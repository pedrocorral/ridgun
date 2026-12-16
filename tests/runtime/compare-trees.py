#!/usr/bin/env python3
# The comparison run of 08 step 2 (TASK-0193): for each source, the tree of the old reader and the
# tree stage 4 gives through adapter A2 (`test compare.ridgun old|new`), both printed by
# driver/adapters/oldtree. Usage: compare-trees.py DIR, where DIR holds KEY.old and KEY.new for
# each source and names.txt maps KEY to its path (a tab between). Each source is one of:
#   refused-old  the old reader writes faults: not a program to compare;
#   refused-new  stages 3 and 4 said something: a gap of stage 3 or 4 (FINDINGS), counted;
#   same         one tree;
#   differ       the trees differ: an error of A2, of the old reader or a decided difference.
# Before the trees are compared, two decided differences are taken out: the functions the old tree
# keeps that A2 does not give and that no function both trees give reaches by its calls (the old
# reader reached library functions by a word of the program, A2 by symbol; the lowering drops them
# by name either way); and `Maybe T` written without parentheses, a group of the old tree
# (`(tuple 'Maybe T)`) where A2 gives the option type (`(Maybe T)`), one type to the checker
# (`qualify declared adt`), and the parentheses are not a fact of N. Prints one line per class with its count, then each source that differs
# with its first differing line.
import os
import re
import sys

FN = re.compile(r'^fn (\S+) ')
GROUPED_OPTION = re.compile(r"\(tuple 'Maybe ")


def functions(lines):
    """The functions of a tree, by name, each with its lines, in order."""
    out, name, body = [], None, []
    for line in lines:
        m = FN.match(line)
        if m or line.startswith('type ') or line.startswith('(fault '):
            if name is not None:
                out.append((name, body))
            name, body = (m.group(1), [line]) if m else (None, [])
            if not m:
                out.append((None, [line]))
        elif name is not None:
            body.append(line)
        else:
            out.append((None, [line]))
    if name is not None:
        out.append((name, body))
    return out


def unreached_dropped(old, new):
    """The old tree without the functions it keeps that the new tree does not give and that no
    function both trees give reaches, by its calls, through any number of functions."""
    new_names = {name for name, _ in functions(new) if name}
    parts = functions(old)
    bodies = {name: '\n'.join(body) for name, body in parts if name}
    reached = {name for name in bodies if name in new_names}
    todo = list(reached)
    while todo:
        text = bodies[todo.pop()]
        for name in bodies:
            if name not in reached and re.search(r'[ (]' + re.escape(name) + r'[ )]', text):
                reached.add(name)
                todo.append(name)
    return [line for name, body in parts if name is None or name in reached for line in body]


def main():
    d = sys.argv[1]
    names = dict(line.rstrip('\n').split('\t', 1) for line in open(os.path.join(d, 'names.txt')))
    counts = {'refused-old': 0, 'refused-new': 0, 'same': 0, 'differ': 0}
    differ = []
    for key in sorted(names):
        old = open(os.path.join(d, key + '.old'), errors='replace').read().split('\n')
        new = open(os.path.join(d, key + '.new'), errors='replace').read().split('\n')
        if any(line.startswith('(fault ') for line in old) or 'rc=124' in old:
            counts['refused-old'] += 1
            continue
        if any(line.startswith('stage 3 or 4 said:') for line in new) or 'rc=124' in new:
            counts['refused-new'] += 1
            continue
        a = [GROUPED_OPTION.sub('(Maybe ', line) for line in unreached_dropped(old, new)]
        b = new
        if a == b:
            counts['same'] += 1
        else:
            counts['differ'] += 1
            first = next((i for i in range(min(len(a), len(b))) if a[i] != b[i]), min(len(a), len(b)))
            differ.append((names[key], a[first] if first < len(a) else '', b[first] if first < len(b) else ''))
    for k in ('same', 'differ', 'refused-old', 'refused-new'):
        print(k, counts[k])
    for path, x, y in differ:
        print('differ', path)
        print('  old:', x[:300])
        print('  new:', y[:300])


main()
