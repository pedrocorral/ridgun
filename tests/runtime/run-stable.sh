#!/bin/sh
# aspect: result, errors, neighbours
# The build tool on a project made with `stable new`:
#   - `stable run` after `stable build` runs what was built: `stable build` writes the stamp
#     of the sources (up to 1.0.64 only `stable run` did, and the first run built again);
#   - `stable check` reports a source with a type error;
#   - `stable test` asks for a test of each `arch ::` function with a variant.
# Run from the repository root:  sh tests/runtime/run-stable.sh
#   RIDGUNC=/path/to/ridgunc  STABLE=/path/to/stable
set -u
ulimit -v 6000000
ridgunc=${RIDGUNC:-$PWD/bin/ridgunc}
stable=${STABLE:-$PWD/bin/stable}
case $ridgunc in /*) ;; *) ridgunc=$PWD/$ridgunc ;; esac
case $stable in /*) ;; *) stable=$PWD/$stable ;; esac
base=${XDG_CACHE_HOME:-$HOME/.cache}/ridgun-tests
mkdir -p "$base" || exit 1
tmp=$(mktemp -d "$base/stable.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
# `stable` starts the `ridgunc` of the PATH
mkdir -p "$tmp/bin"
cp "$ridgunc" "$tmp/bin/ridgunc"
cp "$stable" "$tmp/bin/stable"
PATH=$tmp/bin:$PATH; export PATH
RIDGUN_JOBS=${RIDGUN_JOBS:-4}; export RIDGUN_JOBS
cd "$tmp" || exit 1
failed=0
ok() { echo "ok    stable: $1"; }
bad() { echo "FAIL  stable: $1"; failed=1; }
plain() { sed 's/\x1b\[[0-9;]*m//g'; }

timeout 120 stable new demo > new.txt 2>&1 || { echo "FAIL  stable: 'stable new demo' failed"; cat new.txt; exit 1; }
cd demo || exit 1

# result: build, then run without a second build
timeout 300 stable build 2>&1 | plain > build.txt
timeout 300 stable run 2>&1 | plain > run.txt
if grep -q "Built native executable" build.txt && grep -q "Hello from demo" run.txt && ! grep -q "Building native executable" run.txt; then
  ok "stable run after stable build runs what was built"
else
  bad "stable run after stable build built again, or did not run"; cat run.txt
fi
echo "-- a change" >> src/main/ridgun/demo/main.ridgun
timeout 300 stable run 2>&1 | plain > run2.txt
if grep -q "Building native executable" run2.txt && grep -q "Hello from demo" run2.txt; then
  ok "stable run after a change of the sources builds again"
else
  bad "stable run after a change did not build again"; cat run2.txt
fi

# errors: a source two folders down with a type error is seen by `stable check`
mkdir -p src/main/ridgun/a
printf 'fn :: near bad Int => Int\n      near bad n =  n + "x"\n' > src/main/ridgun/a/near.ridgun
timeout 300 stable check 2>&1 | plain > check.txt
if grep -q "a/near.ridgun: error" check.txt; then ok "stable check reports a source with a type error"; else bad "stable check did not report a/near.ridgun"; cat check.txt; fi
rm -rf src/main/ridgun/a

# neighbours: an arch function with a variant needs a test file that names it
mkdir -p src/main/ridgun/lib
cat > src/main/ridgun/lib/groups.ridgun <<'EOF'
arch :: twice Tensor[U32 * 4] => Tensor[U32 * 4]
        twice a        =  a_i + a_i
        twice a on x64 =  a_i shl 1
EOF
asks() { grep -q "processor operation 'twice' has a variant and no test names it" "$1"; }
timeout 300 stable test 2>&1 | plain > t1.txt
if asks t1.txt; then ok "an arch function with a variant and no test stops stable test"; else bad "no test was asked for the arch function"; tail -5 t1.txt; fi
printf 'import groups\n\nfn :: main => ()\n      main =\n        t = Tensor[U32 * 4] with 21\n        echo (twice t)\n' > "src/test/ridgun/test groups.ridgun"
timeout 300 stable test 2>&1 | plain > t3.txt
if ! asks t3.txt; then ok "a call of the operation in a test file is its test"; else bad "a real call was not taken as a test"; tail -5 t3.txt; fi

cd /
[ "$failed" -eq 0 ] && echo "the build tool holds"
exit "$failed"
