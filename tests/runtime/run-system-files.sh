#!/bin/sh
# @tests TS-VM-002
# aspect: result, neighbours
# The files of the system the runtime reads whole, users, groups, hosts and the server of names (tests/runtime/system-files.c says what is asked): the runtime of the tree
# built with the names of four files this script writes in place of those of the machine and a port of its own in place of 53, at three sizes, of which the last two are longer than
# 64 KiB and than 1 MiB. Then what the runtime tells of a program it ran, of who it becomes and of a line typed.
# Run from the repository root:  sh tests/runtime/run-system-files.sh      ends with 77 when cc is not here
set -u
ulimit -v 6000000
command -v cc > /dev/null 2>&1 || { echo "not run  system files: cc is not here"; exit 77; }
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cp -r src/main/runtime "$tmp/runtime"
named() {  # named <the file of the machine> <the one written>: its name in the source, a constant of so many bytes, is the other
  grep -q "\[[0-9]* x i8\] c\"$1\\\\00\"" "$tmp/runtime/posix/posix.ll" || { echo "FAIL  the runtime does not name $1"; exit 1; }
  sed "s|\[[0-9]* x i8\] c\"$1\\\\00\"|[$((${#2} + 1)) x i8] c\"$2\\\\00\"|" "$tmp/runtime/posix/posix.ll" > "$tmp/posix.ll" && mv "$tmp/posix.ll" "$tmp/runtime/posix/posix.ll"
}
named /etc/passwd "$tmp/users"
named /etc/hosts "$tmp/hosts"
named /etc/group "$tmp/groups"
named /etc/resolv.conf "$tmp/servers"
named /dev/tty "$tmp/no terminal"
port=$((20000 + $$ % 20000))
[ "$(grep -c "i64 %server, i64 53)" "$tmp/runtime/posix/posix.ll")" -eq 1 ] || { echo "FAIL  the port of a server of names is not in one place"; exit 1; }
sed "s|i64 %server, i64 53)|i64 %server, i64 $port)|" "$tmp/runtime/posix/posix.ll" > "$tmp/posix.ll" && mv "$tmp/posix.ll" "$tmp/runtime/posix/posix.ll"
sh "$tmp/runtime/build-linux.sh" x86_64 "$tmp/rt.o" > /dev/null || { echo "FAIL  the runtime is not built"; exit 1; }
failed=0
for lines in 20 5000 40000; do
  last=$((999 + lines))
  awk -v l="$last" 'BEGIN { for (k = 1000; k <= l; k++) printf "u%d:x:%d:%d:one user:/home/u%d:/bin/sh%s", k, k, k, k, k < l ? "\n" : "" }' > "$tmp/users"
  awk -v l="$last" 'BEGIN { for (k = 1000; k <= l; k++) printf "10.%d.%d.%d h%d%s", int(k / 65536), int(k / 256) % 256, k % 256, k, k < l ? "\n" : "" }' > "$tmp/hosts"
  awk -v l="$last" 'BEGIN { for (k = 1000; k <= l; k++) printf "g%d:x:%d:%s", k, k, k < l ? "\n" : "" }' > "$tmp/groups"
  awk -v l="$last" 'BEGIN { for (k = 1000; k <= l; k++) printf "# line %d says nothing of a server\n", k; printf "nameserver 127.0.0.1" }' > "$tmp/servers"
  cc -O2 -Wall -Werror -ffreestanding -fno-stack-protector -fPIC -mno-sse -DLAST="$last" -DPORT="$port" -c tests/runtime/system-files.c -o "$tmp/asks.o" || { echo "FAIL  system-files.c is not built"; exit 1; }
  ld -T tests/runtime/program.lds "$tmp/asks.o" "$tmp/rt.o" -o "$tmp/asks" || { echo "FAIL  not linked"; exit 1; }
  echo "files of $(wc -c < "$tmp/users"), $(wc -c < "$tmp/groups"), $(wc -c < "$tmp/hosts") and $(wc -c < "$tmp/servers") bytes:"
  timeout 60 "$tmp/asks"; said=$?
  [ "$said" -eq 0 ] || { echo "FAIL  system files of $lines lines: ended with $said"; failed=1; }
done
echo "${0##*/}" > "${RIDGUN_ENDED:-/dev/null}"
exit $failed
