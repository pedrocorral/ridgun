#!/bin/sh
# The measures of a timed case. A case that times itself prints, whether it holds or not, one line
#   measure: <what>: <took> ns, yardstick <base> ns, bound <bound> ns
# beside what it promises. This takes those lines out of OUT, so that what is left is what the case
# promises, and adds each to the log of measures with the name of the case and its margin: what is
# left of the bound, in hundredths of it (below 0: over the bound).
# Why always: a report that keeps a number only when a case fails says nothing of how near the
# others are, nor whether they were measured at all.
#   sh tests/measures.sh OUT NAME [LOG]      LOG: $RIDGUN_MEASURES, else the lines are only taken out
#   sh tests/measures.sh limit NAME WHAT MEASURE BOUND UNIT      one line for a limit of a header
log=${RIDGUN_MEASURES:-/dev/null}
# One line of the log: name n, text w, measure t, bound b.
said='function said(n, w, t, b) { printf "%s: %s, margin %d %%\n", n, w, (b > 0) ? int((b - t) * 100 / b) : 0 }'
if [ "$1" = limit ]; then
  awk -v n="$2" -v w="$3 $4 $6, bound $5 $6" -v t="$4" -v b="$5" "$said"' BEGIN { said(n, w, t, b) }' >> "$log"
  exit 0
fi
out=$1; name=$2; log=${3:-$log}
grep -q '^measure: ' "$out" || exit 0
sed -n 's/^measure: //p' "$out" | awk -v n="$name" "$said"'
  { t = ""; b = 0
    for (i = 1; i < NF; i++) { if ($i == "bound") b = $(i + 1); if ($(i + 1) == "ns," && t == "") t = $i }
    said(n, $0, t + 0, b + 0) }' >> "$log"
sed '/^measure: /d' "$out" > "$out.kept" && cat "$out.kept" > "$out" && rm -f "$out.kept"
