# Who leaves the list of the threads with something on offer (design 16 R15; core/ranges.ll, `rg_offers_left`; core/threads.ll, `rg_records_turned`), gone through in every order. One thread offers a
# group by a plain write, goes on the list by a locked step when it is not on it, and reads whether somebody looks, and calls when nobody does. Another looks, turns the list, and stops looking at some
# moment; then it asks for the barrier and reads the offers of the list a last time. At the end the group was found or somebody was called.
#   listed_steps.py [taken-off]     taken-off: who looks takes a thread off the list when it reads that it offers nothing
# The model is that of the design session (2026-12-31).
import sys
taken_off = sys.argv[1:] == ["taken-off"]; TURNS = 2

def after(s):  # the offer in the memory, in the buffer, the thread on the list, one looks, the step of who offers and of who looks, whether somebody comes, the turns of the list so far
    shown, held, listed, looks, a, b, comes, turns = s
    if held: yield True, False, listed, looks, a, b, comes, turns
    if a == "offer": yield shown, True, listed, looks, "list", b, comes, turns
    if a == "list": yield (shown, held, listed, looks, "ask", b, comes, turns) if listed else (True, False, True, looks, "ask", b, comes, turns)
    if a == "ask": yield shown, held, listed, looks, "end", b, comes or not looks, turns
    if b == "look":
        if turns < TURNS:
            if listed and shown: yield shown, held, listed, looks, a, "end", True, turns
            else: yield shown, held, listed and not taken_off, looks, a, "look", comes, turns + 1
        yield shown, held, listed, False, a, "barrier", comes, turns
    if b == "barrier": yield shown or held, False, listed, looks, a, "last", comes, turns
    if b == "last": yield shown, held, listed, looks, a, "end", comes or (listed and shown), turns

start = (False, False, True, True, "offer", "look", False, 0); seen = {start}; todo = [start]; lost = 0
while todo:
    s = todo.pop(); nx = list(after(s))
    if not nx and not s[6]: lost += 1
    for n in nx:
        if n not in seen: seen.add(n); todo.append(n)
print("the list of the threads with offers", *sys.argv[1:], "in all of", len(seen), "states:", "a group lies there and nobody comes" if lost else "somebody comes")
sys.exit(1 if lost else 0)
