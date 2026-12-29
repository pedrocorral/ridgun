# takes.py TABLE RUNTIME: what the runtime does with the holder of each operand of an entry against what the row of the
# entry says (` takes J`, ` shares J` in `ridgunc dump --stage entries`, back/runtime/entries.ridgun). Read from the bodies.
# An entry takes an operand when a path lets go of it, writes it into a block as it is, gives it back as it is, or hands
# it to a function that does; an entry that keeps or gives a value it leaves to who calls gives it a holder of its own
# first (`rg_clone`). What a function writes into memory of its own frame (`alloca`) ends with it, so it is held by nobody there.
# An entry shares an operand when a path makes one holder more of it, itself or in a function it hands it to: the value
# has two holders after the call, and a build that is not told lets the block go at the first. The row may say it of
# an operand the entry does not share (a type that may lie in what the row gives), never the other way.
# An operand the row says is taken is taken on every way from the first block of the entry to its end: a way that does nothing
# with it leaves a holder nobody lets go. A value that is no block (`rg_is_heap`), or is one of the pool (the immortal bit of its
# count), has none to let go, and a way that stops the program has no end.
# A number of the machine has no holder (` number J`) and is not compared. Prints one line for each entry where the two
# differ, then how many entries and operands were compared.
import sys, re, glob

bodies = {}
for path in sorted(glob.glob(sys.argv[2] + '/core/*.ll')):
    lines = open(path).read().split('\n')
    for i, line in enumerate(lines):
        head = re.match(r'define .*?@([\w.$]+)\((.*)\)', line)
        if head:
            end = lines.index('}', i)
            bodies[head.group(1)] = (re.findall(r'%([\w.]+)', head.group(2)), lines[i + 1:end])


# The names of a body that are addresses in the frame of the function: an `alloca`, and what is counted from one.
def framed(body):
    own = set()
    for line in body:
        made = re.match(r'\s*%([\w.$]+) = (alloca\b|(?:ptrtoint|add|getelementptr)\b.*?%([\w.$]+))', line)
        if made and (made.group(2) == 'alloca' or made.group(3) in own):
            own.add(made.group(1))
    return own


# The parameters each name of a body is: itself, an address counted from one, a choice between some.
def meant(params, body):
    means = {p: {p} for p in params}
    size = -1
    while size != sum(map(len, means.values())):
        size = sum(map(len, means.values()))
        for line in body:
            made = re.match(r'\s*%([\w.$]+) = (?:(?:sub|add) i64 %([\w.$]+), -?\d+$|(?:inttoptr|ptrtoint) \w+ %([\w.$]+) to|(?:phi|select) (.*))', line)
            if made:
                named = [made.group(2) or made.group(3)] if not made.group(4) else re.findall(r'%([\w.$]+)(?=,| \]|$)', made.group(4))
                for n in named:
                    if n in means:
                        means.setdefault(made.group(1), set()).update(means[n])
    return means


def names(args):
    return [a.strip().split()[-1].lstrip('%') if '%' in a else '' for a in args.split(',')]


frames = {name: framed(body) for name, (_, body) in bodies.items()}
means = {name: meant(*of) for name, of in bodies.items()}


# The operands of every function that one of `first` is done to, by it or by what it calls; `same`: only of the operand as it is.
def reached(first, same):
    have = {name: set(first.get(name, ())) for name in {**bodies, **first}}
    grew = True
    while grew:
        grew = False
        for name, (params, body) in bodies.items():
            for line in body:
                for callee, args in re.findall(r'@([\w.$]+)\(([^()]*)\)', line):
                    given = names(args)
                    if callee == 'rg_st' and given[0] in frames[name]:
                        continue
                    for k in have.get(callee, ()):
                        if k < len(given):
                            for p in ({given[k]} & set(params)) if same else means[name].get(given[k], ()):
                                if params.index(p) not in have[name]:
                                    have[name].add(params.index(p))
                                    grew = True
    return have


# One holder more of a value, where it is counted.
shared = reached({'rg_clone': {0}, 'rg_value_inc': {0}, 'rg_rc_inc': {0}, 'rg_number_inc': {0}}, False)
# Those that let go of a holder where it is counted, or of a block, or of a value by its last holder; the write of a word;
# and what an entry gives back as it is, with no holder made for it.
first = {'rg_drop': {0}, 'rg_drop_last': {0}, 'rg_free': {0}, 'rg_block_release': {0}, 'rg_parts_let_go': {0}, 'rg_st': {1}}
gives = {name: {params.index(m.group(1)) for line in body for m in [re.match(r'\s*ret i64 %([\w.$]+)$', line)] if m and m.group(1) in params} - shared[name]
         for name, (params, body) in bodies.items()}
taken = reached(first, True)



# The functions that never come back: no line of theirs returns.
endless = {name for name, (_, body) in bodies.items() if not any(re.match(r'\s*ret\b', line) for line in body)}


# The blocks of a body, by their labels in order, each its lines.
def blocks(body):
    parts, at = {}, ''
    for line in body:
        label = re.match(r'([\w.$]+):', line)
        at = label.group(1) if label else at
        parts.setdefault(at, []).extend([] if label else [line])
    return parts


# Whether the lines of a block do something with operand p: let it go, keep it, give it on or give it back, or choose it as another name.
def handled(lines, p):
    for line in lines:
        if re.match(rf'\s*(?:ret i64 %{re.escape(p)}|unreachable)$', line) or re.search(rf'= (?:phi|select) .*%{re.escape(p)}\b', line):
            return True
        for callee, args in re.findall(r'@([\w.$]+)\(([^()]*)\)', line):
            given = names(args)
            if callee in endless or any(k < len(given) and given[k] == p for k in taken.get(callee, ())):
                return True
    return False


# The labels a block goes on to while operand p may have a holder.
def onward(lines, p):
    text = '\n'.join(lines)
    goes = re.search(r'br i1 %([\w.$]+), label %([\w.$]+), label %([\w.$]+)', text)
    if goes and re.search(rf'%{re.escape(goes.group(1))} = call i1 @rg_is_heap\(i64 %{re.escape(p)}\)', text):
        return [goes.group(2)]
    if goes and '@rg_repr_immortal_bit()' in text and re.search(rf'%{re.escape(goes.group(1))} = icmp ne i64 %[\w.$]+, 0', text):
        return [goes.group(3)]
    return re.findall(r'label %([\w.$]+)', text)


# A way through a body on which nothing is done with operand p, as the labels it passes; none when there is no such way.
def left_out(body, p):
    parts = blocks(body)
    ways, seen = [[next(k for k in parts if parts[k])]], set()
    while ways:
        way = ways.pop()
        here = parts[way[-1]]
        if way[-1] in seen or handled(here, p):
            continue
        seen.add(way[-1])
        if any(re.match(r'\s*ret\b', line) for line in here):
            return way
        ways += [way + [k] for k in onward(here, p)]
    return None


compared = operands = wrong = 0
for line in open(sys.argv[1]):
    words = line.split()
    if len(words) < 3 or words[1] not in bodies:
        continue
    says, may, bare = ({int(words[k + 1]) for k in range(len(words) - 1) if words[k] == w} for w in ('takes', 'shares', 'number'))
    does = (taken[words[1]] | gives[words[1]]) - bare
    more = shared[words[1]] - bare
    compared += 1
    operands += len(bodies[words[1]][0]) - len(bare)
    if says != does:
        wrong += 1
        print(f'{words[1]}: the row takes {sorted(says)}, the runtime {sorted(does)}')
    if more - may:
        wrong += 1
        print(f'{words[1]}: the runtime shares {sorted(more)}, the row {sorted(may)}')
    for j in sorted(says & does):
        way = left_out(bodies[words[1]][1], bodies[words[1]][0][j])
        if way:
            wrong += 1
            print(f'{words[1]}: operand {j} is taken, and nothing is done with it on the way {" ".join(k or "first" for k in way)}')
print(f'{compared} entries, {operands} operands, {wrong} differ')
sys.exit(1 if wrong or not compared else 0)
