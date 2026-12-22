#!/bin/sh
# aspect: neighbours
# Every case of tests/cases through one stage of the compiler: one rule for the scripts of
# tests/runtime that ask it of their stage (`.` it). The cases are independent, so they run in
# RIDGUN_JOBS lanes (4 when it does not say); each has its own limit of time and memory. Every case
# gives one line of answer, and a case with no answer is a fault: a lane that dies is never a pass.
# It reads $tmp (a folder of the run) and $ridgunc, and is run from the repository root.

# every_case <kb> <stage> <hidden> <builds|refused>: into $n the cases asked and into $faults those
# with a fault, a line each. `builds`: the cases that must build give status 0 and no internal
# error; `refused`: those that want a build error give its text. Lines that match <hidden> are the
# dump itself and are not shown in a fault. Stage 6s is stage 6 for a case marked `-- no-strict`.
every_case() {
  for f in tests/cases/*/*.ridgun; do
    if [ "$4" = refused ]; then grep -q 'expect-build-error:' "$f" || continue
    else grep -q 'expect-build-error' "$f" && continue
      grep -q "^$f	" tests/runtime/declare-decided.txt && continue
    fi
    case " ${open_cases:-} " in *" $f "*) continue ;; esac
    echo "$f"
  done > "$tmp/every.list"
  cat > "$tmp/every.one" <<'ONE'
f=$1; ridgunc=$2; stage=$4; hidden=$5; kind=$6
ulimit -v "$3"
if [ "$stage" = 6s ] && grep -q -- '-- no-strict' "$f"; then stage=6; fi
out=$(timeout 30 "$ridgunc" dump --stage "$stage" "$f" 2>&1; echo "rc=$?")
if [ "$kind" = refused ]; then
  want=$(grep -m1 'expect-build-error:' "$f" | sed 's/.*expect-build-error: //')
  got=$(echo "$out" | grep -v "$hidden" | sed 's#tests/cases/[a-z0-9_-]*/[a-z0-9_]*\.ridgun#main.ridgun#')
  if echo "$got" | grep -qF -- "$want"; then echo "held $f"
  else echo "fault $f: wants '$want'; got $(echo "$got" | grep 'error' | head -1 | cut -c1-300)"; fi
elif echo "$out" | tail -1 | grep -qx 'rc=0' && ! echo "$out" | grep -q 'internal error'; then echo "held $f"
else echo "fault $f: $(echo "$out" | grep -v "$hidden" | head -2 | tr '\n' ' ' | cut -c1-300)"
fi
ONE
  xargs -P "${RIDGUN_JOBS:-4}" -I{} sh "$tmp/every.one" {} "$ridgunc" "$1" "$2" "$3" "$4" < "$tmp/every.list" > "$tmp/every.answers"
  n=$(wc -l < "$tmp/every.list")
  faults=$(sed -n 's/^fault //p' "$tmp/every.answers" | sort)
  answers=$(grep -c '^held \|^fault ' "$tmp/every.answers")
  [ "$answers" -eq "$n" ] || faults="$faults
$((n - answers)) of $n cases gave no answer"
  [ -z "$faults" ] || faults="
$faults"
}
