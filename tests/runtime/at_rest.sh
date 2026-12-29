# tests/runtime/at_rest.sh: read by run-ranges.sh and run-threads.sh.
# counts_seen <agents.ll of a copy of the runtime>: its words of threads seen from outside, for at_rest.c; 1 when one of them stands otherwise than here
counts_seen() {
  awk '/^@rg_(pool|jobs_active|turns_count) = internal global i64 0$/ || /^@rg_parked = internal global \[4 x i64\] zeroinitializer$/ { sub(/internal /, ""); seen++ }
    { print }
    END { exit seen != 4 }' "$1" > "$1.seen" && mv "$1.seen" "$1"
}
# the words that say what the threads of a program are at, for within.py: those of at_rest.c
counts=rg_threads,rg_live,rg_pool,rg_jobs_active,rg_turns_count
# at_rest_made <the object>
at_rest_made() { cc -O2 -Wall -Werror -ffreestanding -fno-stack-protector -fPIC -mno-sse -c tests/runtime/at_rest.c -o "$1"; }
