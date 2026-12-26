#!/bin/sh
# aspect: errors
# What a dump of a stage must show: one rule for the scripts of tests/runtime that read one (`.` it). It asks of the script `dumped <file>`,
# the text of the stage with its status as the last line (`rc=0`), and `ok` and `bad`. A pattern that is not found is said with the lines that match
# as much of its beginning as any does, and with the whole text: a failure is read from the log, and no run is made again to know what it was.

# whole <text>: the text, set apart in a log.
whole() { printf '%s\n' "$1" | sed 's/^/        /'; }

# nearest <text> <pattern>: the lines of the text that match the longest beginning of the pattern that any line matches.
nearest() {
  head=$2
  while [ ${#head} -gt 4 ]; do
    head=${head%?}
    case $head in *'|'|*'\') continue ;; esac
    if near=$(printf '%s\n' "$1" | grep -E -- "$head" 2> /dev/null); then
      echo "      it is matched as far as '$head', by:"; whole "$near"; return
    fi
  done
  echo "      no line matches a beginning of it"
}

# shows <name> <file> <regex>...: status 0, no fault, and each pattern in the dump; a pattern that starts with ! must match no line.
shows() {
  name=$1; out=$(dumped "$2"); shift 2
  if ! printf '%s\n' "$out" | tail -1 | grep -qx 'rc=0' || printf '%s\n' "$out" | grep -q 'internal error'; then
    bad "$name: the dump has a fault:"; whole "$out"; return
  fi
  for re in "$@"; do
    case $re in
      !*) if hit=$(printf '%s\n' "$out" | grep -E -- "${re#!}"); then bad "$name: a line matches '${re#!}':"; whole "$hit"; return; fi ;;
      *) if ! printf '%s\n' "$out" | grep -qE -- "$re"; then
          bad "$name: no line matches '$re'"; nearest "$out" "$re"; echo "      the whole text:"; whole "$out"; return
        fi ;;
    esac
  done
  ok "$name"
}
