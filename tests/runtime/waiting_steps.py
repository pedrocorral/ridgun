# A thread that waits for a `||` line and sleeps, against the one that ends that line (design 16 R15; core/ranges.ll, `rg_line_awaited`, `rg_room_put`, `rg_bell_rung`), gone through in every
# order. Beside them a worker may be among those that look at groups, and leave at any moment (core/threads.ll, `rg_lookers`): while somebody looks who waits asks for no barrier, and who ends the line has a fence of its own; once
# nobody does, it is the other way round. A plain write waits in the buffer of its thread; a lock, a counted step and a fence empty that buffer; the barrier empties both. Who waits must always go on.
#   waiting_steps.py [leaves] [FAULT]     leaves: a worker looks as it begins, and leaves; FAULT leaves a step out, of who waits: no-barrier (before it reads the line), no-fence (before its last look), no-again (that look);
#                                or of who ends the line: no-own (its fence while somebody looks)
# The model is that of the design session (2026-12-31).
import sys
LEAVES = "leaves" in sys.argv[1:]; FAULT = "".join(w for w in sys.argv[1:] if w != "leaves")
STATE, WAITS, SAYS, BELL, LOOKED = range(5)   # last, whether somebody looks; 1 while the line has not ended; 1 when who waits is on the list; 1 while it says it sleeps; its bell
FREE = 0

def seen_by(m, b, t, w):
    for v, x in reversed(b[t]):
        if v == w: return x
    return m[w]

def emptied(m, b, threads):
    m = list(m); b = list(b)
    for t in threads:
        for w, x in b[t]: m[w] = x
        b[t] = ()
    return tuple(m), tuple(b)

def written(b, t, w, x): b = list(b); b[t] += ((w, x),); return tuple(b)

def drained(s):  # the oldest write of a buffer reaches the memory
    m, b, l, p, q = s
    for t in (0, 1):
        if b[t]:
            k = list(m); k[b[t][0][0]] = b[t][0][1]; n = list(b); n[t] = b[t][1:]
            yield tuple(k), tuple(n), l, p, q

def waiter(s):
    m, b, l, p, q = s
    if p == "lock" and l == FREE: yield (*emptied(m, b, [0]), 1, "list", q)
    if p == "list": yield m, written(b, 0, WAITS, 1), l, "unlock", q
    if p == "unlock": yield (*emptied(m, b, [0]), FREE, "barrier", q)
    if p == "barrier": yield (*((m, b) if FAULT == "no-barrier" else emptied(m, b, [0] if m[LOOKED] else [0, 1])), l, "look", q)
    if p == "look": yield m, b, l, "out" if seen_by(m, b, 0, STATE) == 0 else "bell", q
    if p == "bell": yield (*emptied(m, written(b, 0, BELL, 0), [0]), l, "says", q)
    if p == "says": yield m, written(b, 0, SAYS, 1), l, "fence", q
    if p == "fence": yield (*((m, b) if FAULT == "no-fence" else emptied(m, b, [0])), l, "again", q)
    if p == "again": yield m, b, l, "out" if FAULT != "no-again" and seen_by(m, b, 0, STATE) == 0 else "sleep", q
    if p == "sleep" and m[BELL] == 1: yield m, written(b, 0, SAYS, 0), l, "look", q

def ender(s):
    m, b, l, p, q = s
    if q == "put": yield m, written(b, 1, STATE, 0), l, p, "asked"
    if q == "asked": yield m, b, l, p, "fence" if m[LOOKED] and FAULT != "no-own" else "reads"
    if q == "fence": yield (*emptied(m, b, [1]), l, p, "reads")
    if q == "reads": yield m, b, l, p, "lock" if seen_by(m, b, 1, WAITS) else "end"
    if q == "lock" and l == FREE: yield (*emptied(m, b, [1]), 2, p, "asks")
    if q == "asks": yield m, b, l, p, "ring" if seen_by(m, b, 1, SAYS) else "unlock"
    if q == "ring": k, n = emptied(m, b, [1]); yield k[:BELL] + (1,) + k[LOOKED:], n, l, p, "unlock"
    if q == "unlock": yield (*emptied(m, b, [1]), FREE, p, "end")

def worker(s):
    m, b, l, p, q = s
    if m[LOOKED]: yield m[:LOOKED] + (0,), b, l, p, q

start = ((1, 0, 0, 1, int(LEAVES)), ((), ()), FREE, "lock", "put"); seen = {start}; todo = [start]; still = 0
while todo:
    s = todo.pop(); nx = [*drained(s), *waiter(s), *ender(s), *worker(s)]
    if not nx and s[3] != "out": still += 1
    for n in nx:
        if n not in seen: seen.add(n); todo.append(n)
print("a thread that waits for a line", *sys.argv[1:], "in all of", len(seen), "states:", "it sleeps for ever" if still else "it goes on")
sys.exit(1 if still else 0)
