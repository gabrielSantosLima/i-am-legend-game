#!/usr/bin/env bash
# Local and CI checks for the Godot project.
# Requires: godot 4.7.2 on PATH or GODOT_BIN set, Python with gdtoolkit.
set -euo pipefail

GODOT_BIN="${GODOT_BIN:-godot}"

echo "== gdformat =="
gdformat --check core features tests tools

echo "== gdlint =="
gdlint core features tests tools

echo "== import project =="
"$GODOT_BIN" --headless --path . --import

echo "== unit tests =="
"$GODOT_BIN" --headless --path . res://tests/test_runner.tscn

echo "All checks passed."
