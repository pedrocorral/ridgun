#!/bin/sh
# The groups a change runs before it is installed, by what it touches (tests/before-install.txt).
#   git diff --name-only HEAD | sh tests/before-install.sh      the groups for the paths read, one line; then the units and the
#                                                               folders of cases the change itself holds
#   sh tests/before-install.sh --whole                          whether every group is in the table, every name in it is a group, and every
#                                                               folder of sources has a line of its own
# The script of a group asks for its group. A source with no line of its own in the table takes every group. Exit status 1 when a group is in no line, or a name is no group.
cd "$(dirname "$0")/.." || exit 1
table=tests/before-install.txt
groups=$( { for f in tests/runtime/run-*.sh; do b=${f##*/run-}; echo "${b%.sh}"; done; echo editors; } | sort -u)
if [ "${1:-}" = --whole ]; then
  named=$(sed '/^#/d' "$table" | awk '{ for (i = 2; i <= NF; i++) print $i }' | sort -u)
  bad=0
  for g in $groups; do printf '%s\n' $named | grep -qxF -- "$g" || { echo "FAIL  before the install: no line of $table names the group $g"; bad=1; }; done
  for g in $named; do printf '%s\n' $groups | grep -qxF -- "$g" || { echo "FAIL  before the install: $table names $g, which is no group"; bad=1; }; done
  for d in $(find src/main -type f ! -path '*/__pycache__/*' | sed 's|/[^/]*$|/|' | sort -u); do
    [ "$(echo "$d" | sh tests/before-install.sh | sed -n 's/^groups//p' | wc -w)" -lt "$(echo $groups | wc -w)" ] || { echo "FAIL  before the install: $d has no line of its own in $table, so a change there asks every group"; bad=1; }
  done
  [ "$bad" -eq 0 ] && echo "ok    before the install: every group is in the table, and every folder of sources has its line"
  exit "$bad"
fi
awk -v every="$(echo $groups)" '
  FNR == NR { if ($0 !~ /^#/ && $1 != "after") { n++; start[n] = $1; for (i = 2; i <= NF; i++) asks[n] = asks[n] " " $i }; next }
  # a line whose folder has folders with lines of their own is not the line of a new one beside them
  !read { read = 1; for (k = 1; k <= n; k++) for (j = 1; j <= n; j++) if (j != k && start[j] ~ /\/$/ && index(start[j], start[k]) == 1) wide[k] = 1 }
  { seen = 0
    for (k = 1; k <= n; k++) if (start[k] == "*" || index($0, start[k]) == 1) { if (start[k] != "*" && !wide[k]) seen = 1; m = split(asks[k], g, " "); for (i = 1; i <= m; i++) if (!(g[i] in given)) { given[g[i]] = 1; out = out " " g[i] } }
    if ($0 ~ /^tests\/runtime\/run-.*\.sh$/) { g[1] = $0; sub(/^tests\/runtime\/run-/, "", g[1]); sub(/\.sh$/, "", g[1]); if (!(g[1] in given)) { given[g[1]] = 1; out = out " " g[1] } }
    if ($0 ~ /^src\/main\// && !seen) { m = split(every, g, " "); for (i = 1; i <= m; i++) if (!(g[i] in given)) { given[g[i]] = 1; out = out " " g[i] } }
    if ($0 ~ /^src\/test\/ridgun\/test .*\.ridgun$/) { u = $0; sub(/^src\/test\/ridgun\/test /, "", u); sub(/\.ridgun$/, "", u); units = units "\nunit   " u }
    if ($0 ~ /^tests\/cases\//) { split($0, p, "/"); if (!(p[3] in folder)) { folder[p[3]] = 1; cases = cases " " p[3] } } }
  END { print "groups" out units; if (cases != "") print "cases " cases }' "$table" -
