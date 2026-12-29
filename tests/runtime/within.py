"""Runs a command, its output and its status as they are, within SECONDS; past them it says what each thread of the program was at, and what the words of
the runtime named with --words held, ends it, and gives 124.

Usage: python3 -I tests/runtime/within.py SECONDS [--words NAME,NAME...] COMMAND...

A time that ran out does not say why. Of each thread it says whether it ran, stood ready or slept, the time it had a processor and the time it stood ready
without one: threads that all sleep, with little time of either, wait for a wake that was lost; one that ran all the while goes round; and much time ready
without a processor is the load of the machine, not of the program.
"""
import os
import struct
import subprocess
import sys

STATES = {"R": "runs or stands ready", "S": "sleeps", "D": "waits for the system"}


def read(path):
    """The text of a file of /proc; none when the thread has ended meanwhile."""
    try:
        with open(path, encoding="utf-8", errors="replace") as file:
            return file.read()
    except OSError:
        return ""


def said(pid):
    """A line for each thread of the program."""
    lines = []
    for thread in sorted(os.listdir(f"/proc/{pid}/task"), key=int):
        at = f"/proc/{pid}/task/{thread}/"
        state, times = read(at + "stat").rpartition(")")[2].split(), read(at + "schedstat").split()
        if state and len(times) == 3:
            ran, stood = int(times[0]) // 10**6, int(times[1]) // 10**6
            lines.append(f"  thread {thread} {STATES.get(state[0], state[0])}: {ran} ms with a processor, {stood} ms ready without one, on {times[2]} turns")
    return lines


def words(pid, names):
    """A line for each word of 64 bits of the program that has one of the names, in two halves and whole: a count of the runtime may lie in either."""
    listed = subprocess.run(["nm", f"/proc/{pid}/exe"], capture_output=True, text=True, check=False).stdout.splitlines()
    at = {row[2]: int(row[0], 16) for row in map(str.split, listed) if len(row) == 3 and row[2] in names}
    lines = [f"  {name}: the program names no such word" for name in names if name not in at]
    with open(f"/proc/{pid}/mem", "rb") as memory:
        for name, address in at.items():
            memory.seek(address)
            value = struct.unpack("<q", memory.read(8))[0]
            lines.append(f"  {name}: {value}, high half {value >> 32}, low half {value & 0xffffffff}")
    return lines


def main():
    """The status of the command, or 124."""
    seconds, command, names = float(sys.argv[1]), sys.argv[2:], []
    if command[0] == "--words":
        names, command = command[1].split(","), command[2:]
    program = subprocess.Popen(command)
    try:
        return program.wait(seconds)
    except subprocess.TimeoutExpired:
        print(f"it had not ended after {sys.argv[1]} s; the load of the machine: {read('/proc/loadavg').strip()}")
        print("\n".join(said(program.pid) + (words(program.pid, names) if names else [])), flush=True)
        program.kill()
        program.wait()
        return 124


if __name__ == "__main__":
    status = main()
    sys.exit(128 - status if status < 0 else status)
