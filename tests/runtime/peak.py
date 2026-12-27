# The most memory a program had resident, in KB, counted from its tables of pages (tests/runtime/growth.sh, `exact_kb`):
#   python3 -I tests/runtime/peak.py PROGRAM ARGS...
# writes two numbers to standard error: all of it, and the part that is of no file. The output of the program is dropped.
# Why not `ru_maxrss`, which `time -v` gives: a process keeps the most of what it was before `exec`, so no program is seen to use
# less than the one that started it, 1 500 KB and more (FINDINGS E985). Resident memory falls only where a program gives some back,
# so it is read (smaps_rollup) before each such call and before the end. Addresses are not randomised and huge pages are off, so
# the same program gives the same number.
# For a program of one thread on Linux x86-64: it runs on one processor, where a program starts no worker.
import ctypes
import os
import platform
import signal
import sys

PTRACE_TRACEME, PTRACE_GETREGS, PTRACE_SYSCALL, PTRACE_SETOPTIONS = 0, 12, 24, 0x4200
SYSGOOD, TRACECLONE, EXITKILL = 0x1, 0x8, 0x100000
PR_SET_THP_DISABLE, ADDR_NO_RANDOMIZE = 41, 0x0040000
# mmap (over what was there), munmap, brk, mremap, madvise, exit, exit_group
GIVES_BACK = {9, 11, 12, 25, 28, 60, 231}
SYSCALL_NUMBER = 15

libc = ctypes.CDLL(None, use_errno=True)
libc.ptrace.argtypes = [ctypes.c_long, ctypes.c_long, ctypes.c_void_p, ctypes.c_void_p]
libc.ptrace.restype = ctypes.c_long


def no_measure(why):
    sys.exit("no-measure: " + why)


def ptrace(what, pid, data):
    if libc.ptrace(what, pid, None, data) < 0:
        no_measure("ptrace %d, errno %d" % (what, ctypes.get_errno()))


def start(argv):
    pid = os.fork()
    if pid:
        return pid
    try:
        os.sched_setaffinity(0, {min(os.sched_getaffinity(0))})
        nothing = os.open("/dev/null", os.O_WRONLY)
        os.dup2(nothing, 1)
        os.dup2(nothing, 2)
        if libc.prctl(PR_SET_THP_DISABLE, 1, 0, 0, 0) == 0 and libc.personality(ADDR_NO_RANDOMIZE) != -1:
            ptrace(PTRACE_TRACEME, 0, None)
            os.execv(argv[0], argv)
    finally:
        os._exit(127)


def resident(pid):
    with open("/proc/%d/smaps_rollup" % pid) as f:
        rows = dict(line.split(":", 1) for line in f if line.startswith(("Rss:", "Anonymous:")))
    return int(rows["Rss"].split()[0]), int(rows["Anonymous"].split()[0])


def peak(argv):
    with open(argv[0], "rb") as f:
        f.read()  # every page of the file is in memory before the run
    pid = start(argv)
    if not os.WIFSTOPPED(os.waitpid(pid, 0)[1]):
        no_measure("the program did not start")
    ptrace(PTRACE_SETOPTIONS, pid, SYSGOOD | TRACECLONE | EXITKILL)
    words = (ctypes.c_ulonglong * 32)()
    most, handed = (0, 0), 0
    while True:
        ptrace(PTRACE_SYSCALL, pid, handed)
        status = os.waitpid(pid, 0)[1]
        handed = 0
        if os.WIFEXITED(status) and os.WEXITSTATUS(status) == 0 and most[0]:
            return most
        if not os.WIFSTOPPED(status):
            no_measure("the program ended with status %d" % status)
        if status >> 16:
            no_measure("the program started a thread")
        if os.WSTOPSIG(status) == signal.SIGTRAP | 0x80:
            ptrace(PTRACE_GETREGS, pid, ctypes.addressof(words))
            if words[SYSCALL_NUMBER] in GIVES_BACK:
                most = tuple(map(max, most, resident(pid)))
        else:
            handed = os.WSTOPSIG(status)


if platform.machine() != "x86_64":
    no_measure("the numbers of the calls are those of x86-64")
print(*peak(sys.argv[1:]), file=sys.stderr)
