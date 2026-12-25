# takes.py TABLE RUNTIME: what the runtime does with the holder of each operand of an entry against what the row of the
# entry says (` takes J` in `ridgunc dump --stage entries`, back/runtime/entries.ridgun). Read from the bodies: an entry
# takes an operand when a path lets go of it, writes it into a block as it is, or hands it to a function that does; an
# entry that keeps a value it leaves to who calls gives it a holder of its own first (`rg_clone`), and so writes another
# word. What a function writes into memory of its own frame (`alloca`) ends with it, so it is held by nobody there.
# A number of the machine has no holder (` number J`) and is not compared. Prints one line for each entry where the two differ, then how many entries and operands were compared.
import sys, re, glob

bodies = {}
for path in sorted(glob.glob(sys.argv[2] + '/core/*.ll')):
    lines = open(path).read().split('\n')
    for i, line in enumerate(lines):
        head = re.match(r'define .*?@([\w.$]+)\((.*)\)', line)
        if head:
            end = lines.index('}', i)
            bodies[head.group(1)] = (re.findall(r'%(\w+)', head.group(2)), lines[i + 1:end])

# Those that let go of a holder where it is counted, or of a block, and the write of a word.
taken = {'rg_drop': {0}, 'rg_free': {0}, 'rg_block_release': {0}, 'rg_parts_let_go': {0}, 'rg_st': {1}}


# The names of a body that are addresses in the frame of the function: an `alloca`, and what is counted from one.
def framed(body):
    own = set()
    for line in body:
        made = re.match(r'\s*%([\w.$]+) = (alloca\b|(?:ptrtoint|add|getelementptr)\b.*?%([\w.$]+))', line)
        if made and (made.group(2) == 'alloca' or made.group(3) in own):
            own.add(made.group(1))
    return own


def names(args):
    return [a.strip().split()[-1].lstrip('%') if a.strip() else '' for a in args.split(',')]


grew = True
while grew:
    grew = False
    for name, (params, body) in bodies.items():
        have = taken.setdefault(name, set())
        own = framed(body)
        for line in body:
            for callee, args in re.findall(r'@([\w.$]+)\(([^()]*)\)', line):
                given = names(args)
                if callee == 'rg_st' and given[0] in own:
                    continue
                for k in taken.get(callee, ()):
                    if k < len(given) and given[k] in params and '%' + given[k] in args:
                        j = params.index(given[k])
                        if j not in have:
                            have.add(j)
                            grew = True

compared = operands = wrong = 0
for line in open(sys.argv[1]):
    words = line.split()
    if len(words) < 3 or words[1] not in bodies:
        continue
    says, bare = ({int(words[k + 1]) for k in range(len(words) - 1) if words[k] == w} for w in ('takes', 'number'))
    does = taken[words[1]] - bare
    compared += 1
    operands += len(bodies[words[1]][0]) - len(bare)
    if says != does:
        wrong += 1
        print(f'{words[1]}: the row takes {sorted(says)}, the runtime {sorted(does)}')
print(f'{compared} entries, {operands} operands, {wrong} differ')
sys.exit(1 if wrong or not compared else 0)
