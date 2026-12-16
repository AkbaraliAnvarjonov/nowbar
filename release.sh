#!/bin/zsh
# Yangi versiya chiqaradi: ./release.sh 1.0.1
# Yig'adi -> zip -> appcast.xml (EdDSA imzo, kalit Keychain'da) -> commit -> push.
# Push'dan keyin Vercel saytni o'zi yangilaydi, foydalanuvchilarga Sparkle yangilanishni taklif qiladi.
set -e
cd "$(dirname "$0")"

VERSION="$1"
[[ "$VERSION" =~ '^[0-9]+\.[0-9]+\.[0-9]+$' ]] || { echo "Foydalanish: ./release.sh 1.2.3"; exit 1; }
[ -z "$(git status --porcelain)" ] || { echo "Avval o'zgarishlarni commit qiling."; exit 1; }

SITE_URL="https://nowbar-ten.vercel.app"
echo "$VERSION" > VERSION
NO_INSTALL=1 ./build.sh

# Sparkle uchun faqat oxirgi versiya saqlanadi (repo og'irlashmasin).
rm -rf site/releases && mkdir -p site/releases site/download
ditto -c -k --keepParent build/NowBar.app "site/releases/NowBar-$VERSION.zip"
cp "site/releases/NowBar-$VERSION.zip" site/download/NowBar.zip

rm -f site/appcast.xml # faqat mavjud (oxirgi) versiya yozilsin, o'chirilgan zip'larga ishora qolmasin
vendor/sparkle/bin/generate_appcast --account nowbar \
    --download-url-prefix "$SITE_URL/releases/" \
    -o site/appcast.xml site/releases

sed -i '' -E "s|<span id=\"version\">[^<]*</span>|<span id=\"version\">$VERSION</span>|" site/index.html

git add -A
git -c user.name="Khabibkhanov" -c user.email="hamidulloxon2002@gmail.com" commit -q -m "Release v$VERSION"
git tag "v$VERSION"
git push -q origin main --tags
echo "v$VERSION chiqarildi. Bir daqiqadan keyin: $SITE_URL"
