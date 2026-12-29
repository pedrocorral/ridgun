# objects-kept.sh: read by a group that links a program with a runtime or a piece of its own (`. tests/runtime/objects-kept.sh`).
# objects_kept PROGRAM FOLDER: the program built for x86_64-linux by $ridgunc, and the object `llc` made of each of its parts kept in FOLDER, the
# very ones the compiler links. An `llc` put first on PATH runs the one of the system and copies what it wrote; it ends as that one ended.
objects_kept() {
  mkdir -p "$2/tools" || return 1
  cat > "$2/tools/llc" <<END
#!/bin/sh
"$(command -v llc)" "\$@" || exit \$?
while [ \$# -gt 1 ]; do [ "\$1" = -o ] && { cp "\$2" "$2/"; exit; }; shift; done
exit 1
END
  chmod +x "$2/tools/llc" || return 1
  PATH="$2/tools:$PATH" RIDGUN_NO_CACHE=1 timeout 300 "$ridgunc" build "$1" -o "$2/built" --quiet --target x86_64-linux || return 1
  ls "$2"/*.o > /dev/null
}
