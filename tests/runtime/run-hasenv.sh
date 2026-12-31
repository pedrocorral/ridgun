#!/bin/sh
# @tests TS-VM-002
# aspect: context, targets
# `sys hasenv` reads the environment the program was started with (1.1.14), on the LLVM path
# (x86_64-linux) and on the pure x86-64 path (x86_64-elf):
#   - a variable set and not empty: `sys hasenv` True, `sys getenv` its value;
#   - a variable set and empty (`env TZ= prog`): True and "";
#   - a variable not set (`env -u TZ prog`): False and "".
# `sys getenv` gives "" for the last two; `sys hasenv` is what tells them apart (glibc reads
# `TZ=""` as UTC and an unset `TZ` as /etc/localtime).
# Run from the repository root:  sh tests/runtime/run-hasenv.sh     RIDGUNC=/path/to/ridgunc
set -u
ulimit -v 6000000
ridgunc=${RIDGUNC:-$PWD/bin/ridgunc}
case $ridgunc in /*) ;; *) ridgunc=$PWD/$ridgunc ;; esac
base=${XDG_CACHE_HOME:-$HOME/.cache}/ridgun-tests
mkdir -p "$base" || exit 1
tmp=$(mktemp -d "$base/hasenv.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
cd "$tmp" || exit 1
cat > main.ridgun <<'EOF'
fn :: main => ()
      main =  echo "{sys hasenv "TZ"} [{sys getenv "TZ"}]"
EOF
fails=0
ok() { echo "ok    $1"; }
bad() { echo "FAIL  $1"; fails=$((fails + 1)); }
for target in x86_64-linux x86_64-elf; do
  RIDGUN_NO_CACHE=1 timeout 300 "$ridgunc" build main.ridgun -o "p-$target" --target "$target" --quiet > build.txt 2>&1
  if [ ! -x "p-$target" ]; then bad "$target: does not build: $(cat build.txt)"; continue; fi
  got=$(env TZ=Europe/Madrid timeout 10 "./p-$target")
  [ "$got" = "True [Europe/Madrid]" ] && ok "$target: TZ set" || bad "$target: TZ set gives '$got'"
  got=$(env TZ= timeout 10 "./p-$target")
  [ "$got" = "True []" ] && ok "$target: TZ empty" || bad "$target: TZ empty gives '$got'"
  got=$(env -u TZ timeout 10 "./p-$target")
  [ "$got" = "False []" ] && ok "$target: TZ unset" || bad "$target: TZ unset gives '$got'"
done
echo "${0##*/}" > "${RIDGUN_ENDED:-/dev/null}"
[ "$fails" -eq 0 ] && echo "sys hasenv tells an empty variable from an unset one" && exit 0
exit 1
