"""The rows of FINDINGS that are open, and what lets each one wait: a version goes out with none that nothing lets.

Usage: python3 -I tests/open-rows.py FINDINGS LEFT REPOSITORY

LEFT holds a line a row, in one of two forms:
    E1040 design COMMIT: why      the commit is of docs/compiler/design, and names the row
    E844 owner DATE: why          the owner said on that day that a version may go out with the row open; LEFT quotes the words as
                                  they were typed, in a line of its own: # owner DATE: "..."
A row let by stays open. One opened after the words were said is not covered by them, so it is not to be written in LEFT with their date.
Exit 0 when each open row has a line that holds and each line has an open row, else 1.
"""

import re
import subprocess
import sys

OPEN = re.compile(r"(\*\*)?(open|partly|written|waits|half|seen|to be|not (?:closed|built))\b", re.I)
CLOSED = re.compile(r"\bclosed (on|in) (20\d\d|1\.1\.6)", re.I)
RAN = re.compile(r"\b(holds?|held|shown|measured) (on|in|by|since|from) ", re.I)
DUE = re.compile(r"\bto be (run|measured|read|counted)\b|\bnot measured\b", re.I)


def is_open(state):
    """Whether the state of a row leaves it open. Code that is in and was not run is open too: what counts is whether a run is said after the last word that asks for one."""
    if CLOSED.search(state[-420:]):
        return False
    ran = [met.end() for met in RAN.finditer(state)]
    due = [met.end() for met in DUE.finditer(state)]
    if re.match(r"(\*\*)?written", state, re.I) and not ran:
        return True
    if re.match(r"(\*\*)?(written|repaired)\b", state, re.I):
        return bool(due) and (not ran or ran[-1] < due[-1])
    return bool(OPEN.match(state))


def rows(path):
    """The state of each row of FINDINGS, by its number: its last column."""
    states = {}
    with open(path, encoding="utf-8") as findings:
        for line in findings:
            met = re.match(r"\| ((?:E|A|S)?\d+) \|", line)
            if met:
                states[met[1]] = re.split(r" (?<!\\)\| ", line.rstrip().rstrip("|").rstrip())[-1].lstrip("| *").strip()
    return states


def git(repository, *asked):
    """What git says, and nothing when it refuses."""
    said = subprocess.run(["git", "-C", repository, *asked], capture_output=True, text=True, check=False)
    return "" if said.returncode else said.stdout


def refused(row, how, what, text, repository):
    """Why a line of LEFT does not let its row by; nothing when it does."""
    if how == "owner":
        quoted = re.search(r"^# owner " + re.escape(what) + r': ".+"', text, re.M)
        return None if quoted else f"no words of the owner of {what} are quoted"
    changed = git(repository, "show", what, "--", "docs/compiler/design")
    if not changed:
        return f"{what} is no commit of the design"
    named = re.search(rf"\b{row}\b", changed + git(repository, "log", "-1", "--format=%B", what))
    return None if named else f"{what} does not name the row"


def main():
    """Say each open row that nothing lets by, and each line that lets nothing by."""
    findings, left, repository = sys.argv[1:]
    states = rows(findings)
    still = {row: state for row, state in states.items() if is_open(state)}
    with open(left, encoding="utf-8") as source:
        text = source.read()
    let = set()
    faults = []
    for line in text.split("\n"):
        if not line.strip() or line.startswith("#"):
            continue
        met = re.match(r"(\w+) (design|owner) (\S+): (.+)$", line)
        if not met:
            faults.append(f"a line that lets no row by: {line}")
            continue
        row, how, what, _ = met.groups()
        why = f"{row} is not open" if row not in still else refused(row, how, what, text, repository)
        if why:
            faults.append(f"{line}: {why}")
        else:
            let.add(row)
    faults += [f"{row} is open and nothing lets it wait: {state}" for row, state in still.items() if row not in let]
    for fault in faults:
        print("REFUSED ", fault)
    print(f"{len(states)} rows, {len(still)} open, {len(let)} let by")
    sys.exit(1 if faults or not states else 0)


if __name__ == "__main__":
    main()
