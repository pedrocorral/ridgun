# The findings of `ridgunc lint` over the compiler, as tests/runtime/known.py reads them:
#   python3 -I tests/runtime/lint_known.py < LINES        or, with `--kinds`, the kinds that tests/known-lint.txt may hold
# What each is: its kind, the folder, and what it is of, which stands between ` in its words. D8, K2, K4 and K9 are of a function; K3 is of a call, the leaf
# and the join it calls, and K3-across, the other half of the rule, of a call to a leaf of another file; K5 is of each function of the ring, so that a ring that loses one is a shorter list; F3 is of an import. A finding of any
# other rule, and a line that is no finding, is what its words are: none of those is known, so each is refused.
import re
import sys

KNOWN = {
    "D8": lambda names, words: names[:1],
    "F3": lambda names, words: [words.replace(" is of level 1 and imports ", " imports ").split(",")[0]],
    "K2": lambda names, words: names[:1],
    "K3": lambda names, words: [names[0] + " calls " + names[1]],
    "K3-across": lambda names, words: [names[0] + " calls " + names[1]],
    "K4": lambda names, words: names[:1],
    "K5": lambda names, words: names,
    "K9": lambda names, words: names[:1],
}


def kind(rule, words):
    return "K3-across" if rule == "K3" and " is a leaf and calls " not in words else rule


if sys.argv[1:] == ["--kinds"]:
    print(" ".join(KNOWN))
    sys.exit(0)
for line in sys.stdin:
    line = line.rstrip("\n")
    m = re.match(r"breaks rule (\w+) at (?:.*/)?src/main/ridgun/(?:lib/)?(?:(.*)/)?[^/:]*:\d+:\d+: (.*)$", line)
    rule, folder, words = m.groups() if m else ("no rule", "", line)
    of = kind(rule, words)
    for x in KNOWN[of](re.findall(r"`([^`]*)`", words), words) if of in KNOWN else [words]:
        if line:
            print("%s %s: %s\t%s" % (of, folder or ".", x, line))
