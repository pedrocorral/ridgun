#!/bin/sh
# packed-text.sh FILE: the bytes of FILE as the items of a list of texts of a source of Ridgun, six
# bits a character: the character of code 48 + v for the value v, four for three bytes, the first
# bits first (`bytes unpacked`, src/main/ridgun/lib/common/packed.ridgun). base64 cuts the bytes so;
# only its characters are others. `\\` is written twice, as in every text of a source.
set -eu
base64 -w 4096 "$1" | tr 'A-Za-z0-9+/=' '0-o0' | sed 's/\\/\\\\/g; s/.*/"&"/' | paste -sd, - | sed 's/,/, /g'
