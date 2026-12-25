#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
[[ $(uname -m) == arm64 ]] || { echo '请在 Apple 芯片 Mac 上打包。' >&2; exit 1; }
mkdir -p build
work=$(mktemp -d "${TMPDIR:-/tmp}/KittySkin.XXXXXXXX")
stage="$work/stage"
image="$work/KittySkin.dmg"
mount="$work/check"
mounted=false
cleanup() {
  if $mounted; then /usr/sbin/diskutil eject "$mount" || return; fi
  /bin/rm -rf -- "$work"
}
trap cleanup EXIT

KITTYSKIN_OUT="$stage" ./build.command
ln -s /Applications "$stage/Applications"
if /usr/sbin/diskutil image create from --help 2>&1 | grep -q volumeName; then
  /usr/sbin/diskutil image create from --format UDZO --volumeName KittySkin "$stage" "$image"
  /usr/sbin/diskutil image attach --readOnly --nobrowse --mountPoint "$mount" "$image"
else
  /usr/bin/hdiutil create -srcfolder "$stage" -volname KittySkin -fs HFS+ -format UDZO "$image"
  /usr/bin/hdiutil attach -readonly -nobrowse -mountpoint "$mount" "$image"
fi
mounted=true
test "$(readlink "$mount/Applications")" = /Applications
app="$mount/KittySkin.app"
/usr/bin/codesign --verify --deep --strict "$app"
/usr/bin/diff -r "$stage/KittySkin.app" "$app"
test -n "$(/usr/libexec/PlistBuddy -c 'Print :NSMicrophoneUsageDescription' "$app/Contents/Info.plist")"
cmp assets/KittySkin.icns "$app/Contents/Resources/KittySkin.icns"
for file in MacOS/KittySkin Helpers/PalettePicker; do
  test -x "$app/Contents/$file"
  /usr/bin/xcrun lipo "$app/Contents/$file" -verify_arch arm64
done
/usr/sbin/diskutil eject "$mount"
mounted=false
mv "$image" build/KittySkin.dmg
(cd build && /usr/bin/shasum -a 256 KittySkin.dmg | tee KittySkin.dmg.sha256)
