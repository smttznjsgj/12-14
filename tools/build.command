#!/bin/zsh
set -euo pipefail
cd "${0:A:h:h}"
engine=${GODOT:-/Applications/Godot.app/Contents/MacOS/Godot}
platform=${1:-all}
case "$platform" in
  all|macOS|Windows) ;;
  *) print -u2 '用法: tools/build.command [all|macOS|Windows]'; exit 2 ;;
esac
game_name=$(awk -F '"' '/^config\/name=/{print $2; exit}' game/project.godot)
game_version=$(awk -F '"' '/^config\/version=/{print $2; exit}' game/project.godot)
release="${game_name}-${game_version}"
windows_dir="${release}-Windows-x64"
mac_app="${release}.app"
mac_zip="${release}-macOS.zip"
windows_zip="${windows_dir}.zip"
mkdir -p dist docs
"$engine" --headless --path game --import >docs/import.log 2>&1
if grep -E 'SCRIPT ERROR|^ERROR:' docs/import.log; then exit 1; fi

: >docs/static.log
for script in game/src/*.gd; do
  print -r -- "$script" | tee -a docs/static.log
  "$engine" --headless --path game --check-only --script "res://${script#game/}" >>docs/static.log 2>&1 || { tail -15 docs/static.log; exit 1; }
done
if grep -E 'SCRIPT ERROR|^ERROR:' docs/static.log; then exit 1; fi

staging=$(mktemp -d "$PWD/dist/.build.XXXXXX")
trap 'rm -rf -- "$staging"' EXIT

export_game() {
  local preset=$1 destination=$2
  local logfile="docs/export-$preset.log"
  "$engine" --headless --path game --export-release "$preset" "$destination" >"$logfile" 2>&1 || { tail -22 "$logfile"; exit 1; }
  if grep -E 'SCRIPT ERROR|^ERROR:' "$logfile"; then exit 1; fi
}

archives=()
if [[ "$platform" != Windows ]]; then
  export_game macOS "$staging/$mac_app"
  codesign --force --deep --sign - "$staging/$mac_app"
  codesign --verify --deep --strict --verbose=2 "$staging/$mac_app"
  ditto -c -k --keepParent "$staging/$mac_app" "$staging/$mac_zip"
  archives+=("dist/$mac_zip")
fi
if [[ "$platform" != macOS ]]; then
  mkdir -p "$staging/$windows_dir"
  export_game Windows "$staging/$windows_dir/$release.exe"
  test -s "$staging/$windows_dir/$release.exe"
  test -s "$staging/$windows_dir/$release.pck"
  ditto -c -k --norsrc --keepParent "$staging/$windows_dir" "$staging/$windows_zip"
  archives+=("dist/$windows_zip")
fi

if [[ "$platform" != Windows ]]; then
  if [[ -d "dist/$mac_app" ]]; then mv "dist/$mac_app" "$staging/previous.app"; fi
  mv "$staging/$mac_app" dist/
  mv "$staging/$mac_zip" dist/
fi
if [[ "$platform" != macOS ]]; then
  if [[ -d "dist/$windows_dir" ]]; then mv "dist/$windows_dir" "$staging/previous-windows"; fi
  mv "$staging/$windows_dir" dist/
  mv "$staging/$windows_zip" dist/
fi
shasum -a 256 "${archives[@]}" > docs/release.sha256
print -l -- "${archives[@]}"
