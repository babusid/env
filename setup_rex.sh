#!/usr/bin/env bash
set -euo pipefail

destination=/Applications/Rex.app
if [[ -d "$destination" || -d "$HOME/Applications/Rex.app" ]]; then
  exit 0
fi

download_url=https://blob.superlogical.com/download/rex-app/stable/latest.dmg
work_dir="$(mktemp -d)"
mount_dir="$work_dir/mount"
mounted=false

cleanup() {
  if "$mounted"; then
    hdiutil detach "$mount_dir" -quiet
  fi
  rm -rf "$work_dir"
}
trap cleanup EXIT

echo "Installing Rex for macOS..."
curl --fail --silent --show-error --location "$download_url" --output "$work_dir/Rex.dmg"
mkdir "$mount_dir"
hdiutil attach "$work_dir/Rex.dmg" -mountpoint "$mount_dir" -readonly -nobrowse -quiet
mounted=true

codesign --verify --deep --strict \
  -R='anchor apple generic and identifier "com.superlogical.rex" and certificate leaf[subject.OU] = "AG92C3PT77"' \
  "$mount_dir/Rex.app"
ditto "$mount_dir/Rex.app" "$destination"
