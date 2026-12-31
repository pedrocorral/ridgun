#!/bin/sh
# @tests TS-COMP-047
# The proofs of form of the design (docs/compiler/design/form): each file is a program of the language
# with empty leaves, and the design says each passes `ridgunc check`. One line for each; 1 when one fails.
#   RIDGUNC=<compiler> sh tests/runtime/run-design-form.sh
cd "$(dirname "$0")/../../docs/compiler/design/form" || exit 2
ridgunc=${RIDGUNC:-../../../../bin/ridgunc}
ulimit -v 6000000
bad=0
for f in *.ridgun; do
  if out=$(timeout 60 "$ridgunc" check "$f" 2>&1); then
    echo "PASS form $f"
  else
    bad=1
    echo "FAIL form $f"
    printf '%s\n' "$out" | head -40
  fi
done
echo "${0##*/}" > "${RIDGUN_ENDED:-/dev/null}"
exit $bad
