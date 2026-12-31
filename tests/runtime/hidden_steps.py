# That nothing on offer of a thread can begin is written of it, and taken back (design 16 R15; core/ranges.ll, `rg_lines_there`, `rg_line_waits_rung`, `rg_lines_offered`), gone through in every order.
# A thread has offered a group with a line that waits for one, which another thread ends (`ends`); or it offers a second group, with a line that may begin, while the first waits on (`offers`). Two that look find out whether anything of it can begin, one after the
# other as they hold its lock: they read the count of what it has offered, then the lines; when none may, they write that count of it, leave the mark in the room, and read the lines again. Who ends the line writes
# its state, has a fence since somebody looks, and reads the mark; when it is there it takes the mark away and then what is written of the thread. When all is done and a line that may begin is left, it is shown.
#   hidden_steps.py ends|offers [FAULT]     no-mark (who looks leaves none), no-again (it does not read the lines again), no-fence (who ends the line has none), mark-first (the mark before what is written),
#                               count-first (who offers writes the count before the list)
import sys
WHAT = sys.argv[1]; FAULT = "".join(sys.argv[2:])
ENDED, SECOND, COUNT, WRITTEN, MARK = range(5)     # the line has ended; the second group is on the list; how many were offered; the count written of the thread, 0 for none; the mark
OFFERS, ENDS, LOOK1, LOOK2 = range(4)

def rd(m, b, t, w):
    for v, x in reversed(b[t]):
        if v == w: return x
    return m[w]

def put(m, b, t, w, x):
    b = list(b); b[t] += ((w, x),); return m, tuple(b)

def full(m, b, t):     # a fence, or a locked step before its own write
    m = list(m); b = list(b)
    for w, x in b[t]: m[w] = x
    b[t] = (); return tuple(m), tuple(b)

def at(m, w, x): m = list(m); m[w] = x; return tuple(m)

def may(m, b, t): return rd(m, b, t, ENDED) or rd(m, b, t, SECOND)

def after(s):     # the words, the buffers, the step of each thread, what each of those that look read as the count, whether the lock is held
    m, b, p, n, held = s
    def go(t, q, mb=(m, b), n=n, held=held): k = list(p); k[t] = q; return mb[0], mb[1], tuple(k), n, held
    for t in range(4):
        if b[t]:
            w, x = b[t][0]; k = list(b); k[t] = b[t][1:]; yield at(m, w, x), tuple(k), p, n, held
    first, then = ((COUNT, 2), (SECOND, 1)) if FAULT == "count-first" else ((SECOND, 1), (COUNT, 2))
    if p[OFFERS] == 0: yield go(OFFERS, 1, put(m, b, OFFERS, *first))
    if p[OFFERS] == 1: yield go(OFFERS, 9, put(m, b, OFFERS, *then))
    if p[ENDS] == 0: yield go(ENDS, 1, put(m, b, ENDS, ENDED, 1))
    if p[ENDS] == 1: yield go(ENDS, 2, (m, b) if FAULT == "no-fence" else full(m, b, ENDS))
    if p[ENDS] == 2: yield go(ENDS, 3 if rd(m, b, ENDS, MARK) else 9)
    if p[ENDS] == 3: k, c = full(m, b, ENDS); yield go(ENDS, 4, (at(k, MARK, 0), c))
    if p[ENDS] == 4: yield go(ENDS, 9, put(m, b, ENDS, WRITTEN, 0))
    for t in (LOOK1, LOOK2):
        q = p[t]; i = t - LOOK1
        if q == 0 and not held: k, c = full(m, b, t); yield go(t, 1, (k, c), held=True)
        if q == 1: k = list(n); k[i] = rd(m, b, t, COUNT); yield go(t, 8 if rd(m, b, t, WRITTEN) == k[i] else 2, n=tuple(k))
        if q == 2: yield go(t, 8 if may(m, b, t) else 3)
        steps = [("mark", "write") if FAULT == "mark-first" else ("write", "mark")][0]
        if q in (3, 4):
            if steps[q - 3] == "write": yield go(t, q + 1, put(m, b, t, WRITTEN, n[i]))
            elif FAULT == "no-mark": yield go(t, q + 1, full(m, b, t))
            else: k, c = full(m, b, t); yield go(t, q + 1, (at(k, MARK, 1), c))
        if q == 5: yield go(t, 6 if may(m, b, t) and FAULT != "no-again" else 8)
        if q == 6: yield go(t, 8, put(m, b, t, WRITTEN, 0))
        if q == 8: k, c = full(m, b, t); yield go(t, 9, (k, c), held=False)

start = ((0, 0, 1, 0, 0), ((),) * 4, (9, 0, 0, 0) if WHAT == "ends" else (0, 9, 0, 0), (0, 0), False); seen = {start}; todo = [start]; hidden = 0
while todo:
    s = todo.pop(); nx = list(after(s)); m = s[0]
    if not nx and m[WRITTEN] == m[COUNT]: hidden += 1
    for x in nx:
        if x not in seen: seen.add(x); todo.append(x)
print(WHAT, "in all of", len(seen), "states:", "a line that may begin stays hidden" if hidden else "every line that may begin is shown", FAULT)
sys.exit(1 if hidden else 0)
