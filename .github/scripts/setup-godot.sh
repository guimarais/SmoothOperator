#!/usr/bin/env bash
set -euo pipefail

version=4.5.1
release="https://github.com/godotengine/godot-builds/releases/download/$version-stable"
install_dir="$RUNNER_TEMP/godot"
mkdir -p "$install_dir/bin"

fetch() {
    local filename=$1 checksum=$2
    curl -fsSL --retry 3 "$release/$filename" -o "$install_dir/$filename"
    printf '%s  %s\n' "$checksum" "$install_dir/$filename" | shasum -a 256 -c -
}

case "$(uname -s)" in
    Linux)
        editor="Godot_v$version-stable_linux.x86_64.zip"
        fetch "$editor" 02ec53d1cc7dbb9cc6355393c61b9ab43d1244751a124f10248a4802830788cd
        unzip -q "$install_dir/$editor" -d "$install_dir"
        ln -s "$install_dir/Godot_v$version-stable_linux.x86_64" "$install_dir/bin/godot"
        templates="${XDG_DATA_HOME:-$HOME/.local/share}/godot/export_templates/$version.stable"
        ;;
    Darwin)
        editor="Godot_v$version-stable_macos.universal.zip"
        fetch "$editor" 65c27959d02aaacfc131ec7ecb90179ba8045200cb02982bf2be96d117010b8a
        unzip -q "$install_dir/$editor" -d "$install_dir"
        printf '#!/bin/sh\nexec "%s" "$@"\n' "$install_dir/Godot.app/Contents/MacOS/Godot" > "$install_dir/bin/godot"
        chmod +x "$install_dir/bin/godot"
        templates="$HOME/Library/Application Support/Godot/export_templates/$version.stable"
        ;;
    *) echo "Unsupported build host" >&2; exit 1 ;;
esac

"$install_dir/bin/godot" --version
printf '%s\n' "$install_dir/bin" >> "$GITHUB_PATH"

case "${1:-test}" in
    test) exit 0 ;;
    linux) entries=(templates/linux_release.x86_64) ;;
    windows) entries=('templates/windows_release_x86_64*') ;;
    android) entries=(templates/android_debug.apk templates/android_release.apk templates/android_source.zip) ;;
    ios) entries=(templates/ios.zip) ;;
    web) entries=(templates/web_nothreads_release.zip) ;;
    *) echo "Unknown export template group" >&2; exit 1 ;;
esac

archive="Godot_v$version-stable_export_templates.tpz"
fetch "$archive" 1998af37f1387684e2c211cdb483daf492fc64dc6b12096bddcdca25b6910c86
mkdir -p "$templates"
unzip -jo "$install_dir/$archive" templates/version.txt "${entries[@]}" -d "$templates"
