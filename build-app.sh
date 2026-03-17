#!/bin/bash
# BlinkReminder.app 번들 빌드 + DMG 배포 스크립트

set -e

APP_NAME="BlinkReminder"
VERSION="1.0.0"
BUILD_DIR=".build/release"
APP_DIR="$APP_NAME.app/Contents"
DMG_NAME="${APP_NAME}-${VERSION}.dmg"
DMG_TEMP="dmg-temp"

echo "🔨 릴리즈 빌드 중..."
swift build -c release

echo "📦 .app 번들 생성 중..."
rm -rf "$APP_NAME.app"
mkdir -p "$APP_DIR/MacOS"
mkdir -p "$APP_DIR/Resources"

# 바이너리 복사
cp "$BUILD_DIR/$APP_NAME" "$APP_DIR/MacOS/$APP_NAME"

# 아이콘 복사
if [ -f "AppIcon.icns" ]; then
    cp AppIcon.icns "$APP_DIR/Resources/AppIcon.icns"
    echo "🎨 앱 아이콘 적용됨"
fi

# Info.plist 생성
cat > "$APP_DIR/Info.plist" << 'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleName</key>
    <string>BlinkReminder</string>
    <key>CFBundleDisplayName</key>
    <string>Blink Reminder</string>
    <key>CFBundleIdentifier</key>
    <string>com.pildong.blink-reminder</string>
    <key>CFBundleVersion</key>
    <string>1.0.0</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0.0</string>
    <key>CFBundleExecutable</key>
    <string>BlinkReminder</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>LSMinimumSystemVersion</key>
    <string>12.0</string>
    <key>CFBundleIconFile</key>
    <string>AppIcon</string>
    <key>LSUIElement</key>
    <true/>
    <key>NSHumanReadableCopyright</key>
    <string>Copyright © 2026 pildong. All rights reserved.</string>
</dict>
</plist>
PLIST

echo "✅ $APP_NAME.app 생성 완료! ($(du -sh "$APP_NAME.app" | cut -f1))"

# --- DMG 생성 ---
echo ""
echo "💿 DMG 생성 중..."

# 이전 산출물 정리
rm -rf "$DMG_TEMP" "$DMG_NAME"

# DMG용 임시 디렉토리 구성
mkdir -p "$DMG_TEMP"
cp -R "$APP_NAME.app" "$DMG_TEMP/"

# Applications 심볼릭 링크 (드래그 앤 드롭 설치용)
ln -s /Applications "$DMG_TEMP/Applications"

# DMG 생성
hdiutil create \
    -volname "$APP_NAME" \
    -srcfolder "$DMG_TEMP" \
    -ov \
    -format UDZO \
    "$DMG_NAME"

# 임시 디렉토리 정리
rm -rf "$DMG_TEMP"

echo ""
echo "✅ 배포 파일 생성 완료!"
echo "   📦 $DMG_NAME ($(du -sh "$DMG_NAME" | cut -f1))"
echo ""
echo "사용 방법:"
echo "  1. $DMG_NAME 더블클릭으로 열기"
echo "  2. BlinkReminder를 Applications 폴더로 드래그"
echo "  3. Launchpad에서 'Blink Reminder' 검색하여 실행"
