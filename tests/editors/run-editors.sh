#!/bin/sh
# tests/editors/run-editors.sh — the colouring of Ridgun in Emacs, gedit and VS Code.
#   sh tests/editors/run-editors.sh            all
#   sh tests/editors/run-editors.sh --update   writes expected/*.txt again (review the change)
# A part whose tool is missing prints SKIP; with RIDGUN_EDITORS_STRICT=1 that is a failure.
# @tests TS-TOOL-004
# aspect: result, errors, context, neighbours, speed
set -u
cd "$(dirname "$0")/../.." || exit 2
t=$(mktemp -d) || exit 2
trap 'rm -rf "$t"' EXIT
fails=0
ok() { echo "ok   $1"; }
fail() { echo "FAIL $1"; fails=$((fails + 1)); }
need() {
  command -v "$1" >/dev/null 2>&1 && return 0
  echo "SKIP $2: no $1"
  [ "${RIDGUN_EDITORS_STRICT:-0}" = 1 ] && fails=$((fails + 1))
  return 1
}
limit() { (ulimit -v 6000000; timeout 300 "$@"); }
ridgunc prelude > "$t/prelude.ridgun" || { echo "FAIL ridgunc prelude"; exit 1; }
# the fixtures, every source of the compiler (its folders, by phase), and the cases of five groups
files="tests/editors/fixtures/*.ridgun $(find src/main/ridgun/lib -name '*.ridgun' | sort | tr '\n' ' ')"
for d in adts agents files functions guards; do files="$files tests/cases/$d/*.ridgun"; done

if need gjs scanner; then
  for n in mixfix uses; do
    limit gjs tests/editors/scan.gjs.js "$t/prelude.ridgun" "tests/editors/fixtures/$n.ridgun" > "$t/$n.txt"
    if [ "${1:-}" = --update ]; then cp "$t/$n.txt" "tests/editors/expected/$n.txt"; fi
    if diff -u "tests/editors/expected/$n.txt" "$t/$n.txt"; then ok "classes of $n"; else fail "classes of $n"; fi
  done

  # the names of the compiler: one list in the compiler (every row of the registry whose
  # name is a word, as `dump --stage 3b` says it: how the table is written in the source is not asked, FINDINGS E1228; the words of the operators are a list of the scanners' own), copied in both scanners. Neither side has a name the other lacks, but the words of a
  # form of the language that no row holds alone.
  forms="agent_of receive send to try_receive"
  printf 'fn :: main => ()\n      main =  ()\n' > "$t/none.ridgun"
  ridgunc dump --stage 3b "$t/none.ridgun" | sed -n 's/^#[0-9]* fn [a-z_].* spelled \([a-z_0-9]*\) section .*/\1/p' | grep -vxE 'and|or|xor|not|shl|shr|rotl|rotr' | sort -u > "$t/compiler.lst"
  [ "$(wc -l < "$t/compiler.lst")" -gt 100 ] || fail "builtins: the list of the compiler was not found"
  for f in tools/editors/vscode/ridgun-scan.js tools/editors/emacs/ridgun-scan.el; do
    awk '/BUILTINS = |ridgun-scan--builtins$/ { on = 1 } on { print } on && /agent_of/ { exit }' "$f" |
      sed 's,//.*,,; s/^.*BUILTINS = //; s/(defconst [^ ]*//; s/(split-string//; s/(concat//; s/\.split.*//' |
      grep -o '[a-z_0-9]*' | sort -u > "$t/editor.lst"
    printf '%s\n' $forms | sort -u - "$t/compiler.lst" > "$t/wanted.lst"
    lack=$(comm -13 "$t/editor.lst" "$t/wanted.lst" | tr '\n' ' ')
    more=$(comm -23 "$t/editor.lst" "$t/wanted.lst" | tr '\n' ' ')
    if [ -z "$lack$more" ]; then ok "builtins of $f"; else fail "builtins of $f lack: $lack; have, and the compiler has not: $more"; fi
  done
fi

if need gjs "Emacs = scanner" && need emacs "Emacs = scanner"; then
  n=0 bad=0
  for f in $files; do
    n=$((n + 1))
    limit gjs tests/editors/scan.gjs.js --tokens "$t/prelude.ridgun" "$f" > "$t/a"
    limit emacs -Q --batch -l tests/editors/scan.el -- "$t/prelude.ridgun" "$f" > "$t/b" 2> "$t/err"
    if ! [ -s "$t/a" ] || ! cmp -s "$t/a" "$t/b"; then
      bad=$((bad + 1)); echo "  differs: $f"; diff "$t/a" "$t/b" | head -6; tail -3 "$t/err"
    fi
  done
  if [ $bad = 0 ]; then ok "Emacs = scanner on $n files"; else fail "Emacs = scanner: $bad of $n files"; fi
fi

if need emacs "Emacs faces"; then
  if limit emacs -Q --batch -l tests/editors/emacs-faces.el -- "$t/prelude.ridgun" tests/editors/fixtures/*.ridgun \
      src/main/ridgun/lib/common/names.ridgun src/main/ridgun/lib/front/read/lexer.ridgun src/main/ridgun/lib/front/read/parser.ridgun \
      > "$t/faces" 2>&1; then ok "Emacs faces"; else cat "$t/faces"; fail "Emacs faces"; fi
fi

if need gjs gedit; then
  mkdir "$t/lang"
  limit gjs tools/editors/gedit/ridgun-names.js tools/editors/gedit/ridgun.lang "$t/lang/ridgun.lang" tests/editors/fixtures >/dev/null ||
    fail "gedit: names"
  for dir in tools/editors/gedit "$t/lang"; do
    for scheme in tango solarized-dark; do
      limit gjs tests/editors/gedit-colors.gjs.js "$dir" "$scheme" tests/editors/fixtures/mixfix.ridgun > "$t/g" 2> "$t/err" ||
        { cat "$t/err"; fail "gedit load $scheme"; continue; }
      colour() { grep -o -- "$1{#[0-9a-f]*}" "$t/g" | head -1 | grep -o '#[0-9a-f]*'; }
      fun=$(colour describe); op=$(colour add); typ=$(colour Int); num=$(colour 0x1F); sig=$(colour '=>')
      # the parameter `s` of `describe s =` has no colour
      if [ -n "$fun" ] && [ -n "$op" ] && [ -n "$typ" ] && [ -n "$num" ] && [ -n "$sig" ] &&
         [ "$fun" != "$op" ] && [ "$fun" != "$typ" ] && [ "$op" != "$typ" ] &&
         grep -q "describe{$fun} s ={" "$t/g"; then ok "gedit $scheme ($(basename "$dir"))"
      else cat "$t/g"; fail "gedit $scheme: function=$fun operator=$op type=$typ number=$num sign=$sig"; fi
    done
  done
  # with the names of the project, a use of a name of several words is painted
  limit gjs tests/editors/gedit-colors.gjs.js "$t/lang" tango tests/editors/fixtures/uses.ridgun > "$t/g" 2>/dev/null
  if grep -q 'strip{#[0-9a-f]*} module{#[0-9a-f]*} ext{#[0-9a-f]*} path$' "$t/g" && grep -q 'find gone thing path$' "$t/g"
  then ok "gedit names of the project"; else cat "$t/g"; fail "gedit names of the project"; fi

  # GNOME Text Editor: function names are blue in its own schemes, not green
  for pair in Adwaita:#1c71d8 Adwaita-dark:#62a0ea; do
    scheme=${pair%:*} blue=${pair#*:}
    RIDGUN_GSV=5 limit gjs tests/editors/gedit-colors.gjs.js tools/editors/gedit "$scheme" tests/editors/fixtures/mixfix.ridgun > "$t/g" 2> "$t/err"
    if grep -q "describe{$blue} Shape" "$t/g" && grep -q "describe{$blue} s ={" "$t/g"
    then ok "GNOME Text Editor $scheme"; else cat "$t/err" "$t/g"; fail "GNOME Text Editor $scheme: function names are not $blue"; fi
  done

  limit gjs tests/editors/tmgrammar.gjs.js tests/editors/fixtures/mixfix.ridgun > "$t/tm" || fail "TextMate reader"
  missing=
  for s in comment.line entity.name.function.ridgun entity.name.function.operator string.quoted.double \
           meta.interpolation constant.numeric support.type.primitive variable.other.enummember \
           keyword.operator.symbol keyword.operator.sign keyword.operator.word; do
    grep -q ":$s" "$t/tm" || missing="$missing $s"
  done
  if [ -z "$missing" ]; then ok "TextMate scopes"; else fail "TextMate lacks:$missing"; fi
fi

echo "${0##*/}" > "${RIDGUN_ENDED:-/dev/null}"
if [ $fails = 0 ]; then echo "editors: all passed"; else echo "editors: $fails failed"; exit 1; fi
