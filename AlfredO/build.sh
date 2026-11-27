#!/bin/zsh
# Compila AlfredO.app nella cartella build/ (icona compresa)
set -e
cd "$(dirname "$0")"
APP=build/AlfredO.app
TMP=build/tmp
rm -rf "$APP" "$TMP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources" "$TMP"

# 1. App
swiftc -O -swift-version 5 main.swift Mustache.swift HUD.swift Extras.swift -o "$APP/Contents/MacOS/AlfredO" \
  -framework AppKit -framework IOKit -framework CoreAudio -framework ServiceManagement -framework Carbon

# 2. Icona: il baffo viene disegnato dal codice e convertito in .icns
swiftc -swift-version 5 Mustache.swift tools/make_icon/main.swift -o "$TMP/make_icon"
"$TMP/make_icon" "$TMP/AppIcon.iconset" >/dev/null
iconutil -c icns "$TMP/AppIcon.iconset" -o "$APP/Contents/Resources/AppIcon.icns"

# 3. Info.plist
cat > "$APP/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>CFBundleIdentifier</key><string>it.piratepixel.alfredo</string>
  <key>CFBundleName</key><string>AlfredO</string>
  <key>CFBundleDisplayName</key><string>AlfredO</string>
  <key>CFBundleExecutable</key><string>AlfredO</string>
  <key>CFBundleIconFile</key><string>AppIcon</string>
  <key>CFBundleDevelopmentRegion</key><string>en</string>
  <key>CFBundleLocalizations</key><array><string>en</string><string>it</string></array>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>1.1</string>
  <key>CFBundleVersion</key><string>2</string>
  <key>LSMinimumSystemVersion</key><string>14.0</string>
  <key>LSUIElement</key><true/>
</dict></plist>
PLIST

# 4. Lingue: le cartelle .lproj fanno comparire AlfredO in
#    Impostazioni di Sistema → Generali → Lingua e Zona → Applicazioni
for lang in en it; do
  mkdir -p "$APP/Contents/Resources/$lang.lproj"
  printf '"CFBundleDisplayName" = "AlfredO";\n' > "$APP/Contents/Resources/$lang.lproj/InfoPlist.strings"
done

rm -rf "$TMP"
codesign --force --sign - "$APP"
echo "OK: $APP"
