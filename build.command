#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
if ! /usr/bin/xcrun --find clang >/dev/null 2>&1; then
  echo "请先运行 xcode-select --install 安装 Apple 命令行工具。"
  exit 1
fi
A="${KITTYSKIN_OUT:-build}/KittySkin.app"
minimum=$(/usr/libexec/PlistBuddy -c "Print :LSMinimumSystemVersion" src/Info.plist)
flags=(-Os -fobjc-arc -Wall "-mmacosx-version-min=$minimum")
D="$A/Contents"
mkdir -p "$D/MacOS" "$D/Helpers" "$D/Resources"
cp src/Info.plist "$D/Info.plist"
cp LICENSE NOTICE.md src/base.css src/bubbles.css src/themes.json assets/KittySkin.icns assets/bunnies.webp assets/hello-kitty.webp "$D/Resources/"
if [[ ${1:-} == --local-icon ]]; then
  cp /Applications/ChatGPT.app/Contents/Resources/electron.icns "$D/Resources/KittySkin.icns"
fi
/usr/bin/xcrun clang "${flags[@]}" -framework Foundation -framework CoreGraphics src/Entry.m -o "$D/MacOS/KittySkin"
/usr/bin/xcrun clang "${flags[@]}" -framework Foundation src/Launcher.m -o "$D/Helpers/KittySkinSession"
/usr/bin/xcrun clang "${flags[@]}" -framework AppKit src/Panel.m -o "$D/Helpers/PalettePicker"
/usr/bin/codesign --force --timestamp=none -s - "$D/Helpers/PalettePicker"
/usr/bin/codesign --force --timestamp=none -s - "$D/Helpers/KittySkinSession"
/usr/bin/xattr -rd com.apple.FinderInfo "$A" 2>/dev/null || true
/usr/bin/codesign --force --timestamp=none -s - "$A"
echo "构建完成  $A"
