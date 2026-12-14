#!/usr/bin/env bash
# Build Four Banners for the web and publish build/web to the gh-pages branch.
# Mirrors the One Drop Lab deployment pattern (source on main, build on gh-pages).
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
python3 "$ROOT/tools/build_web.py"

REMOTE="$(git -C "$ROOT" remote get-url origin)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
cp -R "$ROOT/four-banners/build/web/." "$TMP/"
touch "$TMP/.nojekyll"

cd "$TMP"
git init -b gh-pages >/dev/null
git add .
git -c user.name="WBmaker2" -c user.email="wbmaker2@users.noreply.github.com" \
    commit -m "Deploy 네 개의 깃발 (Claw & Blade Lab)" >/dev/null
git remote add origin "$REMOTE"
git push --force origin gh-pages

echo "Deployed to: https://wbmaker2.github.io/claw-and-blade/"
