"""Functions that are one function written twice: the same types, and the same lines once each name that is their own (the function,
its parameters, its locals) is a number.

Usage: python3 -I tests/runtime/twins.py FILE...

Read are functions of two lines or more; one of a line is a name for what it calls. A group of twins is a line, each with its file and
line; the exit is then 1.
"""

import collections
import re
import sys

WORD = re.compile(r'\b[a-z][a-z0-9]*\b')


def functions(path):
    """Each function of a file: its line, its name, its types and its lines, comments left out."""
    with open(path, encoding="utf-8") as source:
        lines = source.read().split("\n")
    starts = [i for i, line in enumerate(lines) if line.startswith("fn :: ")]
    ends = [i for i, line in enumerate(lines) if re.match(r"\S", line) and not line.startswith("--")] + [len(lines)]
    for at in starts:
        end = min(e for e in ends if e > at)
        signature = lines[at][len("fn :: "):]
        name = re.match(r"[a-z0-9 ]*", signature)[0].strip()
        body = [line.strip() for line in lines[at + 1:end] if line.strip() and not line.lstrip().startswith("--")]
        yield at + 1, name, signature[len(name):].strip(), body


def numbered(name, body):
    """The lines with the function and what it binds itself as numbers, in the order they stand."""
    text = "\n".join(re.sub(r"(?<![a-z0-9] )\b" + re.escape(name) + r"\b", "@", line) for line in body)
    own = set()
    for line in text.split("\n"):
        if line.startswith("@"):
            own |= set(WORD.findall(line.split(" = ")[0]))
    for bound in re.findall(r"(?m)^((?:[a-z][a-z0-9]*, )*[a-z][a-z0-9]*) = ", text) + re.findall(r"\(([^()=]*(?:\([^()]*\))?[^()=]*) =>", text):
        own |= set(WORD.findall(bound))
    for pattern in re.findall(r"(?m)^\| (.*?) => ", text):
        own |= {word for part in re.findall(r"\(([^()]*)\)|([A-Z]\w*(?: [a-z_]\w*)+)", pattern) for word in WORD.findall(" ".join(part))}
    order = {}
    return WORD.sub(lambda met: f"v{order.setdefault(met[0], len(order))}" if met[0] in own else met[0], text)


def main():
    """Read the files and say the groups of twins."""
    met = collections.defaultdict(list)
    count = 0
    for path in sys.argv[1:]:
        for line, name, types, body in functions(path):
            if name and len(body) > 1:
                count += 1
                met[types, numbered(name, body)].append(f"{path}:{line} `{name}`")
    twins = [places for places in met.values() if len(places) > 1]
    for places in twins:
        print("one function written twice:", ", ".join(places))
    if not twins:
        print(f"{count} functions, no two the same")
    sys.exit(1 if twins else 0)


if __name__ == "__main__":
    main()
