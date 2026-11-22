#!/bin/sh
# The only way a compiler goes into bin/.
#   sh tests/install.sh <work folder of tests/gate.sh>
# It installs k2 as bin/ridgunc and stable as bin/stable only when the gate of that folder
# passed (gate.txt ends with GATE-PASS) and no source changed after the gate started.
# It writes the version and the time to ~/.cache/ridgun-tests/installs.log, and removes the
# binaries of the work folder (its logs stay).
set -eu
cd "$(dirname "$0")/.."
if [ $# -ne 1 ]; then echo "usage: sh tests/install.sh <work folder of tests/gate.sh>"; exit 2; fi
V=$1
if [ ! -f "$V/gate.txt" ] || [ "$(tail -1 "$V/gate.txt")" != GATE-PASS ]; then
  echo "not installed: the gate of $V did not pass"
  [ -f "$V/gate.txt" ] && cat "$V/gate.txt"
  exit 1
fi
changed=$(find src/main build.ridgun -type f \( -name '*.ridgun' -o -name '*.ll' \) -newer "$V/start.mark" 2> /dev/null | head -1)
if [ -n "$changed" ]; then
  echo "not installed: $changed changed after the gate started; run tests/gate.sh again"
  exit 1
fi
cp -f --remove-destination "$V/k2" bin/ridgunc
cp -f --remove-destination "$V/stable" bin/stable
log=${XDG_CACHE_HOME:-$HOME/.cache}/ridgun-tests/installs.log
mkdir -p "$(dirname "$log")"
echo "$(date '+%Y-%m-%d %H:%M') $(bin/ridgunc --version)" >> "$log"
rm -f "$V/k2" "$V/stable"
echo "installed: $(bin/ridgunc --version)"
