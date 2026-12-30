# The names of the design and of the code, compared (docs/compiler/design/09-composition.md §9, K6, K7, K8 and a part of K4):
#   python3 -I tests/runtime/design_names.py ROOT
# For each stage folder with a compose.ridgun: each function that stands in it is in a tree of the design file of its stage, and each
# name of a tree is one that stands there (K8); each leaf it calls (a function of a file of leaves, of its folder or of that of another
# stage) has a row in the table of contracts of the stage it stands in, and each row names a function that is there (K6); each leaf with a row is called by its name in a unit of src/test/ridgun that
# imports its file (K7): what stands inside a file of leaves is tested through its leaf; and a file the design calls one of types holds no leaf (K4). Names are the words of a template, its holes and marks left out.
# What is read of the design (09 §8): the fenced blocks of the section `The tree` or `The trees`, but one under a line that begins `**Inside`, which draws what
# stands in a file of leaves. In a block a line is its marks; a label that ends in a colon, which is
# no name; the names, between ` · ` or `, `, each with ` L` after it when it is a leaf and ` ⟲` when it is a knot; two spaces or more;
# the shape. A name with a dot stands in another module, and is looked for there. In the table under `| Leaf |`, the names in
# backticks of the first column; one in brackets after a name is the
# file it stands in, with its folder when that is not the folder of the stage. In a block with no branch the spaces before a line are its depth. A line or a row written otherwise is
# said, and nothing is guessed from it.
# Prints a line for each difference: what it is, by a side, a place and a name, a tab, and the words that say it. The rule is not in what it
# is: a function that leaves the file of the joins for one of leaves breaks K6 where it broke K8 until its contract is written, and is the
# same difference. tests/runtime/known.py holds them. `design_names.py ROOT --design` prints what the lint takes from the design
# instead, and `--kinds` the sides a difference can be of.
import glob
import itertools
import os
import re
import sys

# the folder of a stage, and the design files that compose it
STAGES = [("front/read", ["15-compose-front"]), ("front/meaning", ["15-compose-front", "10-compose-names"]),
          ("front/check", ["11-compose-types", "12-compose-checks"]), ("middle/lower", ["13-compose-middle"]),
          ("middle/opt", ["13-compose-middle"]), ("back/lir", ["14-compose-back"]), ("back/gen", ["14-compose-back"]), ("back/out", ["14-compose-back"])]
BRANCH = "│├└─ "
NAME = re.compile(r"^[a-z][a-z0-9]*( [a-z0-9]+)*$")
DOTTED = re.compile(r"^([A-Za-z]\w*\.)?[a-z][a-z0-9]*( [a-z0-9]+)*$")


def template(head):
    """The words of a signature after its kind, up to `=>`: lower case or whole numbers; holes, types and marks left out."""
    depth, out, word = 0, [], ""
    for c in head.split("=>")[0] if "(" not in head.split("=>")[0] else head:
        if c in "([":
            depth += 1
        elif c in ")]":
            depth -= 1
        elif depth == 0:
            word += c
    for w in word.split("=>")[0].split():
        if re.match(r"^[a-z][a-z0-9]*$", w) or (out and w.isdigit()):
            out.append(w)
    return " ".join(out)


def lines_of(path):
    """The lines of a file by their numbers, but those inside a text in single quotes that goes on over several: what such a text holds
    (the library of the language, in front/meaning/prelude) is no code of the file."""
    inside = False
    for n, line in enumerate(open(path, encoding="utf-8"), 1):
        opens = not line.lstrip().startswith("--") and re.sub(r'"(?:\\.|[^"\\])*"', "", line).count("'") % 2 == 1
        if not inside:
            yield n, line
        inside = ("'" not in line) if inside else opens


def functions(path):
    names = {}
    for n, line in lines_of(path):
        m = re.match(r"^(?:fn|idem|op|arch) :: (.*)$", line)
        if m:
            name = template(m.group(1))
            if name:
                names.setdefault(name, n)
    return names


def called(path, names):
    """The names of a table that the code of a file writes, the longest first; comments and texts are not read. A name of one word is
    no call in a function that binds that word: a parameter, a local or a value of a lambda."""
    parts, by, found = [[]], {}, set()
    for line in open(path, encoding="utf-8"):
        if re.match(r"^(fn|idem|op|arch|import|module|type) ", line):
            parts.append([])
        elif not line.lstrip().startswith("--"):
            parts[-1].append(re.sub(r'"[^"]*"', '""', line))
    for name in names:
        by.setdefault(name.split()[0], []).append(name.split())
    for part in parts:
        code, bound = "\n".join(part), set()
        for head in re.findall(r"^ *([^=\n]*?) = ", code, re.M) + re.findall(r"\(([^()=\n]*) =>", code) + re.findall(r"\|([^=\n]*)=>", code) + re.findall(r"-> ([a-z]\w*)$", code, re.M):
            bound |= set(re.findall(r"[a-z]\w*", head))
        words, k = [w.split(".")[-1] or w for w in re.findall(r"[A-Za-z_][\w.]*|\d+|[^\s\w]", code)], 0  # `wasm32.function code`: the module only says which
        while k < len(words):
            best = max((w for w in by.get(words[k], []) if words[k:k + len(w)] == w and (len(w) > 1 or w[0] not in bound)), key=len, default=None)
            if best:
                found.add(" ".join(best))
            k += len(best) if best else 1
    return found


def leaves_called(path, here, stages):
    """The leaves that a file of joins calls, by the folder each stands in: those of the files it imports. The names of all of them and of
    its own functions are looked for at once, so that a name that begins another is not taken for it."""
    brought = set(re.findall(r"(?m)^import ([\w.]+)", open(path, encoding="utf-8").read()))
    there = {part: {x for x, (f, _) in own.items() if part.replace("/", ".") + "." + f[:-7] in brought} for part, own in stages.items()}
    found = called(path, set(here).union(*there.values()))
    return {part: found & names for part, names in there.items()}


def design(path):
    """What a design file says: names of its trees (leaf or not), names of its contracts, and what is not written to be read."""
    tree, leaves, rows, unread, away, knots = {}, {}, {}, [], {}, set()
    lines, block, table, trees, inside = open(path, encoding="utf-8").read().split("\n"), None, False, False, False
    for n, line in enumerate(lines, 1):
        if line.startswith("```"):
            if block is None:
                block = (line, [])
            else:
                if block[0] == "```" and trees and not inside:
                    drawn = any(re.match(r"^[│ ]*[├└]", text) for _, text in block[1])
                    for at, text in block[1]:
                        read_line(at, text if drawn else text.lstrip(" "), tree, leaves, unread, knots)
                block = None
            continue
        if block is not None:
            block[1].append((n, line))
            continue
        if line.startswith("## "):
            trees = re.match(r"^## \d+\. The trees?$", line) is not None
        if line.strip():
            inside = line.startswith("**Inside")
        if line.startswith("| Leaf |"):
            table = True
        elif table and line.startswith("|---"):
            pass
        elif table and line.startswith("| "):
            first = line.split("|")[1]
            for x in re.findall(r"`([^`]*)`", re.sub(r"\(`[^`]*`\)", "", first)):
                rows.setdefault(x.split(".")[-1], n) if DOTTED.match(x) else unread.append((n, first.strip()))          # `wasm32.function code`: the module only says which
            for x, where in re.findall(r"`([^`]*)` \(`([^`]*)`\)", first):
                away[x.split(".")[-1]] = where
            if "…" in first or "`" not in first:
                unread.append((n, first.strip()))
        elif table:
            table = False
    return tree, leaves, rows, unread, away, knots


def read_line(at, text, tree, leaves, unread, knots):
    body = text.lstrip(BRANCH)
    if not body:
        return
    if not re.match(r"^[│ ]*[├└]", text) and text[:1] in "│ ":
        unread.append((at, "a line with no branch of its own: " + body))
        return
    label = re.match(r"^([^:]*[^: ]):(  +| )(.*)$", re.split(r"  +", body)[0] + "  " + body[len(re.split(r"  +", body)[0]):].lstrip()) if re.match(r"^[^:]*:( |$)", re.split(r"  +", body)[0] + " ") else None
    if label:
        rest = body[body.index(":") + 1:]
        if rest.startswith("  "):
            return
        body = rest.strip()
    first, good = re.split(r"  +", body), []
    after = len(first) > 1 and re.match(r"^L\b", first[1])
    for m in re.split(r" · |, ", re.sub(r" \([^()]*\)$", "", first[0])):
        m = m.strip()
        leaf = bool(after) or m.endswith(" L")
        name = m[:-2].strip() if m.endswith((" L", " ⟲")) else m
        if not DOTTED.match(name):
            unread.append((at, body))
            return
        good.append((name, leaf))
        if m.endswith(" ⟲"):
            knots.add(name)
    for name, leaf in good:
        (leaves if leaf else tree).setdefault(name, at)


def types_named(root):
    """The files of types of each stage, from its sentence in the design file of the stage: the folder, the name, the design file and the line."""
    for part, files in STAGES:
        for f in files:
            for n, line in enumerate(open(root + "/docs/compiler/design/" + f + ".md", encoding="utf-8"), 1):
                m = re.match(r"^\*\*Files of types of `" + re.escape(part) + r"`:\*\* (`\w+`(?:; `\w+`)*)\.", line)
                if m:
                    for name in re.findall(r"`(\w+)`", m.group(1)):
                        yield part, name, f, n


def shared_named(root):
    """The leaves of each stage that several places call, from its sentence in the design file of the stage: the folder, the name, the design file and the line."""
    for part, files in STAGES:
        for f in files:
            for n, line in enumerate(open(root + "/docs/compiler/design/" + f + ".md", encoding="utf-8"), 1):
                m = re.match(r"^\*\*Shared inside `" + re.escape(part) + r"`:\*\* (`[a-z0-9 ]+`(?:; `[a-z0-9 ]+`)*)\.", line)
                if m:
                    for name in re.findall(r"`([a-z0-9 ]+)`", m.group(1)):
                        yield part, name, f, n


def carried(root):
    """The files of the library a script made of a source: the head of each says GENERATED and by which script, and the script is there (01 D8)."""
    lib = root + "/src/main/ridgun/lib/"
    for d, _, fs in sorted(os.walk(lib)):
        for f in sorted(fs):
            if f.endswith(".ridgun"):
                with open(os.path.join(d, f), encoding="utf-8") as it:
                    head = "".join(itertools.takewhile(lambda line: line.startswith("--"), it))
                m = re.search(r"(?m)^-- GENERATED by (\S+)", head)
                if m and os.path.isfile(root + "/" + m.group(1)):
                    yield os.path.relpath(os.path.join(d, f), lib)[:-7]


def declared(root):
    """What the rules of `ridgunc lint --design` take from the design, one a line: `knot FOLDER NAME` for each knot of the trees
    (09 §3) that stands in the file of the joins of its stage, and `opens OPENER FOLDER [NAME]` for who may
    call each function that opens an outcome (09 §7), its words joined by `_`, and
    `holds FILE` for the file of the types of each tree whose nodes may hold what was said of them, `types FILE` for
    each file of types of a stage (09 §9), `shared FOLDER NAME` for each leaf of a stage that several places call (09 §8), `carried FILE` for
    each file a script makes of its source (01 D8), and `general FILE` for each file of level 1 (09 §2).
    They are made at each run and kept nowhere: the design holds them, and the head of a file made by a script says so."""
    for part, files in STAGES:
        here = functions(root + "/src/main/ridgun/lib/" + part + "/compose.ridgun")
        for name in sorted({x for f in files for x in design(root + "/docs/compiler/design/" + f + ".md")[5]}):
            if name in here:
                print("knot " + part + " " + name)
    said = open(root + "/docs/compiler/design/09-composition.md", encoding="utf-8").read()
    folders = {"3": "front/read", "4": "front/meaning", "5": "front/check", "7": "middle/lower", "8": "middle/opt", "9": "back/lir", "10": "back/gen", "11": "back/out"}
    for opener in ("parted", "clean value"):
        m = re.search(r"(?m)^ *\*\*Who may call `%s`:\*\* (.*?)\.(?: |$)" % opener, said)
        if not m:
            sys.exit("09-composition.md has no line that says who may call `%s`" % opener)
        lead = "opens " + opener.replace(" ", "_") + " "
        for who in m.group(1).split("; "):
            one = re.fullmatch(r"`([a-z][a-z0-9 ]*)` of (?:stage (\d+)|the driver)", who)
            if who == "the driver":
                print(lead + "driver")
            elif one and (one.group(2) is None or one.group(2) in folders):
                print(lead + folders.get(one.group(2), "driver") + " " + one.group(1))
            else:
                sys.exit("09-composition.md, who may call `%s`: not read: %s" % (opener, who))
    m = re.search(r"(?m)^ *\*\*Trees whose nodes may hold what was said of them:\*\* (.*?)\.(?: |$)", said)
    if not m:
        sys.exit("09-composition.md has no line that says which trees may hold what was said of a node")
    trees = {"S": "front/read/surface", "N": "front/meaning/core"}
    for tree in m.group(1).split("; "):
        if tree not in trees:
            sys.exit("09-composition.md, the trees that may hold what was said: not read: " + tree)
        print("holds " + trees[tree])
    for part, name, _, _ in types_named(root):
        print("types " + part + "/" + name)
    for part, name, _, _ in shared_named(root):
        print("shared " + part + " " + name)
    for path in carried(root):
        print("carried " + path)
    m = re.search(r"(?m)^\*\*Files of level 1:\*\* (.*?)\.$", said)
    if not m:
        sys.exit("09-composition.md has no line that names the files of level 1")
    for one in m.group(1).split("; "):
        path = re.fullmatch(r"`([a-z]+(?:/[a-z]+)+)`", one)
        if not path:
            sys.exit("09-composition.md, the files of level 1: not read: " + one)
        print("general " + path.group(1))


def contracts(part, own, files, said):
    """The names with a contract in the folder of a stage: the rows of its design files, and in any other each that gives the file with its folder."""
    placed = {(x, where) for v in said.values() for x, where in v[4].items()}
    return {x for f in files for x in said[f][2]} | {x for x, (f, _) in own.items() if (x, part + "/" + f[:-7]) in placed}


def asked(root, seen, said):
    """For each stage, the leaves with a row that no unit calls: the folder, the leaf and where it stands."""
    units = []
    for f in sorted(glob.glob(root + "/src/test/ridgun/*.ridgun")):
        units.append((f, set(re.findall(r"(?m)^import ([\w.]+)", open(f, encoding="utf-8").read())), set(functions(f))))
    for part, (_, own, _, files) in seen.items():
        left = {x for x in contracts(part, own, files, said) if x in own}
        for f, imports, inside in units:
            there = {x for x in left if part.replace("/", ".") + "." + own[x][0][:-7] in imports} - inside
            left -= called(f, there)
        for x in sorted(left):
            yield part, x, own[x]


def main(root):
    lib, docs = root + "/src/main/ridgun/lib/", root + "/docs/compiler/design/"
    joins, leaves = {}, {}
    for part, _ in STAGES:
        here, own = lib + part + "/compose.ridgun", {}
        for f in sorted(glob.glob(lib + part + "/*.ridgun")):
            if f != here and not f.endswith("rt.ridgun"):
                for name, n in functions(f).items():
                    own.setdefault(name, (os.path.basename(f), n))
        joins[part], leaves[part] = functions(here), own
    calls = [leaves_called(lib + part + "/compose.ridgun", joins[part], leaves) for part, _ in STAGES]
    seen = {part: (joins[part], leaves[part], set().union(*(c[part] for c in calls)), files) for part, files in STAGES}
    everywhere = {x for f in glob.glob(lib + "**/*.ridgun", recursive=True) if not f.endswith("rt.ridgun") for x in functions(f)}
    said = {f: design(docs + f + ".md") for _, fs in STAGES for f in fs}

    def tell(name, line):
        print(name + "\t" + line)
    for f, (_, _, _, unread, _, _) in sorted(said.items()):
        for n, what in unread:
            tell("unread %s: %s" % (f, what), "UNREAD  %s.md:%d: %s" % (f, n, what))
    typed = {(part, name + ".ridgun") for part, name, _, _ in types_named(root)}
    for part, (combiners, own, calls, files) in seen.items():
        trees = {x for f in files for x in said[f][0]}
        rows = contracts(part, own, files, said)
        for x, n in combiners.items():
            if x not in trees:
                tell("code %s: %s" % (part, x), "K8  code   %s/compose.ridgun:%d: `%s` is in no tree of %s" % (part, n, x, ", ".join(files)))
        for x in sorted(calls):
            if x not in rows and (part, own[x][0]) not in typed:
                tell("code %s: %s" % (part, x), "K6  code   %s/%s:%d: `%s`, a leaf that a file of joins calls, has no contract in %s" % (part, *own[x], x, ", ".join(files)))
    for f, (tree, _, rows, _, away, _) in sorted(said.items()):
        parts = [p for p, v in seen.items() if f in v[3]]
        for x, n in tree.items():
            if "." in x:
                if x.split(".")[1] not in everywhere:
                    tell("design %s: %s" % (f, x), "K8  design %s.md:%d: `%s` is in no module of the library" % (f, n, x))
            elif not any(x in seen[p][0] for p in parts):
                at = ["%s/%s:%d" % (p, *seen[p][1][x]) for p in parts if x in seen[p][1]]
                tell("design %s: %s" % (f, x), "K8  design %s.md:%d: `%s` is in no compose.ridgun of %s%s" % (f, n, x, ", ".join(parts), "; it stands in " + ", ".join(at) if at else ""))
        for x, n in rows.items():
            if x in away:
                stands = [away[x]] if "/" in away[x] else [p + "/" + away[x] for p in parts]
                if not any(os.path.exists(lib + y + ".ridgun") and x in functions(lib + y + ".ridgun") for y in stands):
                    tell("design %s: %s" % (f, x), "K6  design %s.md:%d: `%s` is not in %s" % (f, n, x, away[x]))
            elif not any(x in seen[p][1] for p in parts):
                tell("design %s: %s" % (f, x), "K6  design %s.md:%d: `%s` is in no file of %s" % (f, n, x, ", ".join(parts)))
    for part, name, f, n in types_named(root):
        path = lib + part + "/" + name + ".ridgun"
        if not os.path.exists(path):
            tell("design %s: %s" % (f, name), "K4  design %s.md:%d: `%s` is no file of %s" % (f, n, name, part))
            continue
        for x in sorted(x for x in functions(path) if x in {r for g in seen[part][3] for r in said[g][2]}):
            tell("design %s: %s" % (f, x), "K4  design %s.md:%d: `%s` is called a file of types, and `%s` of it has a contract: it is a leaf" % (f, n, name, x))
    for part, x, at in asked(root, seen, said):
        tell("unasked %s: %s" % (part, x), "K7  code   %s/%s:%d: `%s`, a leaf with a contract, is called in no unit of src/test/ridgun that imports its file" % (part, *at, x))


KINDS = ["code", "design", "unread", "unasked"]
if sys.argv[2:] == ["--design"]:
    declared(sys.argv[1])
elif sys.argv[1:] == ["--kinds"]:
    print(" ".join(KINDS))
else:
    main(sys.argv[1])
