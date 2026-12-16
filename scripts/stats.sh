#!/bin/zsh
# NowBar statistikasi: GitHub Releases yuklab olishlari va fikr-mulohazalar.
# DMG = yangi o'rnatishlar, zip = Sparkle orqali yangilanishlar.
set -e
REPO="khabibkhanov/nowbar"
FEEDBACK="khabibkhanov/nowbar-feedback"

echo "Vercel davri (v1.5.0 gacha, /yuklab ochilishlari): 3"
echo "Yuklab olishlar (versiya bo'yicha):"
gh api "repos/$REPO/releases?per_page=100" --jq '
  .[] | "  \(.tag_name)\t DMG: \([.assets[] | select(.name | endswith(".dmg")) | .download_count] | add // 0)\t yangilanish: \([.assets[] | select(.name | endswith(".zip")) | .download_count] | add // 0)"'
gh api "repos/$REPO/releases?per_page=100" --jq '
  "Jami: DMG \([.[].assets[] | select(.name | endswith(".dmg")) | .download_count] | add // 0), yangilanish \([.[].assets[] | select(.name | endswith(".zip")) | .download_count] | add // 0)"'

echo
echo "Fikr-mulohazalar (ochiq):"
for label in bug enhancement feedback; do
  printf "  %-12s %s\n" "$label" "$(gh issue list -R "$FEEDBACK" --label "$label" --state open --json number --jq length)"
done
echo "  Ko'rish: https://github.com/$FEEDBACK/issues"
