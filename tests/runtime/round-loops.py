# Prints the number of loops of an LLVM IR file that run a loop each time round and reserve no
# block on the way round: the round of a step that is taken (FR-COMP-036 AC-11, FR-COMP-047 point 14).
#   python3 -I tests/runtime/round-loops.py FILE.ll ENTRIES.ridgun
# A loop is a strongly connected part of the blocks of a function (the blocks a path can leave and
# come back to). It runs a loop each time when it calls a function of the file that has a loop. It
# reserves a block when one of its blocks calls an entry of the runtime whose row gives a new block
# (`EntryRow ... (Some EntryBlock)` in src/main/ridgun/lib/back/runtime/entries.ridgun, the one home
# of that fact). A path that leaves the loop for good (the last round, which may make its result)
# is no part of it.
import re
import sys

LABEL = re.compile(r"^([\w.$-]+):")
TARGET = re.compile(r"label %([\w.$-]+)")
CALL = re.compile(r"call [^@]*@([\w.$-]+)\(")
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
                    blocks[current] = {"succ": [], "calls": []}
                elif current is not None:
                    blocks[current]["calls"] += CALL.findall(line)
                    stripped = line.strip()
                    if stripped.startswith(("br ", "switch ")) or stripped.startswith("[") or "label %" in stripped:
                        blocks[current]["succ"] += TARGET.findall(line)
    return fns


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
    count = 0
    for name, ps in loops.items():
        for part in ps:
            calls = [c for b in part for c in fns[name][b]["calls"]]
            runs_loop = any(c in looping and c != name for c in calls)
            reserves = any(r.match(c) for c in calls for r in gives_block)
            if runs_loop and not reserves:
                count += 1
    print(count)


main()
