# loop_frames.py LISTING: how many instructions of the rounds of a program read or write the frame, in its listing of stage 10
# (`ridgunc dump --stage 10e`). A round is the blocks that a jump back joins: each comes
# to the others and is come to by them. A block that calls stands aside in it, or the round is no matter of registers: what it
# saves is not counted. No loop at all is a fault of the case: status 2.
import re
import sys


def functions(lines):
    name, body = None, []
    for line in lines:
        if re.match(r'\S.*:$', line) and not re.match(r'L\d+:$', line):
            if name:
                yield name, body
            name, body = line[:-1], []
        elif name:
            body.append(line.strip())
    if name:
        yield name, body


def blocks(body):
    made, label, fresh = {}, 'entry', 0
    order = [label]
    made[label] = []
    for ins in body:
        m = re.match(r'(L\d+):$', ins)
        ended = made[label] and re.match(r'(jmp|j\d+|ret)\b', made[label][-1])
        if m or ended:
            fresh += 1
            label = m.group(1) if m else 'after%d' % fresh
            order.append(label)
            made[label] = []
        if not m and ins:
            made[label].append(ins)
    return order, made


def ways(order, made):
    to = {}
    for i, b in enumerate(order):
        last = made[b][-1] if made[b] else ''
        m = re.match(r'(jmp|j\d+)\s+(L\d+)$', last)
        to[b] = {m.group(2)} if m else set()
        if not re.match(r'(jmp|ret)\b', last) and i + 1 < len(order):
            to[b].add(order[i + 1])
    return to


def reached(to, start):
    seen, wait = set(), list(to[start])
    while wait:
        b = wait.pop()
        if b not in seen and b in to:
            seen.add(b)
            wait.extend(to[b])
    return seen


rounds = touched = 0
for name, body in functions(open(sys.argv[1]).read().split('\n')):
    order, made = blocks(body)
    to = ways(order, made)
    for b in order:
        if b in reached(to, b):
            rounds += 1
            if not any(i.startswith('call') for i in made[b]):
                touched += sum('[rbp' in i for i in made[b])
print(touched)
sys.exit(0 if rounds else 2)
