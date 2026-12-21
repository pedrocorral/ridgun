# Prints the number of functions as written whose round is taken: a loop of an LLVM IR file that
# runs a loop each time round and reserves no block on the way round (FR-COMP-036 AC-11, FR-COMP-047
# point 14). The copies stage 8 makes of a function (a round, that whose tensors are apart, a bounded and a checked copy, a version,
# a copy for kinds) are that function, as `ridgunc steps` tells it (FR-COMP-036 point 8): a symbol
# is `rg_p_` or `rg_v_` and the code of its name (`mname code`, back/gen/symbols), whose letters of a
# copy lead to the symbol number of the function written (`name sym`, middle/lower/mir).
#   python3 -I tests/runtime/round-loops.py FILE.ll ENTRIES.ridgun
# A loop is a strongly connected part of the blocks of a function (the blocks a path can leave and
# come back to). It runs a loop each time when it calls a function of the file that has a loop. It
# reserves a block when one of its blocks calls an entry of the runtime whose row gives a new block
# (`EntryRow ... (Some EntryBlock)` in src/main/ridgun/lib/back/runtime/entries.ridgun, the one home
# of that fact). A path that leaves the loop for good (the last round, which may make its result)
# is no part of it. A call through the version of a function chosen at start (a load of `@S.chosen`,
# the slot `S.choose` stores the address of one version in, FR-COMP-034 point 4) calls each function
# whose address `S.choose` stores.
import re
import sys

LABEL = re.compile(r"^([\w.$-]+):")
TARGET = re.compile(r"label %([\w.$-]+)")
CALL = re.compile(r"call [^@]*@([\w.$-]+)\(")
CHOSEN = re.compile(r"@([\w.$-]+\.chosen)\b")
ADDRESS = re.compile(r"ptrtoint \(ptr @([\w.$-]+) to i64\)")
ROW = re.compile(r'EntryRow "([^"]+)".*\(Some EntryBlock\)')


def reserving(entries_path):
    with open(entries_path, encoding="utf-8") as f:
        names = [m.group(1) for m in (ROW.search(line) for line in f) if m]
    return [re.compile("rg_" + re.sub(r"\\\{[^}]*\\\}", "[A-Za-z0-9_]+", re.escape(n)) + "$") for n in names]


def functions(ll_path):
    fns, name, blocks, current = {}, None, {}, None
    with open(ll_path, encoding="utf-8") as f:
        for line in f:
            if line.startswith("define "):
                name = re.search(r"@([\w.$-]+)\(", line).group(1)
                blocks, current = {}, None
            elif name is not None and line.startswith("}"):
                fns[name] = blocks
                name = None
            elif name is not None:
                label = LABEL.match(line)
                if label:
                    current = label.group(1)
                    blocks[current] = {"succ": [], "calls": [], "chosen": [], "addresses": []}
                elif current is not None:
                    blocks[current]["calls"] += CALL.findall(line)
                    blocks[current]["chosen"] += CHOSEN.findall(line)
                    blocks[current]["addresses"] += ADDRESS.findall(line)
                    stripped = line.strip()
                    if stripped.startswith(("br ", "switch ")) or stripped.startswith("[") or "label %" in stripped:
                        blocks[current]["succ"] += TARGET.findall(line)
    return through_chosen(fns)


def through_chosen(fns):
    # The versions each slot `S.chosen` may hold: the functions whose address `S.choose` stores.
    versions = {}
    for name, blocks in fns.items():
        if name.endswith(".choose"):
            slot = name[: -len(".choose")] + ".chosen"
            versions[slot] = [a for b in blocks.values() for a in b["addresses"] if a in fns and a != name]
    for name, blocks in fns.items():
        if not name.endswith(".choose"):
            for b in blocks.values():
                b["calls"] += [v for slot in b["chosen"] for v in versions.get(slot, [])]
    return fns


def written(name):
    # The function as written of a symbol: the symbol number its code leads to, else the symbol.
    for head in ("rg_p_", "rg_v_"):
        if name.startswith(head):
            code, i = name[len(head):], 0
            while i < len(code):
                c = code[i]
                if c in "olpcv":
                    return code[i + 1:code.index(".", i + 1)]
                if c in "rwtbya":
                    i += 1
                elif c in "ukq":
                    i = code.index(".", i + 1) + 1
                elif c in "fg":
                    i = code.index(".", code.index(".", i + 1) + 1) + 1
                else:
                    break
    return name


def parts(blocks):
    # Tarjan's strongly connected components, without recursion.
    index, low, on, stack, out, counter = {}, {}, set(), [], [], [0]
    for root in blocks:
        if root in index:
            continue
        work = [(root, iter(blocks[root]["succ"]))]
        index[root] = low[root] = counter[0]; counter[0] += 1
        stack.append(root); on.add(root)
        while work:
            node, it = work[-1]
            nxt = next(it, None)
            if nxt is None:
                work.pop()
                if work:
                    low[work[-1][0]] = min(low[work[-1][0]], low[node])
                if low[node] == index[node]:
                    part = []
                    while True:
                        w = stack.pop(); on.discard(w); part.append(w)
                        if w == node:
                            break
                    out.append(part)
            elif nxt not in blocks:
                continue
            elif nxt not in index:
                index[nxt] = low[nxt] = counter[0]; counter[0] += 1
                stack.append(nxt); on.add(nxt)
                work.append((nxt, iter(blocks[nxt]["succ"])))
            elif nxt in on:
                low[node] = min(low[node], index[nxt])
    return [p for p in out if len(p) > 1 or p[0] in blocks[p[0]]["succ"]]


def main():
    fns = functions(sys.argv[1])
    gives_block = reserving(sys.argv[2])
    loops = {name: parts(blocks) for name, blocks in fns.items()}
    looping = {name for name, ps in loops.items() if ps}
    changed = True
    while changed:
        changed = False
        for name, blocks in fns.items():
            if name not in looping and any(c in looping for b in blocks.values() for c in b["calls"]):
                looping.add(name); changed = True
    taken = set()
    for name, ps in loops.items():
        for part in ps:
            calls = [c for b in part for c in fns[name][b]["calls"]]
            runs_loop = any(c in looping and c != name for c in calls)
            reserves = any(r.match(c) for c in calls for r in gives_block)
            if runs_loop and not reserves:
                taken.add(written(name))
    print(len(taken))


main()
