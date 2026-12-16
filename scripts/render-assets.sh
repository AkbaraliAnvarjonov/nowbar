#!/bin/zsh
# Ilova ikonkasi (assets/AppIcon.icns) va sayt rasmlarini (site/img) koddan qayta chizadi.
# Dizayn o'zgarganda ishga tushiring, natijani commit qiling.
set -e
cd "$(dirname "$0")/.."

NO_INSTALL=1 ./build.sh >/dev/null
OUT=$(mktemp -d)
build/NowBar.app/Contents/MacOS/NowBar --render-assets "$OUT"

# .icns: Apple talab qiladigan barcha o'lchamlar.
ICONSET="$OUT/AppIcon.iconset"
mkdir -p "$ICONSET" assets
for size in 16 32 128 256 512; do
    sips -z $size $size "$OUT/icon-1024.png" --out "$ICONSET/icon_${size}x${size}.png" >/dev/null
    sips -z $((size * 2)) $((size * 2)) "$OUT/icon-1024.png" --out "$ICONSET/icon_${size}x${size}@2x.png" >/dev/null
done
iconutil -c icns "$ICONSET" -o assets/AppIcon.icns

mkdir -p site/img
sips -z 256 256 "$OUT/icon-1024.png" --out site/img/icon.png >/dev/null
sips -z 64 64 "$OUT/icon-1024.png" --out site/favicon.png >/dev/null
cp "$OUT/island-collapsed.png" "$OUT/island-expanded.png" site/img/
sips -s format jpeg -s formatOptions 88 "$OUT/og.png" --out site/img/og.jpg >/dev/null # ijtimoiy rasm 1 MB dan kichik bo'lishi kerak
tiffutil -cathidpicheck "$OUT/dmg-bg.png" "$OUT/dmg-bg@2x.png" -out assets/dmg-background.tiff >/dev/null
rm -rf "$OUT"
echo "Tayyor: assets/AppIcon.icns, assets/dmg-background.tiff, site/img/"
