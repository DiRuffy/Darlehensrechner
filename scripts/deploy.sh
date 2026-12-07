#!/usr/bin/env bash
# Baut die App ohne Service-Worker und mit Cache-Busting, dann Deploy auf gh-pages.
set -euo pipefail
cd "$(dirname "$0")/.."

TS=$(date +%s)
flutter build web --release --pwa-strategy=none --base-href "/Darlehensrechner/"

# Cache-Busting: jede Datei bekommt bei jedem Build eine neue Versions-URL
sed -i.bak "s|main\.dart\.js|main.dart.js?v=$TS|g" build/web/flutter_bootstrap.js
sed -i.bak "s|flutter_bootstrap\.js|flutter_bootstrap.js?v=$TS|g" build/web/index.html
rm -f build/web/*.bak
touch build/web/.nojekyll

if [ "${1:-}" = "--build-only" ]; then exit 0; fi

TMP_DIR=$(mktemp -d)
cp -R build/web/. "$TMP_DIR/"
cd "$TMP_DIR"
git init -q -b gh-pages
git config http.postBuffer 524288000
git add -A
git commit -q -m "Deploy $TS"
git remote add origin https://github.com/DiRuffy/Darlehensrechner.git
git push --force origin gh-pages
rm -rf "$TMP_DIR"
