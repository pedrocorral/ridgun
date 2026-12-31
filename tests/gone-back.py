#!/usr/bin/env python3
# gone-back.py REPOSITORY TREE [MEANT]: whether the files of TREE that differ from the head of REPOSITORY undo what a commit before it did.
# A text made apart from the head, and laid over it, brings back what the head had taken away: 1.1.70.1 put back the eight cases that
# 1.1.70.0 had deleted, since its text was older (FINDINGS E1201). Two things say so, and each is a line `BACK`:
#   a file that a commit deleted and the head does not have, there again, whatever it holds;
#   a file the head has, with bytes it had before and has no more.
# A file that goes back because it is meant to is a line of MEANT: its path, then why. A line there for a file that does not go back
# is refused too. Ends with 1 when something goes back unsaid, 2 when the history is not there to be asked.
import os
import subprocess
import sys

FOLDERS = ("src", "tests", "examples", "editors")
NONE = "0" * 40


def git(repo, *args, given=None):
    r = subprocess.run(["git", "-C", repo, *args], input=given, capture_output=True, text=True)
    if r.returncode != 0:
        print("the history is not there to be asked: git " + " ".join(args[:2]) + ": " + r.stderr.strip()[:200])
        sys.exit(2)
    return r.stdout


def files(tree):
    for top in FOLDERS:
        for at, inner, names in os.walk(os.path.join(tree, top)):
            inner[:] = [d for d in inner if d != "__pycache__"]
            for n in names:
                path = os.path.join(at, n)
                if not os.path.islink(path):
                    yield os.path.relpath(path, tree)


# The blobs each path has had, and the paths a commit deleted.
def history(repo):
    had, deleted = {}, set()
    for line in git(repo, "-c", "core.quotepath=off", "log", "-m", "--first-parent", "--raw", "--no-abbrev", "--no-renames", "--format=", "HEAD", "--", *FOLDERS).splitlines():
        meta, path = line.split("\t", 1)
        before, after = meta.split()[2:4]
        had.setdefault(path, set()).update({before, after} - {NONE})
        if after == NONE:
            deleted.add(path)
    return had, deleted


def main(repo, tree, meant):
    head = {}
    for line in git(repo, "-c", "core.quotepath=off", "ls-tree", "-r", "HEAD", "--", *FOLDERS).splitlines():
        meta, path = line.split("\t", 1)
        head[path] = meta.split()[2]
    here = sorted(files(tree))
    if not here:
        print(f"no file of {', '.join(FOLDERS)} in {tree}")
        return 2
    blobs = git(repo, "hash-object", "--no-filters", "--stdin-paths", given="".join(os.path.abspath(os.path.join(tree, p)) + "\n" for p in here)).split()
    had, deleted = history(repo)
    said = {}
    for line in open(meant, encoding="utf-8") if meant else ():
        path, _, why = line.strip().partition(" ")
        if path and not path.startswith("#"):
            said[path] = why.strip()
    back = {}
    for path, blob in zip(here, blobs):
        if path not in head and path in deleted:
            back[path] = "a commit deleted it, and it is there again"
        elif path in head and blob != head[path] and blob in had.get(path, ()):
            back[path] = "it has the bytes it had before a commit changed it"
    bad = 0
    for path, what in back.items():
        if said.get(path):
            print(f"meant {path}: {said[path]}")
        else:
            print(f"BACK {path}: {what}")
            bad = 1
    for path in said:
        if path not in back:
            print(f"BACK {path}: it is said to go back and does not")
            bad = 1
    if not bad:
        print(f"ok    {len(here)} files, none undoes a commit unsaid")
    return bad


sys.exit(main(sys.argv[1], sys.argv[2], sys.argv[3] if len(sys.argv) > 3 else None))
