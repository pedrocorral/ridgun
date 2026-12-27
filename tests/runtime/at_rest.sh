# tests/runtime/at_rest.sh: read by run-ranges.sh and run-threads.sh.
# counts_seen <agents.ll of a copy of the runtime>: its counts of threads seen from outside, for at_rest.c; 1 when one of them stands otherwise than here
counts_seen() {
  awk '/^@rg_(idle|looking|processors_free|jobs_active) = internal global i64 0$/ { sub(/internal /, ""); seen++ }
    { print }
    END { exit seen != 4 }' "$1" > "$1.seen" && mv "$1.seen" "$1"
}
# at_rest_made <the object>
at_rest_made() { cc -O2 -Wall -Werror -ffreestanding -fno-stack-protector -fPIC -mno-sse -c tests/runtime/at_rest.c -o "$1"; }
