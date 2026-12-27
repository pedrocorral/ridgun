# What breaks a rule and was there when the rule was first asked, held by name and not by number:
#   ... | python3 -I tests/runtime/known.py ROOT LIST KIND…
#   ... | python3 -I tests/runtime/known.py ROOT LIST --write KIND=ROW…
# Reads a line for each finding: what it is, a tab, and the words that say it. What it is begins with its kind: the rule, or the side it is of.
# LIST, a path under ROOT, holds what is known, one a line: the row of docs/compiler/FINDINGS.md that says why, a space, and what it is (`#`: a
# comment). Its line `# asked: KIND…` names the kinds that are held so. Refused, each with its line: a finding that is not in the list; a line of
# the list that is no finding any more; a line that a version of the list has and the version before it had not, from its first commit to the file
# as it stands, unless no version before it asked the kind. So the list of a kind is made whole when the kind is first asked and only grows
# shorter after, and one finding cannot go while another comes in its place, which a count lets by. Refused too: a line whose row is not in
# FINDINGS, a line of a kind the list does not ask, and a list that asks other KINDs than the check that reads it: else a kind that finds nothing
# at first could be asked later, with what was let in between. What is known is work still open and nothing more: tests/may-install.sh refuses a
# version whose asked checks say that the list is to hold none of it. `--write` prints the list anew, each line with the ROW of its KIND: of a kind
# it asked before, the lines still found; of one it did not, all that is found. Ends with 1 when something is refused.
import os
import subprocess
import sys

ASKED = "# asked: "


def kept(text):
    lines = [x.split(" ", 1) for x in text.split("\n") if x.strip() and not x.startswith("#")]
    return {x[-1]: x[0] for x in lines}


def asked(text):
    return {k for x in text.split("\n") if x.startswith(ASKED) for k in x[len(ASKED):].split()}


def kind(what):
    return what.split(" ", 1)[0]


def longer(root, path, now):
    def git(*words):
        return subprocess.run(["git", "-C", root, *words], capture_output=True, text=True)
    commits = git("log", "--reverse", "--format=%h", "--", path)
    texts = [(c, git("show", c + ":" + path)) for c in commits.stdout.split()] if commits.returncode == 0 else []
    held = [(c, g.stdout) for c, g in texts if g.returncode == 0] + [("the file as it stands", now)]
    out, before, seen = [], set(), set()
    for c, text in held:
        after = set(kept(text))
        out += [(c, x) for x in sorted(after - before) if kind(x) in seen]
        before, seen = after, seen | asked(text)
    return out


def written(old, found, rows):
    before, known = asked(old), kept(old)
    for x in sorted(found):
        if kind(x) not in rows:
            print("UNREAD  no row is given for: " + x, file=sys.stderr)
            return 1
    for x in old.split("\n"):
        if x.startswith("#") and not x.startswith(ASKED):
            print(x)
    print(ASKED + " ".join(sorted(before | set(rows))))
    for x in sorted(found):
        if x in known:
            print(known[x] + " " + x)
        elif kind(x) not in before:
            print(rows[kind(x)] + " " + x)
    return 0


def main(root, path, words):
    found = {}
    for line in sys.stdin.read().split("\n"):
        if line:
            what, tab, said = line.partition("\t")
            if not tab:
                print("UNREAD  " + line)
                return 1
            found.setdefault(what, said)
    full = root + "/" + path
    text = open(full, encoding="utf-8").read() if os.path.exists(full) else ""
    if words[:1] == ["--write"]:
        return written(text, found, dict(x.rsplit("=", 1) for x in words[1:]))
    known, kinds = kept(text), asked(text)
    bad = [found[x] for x in sorted(found) if x not in known]
    bad += ["GONE    %s: it is found no more: take it out of %s" % (x, path) for x in sorted(set(known) - set(found))]
    with open(root + "/docs/compiler/FINDINGS.md", encoding="utf-8") as f:
        there = {line.split("|")[1].strip() for line in f if line.startswith("| E")}
    bad += ["NO ROW  %s: %s is no row of FINDINGS" % (x, known[x]) for x in sorted(known) if known[x] not in there]
    bad += ["NO KIND %s: %s does not ask its kind" % (x, path) for x in sorted(known) if kind(x) not in kinds]
    if text and kinds != set(words):
        bad += ["KINDS   %s asks %s, and the check asks %s" % (path, " ".join(sorted(kinds)), " ".join(sorted(words)))]
    bad += ["LONGER  %s: %s has it and the version before had not; %s only grows shorter" % (x, c, path) for c, x in longer(root, path, text)]
    print("\n".join(bad) if bad else "ok    nothing is found" + (" but the %d of %s" % (len(known), path) if known else ""))
    return 1 if bad else 0


sys.exit(main(sys.argv[1], sys.argv[2], sys.argv[3:]))
