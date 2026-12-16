#!/bin/zsh
# Homebrew tap'dagi cask'ni yangilaydi: ./scripts/update-cask.sh 1.6.0 [DMG yo'li]
# DMG berilmasa GitHub Release'dan yuklab olinadi. release.sh har relizda chaqiradi.
set -e
cd "$(dirname "$0")/.."
VERSION="$1"
DMG="$2"
TAP="khabibkhanov/homebrew-tap"
if [ -z "$DMG" ]; then
    DMG=$(mktemp -d)/NowBar.dmg
    gh release download "v$VERSION" -R khabibkhanov/nowbar -p NowBar.dmg -O "$DMG"
fi
SHA=$(shasum -a 256 "$DMG" | cut -d' ' -f1)
CASK=$(sed -e "s/__VERSION__/$VERSION/" -e "s/__SHA256__/$SHA/" scripts/cask.rb.template)
# Fayl bor bo'lsa GitHub uning joriy sha'sini talab qiladi.
EXTRA=()
CURRENT=$(gh api "repos/$TAP/contents/Casks/nowbar.rb" --jq .sha 2>/dev/null || true)
[ -n "$CURRENT" ] && EXTRA=(-f "sha=$CURRENT")
gh api -X PUT "repos/$TAP/contents/Casks/nowbar.rb" \
    -f message="nowbar $VERSION" \
    -f content="$(printf '%s\n' "$CASK" | base64)" \
    "${EXTRA[@]}" >/dev/null
echo "Homebrew: nowbar $VERSION ($SHA)"
