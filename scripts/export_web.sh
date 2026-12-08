#!/usr/bin/env bash
# Export the web build to dist/. Requires Godot 4.7.2 and the web templates.
set -euo pipefail

GODOT_BIN="${GODOT_BIN:-godot}"
OUTPUT_DIR="${OUTPUT_DIR:-dist}"

rm -rf "$OUTPUT_DIR"
mkdir -p "$OUTPUT_DIR"

"$GODOT_BIN" --headless --path . --import
"$GODOT_BIN" --headless --path . --export-release "Web" "$OUTPUT_DIR/index.html"

# Keep Godot from scanning the exported files on the next import.
touch "$OUTPUT_DIR/.gdignore"

echo "Web build exported to $OUTPUT_DIR"
