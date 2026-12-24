# aspect: speed
# The instructions a program runs in user mode, as the processor counts them, with every thread
# the program starts and none of the programs it starts (ASSUMPTIONS A36: a check counts the
# compiler alone, not opt, llc and ld). Run as:  python3 -I counted.py OUT PROGRAM ARGS...
# It starts PROGRAM, writes the count to OUT when the program ends, and ends with the program's
# status (128 + n for a program ended by signal n). When the kernel gives no counter
# (kernel.perf_event_paranoid above 2, or no such event), OUT is left empty, the program is not
# run, and the status is 125: tests/runtime/growth.sh says "no-counter".
# Why this and not `perf stat`: perf stat counts a run with the programs it starts, or with
# `--no-inherit` the first thread alone; the counter of the kernel with `inherit` and
# `inherit_thread` (Linux 5.13 and later) follows the threads only. The fields and bits are those
# of `struct perf_event_attr` in linux/perf_event.h.
# The program runs on one processor, the one it starts on, with all its threads: a thread that waits
# for another, or finds no work, runs instructions while it looks, as many as the clock gives it, so
# on several processors one run was not the count of the next (7 083 to 7 099 million for one dump of
# the compiler, and 7 119.8 to 7 120.7 on one; FINDINGS E797). The work counted is all of it.
import ctypes, os, struct, sys

PERF_TYPE_HARDWARE = 0
PERF_COUNT_HW_INSTRUCTIONS = 1
PERF_ATTR_SIZE_VER5 = 112
PERF_FLAG_FD_CLOEXEC = 8
SYS_PERF_EVENT_OPEN = 298  # x86-64

# The bits of the word of flags, in the order the header declares them.
DISABLED = 1 << 0
INHERIT = 1 << 1
EXCLUDE_KERNEL = 1 << 5
EXCLUDE_HV = 1 << 6
ENABLE_ON_EXEC = 1 << 12
INHERIT_THREAD = 1 << 35


def attr_bytes():
    flags = DISABLED | INHERIT | EXCLUDE_KERNEL | EXCLUDE_HV | ENABLE_ON_EXEC | INHERIT_THREAD
    head = struct.pack('=IIQQQQQ', PERF_TYPE_HARDWARE, PERF_ATTR_SIZE_VER5,
                       PERF_COUNT_HW_INSTRUCTIONS, 0, 0, 0, flags)
    return head + bytes(PERF_ATTR_SIZE_VER5 - len(head))


def main():
    out, argv = sys.argv[1], sys.argv[2:]
    libc = ctypes.CDLL(None, use_errno=True)
    libc.syscall.restype = ctypes.c_long
    go_r, go_w = os.pipe()
    pid = os.fork()
    if pid == 0:
        os.close(go_w)
        if os.read(go_r, 1) != b'1':
            os._exit(125)
        os.close(go_r)
        os.sched_setaffinity(0, {libc.sched_getcpu()})
        try:
            os.execvp(argv[0], argv)
        finally:
            os._exit(127)
    os.close(go_r)
    attr = ctypes.create_string_buffer(attr_bytes(), PERF_ATTR_SIZE_VER5)
    fd = libc.syscall(SYS_PERF_EVENT_OPEN, attr, pid, -1, -1, PERF_FLAG_FD_CLOEXEC)
    open(out, 'w').close()
    os.write(go_w, b'1' if fd >= 0 else b'0')
    os.close(go_w)
    _, st = os.waitpid(pid, 0)
    if fd < 0:
        return 125
    count = struct.unpack('=Q', os.read(fd, 8))[0]
    os.close(fd)
    with open(out, 'w') as f:
        f.write('%d\n' % count)
    return os.WEXITSTATUS(st) if os.WIFEXITED(st) else 128 + os.WTERMSIG(st)


sys.exit(main())
