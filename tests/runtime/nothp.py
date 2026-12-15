# Runs a program with transparent huge pages turned off for it and for what it starts
# (PR_SET_THP_DISABLE, kept across fork and exec): the peak of a run is then the pages the
# program touches, not pages the kernel merged later (tests/runtime/growth.sh, `peak_kb`).
#   python3 -I tests/runtime/nothp.py PROGRAM ARGS...
import ctypes
import os
import sys

PR_SET_THP_DISABLE = 41
if ctypes.CDLL(None, use_errno=True).prctl(PR_SET_THP_DISABLE, 1, 0, 0, 0) != 0:
    sys.exit("nothp: prctl PR_SET_THP_DISABLE failed, errno " + str(ctypes.get_errno()))
os.execvp(sys.argv[1], sys.argv[1:])
