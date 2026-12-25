#!/usr/bin/env python3
# pages.py ROOT OUT: writes each whole program of docs/book and docs/lang to OUT, a file each, and says where it stands:
# "FILE.ridgun docs/lang/spec.md:72". A program is whole when it has `fn :: main =>`; a .ridgun file of those folders is one.
import os, re, sys
root, out = sys.argv[1:3]
n = 0
for top in ("docs/book", "docs/lang"):
    for d, _, fs in sorted(os.walk(os.path.join(root, top))):
        for f in sorted(fs):
            path = os.path.join(d, f)
            if f.endswith(".ridgun"): pieces = [(1, open(path, encoding="utf-8").read())]
            elif f.endswith(".md"):
                text = open(path, encoding="utf-8").read()
                pieces = [(text[:m.start(1)].count("\n") + 1, m[1]) for m in re.finditer(r"^```ridgun[^\n]*\n(.*?)^```", text, re.M | re.S)]
            else: continue
            for line, piece in pieces:
                if not re.search(r"^fn :: main *=>", piece, re.M): continue
                n += 1
                open(os.path.join(out, "page%d.ridgun" % n), "w", encoding="utf-8").write(piece)
                print("page%d.ridgun %s:%d" % (n, os.path.relpath(path, root), line))
