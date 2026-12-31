#!/usr/bin/env bash
# tools/editors/gedit/install.sh
# Installs Ridgun syntax highlighting (ridgun.lang) for gedit and GNOME Text Editor,
# and installs the canonical formatter tool (ridgun-format) for gedit External Tools.
#   install.sh                      the language file as it is
#   install.sh --names DIR...       with the names of two words or more of the .ridgun files of
#                                   the folders, so that their uses are coloured too (needs gjs)
# @implements FR-TOOL-001
# @implements FR-TOOL-004

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LANG_FILE="$SCRIPT_DIR/ridgun.lang"

if [ $# -gt 0 ]; then
  if [ "$1" != "--names" ] || [ $# -lt 2 ]; then
    echo "usage: install.sh [--names DIR...]" >&2
    exit 2
  fi
  shift
  TMP_DIR="$(mktemp -d)"
  trap 'rm -rf "$TMP_DIR"' EXIT
  gjs "$SCRIPT_DIR/ridgun-names.js" "$LANG_FILE" "$TMP_DIR/ridgun.lang" "$@"
  LANG_FILE="$TMP_DIR/ridgun.lang"
fi

for ver in libgedit-gtksourceview-300 gtksourceview-3.0 gtksourceview-4 gtksourceview-5; do
  dest_dir="$HOME/.local/share/$ver/language-specs"
  mkdir -p "$dest_dir"
  cp "$LANG_FILE" "$dest_dir/ridgun.lang"
  echo "[installed] $dest_dir/ridgun.lang"
done

GEDIT_TOOLS_DIR="$HOME/.config/gedit/tools"
mkdir -p "$GEDIT_TOOLS_DIR"
cp "$SCRIPT_DIR/ridgun-format" "$GEDIT_TOOLS_DIR/ridgun-format"
chmod +x "$GEDIT_TOOLS_DIR/ridgun-format"
echo "[installed] $GEDIT_TOOLS_DIR/ridgun-format"
