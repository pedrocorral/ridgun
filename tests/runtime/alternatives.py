"""Alternatives side by side that give one answer and are not joined by `or` (docs/compiler/design/01-rules.md, the rules of a match).

Usage: python3 -I tests/runtime/alternatives.py FILE...

Read are alternatives of one line whose patterns are constructors, tuples or lists that bind nothing, in parentheses or not; a guard, a name bound, a text or lines of its own
under it leave one apart. Two that would pass 160 characters as one line may stand on two. Each place is a line with its file and its
line; the exit is then 1.
"""

import re
import sys

ALTERNATIVE = re.compile(r'^(\s*)\| ([A-Z(\[].*?) => (\S.*)$')
NAME = re.compile(r'(?<![A-Za-z])(?!or\b)[a-z]\w*')
WIDTH = 160


def alternative(line):
    """The indent, the patterns and the answer of an alternative that binds nothing; none for any other line."""
    met = ALTERNATIVE.match(line)
    if not met:
        return None
    indent, patterns, answer = met.groups()
    apart = '--' in answer or answer.endswith(('->', '=')) or '"' in patterns or NAME.search(patterns)
    return None if apart else (indent, patterns, answer)


def under(line, indent):
    """Whether a line stands under an alternative of that indent."""
    return bool(line.strip()) and len(line) - len(line.lstrip()) > len(indent)


def repeated(lines):
    """The places, from 1, of the alternatives that could be on the line of the one above."""
    for at in range(1, len(lines)):
        above, here = alternative(lines[at - 1]), alternative(lines[at])
        if not above or not here or above[0] != here[0] or above[2] != here[2]:
            continue
        if at + 1 < len(lines) and under(lines[at + 1], here[0]):
            continue
        first = here[1].split(' or ')[0]
        if len(f'{above[0]}| {above[1]} or {first} => {above[2]}') <= WIDTH:
            yield at + 1


def main():
    """Read the files and say each alternative that repeats the answer above it."""
    places = 0
    for path in sys.argv[1:]:
        with open(path, encoding="utf-8") as source:
            for line in repeated(source.read().split("\n")):
                places += 1
                print(f"{path}:{line} gives the answer of the alternative above it")
    if not places:
        print(f"{len(sys.argv) - 1} files")
    sys.exit(1 if places else 0)


main()
