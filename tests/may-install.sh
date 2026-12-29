#!/bin/sh
# Whether a compiler may be installed: an install is of a binary, so every check asked for ran on those very bytes (FINDINGS E983).
#   sh tests/may-install.sh <version> <binary> <record> <asked> <known> <changed>
# <record> is what tests/checked.sh writes. <asked> holds the checks, one a line: its name, then why it is asked. <known> holds the lines that are known to fail,
# each with the row of docs/compiler/FINDINGS.md that says why: `<row> <check> <regular expression of the line, from its beginning to its end>`. It ends in `$` and has no `.*` nor
# `.+`: a part of the line that may be anything may be another failure, and the row speaks of one (FINDINGS E1058).
# A line `<row> <check> stops <regular expression>` is of a check whose own script ends at that line: what it asks after it did not run, and that is said, before the rest. It lets by that
# line alone, as the last one that fails; every other check that was cut off refuses, and so does this one when it says anything else.
# A line `none <list> <regular expression>` of <asked> asks for no check: <list>, a path from the root of the repository, is to hold no line that
# matches, comments apart. What stands in a list of what is known (tests/runtime/known.py) is work still open, and this is how a version says that it is to be done.
# <changed> holds the paths of the files the version changes, one a line. Each group tests/before-install.sh gives for them is a check of <asked>, or stands in a line
# `left <groups> until <version>: <why>` of it: what a table asks and nobody ran is seen before the install, and not by the gate after it (FINDINGS E1014).
# That version is later than this one, and it pays: a group some version left until <version> (tests/installed) is a check of <asked> there, for a reason that nobody
# asks again is no reason. It is owed until a version as late as the one named is installed.
# Of each check the last run on these bytes counts. It is refused when there is none, when a line of it fails and is not known, when it
# ended with 1 and says no line that fails, and when it did not come to its end: it ended with anything but 0 or 1, or with 1 and without
# its last line that says how many lines it ran and how many failed. One that breaks after a known line is seen by that.
# The known lines that failed are said first: the compiler is installed with them open, and never as if nothing had failed.
# Exit status 0 when it may be installed, 1 when not.
set -u
if [ $# -ne 6 ]; then echo "usage: sh tests/may-install.sh <version> <binary> <record> <asked> <known> <changed>"; exit 2; fi
version=$1; shift; installed=${INSTALLED:-$(dirname "$0")/installed}
binary=$1; record=$2; asked=$3; known=$4; changed=$5; rows=$(dirname "$0")/../docs/compiler/FINDINGS.md
for f in "$binary" "$record" "$asked" "$changed"; do [ -s "$f" ] || { echo "REFUSED  there is no $f, or it is empty"; exit 1; }; done
hash=$(sha256sum "$binary" | cut -c1-64)
tmp=$(mktemp -d) || exit 1
trap 'rm -rf "$tmp"' EXIT
sed '/^#/d' "$known" > "$tmp/known"
: > "$tmp/open"; : > "$tmp/said"; refused=0; held=0; short=0
no() { echo "REFUSED  $1" >> "$tmp/said"; refused=$((refused + 1)); }
while read -r row check text; do
  [ -n "$row" ] || continue
  text=${text#stops }
  [ -n "$check" ] && [ -n "$text" ] || no "the known line of $row names no check or no text"
  grep -q "^| $row |" "$rows" || no "the known line of $row has no row in FINDINGS"
  case $text in *'.*'*|*'.+'*) no "the known line of $row leaves a part of the line to be anything" ;; *'$') ;; *) no "the known line of $row does not say how the line ends" ;; esac
done < "$tmp/known"
# later ONE OTHER: whether ONE is a later version than OTHER
later() { [ "$1" != "$2" ] && [ "$(printf '%s\n' "$1" "$2" | sort -V | tail -n 1)" = "$1" ]; }
grep '^left ' "$asked" | grep -vE '^left [^:]*[^: ][^:]* until [0-9][0-9.]*: *[^ ]' > "$tmp/bare"
while IFS= read -r line; do no "a line that leaves groups names none, no version that pays or no reason: $line"; done < "$tmp/bare"
sed -n 's/^left \([^:]*\) until [0-9.]*:.*/\1/p' "$asked" | tr ' ' '\n' > "$tmp/left"
for until in $(sed -n 's/^left [^:]* until \([0-9.]*\):.*/\1/p' "$asked" | sort -u); do later "$until" "$version" || no "what is left until $until is due: this is $version"; done
newest=$(ls "$installed" | sed -n 's/\.asked$//p' | sort -V | tail -n 1)
cat "$installed"/*.asked 2> /dev/null | sed -n 's/^left \([^:]*\) until \([0-9.]*\):.*/\2 \1/p' | awk '{ for (i = 2; i <= NF; i++) print $1, $i }' | sort -u > "$tmp/owed"
while read -r until group; do
  { later "$until" "$version" || ! later "$until" "$newest"; } && continue
  awk '!/^#/ { print $1 }' "$asked" | grep -qxF -- "$group" || no "$group was left until $until and is not asked"
done < "$tmp/owed"
for group in $(sh "$(dirname "$0")/before-install.sh" < "$changed" | sed -n 's/^groups//p'); do
  awk '!/^#/ { print $1 }' "$asked" | grep -qxF -- "$group" || grep -qxF -- "$group" "$tmp/left" || no "the change asks for $group (tests/before-install.txt), which is neither asked nor left with a reason"
done
sed -n 's/^none *//p' "$asked" > "$tmp/empty"
while read -r list text; do
  [ -n "$list" ] && [ -n "$text" ] || { no "a line that asks for none in $asked names no list or no text"; continue; }
  [ -f "$(dirname "$0")/../$list" ] || { no "there is no $list, which is to hold none of: $text"; continue; }
  left=$(grep -v '^#' "$(dirname "$0")/../$list" | grep -cE -e "$text")
  if [ "$left" -eq 0 ]; then echo "held     none in $list: $text" >> "$tmp/said"; else no "$list still holds $left of: $text"; fi
done < "$tmp/empty"
for name in $(awk '!/^#/ && NF && $1 != "left" && $1 != "none" { print $1 }' "$asked"); do
  awk -v h="$hash" -v n="$name" '$1 == "check" && $2 == h && $3 == n { last = $4; k = 0; whole = "cut"; next }
    $1 == "ended" && $2 == h && $3 == n { whole = "whole" }
    $1 == "fails" && $2 == h && $3 == n { sub(/^fails [^ ]+ [^ ]+ /, ""); line[++k] = $0 }
    END { print last, whole; for (i = 1; i <= k; i++) print line[i] }' "$record" > "$tmp/run"
  status=$(sed -n '1s/ .*//p' "$tmp/run"); whole=$(sed -n '1s/.* //p' "$tmp/run"); sed 1d "$tmp/run" > "$tmp/fails"
  if [ -z "$status" ]; then
    other=$(awk -v n="$name" '$1 == "check" && $3 == n { o = substr($2, 1, 12) } END { print o }' "$record")
    if [ -n "$other" ]; then no "$name ran on another binary only, $other"; else no "$name never ran"; fi
    continue
  fi
  case $status in 0|1) ;; *) no "$name did not come to its end: it ended with $status"; continue ;; esac
  if [ "$status" -eq 1 ] && [ ! -s "$tmp/fails" ]; then no "$name ended with 1 and says no line that fails"; continue; fi
  stops=$(while read -r r check text; do case $text in 'stops '*) [ "$check" = "$name" ] && tail -n 1 "$tmp/fails" | grep -qE -e "^(${text#stops })" && { echo "$r"; break; } ;; esac; done < "$tmp/known")
  if [ -n "$stops" ]; then echo "OPEN     $stops, $name stops at its line that fails: what it asks after it did not run" >> "$tmp/open"
  elif [ "$status" -eq 1 ] && [ "$whole" = cut ]; then no "$name did not come to its end: it ended with 1 and does not say how many lines it ran"; fi
  bad=0
  while IFS= read -r line; do
    row=$(while read -r r check text; do [ "$check" = "$name" ] && printf '%s\n' "$line" | grep -qE -e "^(${text#stops })" && { echo "$r"; break; }; done < "$tmp/known")
    if [ -n "$row" ]; then echo "OPEN     $row, $name: $line" >> "$tmp/open"; else no "$name: $line"; bad=1; fi
  done < "$tmp/fails"
  if [ ! -s "$tmp/fails" ]; then held=$((held + 1)); echo "held     $name" >> "$tmp/said"; elif [ "$bad" -eq 0 ]; then short=$((short + 1)); fi
done
[ $((held + short + refused)) -gt 0 ] || no "no check is asked for"
cat "$tmp/open" "$tmp/said"
opened=$(sed 's/^OPEN *\([^,]*\),.*/\1/' "$tmp/open" | sort -u | paste -sd' ' -)
if [ "$refused" -gt 0 ]; then echo "$binary may not be installed: $refused refused, $(printf '%.12s' "$hash")"; exit 1; fi
if [ -n "$opened" ]; then echo "$binary may be installed with these open: $opened; $held checks held, $short have a known line that fails, $(printf '%.12s' "$hash")"
else echo "$binary may be installed: $held checks held, none open, $(printf '%.12s' "$hash")"; fi
