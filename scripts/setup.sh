#!/bin/zsh
# Tashqi bog'liqliklarni tayyorlaydi: mediaremote-adapter (BSD-3, universal yig'iladi) va Sparkle.
# Natija: vendor/MediaRemoteAdapter.framework va vendor/mediaremote-adapter.pl
set -e
cd "$(dirname "$0")/.."

REPO=https://github.com/ungive/mediaremote-adapter.git
COMMIT=9e9dcbe4f05e322a35e818c256b3e960c3a74f28
SRC=vendor/mediaremote-adapter
OUT=vendor/MediaRemoteAdapter.framework

if [ ! -d "$SRC/.git" ]; then
    git clone "$REPO" "$SRC"
fi
git -C "$SRC" fetch --depth 1 origin "$COMMIT" 2>/dev/null || true
git -C "$SRC" checkout -q "$COMMIT"

# Standart framework tuzilmasi (Versions/A + Info.plist): codesign --strict shuni talab qiladi.
rm -rf "$OUT"
mkdir -p "$OUT/Versions/A/Resources"
clang -dynamiclib -fobjc-arc -fvisibility=default -arch arm64 -arch x86_64 -mmacosx-version-min=14.0 \
    -I"$SRC/include" -I"$SRC/src" \
    "$SRC"/src/adapter/*.m "$SRC"/src/private/MediaRemote.m "$SRC"/src/utility/*.m \
    -framework Foundation -framework AppKit -framework UniformTypeIdentifiers \
    -install_name @rpath/MediaRemoteAdapter.framework/Versions/A/MediaRemoteAdapter \
    -o "$OUT/Versions/A/MediaRemoteAdapter" 2>&1 | grep -v "warning:" | grep -E "error" || true
cat > "$OUT/Versions/A/Resources/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleIdentifier</key><string>com.vandenbe.MediaRemoteAdapter</string>
    <key>CFBundleName</key><string>MediaRemoteAdapter</string>
    <key>CFBundleExecutable</key><string>MediaRemoteAdapter</string>
    <key>CFBundlePackageType</key><string>FMWK</string>
    <key>CFBundleShortVersionString</key><string>0.1</string>
    <key>CFBundleVersion</key><string>0.1.0</string>
</dict>
</plist>
PLIST
ln -s A "$OUT/Versions/Current"
ln -s Versions/Current/MediaRemoteAdapter "$OUT/MediaRemoteAdapter"
ln -s Versions/Current/Resources "$OUT/Resources"
cp "$SRC/bin/mediaremote-adapter.pl" vendor/
cp "$SRC/LICENSE" vendor/mediaremote-adapter.LICENSE
lipo -info "$OUT/MediaRemoteAdapter"

# Sparkle (MIT): avtoyangilanish uchun.
SPARKLE_VERSION=2.11.0
if [ ! -d vendor/sparkle/Sparkle.framework ]; then
    rm -rf vendor/sparkle && mkdir -p vendor/sparkle
    curl -fsSL "https://github.com/sparkle-project/Sparkle/releases/download/$SPARKLE_VERSION/Sparkle-$SPARKLE_VERSION.tar.xz" \
        | tar xJ -C vendor/sparkle
fi
echo "Sparkle $SPARKLE_VERSION tayyor"
