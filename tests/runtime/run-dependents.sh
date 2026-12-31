#!/bin/sh
# @tests TS-COMP-034
# aspect: context, speed, memory
# A program takes the libraries the way every project but libs takes them: as bundles in
# .stable/deps. This builds such a program with the crypto library of ../libs and checks:
#   1. the processor units of its `arch ::` functions are in the IR;
#   2. SHA-256 and HMAC run inside a time bound (ten times the time measured when right).
# Why: up to 1.0.58 the variants of an `arch ::` function of a bundle were dropped and the
# program ran the portable definition: SHA-256 120 to 400 times slower in every dependent
# project, and no test saw it (Vonkeep, 2026-11-22).
# Run from the repository root:  sh tests/runtime/run-dependents.sh
#   RIDGUNC=/path/to/ridgunc   LIBS=/path/to/libs (default ../libs)
# Every process here has a bound of memory and of time. The work folder is in the cache
# folder of the user, not in /tmp (memory on many systems), and is removed at the end.
set -u
ulimit -v 6000000
ridgunc=${RIDGUNC:-$PWD/bin/ridgunc}
case $ridgunc in /*) ;; *) ridgunc=$PWD/$ridgunc ;; esac
libs=${LIBS:-$PWD/../libs}
# the bundles the library itself makes, as the gate takes them
bundles=$libs/target/bundles
if [ ! -f "$bundles/crypto.ridgunlib" ]; then
  echo "FAIL  dependents: no bundle of the crypto library in $libs/target/bundles (set LIBS)"
  exit 1
fi
if [ ! -d "$libs/src/main/ridgun/lib" ]; then
  echo "FAIL  dependents: no sources of the crypto library at $libs (set LIBS)"
  exit 1
fi
base=${XDG_CACHE_HOME:-$HOME/.cache}/ridgun-tests
mkdir -p "$base" || exit 1
tmp=$(mktemp -d "$base/dependents.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/.stable/deps"
cp "$bundles"/*.ridgunlib "$tmp/.stable/deps/" || exit 1
cd "$tmp" || exit 1
# `sha256 bytes`: the crypto library dropped `sha256 raw`, which only called it (libs e521969,
# 2026-12-06; the 1.1.28 gate found the program no longer built, with 1.1.27 too).
cat > main.ridgun <<'EOF'
import crypto

fn :: rep (Int => Int) Int Int => Int
      rep f acc n =
        | n <= 0    => acc
        | otherwise => rep f (acc + (f n)) (n - 1)

fn :: ns each (Int => Int) Int => Int
      ns each f n =
        t = sys time ns
        r = rep f 0 n
        ((sys time ns) - t + r - r) / n

-- Written here: the program names no module of the library but the one it measures.
fn :: letters Int => String
      letters n =
        | n <= 0 => ""
        | otherwise => "s" + (letters (n - 1))

fn :: main => ()
      main =
        m40 = letters 40
        m4096 = letters 4096
        k = sha256 bytes "key"
        echo (sha256 hex "abc")
        echo (ns each (i => str len (sha256 bytes m40)) 2000)
        echo (ns each (i => str len (sha256 bytes m4096)) 200)
        echo (ns each (i => str len (hmac sha256 k m40)) 1000)
EOF
failed=0
if ! RIDGUN_KEEP_IR="$tmp/prog.ll" timeout 300 "$ridgunc" build main.ridgun -o prog --quiet > build.log 2>&1; then
  echo "FAIL  dependents: the program with crypto as a dependency does not build"
  cat build.log
  exit 1
fi
# a function told the features of a processor that calls an instruction of SHA-256: what the IR says, whatever the function is called
units=$(awk '/^define / { told = /"target-features"="[^"]*\+sha/ } told && /call .*@llvm\.(x86\.sha256|aarch64\.crypto\.sha256)/ { n++; told = 0 } END { print n + 0 }' prog.ll)
if [ "$units" -gt 0 ]; then
  echo "ok    dependents: $units functions of a processor with SHA-256 in the IR"
else
  echo "FAIL  dependents: no function of a processor with SHA-256 in the IR: the arch functions of the bundle lost their variants"
  failed=1
fi
timeout 60 ./prog > out.txt 2>&1
rc=$?
if [ "$rc" -ne 0 ]; then
  echo "FAIL  dependents: the program ended with status $rc"
  cat out.txt
  exit 1
fi
digest=$(sed -n 1p out.txt)
if [ "$digest" = "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad" ]; then
  echo "ok    dependents: sha256 of \"abc\""
else
  echo "FAIL  dependents: sha256 of \"abc\" is '$digest'"
  failed=1
fi
# check <line> <name> <bound in ns>
check() {
  got=$(sed -n "$1p" out.txt)
  case $got in ''|*[!0-9]*) echo "FAIL  dependents: $2: no time read ('$got')"; failed=1; return ;; esac
  if [ "$got" -le "$3" ]; then
    echo "ok    dependents: $2 takes $got ns (bound $3)"
  else
    echo "FAIL  dependents: $2 takes $got ns, over the bound of $3 ns"
    failed=1
  fi
}
# Measured right on a Ryzen 7 8845HS: 400, 8500 and 800 ns. Wrong (1.0.58): 60000, 3650000, 220000.
check 2 "sha256 bytes of 40 bytes" 6000
check 3 "sha256 bytes of 4096 bytes" 100000
check 4 "hmac sha256 of 40 bytes" 12000
# Memory of the compiler: the same program built with --strict takes about the memory it
# takes without. Up to 1.0.60 the strict pass over the headers kept memory for each token it
# read: a program on the crypto library took four times the memory to build with --strict
# (1.5 GB against 384 MB for a suite of libs) and did not build under a limit of 4 GB of
# address space (libs, 2026-11-22). The bound: strict at most 1.5 times the plain build.
# peak_kb <args of ridgunc...>: the highest resident memory of the compiler process, in KB
peak_kb() {
  "$ridgunc" "$@" > mem.log 2>&1 &
  pid=$!
  top=0
  while kill -0 "$pid" 2> /dev/null; do
    v=$(awk '/VmHWM/{print $2}' "/proc/$pid/status" 2> /dev/null)
    case $v in ''|*[!0-9]*) ;; *) [ "$v" -gt "$top" ] && top=$v ;; esac
    sleep 0.05
  done
  wait "$pid" || top=0
  echo "$top"
}
# The layout where it showed: the libraries as files of the project itself (as in libs, whose
# suites import ../../main/ridgun/lib), so the strict pass reads the headers of all of them.
mkdir -p "$tmp/own/src/main/ridgun/lib" "$tmp/own/src/test/ridgun"
cp -r "$libs/src/main/ridgun/lib/." "$tmp/own/src/main/ridgun/lib/"  # with the folders its modules are in
cp "$libs/build.ridgun" "$tmp/own/"
{ echo "import tls"; echo "import mail"; cat main.ridgun; } > "$tmp/own/src/test/ridgun/main.ridgun"
cd "$tmp/own" || exit 1
# RIDGUN_NO_CACHE: both are real builds. With the cache of executables a second run of this
# script took the plain build from the cache (11 MB) and failed the bound against a real
# strict build (92 MB), on 2026-11-25.
export RIDGUN_NO_CACHE=1
plain=$(peak_kb build src/test/ridgun/main.ridgun -o prog3 --quiet)
strict=$(peak_kb build --strict src/test/ridgun/main.ridgun -o prog4 --quiet)
unset RIDGUN_NO_CACHE
if [ "$plain" -eq 0 ] || [ "$strict" -eq 0 ]; then
  echo "FAIL  dependents: the memory of the build was not read (plain $plain KB, strict $strict KB)"
  cat mem.log
  failed=1
elif [ "$strict" -le $((plain * 3 / 2)) ]; then
  echo "ok    dependents: the build with --strict takes $((strict / 1024)) MB, the plain build $((plain / 1024)) MB"
else
  echo "FAIL  dependents: the build with --strict takes $((strict / 1024)) MB, over 1.5 times the $((plain / 1024)) MB of the plain build"
  failed=1
fi
# Time of the strict check: `check --strict` takes about the time of `check`. Up to 1.0.61 the
# strict pass copied all the tokens that were left at every header (the parser's header scan
# puts a token back in front of the rest): 2.5 s more for a suite of libs. Bound: 1.6 times.
ms_of() {
  t0=$(date +%s%N)
  "$ridgunc" "$@" > time.log 2>&1 || { echo 0; return; }
  echo $(( ($(date +%s%N) - t0) / 1000000 ))
}
plain_ms=$(ms_of check src/test/ridgun/main.ridgun)
strict_ms=$(ms_of check --strict src/test/ridgun/main.ridgun)
if [ "$plain_ms" -eq 0 ] || [ "$strict_ms" -eq 0 ]; then
  echo "FAIL  dependents: check failed (plain $plain_ms ms, strict $strict_ms ms)"
  head -c 300 time.log; echo
  failed=1
elif [ "$strict_ms" -le $((plain_ms * 16 / 10 + 200)) ]; then
  echo "ok    dependents: check --strict takes $strict_ms ms, check $plain_ms ms"
else
  echo "FAIL  dependents: check --strict takes $strict_ms ms, over 1.6 times the $plain_ms ms of check"
  failed=1
fi
cd /
[ "$failed" -eq 0 ] && echo "a program with crypto as a dependency runs its processor operations inside the bounds"
echo "${0##*/}" > "${RIDGUN_ENDED:-/dev/null}"
exit "$failed"
