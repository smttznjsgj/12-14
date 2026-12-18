#!/bin/zsh
set -euo pipefail
cd "${0:A:h:h}"

if (( $# > 1 )) || [[ "${1:-}" != "" && "${1:-}" != "--next" ]]; then
  print -u2 '用法：zsh tools/build.command [--next]'
  exit 2
fi

engine=${GODOT:-/Applications/Godot.app/Contents/MacOS/Godot}
project_version() {
  awk -F '"' '/^config\/version=/{print $2; exit}' "$1"
}
app_version() {
  /usr/libexec/PlistBuddy -c 'Print CFBundleShortVersionString' "$1/Contents/Info.plist"
}

game_name=$(awk -F '"' '/^config\/name=/{print $2; exit}' game/project.godot)
version=$(project_version game/project.godot)
if [[ -z "$game_name" || ! "$version" =~ '^0\.0\.(0|[1-9][0-9]*)$' ]]; then
  print -u2 '当前构建流程只接受 0.0.x 系列。'
  exit 2
fi

app="output/${game_name}-${version}.app"
legacy_app="output/${game_name}.app"
mkdir -p output pack docs .build-cache
staging=$(mktemp -d "$PWD/.build-cache/release.XXXXXX")
preserve_staging=false
trap 'if [[ "$preserve_staging" == false ]]; then find "$staging" -depth -delete; fi' EXIT

build_app() {
  local target_app=$1
  "$engine" --headless --path game --import > docs/import.log 2>&1
  if rg -n 'SCRIPT ERROR|^ERROR:' docs/import.log; then return 1; fi

  : > docs/static.log
  local script
  for script in game/src/*.gd; do
    print -r -- "$script" >> docs/static.log
    "$engine" --headless --path game --check-only --script "res://${script#game/}" >> docs/static.log 2>&1 || {
      tail -25 docs/static.log
      return 1
    }
  done
  if rg -n 'SCRIPT ERROR|^ERROR:' docs/static.log; then return 1; fi

  "$engine" --headless --path game --export-release macOS "$target_app" > docs/export-macOS.log 2>&1 || {
    tail -25 docs/export-macOS.log
    return 1
  }
  if rg -n 'SCRIPT ERROR|^ERROR:' docs/export-macOS.log; then return 1; fi
  codesign --force --deep --sign - "$target_app"
  codesign --verify --deep --strict "$target_app"
  if [[ "$(app_version "$target_app")" != "$version" ]]; then
    print -u2 "应用的版本号与工程版本 $version 不一致。"
    return 1
  fi
}

archive_version() {
  local archive="pack/$version"
  local archived_app="${game_name}-${version}.app"
  if [[ -e "$archive" ]]; then
    [[ "$(app_version "$archive/$archived_app")" == "$version" ]]
    [[ "$(project_version "$archive/project/game/project.godot")" == "$version" ]]
    codesign --verify --deep --strict "$archive/$archived_app"
    return
  fi

  mkdir -p "$staging/snapshot/project"
  rsync -a --exclude='/.git/' --exclude='/game/.godot/' --exclude='/.build-cache/' \
    --exclude='/dist/' --exclude='/output/' --exclude='/pack/' --exclude='.DS_Store' \
    ./ "$staging/snapshot/project/"
  local source_app="$app"
  if [[ ! -d "$source_app" && -d "$legacy_app" ]]; then
    source_app="$legacy_app"
  fi
  if [[ -d "$source_app" && "$(app_version "$source_app")" == "$version" ]]; then
    ditto "$source_app" "$staging/snapshot/$archived_app"
    codesign --verify --deep --strict "$staging/snapshot/$archived_app"
  else
    build_app "$staging/snapshot/$archived_app"
  fi
  mv "$staging/snapshot" "$archive"
}

if [[ "${1:-}" == "--next" ]]; then
  archive_version
  next_version="0.0.$(( ${version##*.} + 1 ))"
  sed "/^config\/version=/s/=.*/=\"$next_version\"/" game/project.godot > "$staging/project.godot"
  mv "$staging/project.godot" game/project.godot
  print -r -- "已备份到 pack/$version，本轮版本为 $next_version。"
  exit 0
fi

published_apps=(output/"$game_name"-*.app(N/))
if [[ -d "$legacy_app" ]]; then published_apps+=("$legacy_app"); fi
for published_app in "${published_apps[@]}"; do
  published_version=$(app_version "$published_app")
  if [[ "$published_version" == "$version" ]]; then continue; fi
  archived_app="pack/$published_version/$game_name-$published_version.app"
  archived_project="pack/$published_version/project/game/project.godot"
  if [[ ! -d "$archived_app" || ! -f "$archived_project" || "$(project_version "$archived_project")" != "$published_version" ]]; then
    print -u2 "请先备份 output 中的 $published_version 版。"
    exit 1
  fi
  if [[ "$(app_version "$archived_app")" != "$published_version" ]]; then
    print -u2 "pack 中的应用版本号与 $published_version 不一致。"
    exit 1
  fi
  codesign --verify --deep --strict "$archived_app"
done

build_app "$staging/$game_name.app"
mkdir "$staging/previous"
restore_published_apps() {
  local previous
  for previous in "$staging"/previous/*.app(N/); do
    if ! mv "$previous" output/; then
      preserve_staging=true
      print -u2 "原应用保存在 $staging/previous。"
      return 1
    fi
  done
}
for published_app in "${published_apps[@]}"; do
  if ! mv "$published_app" "$staging/previous/"; then
    restore_published_apps
    exit 1
  fi
done
if ! mv "$staging/$game_name.app" "$app"; then
  restore_published_apps
  exit 1
fi
print -r -- "$app ($version)"
