#!/bin/sh
# aspect: errors, result, targets, neighbours
# The command line of ridgunc: what it does with a word it does not know, and where its flags
# may stand.
#   - an unknown target stops the build with a message and status 1 (up to 1.0.64 it gave an
#     x86-64 ELF without a word);
#   - an unknown command says so and ends with status 2 (it printed the help with status 0);
#   - `--timings`, `--strict` and `--quiet` may stand anywhere, alone or together (`--timings`
#     before the file was read as the file);
#   - the targets a project builds for give a file: x86_64-linux, x86_64-elf, wasm32.
# Run from the repository root:  sh tests/runtime/run-cli.sh     RIDGUNC=/path/to/ridgunc
set -u
ulimit -v 6000000
ridgunc=${RIDGUNC:-$PWD/bin/ridgunc}
case $ridgunc in /*) ;; *) ridgunc=$PWD/$ridgunc ;; esac
base=${XDG_CACHE_HOME:-$HOME/.cache}/ridgun-tests
mkdir -p "$base" || exit 1
tmp=$(mktemp -d "$base/cli.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
cd "$tmp" || exit 1
cat > main.ridgun <<'EOF'
fn :: main => ()
      main =  echo "built"
EOF
failed=0
ok() { echo "ok    cli: $1"; }
bad() { echo "FAIL  cli: $1"; failed=1; }

# errors
timeout 120 "$ridgunc" build main.ridgun -o x --target nosuchmachine > out.txt 2>&1; rc=$?
if [ "$rc" -eq 1 ] && grep -q "unknown target 'nosuchmachine'" out.txt && [ ! -e x ]; then ok "an unknown target stops the build"; else bad "unknown target: status $rc, $(head -c 200 out.txt)"; fi
timeout 120 "$ridgunc" bild main.ridgun > out.txt 2>&1; rc=$?
if [ "$rc" -eq 2 ] && grep -q "unknown command 'bild'" out.txt; then ok "an unknown command ends with status 2"; else bad "unknown command: status $rc, $(head -c 200 out.txt)"; fi
timeout 120 "$ridgunc" > out.txt 2>&1; rc=$?
if [ "$rc" -eq 0 ] && grep -q "^Usage:" out.txt; then ok "no command prints the help"; else bad "no command: status $rc"; fi

# result: the version names the processor ridgunc runs on (it said x86_64 on every machine)
case $(uname -m) in aarch64|arm64) cpu=aarch64 ;; *) cpu=x86_64 ;; esac
timeout 120 "$ridgunc" version > out.txt 2>&1
if grep -q ", $cpu-" out.txt; then ok "the version names the processor of this machine ($cpu)"; else bad "the version does not name $cpu: $(head -c 200 out.txt)"; fi

# result: the flags anywhere
for form in "build --timings main.ridgun -o t1" "build main.ridgun --timings -o t1" "build main.ridgun -o t1 --timings"; do
  rm -f t1
  timeout 300 "$ridgunc" $form > out.txt 2>&1; rc=$?
  if [ "$rc" -eq 0 ] && [ -x t1 ] && grep -q "ridgunc timings" out.txt && [ "$(./t1)" = built ]; then ok "'$form' builds and prints the times"; else bad "'$form': status $rc, $(head -c 200 out.txt)"; fi
done

# neighbours: the three flags together
rm -f t2
timeout 300 "$ridgunc" --strict build --quiet --timings main.ridgun -o t2 > out.txt 2>&1; rc=$?
if [ "$rc" -eq 0 ] && [ -x t2 ] && grep -q "ridgunc timings" out.txt && ! grep -q "Native executable created" out.txt; then ok "--strict, --quiet and --timings together"; else bad "three flags: status $rc, $(head -c 200 out.txt)"; fi

# targets
for t in x86_64-linux x86_64-elf; do
  rm -f t3
  timeout 300 "$ridgunc" build main.ridgun -o t3 --target "$t" --quiet > out.txt 2>&1; rc=$?
  if [ "$rc" -eq 0 ] && [ "$(./t3 2>&1)" = built ]; then ok "target $t builds and runs"; else bad "target $t: status $rc, $(head -c 200 out.txt)"; fi
done
rm -f t4.wasm
timeout 300 "$ridgunc" build main.ridgun -o t4.wasm --target wasm32 --quiet > out.txt 2>&1; rc=$?
if [ "$rc" -eq 0 ] && [ "$(head -c 4 t4.wasm | od -An -c | tr -d ' ')" = '\0asm' ]; then ok "target wasm32 gives a WebAssembly module"; else bad "target wasm32: status $rc, $(head -c 200 out.txt)"; fi

cd /
[ "$failed" -eq 0 ] && echo "the command line holds"
exit "$failed"
