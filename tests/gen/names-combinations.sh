#!/usr/bin/env bash
# Writes the cases tests/cases/names/combinations_<seed>.ridgun: programs whose names are made of
# the same few words (the operator words `not`, `or`, `and`, `xor`, and others), a long name of up
# to 20 words, many names that are pieces of it, other names, and locals named with those words,
# written in many combinations (ADR-0031 rules 1 to 4; the user, 2026-12-09: a test names no
# operator except as a function of the compiler next to those of the program).
#
# Every function returns id * 1000 + the sum of i * operand i, so the output says which function
# each call reached and with which operands in which order. The expected output follows the rule
# of the specification only (docs/lang/names.md): at each place the longest name written whole;
# a local is a word of a name only as its first word; parentheses hold one operand.
#
# Usage: tests/gen/names-combinations.sh [first seed] [last seed]
set -euo pipefail
here="$(cd "$(dirname "$0")/.." && pwd)"
out="$here/cases/names"
first="${1:-1}"
last="${2:-20}"

for seed in $(seq "$first" "$last"); do
  awk -v seed="$seed" '
  function pick(n) { return int(rand() * n) + 1 }
  function words_of(t,   a, n, i, s) { n = split(t, a, " "); s = ""; for (i = 1; i <= n; i++) if (a[i] != "_") s = s (s == "" ? "" : " ") a[i]; return s }
  function nwords(t) { return split(words_of(t), tmp_w, " ") }
  function nslots(t,   a, n, i, c) { n = split(t, a, " "); c = 0; for (i = 1; i <= n; i++) if (a[i] == "_") c++; return c }
  function add_name(t,   k) {
    k = words_of(t)
    if (nwords(t) < 2 || (k in seen)) return 0
    seen[k] = 1; nn++; name[nn] = t; nid[nn] = nn + 10; return 1
  }
  # later words: a local with such a name could not be written in its place (rule 1)
  function mark_later(t,   a, n, i, first) {
    n = split(t, a, " "); first = 1
    for (i = 1; i <= n; i++) if (a[i] != "_") { if (!first) later[a[i]] = 1; first = 0 }
  }
  # One call of name j, written with its operands: sets PV to its value, returns its text.
  function piece(j, depth,   a, n, i, s, v, k, txt, sub_v, w, r) {
    n = split(name[j], a, " "); s = ""; v = nid[j] * 1000; k = 0
    for (i = 1; i <= n; i++) {
      if (a[i] != "_") { s = s (s == "" ? "" : " ") a[i]; continue }
      k++
      r = rand()
      if (r < 0.15 && depth < 2) { txt = "(" piece(pick(nn), depth + 1) ")"; sub_v = PV }
      else if (r < 0.32 && nloc > 0) { w = pick(nloc); txt = loc[w]; sub_v = locv[w] }
      else { sub_v = pick(9); txt = sub_v }
      s = s (s == "" ? "" : " ") txt; v += k * sub_v
    }
    PV = v; return s
  }
  BEGIN {
    srand(seed)
    np = split("not or and xor more less over under keep turn hold spin glow rise fall deep wide", pool, " ")
    isop["not"] = 1; isop["or"] = 1; isop["and"] = 1; isop["xor"] = 1
    L = (seed <= 3) ? 20 : 6 + pick(9)
    big = ""; ns = 0
    for (i = 1; i <= L; i++) {
      big = big (big == "" ? "" : " ") pool[pick(np)]
      if (ns < 6 && rand() < 0.3) { big = big " _"; ns++ }
    }
    nn = 0
    add_name(big); bigj = nn
    nb = split(big, be, " ")
    want = 10 + pick(11)
    for (tries = 0; tries < 400 && nn < want + 1; tries++) {
      s = pick(nb); while (s <= nb && be[s] == "_") s++
      if (s > nb) continue
      e = s + 1 + pick(7); if (e > nb) e = nb
      t = ""; for (i = s; i <= e; i++) t = t (t == "" ? "" : " ") be[i]
      add_name(t)
    }
    for (tries = 0; tries < 50 && nn < want + 6; tries++) {
      # some names take their first operand before their first word (`_ a b`, FR-COMP-014)
      t = (rand() < 0.3) ? "_" : ""; m = 2 + pick(3)
      for (i = 1; i <= m; i++) { t = t (t == "" ? "" : " ") pool[pick(np)]; if (rand() < 0.35) t = t " _" }
      add_name(t)
    }
    for (j = 1; j <= nn; j++) mark_later(name[j])
    # locals: words that are no later word of any name and no operator
    nloc = 0
    for (i = 1; i <= np; i++) if (!(pool[i] in later) && !(pool[i] in isop)) { nloc++; loc[nloc] = pool[i]; locv[nloc] = 100 + i }
    for (j = 1; j <= nn; j++) {
      n = split(name[j], a, " "); sig = ""; lhs = ""; body = nid[j] * 1000; k = 0
      for (i = 1; i <= n; i++) {
        if (a[i] == "_") { k++; sig = sig " Int"; lhs = lhs " p" k; body = body " + " k " * p" k }
        else { sig = sig " " a[i]; lhs = lhs " " a[i] }
      }
      decl[j] = (k > 0 ? "op ::" : "fn ::") sig " => Int\n      " substr(lhs, 2) " =  " body
    }
    nl = 0
    for (j = 1; j <= nn; j++) { nl++; line[nl] = piece(j, 0); val[nl] = PV }
    for (r = 0; r < 3; r++) { nl++; line[nl] = piece(bigj, 0); val[nl] = PV }
    for (r = 0; r < 12; r++) {
      m = 2 + pick(3); s = ""; v = 0
      for (i = 1; i <= m; i++) { s = s (s == "" ? "" : " + ") piece(pick(nn), 0); v += PV }
      nl++; line[nl] = s; val[nl] = v
    }
    printf "-- @tests TS-COMP-005\n"
    printf "-- aspect: result, neighbours\n"
    printf "-- case: generated (tests/gen/names-combinations.sh, seed %d): %d names made of the same words, among them `not`, `or`, `and` and `xor`; a name of %d words, names that are pieces of it and other names; locals named with words that are no later word of a name; each call is read as the longest name written whole in its place, and each value says which function took which operands\n", seed, nn, nwords(big)
    printf "-- source: ADR-0031 rules 1 to 4; the user, 2026-12-09\n"
    printf "-- expect-output:\n"
    for (i = 1; i <= nl; i++) printf "--   %d\n", val[i]
    printf "\n"
    for (j = 1; j <= nn; j++) printf "%s\n\n", decl[j]
    printf "fn :: main => ()\n      main =\n"
    for (w = 1; w <= nloc; w++) printf "        %s = %d\n", loc[w], locv[w]
    for (i = 1; i <= nl; i++) printf "        echo (%s)\n", line[i]
  }' > "$out/combinations_$(printf %02d "$seed").ridgun"
done
