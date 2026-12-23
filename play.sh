#!/usr/bin/env bash
set -euo pipefail
project_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
if [[ -n "${GODOT:-}" ]]; then
  godot="$GODOT"
elif command -v godot >/dev/null 2>&1; then
  godot="$(command -v godot)"
elif command -v godot4 >/dev/null 2>&1; then
  godot="$(command -v godot4)"
elif [[ -x "$HOME/.local/bin/godot-4.5.1" ]]; then
  godot="$HOME/.local/bin/godot-4.5.1"
else
  printf 'Godot 4.5.1 not found. Set GODOT to its executable.\n' >&2
  exit 1
fi
out="$project_dir/desktop/build/local/SmoothOperator.x86_64"
mkdir -p "$(dirname -- "$out")"
"$godot" --headless --path "$project_dir/desktop" --editor --import --quit
"$godot" --headless --path "$project_dir/desktop" --export-release Linux "$out"
exec "$out" "$@"
