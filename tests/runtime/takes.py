# takes.py TABLE RUNTIME: what the runtime does with the holder of each operand of an entry against what the row of the
# entry says (` takes J`, ` stores J`, ` shares J` in `ridgunc dump --stage entries`, back/runtime/entries.ridgun). Read from the bodies.
# An entry takes an operand when a path lets go of it, writes it into a block as it is, gives it back as it is, or hands
# it to a function that does; an entry that keeps or gives a value it leaves to who calls gives it a holder of its own
# first (`rg_clone`). What a function writes into memory of its own frame (`alloca`) ends with it, so it is held by nobody there.
# An entry shares an operand when a path makes one holder more of it, itself or in a function it hands it to: the value
# has two holders after the call, and a build that is not told lets the block go at the first. One made for a call of a function value is taken by that call. The row may say it of
# an operand the entry does not share (a type that may lie in what the row gives), never the other way. Of one it takes, who calls has no holder left to let go.
# An operand the row says is taken is taken on every way from the first block of the entry to its end: a way that does nothing
# with it leaves a holder nobody lets go. A value that is no block (`rg_is_heap`), or is one of the pool (the immortal bit of its
# count), has none to let go, and a way that stops the program has no end.
# An operand is followed through what gives it back, through the memory it is put in and read from again, and through the numbers a call tells, in the
# runtime of each machine (core and its pal). Where it goes to a function with no body here, nothing is known of its holders, and that is said as a
# difference: it is never read as `does not share`. What a comparison, a shift or a product gives is a number, and followed no further. Two kinds of call have no body and are known: an operation of the processor (`llvm.`) and a call of
# the system, which hold no value of a program; and a function of the program, whose code `rg_fn_code` tells, takes each value it is given.
# What it does not see: a let-go of an operand under another name, after a choice or out of memory. The runtime does so with holders it made itself
# (`rg_str_concat` lets go of the one it took of its second text), and to tell the two apart the holders of a way have to be counted. An entry that let go
# so of a holder of who calls, its row silent, would have it let go twice: the programs of run-live-blocks.sh are what asks that. The eleven lines of
# the runtime that do it, which 32 operands reach, were read by hand, and none does.
# An operand the row takes and does not store is let go by the entry, or may lie in what it gives: the types of the row say where. One the entry writes in
# memory of its own, which no value of the program shows, is stored (` stores J`), and a row that says it takes it is refused: the build would count its
# holders by the types, and let go of a block the runtime still reads.
# A number of the machine has no holder (` number J`) and is not compared. Prints one line for each entry where the two
# differ, then how many entries and operands were compared.
import sys, re, glob, os

core = sorted(glob.glob(sys.argv[2] + '/core/*.ll'))
pals = sorted(glob.glob(sys.argv[2] + '/pal/*.ll'))


# The files of the runtime of each machine: those of a pal in two parts, `linux.ll` for every processor and `linux-x86_64.ll` for one, are read together.
def machines():
    first = {os.path.basename(p)[:-3]: p for p in pals}
    parts = {name: name.split('-')[0] for name in first}
    alone = [name for name in first if not any(of == name != other for other, of in parts.items())]
    return [core + sorted({first[parts[name]], first[name]}) for name in alone]


def read_bodies(paths):
    found = {}
    for path in paths:
        lines = open(path).read().split('\n')
        for i, line in enumerate(lines):
            head = re.match(r'define .*?@([\w.$]+)\(([^()]*)\)(.*)', line)
            if head:
                inside = re.search(r'\{(.+)\}\s*$', head.group(3))
                found[head.group(1)] = (re.findall(r'%([\w.]+)', head.group(2)), [inside.group(1)] if inside else lines[i + 1:lines.index('}', i)])
    return found


# The names of a body that are addresses in the frame of the function: an `alloca`, and what is counted from one.
def framed(body):
    own = set()
    for line in body:
        made = re.match(r'\s*%([\w.$]+) = (alloca\b|(?:ptrtoint|add|getelementptr)\b.*?%([\w.$]+))', line)
        if made and (made.group(2) == 'alloca' or made.group(3) in own):
            own.add(made.group(1))
    return own


def names(args):
    return [a.strip().split()[-1].lstrip('%') if '%' in a else '' for a in args.split(',')]


# What a name may stand for, as marks: (k, 0), parameter k, an address counted from it, or a choice of it; (k, 1), what lies in the memory of
# parameter k; (k, 2), what lies in the memory of that; and so on to (k, DEEP), what lies there or anywhere past it. The first word of the take a range is run by is
# the range, and the first word of that its function: a clone of the function is none of the range. OWN, memory that is no parameter's: of the frame, or of a block made there; and WORLD, memory of a name of the module (`@`), and what is
# reached from it: it outlives the call, and no value of the program shows it.
OWN, WORLD = 'own', 'world'
DEEP = 4
MADE = re.compile(r'\s*%([\w.$]+) = (alloca|sub|add|and|or|xor|inttoptr|ptrtoint|getelementptr|phi|select|bitcast|freeze|load|atomicrmw|cmpxchg'
                  r'|extractvalue|insertvalue|zext|trunc)\b(.*)')
# What lets a block go writes in it the list of the free ones: no value is kept there.
LETS_GO = {'rg_drop', 'rg_drop_last', 'rg_free', 'rg_block_release', 'rg_parts_let_go'}


# What gives a block nobody holds: it lies in the lists of the heap until then, and in none after.
GIVES_NEW = {'rg_alloc'}


# What lies in memory at one of `marks`: what was put there (`held`), and what was in it before.
def contents(marks, held):
    found = set()
    for m in marks or {OWN}:
        found |= held.get(m, set()) | (set() if m == OWN else {m} if m == WORLD else {(m[0], min(m[1] + 1, DEEP))})
    return found


# The marks of a function called, as those of who calls it with the names `given`.
def theirs(marks, given, means, held):
    found = marks & {WORLD}
    for m in marks - {OWN, WORLD}:
        if m[0] < len(given):
            here = means.get(given[m[0]], set())
            for _ in range(m[1]):
                here = contents(here, held) if here else here
            while m[1] == DEEP and here and not contents(here, held) <= here:
                here = here | contents(here, held)
            found |= here
    return found


# The names an instruction reads its value from: the base of an address, the choices of a `phi` without their labels, what is
# written and not where.
def sources(does, rest):
    if does == 'phi':
        return re.findall(r'\[ ?%([\w.$]+),', rest)
    if does in ('atomicrmw', 'cmpxchg'):
        return re.findall(r'i64 %([\w.$]+)', rest)
    if does == 'getelementptr':
        return re.findall(r'ptr %([\w.$]+)', rest)
    return re.findall(r'%([\w.$]+)', rest)


# The operands of every function whose value goes through it: `means`, what each of its names stands for; `held`, what its memory holds; `back`, what
# it gives back; `puts`, what it writes in the memory of a parameter. One function is known once those it calls are: all are read until nothing is new.
class Sight:
    def __init__(self):
        self.means, self.held = {n: {p: {(k, 0)} for k, p in enumerate(ps)} for n, (ps, _) in bodies.items()}, {n: {} for n in bodies}
        self.back, self.puts = {n: set() for n in bodies}, {n: set() for n in bodies}
        size = -1
        while size != self.size():
            size = self.size()
            for name in bodies:
                for line in bodies[name][1]:
                    self.read(name, line)

    def size(self):
        return sum(len(s) for of in (self.means, self.held) for t in of.values() for s in t.values()) + sum(len(s) for t in (self.back, self.puts) for s in t.values())

    def put(self, name, at, marks):
        for m in at or {OWN}:
            self.held[name].setdefault(m, set()).update(marks)
            if m != OWN and name not in LETS_GO:
                self.puts[name].update((m, v) for v in marks if v != OWN)

    def stands(self, name, word):
        return self.means[name].get(word[1:], set()) if word.startswith('%') else {WORLD} if word.startswith('@') and word[1:] not in bodies else set()

    def read(self, name, line):
        means, held = self.means[name], self.held[name]
        made = MADE.match(line)
        if made:
            word, does, rest = made.groups()
            whole = means.setdefault(word, set())
            of = [means.get(n, set()) for n in sources(does, rest)] + [{WORLD} for n in re.findall(r'ptr @([\w.$]+)', rest) if n not in bodies]
            if does == 'alloca':
                whole.add(OWN)
            elif does in ('atomicrmw', 'cmpxchg'):
                at = self.stands(name, re.search(r'ptr ([%@][\w.$]+)', rest).group(1))
                self.put(name, at, set().union(*of))
                whole |= contents(at, held)
            else:
                whole |= contents(set().union(*of), held) if does == 'load' else set().union(*of)
        kept = re.match(r'\s*store (?:atomic )?\w+ ([^ ,]+), ptr ([^ ,]+)', line)
        if kept:
            self.put(name, self.stands(name, kept.group(2)), self.stands(name, kept.group(1)))
        for callee, args in re.findall(r'@([\w.$]+)\(([^()]*)\)', line):
            if callee in bodies:
                given = names(args)
                for at, value in list(self.puts[callee]):
                    self.put(name, theirs({at}, given, means, held), theirs({value}, given, means, held))
                word = re.match(r'\s*%([\w.$]+) =', line)
                if word:
                    means.setdefault(word.group(1), set()).update({OWN} if callee in GIVES_NEW else theirs(self.back[callee], given, means, held))
        gives = re.match(r'\s*ret [^%]*%([\w.$]+)$', line)
        if gives:
            self.back[name] |= means.get(gives.group(1), set()) - {OWN}


# The blocks of a body, by their labels in order, each its lines.
def blocks(body):
    parts, at = {}, ''
    for line in body:
        label = re.match(r'([\w.$]+):', line)
        at = label.group(1) if label else at
        parts.setdefault(at, []).extend([] if label else [line])
    return parts


# The lines of a function that may run when some of its parameters are the numbers given (`told`, by their places): of a test of one of them
# against a number, the one way it goes.
def running(name, told):
    params, body = bodies[name]
    parts, ways, seen, lines = blocks(body), [], set(), []
    ways.append(next(k for k in parts if parts[k]))
    while ways:
        at = ways.pop()
        if at in seen:
            continue
        seen.add(at)
        lines += parts[at]
        text = '\n'.join(parts[at])
        goes = re.search(r'br i1 %([\w.$]+), label %([\w.$]+), label %([\w.$]+)', text)
        test = goes and re.search(rf'%{re.escape(goes.group(1))} = icmp (eq|ne) i64 %([\w.$]+), (-?\d+)$', text, re.M)
        if test and test.group(2) in params and params.index(test.group(2)) in told:
            holds = (told[params.index(test.group(2))] == int(test.group(3))) == (test.group(1) == 'eq')
            ways.append(goes.group(2 if holds else 3))
        else:
            ways += re.findall(r'label %([\w.$]+)', text)
    return lines


# The holders a body makes of a function value for a call of it and nothing else: the call takes each (`rg_apply0`, `rg_apply2`), so once it has ended the value
# has no holder more than before. One no call takes is a holder more.
def made_for_a_call(body):
    text = '\n'.join(body)
    made = set(re.findall(r'^\s*%([\w.$]+) = call i64 @rg_clone\(', text, re.M))
    calls = {w: len(re.findall(rf'@rg_apply\d\(i64 %{re.escape(w)}(?![\w.$])', text)) for w in made}
    return {w for w in made if calls[w] and len(re.findall(rf'%{re.escape(w)}(?![\w.$])', text)) == 1 + calls[w]}


# The calls a function makes when it is told those numbers: who is called, the names given, and the numbers told in turn.
def calls_of(name, told):
    params, found, passing = bodies[name][0], [], made_for_a_call(bodies[name][1])
    for line in running(name, told):
        made = re.match(r'\s*%([\w.$]+) = call i64 @rg_clone\(', line)
        if made and made.group(1) in passing:
            continue
        for callee, args in re.findall(r'@([\w.$]+)\(([^()]*)\)', line):
            given, on = names(args), {}
            for k, a in enumerate(args.split(',')):
                number = re.match(r'\s*i64 (-?\d+)$', a)
                if number:
                    on[k] = int(number.group(1))
                elif given[k] in params and params.index(given[k]) in told:
                    on[k] = told[params.index(given[k])]
            found.append((callee, given, tuple(sorted(on.items())) if callee in bodies else ()))
    return found


# The marks of every function that one of `first` is done to, by it or by what it calls, each with one word of `first`. A function is read once for
# each set of numbers a call tells it: what it does to a value may hang on one (the kind of an element).
def reached(first):
    have = {(name, ()): dict(first.get(name, {})) for name in {**bodies, **first}}
    makes = {}
    grew = True
    while grew:
        grew = False
        for name, told in list(have):
            if name not in bodies:
                continue
            if (name, told) not in makes:
                makes[name, told] = calls_of(name, dict(told))
            for callee, given, on in makes[name, told]:
                if (callee, on) not in have:
                    have[callee, on] = dict(first.get(callee, {}))
                    grew = True
                for mark, word in list(have[callee, on].items()):
                    for m in theirs({mark}, given, sight.means[name], sight.held[name]) - {OWN}:
                        if m not in have[name, told]:
                            have[name, told][m] = word
                            grew = True
    return {name: {m[0]: word for m, word in does.items() if m not in (OWN, WORLD) and m[1] == 0} for (name, told), does in have.items() if told == ()}


# The names of a body that are the code of a function value of the program (`rg_fn_code`).
def entered(body):
    code = {m.group(1) for line in body for m in [re.match(r'\s*%([\w.$]+) = call i64 @rg_fn_code\(', line)] if m}
    return {m.group(1) for line in body for m in [re.match(r'\s*%([\w.$]+) = inttoptr i64 %([\w.$]+) to ptr', line)] if m and m.group(2) in code}


# The names a body gives to the code of a function value: each is taken, the function value too.
def given_to_code(body):
    code = entered(body)
    return {word for line in body for callee, args in re.findall(r'%([\w.$]+)\(([^()]*)\)', line) if callee in code for word in names(args)}


# Where each function hands what it was given to one with no body here: by its name, or by a pointer that is no function of the program.
def unread():
    found = {}
    for name, (_, body) in bodies.items():
        own = entered(body)
        for line in body:
            for callee, args in re.findall(r'(?<!asm sideeffect )([@%][\w.$]+)\(([^()]*)\)', line):
                known = callee[1:] in bodies or callee.startswith(('@llvm.', '@wasi_')) or callee[1:] in own
                for word in [] if known else names(args):
                    for m in sight.means[name].get(word, set()) - {OWN}:
                        found.setdefault(name, {}).setdefault(m, callee)
    return found


# The operands that one of `first` is done to, by a function or by what it calls, each as it is given.
def handed(first):
    for name, (params, body) in bodies.items():
        for word in given_to_code(body) & set(params):
            first.setdefault(name, set()).add(params.index(word))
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
                        if k < len(given) and given[k] in params and params.index(given[k]) not in have[name]:
                            have[name].add(params.index(given[k]))
                            grew = True
    return have


# Whether the lines of a block do something with operand p: let it go, keep it, give it on or give it back, or choose it as another name.
def handled(lines, p, code):
    for line in lines:
        if re.match(rf'\s*(?:ret i64 %{re.escape(p)}|unreachable)$', line) or re.search(rf'= (?:phi|select) .*%{re.escape(p)}\b', line):
            return True
        for callee, args in re.findall(r'@([\w.$]+)\(([^()]*)\)', line):
            given = names(args)
            if callee in endless or any(k < len(given) and given[k] == p for k in taken.get(callee, ())):
                return True
        if any(callee in code and p in names(args) for callee, args in re.findall(r'%([\w.$]+)\(([^()]*)\)', line)):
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
    parts, code = blocks(body), entered(body)
    ways, seen = [[next(k for k in parts if parts[k])]], set()
    while ways:
        way = ways.pop()
        here = parts[way[-1]]
        if way[-1] in seen or handled(here, p, code):
            continue
        seen.add(way[-1])
        if any(re.match(r'\s*ret\b', line) for line in here):
            return way
        ways += [way + [k] for k in onward(here, p)]
    return None


# One holder more of a value, where it is counted.
COUNTED = ('rg_clone', 'rg_value_inc', 'rg_rc_inc', 'rg_number_inc')
# Those that let go of a holder where it is counted, or of a block, or of a value by its last holder; and the write of a word.
LET_GO = {**{name: {0} for name in LETS_GO}, 'rg_st': {1}}

table = [words for words in map(str.split, open(sys.argv[1])) if len(words) > 2]
said, compared, operands = [], 0, 0


def differs(text):
    if text not in said:
        said.append(text)


for paths in machines():
    bodies = read_bodies(paths)
    frames = {name: framed(body) for name, (_, body) in bodies.items()}
    sight = Sight()
    shared = reached({name: {(0, 0): name} for name in COUNTED})
    lost = reached(unread())
    # What an entry gives back as it is, with no holder made for it.
    gives = {name: {params.index(m.group(1)) for line in body for m in [re.match(r'\s*ret i64 %([\w.$]+)$', line)] if m and m.group(1) in params} - set(shared[name])
             for name, (params, body) in bodies.items()}
    taken = handed(LET_GO)
    # The functions that never come back: no line of theirs returns.
    endless = {name for name, (_, body) in bodies.items() if not any(re.match(r'\s*ret\b', line) for line in body)}
    entries = [words for words in table if words[1] in bodies]
    compared = len(entries)
    operands = 0
    for words in entries:
        name = words[1]
        takes, stores, may, bare = ({int(words[k + 1]) for k in range(len(words) - 1) if words[k] == w} for w in ('takes', 'stores', 'shares', 'number'))
        says = takes | stores
        does = (taken[name] | gives[name]) - bare
        more = set(shared[name]) - bare - may - says
        operands += len(bodies[name][0]) - len(bare)
        if says != does:
            differs(f'{name}: the row takes {sorted(says)}, the runtime {sorted(does)}')
        if more:
            differs(f'{name}: the runtime shares {sorted(more)}, the row {sorted(may)}')
        for j in sorted(set(lost[name]) - bare - may - says):
            differs(f'{name}: operand {j} goes to {lost[name][j]}, which has no body here: nothing is known of its holders')
        for j in sorted(takes & {value[0] for at, value in sight.puts[name] if at == WORLD and value != WORLD and value[1] == 0}):
            differs(f'{name}: operand {j} is taken and kept where no value of the program shows it: the row is to store it')
        for j in sorted(says & does):
            way = left_out(bodies[name][1], bodies[name][0][j])
            if way:
                differs(f'{name}: operand {j} is taken, and nothing is done with it on the way {" ".join(k or "first" for k in way)}')
for text in said:
    print(text)
print(f'{compared} entries, {operands} operands, {len(said)} differ')
sys.exit(1 if said or not compared else 0)
