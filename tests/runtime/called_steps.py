# Who is called for a group on offer (design 16 R15; core/ranges.ll, `rg_places_on_offer`; core/agents.ll, `rg_places_called`), gone through in every order. One thread offers a group: a plain write,
# which waits in its buffer, and then it reads the word of the pool and that of the watch, and calls a worker when nobody looks, a processor is left and nobody watches. Another thread
# changes what it is counted as by a locked step, reads the word of the pool, and then the offers. When both are done and nobody was called, the group runs on one thread to its end.
#   called_steps.py WHO [no-barrier]     WHO: waits (lets its processor go), found (a worker that looked has work), watched (who watched has work), parks (a worker looks no more);
#                                        takes (a worker that is among those that look at groups has taken lines: it asks for no barrier, as who offers has a fence of its own while somebody looks);
#                                        no-barrier leaves out `rg_looks_begun`, which stands before the offers are read, or that fence
# The model is that of the design session (2026-12-31).
import sys
who = sys.argv[1]; barrier = sys.argv[2:] != ["no-barrier"]
OFFER, LEFT, LOOKS, WATCHED = range(4)
FIRST = {"waits": (0, 0, 0, 0), "found": (0, 2, 1, 0), "watched": (0, 1, 0, 1), "parks": (0, 1, 1, 0), "takes": (0, 2, 1, 1)}
CHANGE = {"waits": {LEFT: 1}, "found": {LOOKS: -1, LEFT: -1}, "watched": {WATCHED: -1}, "parks": {LOOKS: -1}, "takes": {LOOKS: -1, LEFT: -1, WATCHED: -1}}
END = 9

def room(m): return m[LOOKS] == 0 and m[LEFT] > 0

def after(s):  # s: the words, whether the offer is in the buffer still, the step of each thread, whether a worker was called
    m, held, a, b, called = s; shown = (1,) + m[1:]
    if held: yield shown, False, a, b, called
    if a == 0: yield m, True, 4 if who == "takes" and barrier else 1, b, called
    if a == 4: yield shown, False, 1, b, called
    if a == 1: yield m, held, 2 if room(m) else END, b, called
    if a == 2: yield m, held, END, b, called or m[WATCHED] == 0
    if b == 0: yield tuple(x + CHANGE[who].get(i, 0) for i, x in enumerate(m)), held, a, 1, called
    if b == 1: yield m, held, a, 2 if room(m) else END, called
    if b == 2: yield (shown, False, a, 3, called) if held and barrier and who != "takes" else (m, held, a, 3, called)
    if b == 3: yield m, held, a, END, called or m[OFFER] == 1

start = (FIRST[who], False, 0, 0, False); seen = {start}; todo = [start]; lost = 0
while todo:
    s = todo.pop(); nx = list(after(s))
    if not nx and not s[4]: lost += 1
    for n in nx:
        if n not in seen: seen.add(n); todo.append(n)
print(who, "in all of", len(seen), "states:", "nobody is called for a group on offer" if lost else "somebody is called")
sys.exit(1 if lost else 0)
