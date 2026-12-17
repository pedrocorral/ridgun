#!/usr/bin/env python3
# The comparison run of 08 step 2 (TASK-0193): for each source, the tree of the old reader and the
# tree stage 4 gives through adapter A2 (`test compare.ridgun old|new`), both printed by
# driver/adapters/oldtree. Usage: compare-trees.py DIR, where DIR holds KEY.old and KEY.new for
# each source and names.txt maps KEY to its path (a tab between). Each source is one of:
#   refused-old  the old reader writes faults: not a program to compare;
#   refused-both stages 3 and 4 said something, and the old tree holds an error the old reader
#                said in it (`(error syntax PLACE text)`): both refuse it, not a gap;
#   refused-expected  stages 3 and 4 said something, the old tree holds no error, and the source is
#                a case that says its build fails (`-- expect-build-error:`): the old path refuses it
#                too, at a stage after the tree (the type checker), so both refuse it, not a gap;
#                which message the case expects when stage 4 is the reader is 08 step 3 (E213);
#   refused-decided  stages 3 and 4 said something, the old tree holds none, and the source is in
#                tests/runtime/declare-decided.txt: a rule of the language the meaning stages hold and
#                the compiler in use does not yet (until 08 step 3), with its reason there;
#   refused-new  stages 3 and 4 said something where the old tree holds none, in a source that should
#                build: a gap of stage 3 or 4 (FINDINGS), counted;
#   same         one tree;
#   differ-expected  the trees differ in a case that says its build fails (`-- expect-build-error:`):
#                the old path refuses it, so no program that builds reads otherwise; which message
#                the case expects when stage 4 is the reader is 08 step 3 (E213);
#   differ       the trees differ: an error of A2, of the old reader or a decided difference.
# Before the trees are compared, two decided differences are taken out: the functions the old tree
# keeps that A2 does not give and that no function both trees give reaches by its calls (the old
# reader reached library functions by a word of the program, A2 by symbol; the lowering drops them
# by name either way); and `Maybe T` written without parentheses, a group of the old tree
# (`(tuple 'Maybe T)`) where A2 gives the option type (`(Maybe T)`), one type to the checker
# (`qualify declared adt`), and the parentheses are not a fact of N; and a lambda applied where it is
# written, which the old reader keeps as an application (`(form chain L a)`, `(form chain (call L c)
# a)`) and, written after `->`, makes the call of its lifted function (`(call L a)`, the values named
# first when it has captures, `lifted call`): one meaning, one node of N (`NApply`), and A2 gives the
# call; a name applied, which the old reader calls when the word is a function of the program, a
# local named so among them (`(call twice x)`), and keeps as an application when it is not, its value
# written in parentheses among them (`(form chain digits_end 5 3)`), where A2 calls a symbol and
# applies a local (ADR-0031 rule 1): the old resolution reads the local first (a parameter `twice`
# applied runs the parameter), so the meaning is one, and both trees compare a name applied as its
# call; `||` lines whose rest is the tuple of their names in order, which the old reader
# writes `(par v1 v2)` without names and `(where (tuple a b) (-> a  v1) (-> b  v2))` with them, where
# N has one node (`NPar` with that tuple) and A2 gives `par`: one meaning, compared as `par`; a
# constructor of a built-in type written with its type (`Result.Err`, `Timeout.Timeout`), which the
# old reader keeps as written and A2 writes so only beside a constructor of that word the program
# declares (`ctor shared`): where no type of the program has it, compared by its word; and the
# name the old reading gives a tensor of a shape pattern that has none, spelled from
# the word written for its elements (`_tp_Byte`), where N keeps one symbol for `Byte` and `U8`: a
# name no source writes, so both trees take it as one name; and the numbers of the lambdas made
# functions (`__rg_lambda_N`), names no source writes, which the old reader also gave to the lambdas
# of the library functions it kept by a word of the program: each tree numbers them again in the
# order they first stand, and no function is reached through one; and a choice of places of a
# sequence that keeps them in their order, which the old reader writes as a mask (`(select +__+ s)`)
# or by number (`(select 0 3 s)`) as the source spelled it, where N has one match: compared by
# number; and the blank lines that end a tree, which
# belong to no function (the last function of the old tree may be one taken out). Prints one line per
# class with its count,
# then each source that differs with its first differing line.
import os
import re
import sys

FN = re.compile(r'^fn (\S+) ')
GROUPED_OPTION = re.compile(r"\(tuple 'Maybe ")
LAMBDA = re.compile(r'__rg_lambda_\d+$')
CHAIN = '(form chain '
NAME_APPLIED = re.compile(r'\(form chain ([^\s()"\']+)(?=[ )])')
OLD_ERROR = re.compile(r'\(error [a-z]+ \S+:\d+:\d+ ')
HIDDEN_TENSOR = re.compile(r'__U__tp__U__[A-Za-z0-9]+')
MASK_SELECT = re.compile(r'\(select ([+_]+) ')


def places_numbered(line):
    """A mask of places kept in their order, written by the numbers of the places kept."""
    return MASK_SELECT.sub(lambda m: '(select ' + ' '.join(str(i) for i, c in enumerate(m.group(1)) if c == '+') + ' ', line)
LAMBDA_NUMBER = re.compile(r'__rg_lambda_(\d+)(?!\d)')
EXPECTS_REFUSAL = '-- expect-build-error:'


def expects_refusal(path):
    """Whether the source is a case that says its build fails: a line of its header."""
    try:
        with open(path, errors='replace') as f:
            return any(line.startswith(EXPECTS_REFUSAL) for line in f)
    except OSError:
        return False


def closing(s, i):
    """The place of the `)` that closes the `(` at i, past texts in quotes."""
    depth, k = 0, i
    while k < len(s):
        c = s[k]
        if c == '"':
            k += 1
            while k < len(s) and s[k] != '"':
                k += 2 if s[k] == '\\' else 1
        elif c == '(':
            depth += 1
        elif c == ')':
            depth -= 1
            if depth == 0:
                return k
        k += 1
    return len(s) - 1


def items(s):
    """The items of a row of the tree, each as written."""
    out, k = [], 0
    while k < len(s):
        if s[k] == ' ':
            k += 1
        elif s[k] == '(':
            e = closing(s, k)
            out.append(s[k:e + 1])
            k = e + 1
        elif s[k] == '"':
            e = k + 1
            while e < len(s) and s[e] != '"':
                e += 2 if s[e] == '\\' else 1
            out.append(s[k:e + 1])
            k = e + 1
        else:
            e = k
            while e < len(s) and s[e] not in ' ()':
                e += 1
            out.append(s[k:e])
            k = e
    return out


def lambda_called(line):
    """A line with each lambda applied where it is written given as the call `->` makes of it."""
    k = line.find(CHAIN)
    if k < 0:
        return line
    e = closing(line, k)
    parts = [lambda_called(x) for x in items(line[k + len(CHAIN):e])]
    head, values = parts[0], parts[1:]
    inner = items(head[1:-1]) if head.startswith('(call ') else []
    if LAMBDA.match(head):
        made = '(call ' + ' '.join([head] + values) + ')'
    elif inner and LAMBDA.match(inner[1]):
        name = inner[1]
        named = [':val:%s:%d' % (name, i) for i in range(len(values))]
        lets = ['(let %s %s)' % (n, v) for n, v in zip(named, values)]
        made = '(block ' + ' '.join(lets + ['(call ' + ' '.join(inner[1:] + named) + ')']) + ')'
    else:
        made = CHAIN + ' '.join([head] + values) + ')'
    return line[:k] + made + lambda_called(line[e + 1:])


def name_called(line):
    """A line with each name applied given as its call."""
    return NAME_APPLIED.sub(r'(call \1', line)


WHERE = '(where '


def lines_tupled(line):
    """A line with each `where` of `||` lines whose rest is the tuple of their names, in order,
    given as the tuple of their values (`par`)."""
    k = line.find(WHERE)
    if k < 0:
        return line
    e = closing(line, k)
    parts = [lines_tupled(x) for x in items(line[k + len(WHERE):e])]
    rest, binds = parts[0], parts[1:]
    names = items(rest[len('(tuple '):-1]) if rest.startswith('(tuple ') else []
    pairs = [items(b[len('(-> '):-1]) if b.startswith('(-> ') else [] for b in binds]
    if names and len(names) == len(pairs) and all(len(q) == 2 and q[0] == n for q, n in zip(pairs, names)):
        made = '(par ' + ' '.join(q[1] for q in pairs) + ')'
    else:
        made = WHERE + ' '.join(parts) + ')'
    return line[:k] + made + lines_tupled(line[e + 1:])


TYPED_CTOR = re.compile(r'\b([A-Z][A-Za-z0-9_]*)\.([A-Z][A-Za-z0-9_]*)\b')
VARIANTS = re.compile(r' variants \(([^)]*)\)')


def program_ctors(lines):
    """The words of the constructors the types of a tree declare."""
    out = set()
    for line in lines:
        if line.startswith('type '):
            for m in VARIANTS.finditer(line):
                out.update(v.split()[0] for v in m.group(1).split(' | ') if v.split())
    return out


def ctor_worded(line, ctors):
    """A line with each constructor written with its type given by its word where no type of the
    program has that word."""
    return TYPED_CTOR.sub(lambda m: m.group(0) if m.group(2) in ctors else m.group(2), line)


def functions(lines):
    """The functions of a tree, by name, each with its lines, in order. A type, a fault and the
    status of the run (`rc=`, which tests/runtime/run-compare.sh writes after the tree) belong to
    no function."""
    out, name, body = [], None, []
    for line in lines:
        m = FN.match(line)
        if m or line.startswith('type ') or line.startswith('(fault ') or line.startswith('rc='):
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
    new_names = {name for name, _ in functions(new) if name and not LAMBDA.match(name)}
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


def lambdas_renumbered(lines):
    """The lines with the lambdas made functions numbered in the order they first stand."""
    seen = {}

    def number(m):
        return '__rg_lambda_' + str(seen.setdefault(m.group(1), len(seen)))
    return [LAMBDA_NUMBER.sub(number, line) for line in lines]


def blank_ended(lines):
    """The lines without the blank ones, which are no fact of a tree: a function the old tree keeps
    and the comparison takes out takes the blank line after it, wherever it stands."""
    return [line for line in lines if line != '']


def decided_paths():
    """The paths of tests/runtime/declare-decided.txt: sources whose refusal is decided."""
    listed = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'declare-decided.txt')
    return {line.split('\t', 1)[0] for line in open(listed) if '\t' in line and not line.startswith('#')}


def main():
    d = sys.argv[1]
    names = dict(line.rstrip('\n').split('\t', 1) for line in open(os.path.join(d, 'names.txt')))
    decided = decided_paths()
    counts = {'refused-old': 0, 'refused-both': 0, 'refused-expected': 0, 'refused-decided': 0, 'refused-new': 0, 'same': 0, 'differ-expected': 0, 'differ': 0}
    differ = []
    refused = []
    for key in sorted(names):
        old = open(os.path.join(d, key + '.old'), errors='replace').read().split('\n')
        new = open(os.path.join(d, key + '.new'), errors='replace').read().split('\n')
        if any(line.startswith('(fault ') for line in old) or 'rc=124' in old:
            counts['refused-old'] += 1
            continue
        if any(line.startswith('stage 3 or 4 said:') for line in new) or 'rc=124' in new:
            if any(OLD_ERROR.search(line) for line in old):
                counts['refused-both'] += 1
            elif 'rc=124' not in new and expects_refusal(names[key]):
                counts['refused-expected'] += 1
            elif 'rc=124' not in new and names[key] in decided:
                counts['refused-decided'] += 1
            else:
                refused.append(names[key])
                counts['refused-new'] += 1
            continue
        kept = unreached_dropped(old, new)
        ctors = program_ctors(kept) | program_ctors(new)
        a = [ctor_worded(lines_tupled(HIDDEN_TENSOR.sub('__U__tp__', name_called(lambda_called(GROUPED_OPTION.sub('(Maybe ', line))))), ctors) for line in kept]
        b = [ctor_worded(lines_tupled(HIDDEN_TENSOR.sub('__U__tp__', name_called(line))), ctors) for line in new]
        a, b = lambdas_renumbered([places_numbered(x) for x in a]), lambdas_renumbered([places_numbered(x) for x in b])
        if blank_ended(a) == blank_ended(b):
            counts['same'] += 1
        elif expects_refusal(names[key]):
            counts['differ-expected'] += 1
        else:
            counts['differ'] += 1
            first = next((i for i in range(min(len(a), len(b))) if a[i] != b[i]), min(len(a), len(b)))
            differ.append((names[key], a[first] if first < len(a) else '', b[first] if first < len(b) else ''))
    for k in ('same', 'differ', 'differ-expected', 'refused-old', 'refused-both', 'refused-expected', 'refused-decided', 'refused-new'):
        print(k, counts[k])
    for path in refused:
        print('refused', path)
    for path, x, y in differ:
        print('differ', path)
        print('  old:', x[:300])
        print('  new:', y[:300])


main()
