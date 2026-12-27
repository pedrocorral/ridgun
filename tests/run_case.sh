#!/usr/bin/env bash
# tests/run_case.sh: runs one built acceptance case for tests/run.ridgun and measures it.
# Usage: run_case.sh WORK_DIR TIMEOUT_S OUT_FILE TIME_FILE RSS_FILE EXE
#   OUT_FILE   standard output and standard error of EXE
#   TIME_FILE  "USER_MS SYS_MS": CPU that EXE used (all its threads)
#              (the lines `measure: ` of a timed case go to the log of measures, tests/measures.sh)
#   RSS_FILE   "PEAK_KB": the most memory EXE had resident, as the kernel gives it when EXE has ended (`busybox time`, from wait4).
#              It is the greater of two, that of EXE and that of the small program that starts it, some 1 700 KB: so a bound above
#              that is on EXE, and none under it can be asked here (tests/runtime/peak.py counts a smaller one).
#              Why not VmHWM of /proc/<pid>/status, read while EXE runs: what grows after the last look goes unseen (FINDINGS E986)
# Exits with the exit status of EXE, or 124 when EXE ran past TIMEOUT_S (as timeout(1)).
# EXE is asked, when it comes to its end, that no block is left alive (RIDGUN_LIVE, core/call.ll): one left is a text and
# status 1.
# EXE runs with at most 4 GB of address space. No forks while EXE runs: it is looked at every 2 ms, for its end and its time.
set -u
export LC_ALL=C
work=$1 timeout_s=$2 out_f=$3 time_f=$4 rss_f=$5 exe=$6
tools=$(cd "$(dirname "$0")" && pwd)
cd "$work" || exit 1
ulimit -v 4000000

exec {sleep_fd}<> <(:)  # a pipe that never delivers data: `read -t` on it sleeps without a fork
running=1

# Clears `running` when process $1 has exited (zombie or reaped).
# The file is read whole (mapfile) and split without `read`: under load what a `read` loop left in Bash's buffer
# came out of the next `read` of the times file, which stopped the script with status 1.
look() {
  local line state=""
  local -a st_lines=() f=()
  { mapfile -t st_lines < "/proc/$1/status"; } 2>/dev/null
  for line in "${st_lines[@]}"; do
    case $line in State:*) f=($line); state=${f[1]:-}; break ;; esac
  done
  [[ $state == Z || -z $state ]] && running=0
}

# Sends signal $1 to EXE, the one process the launcher has started, or to the launcher before it has started it.
send() {
  local -a started=()
  { read -r -a started < "/proc/$pid/task/$pid/children"; } 2>/dev/null
  kill "-$1" "${started[0]:-$pid}" 2>/dev/null
}

# Sets `ms` from a `times` field such as 1m2.345s.
to_ms() {
  local t=$1 min sec
  min=${t%%m*}; sec=${t#*m}; sec=${sec%s}
  ms=$(( (10#$min * 60 + 10#${sec%.*}) * 1000 + 10#${sec#*.} ))
}

# Sets `user_ms` and `sys_ms` from the children line of a `times` snapshot file.
children_cpu() {
  local -a tl=() f=()
  mapfile -t tl < "$1"
  f=(${tl[1]:-0m0.000s 0m0.000s})
  to_ms "${f[0]}"; user_ms=$ms
  to_ms "${f[1]}"; sys_ms=$ms
}

times > "$work/.times0"
RIDGUN_LIVE=1 busybox time -f %M -o "$work/.peak" "$exe" > "$out_f" 2>&1 &
pid=$!
now_us=${EPOCHREALTIME/./}
deadline_us=$(( now_us + timeout_s * 1000000 ))
timed_out=0
while (( running )); do
  look "$pid"
  (( running )) || break
  now_us=${EPOCHREALTIME/./}
  if (( now_us >= deadline_us )); then
    if (( timed_out )); then
      send KILL
    else
      send TERM
      timed_out=1
      deadline_us=$(( now_us + 2000000 ))
    fi
  fi
  read -t 0.002 -u "$sleep_fd" _
done
wait "$pid"
code=$?
# The last line is the peak; one before it says how EXE ended when not well: by signal N, which the launcher gives as N and a shell as 128 + N
mapfile -t said < "$work/.peak"
[[ ${said[0]:-} == "Command terminated by signal "* ]] && code=$(( 128 + code ))
peak_kb=${said[-1]:-}
[[ $peak_kb =~ ^[0-9]+$ ]] || { echo "run_case.sh: no peak of $exe was read: ${said[*]:-}" >&2; exit 125; }
times > "$work/.times1"

sh "$tools/measures.sh" "$out_f" "${RIDGUN_CASE:-${work##*/}}"

children_cpu "$work/.times0"; u0=$user_ms; s0=$sys_ms
children_cpu "$work/.times1"
printf '%d %d\n' $(( user_ms - u0 )) $(( sys_ms - s0 )) > "$time_f"
printf '%d\n' "$peak_kb" > "$rss_f"
(( timed_out )) && exit 124
exit "$code"
