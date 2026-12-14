#!/usr/bin/env bash
# Build both Godot web games and publish them to the gh-pages branch.
#   /                     -> 네 개의 깃발 (Four Banners)
#   /royal-banquet/       -> 왕의 만찬 (Royal Banquet)
# Source stays on main; the generated build/ folders are never committed to main.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
python3 "$ROOT/tools/build_web.py"

REMOTE="$(git -C "$ROOT" remote get-url origin)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
cp -R "$ROOT/four-banners/build/web/." "$TMP/"
mkdir -p "$TMP/royal-banquet"
cp -R "$ROOT/royal-banquet/build/web/." "$TMP/royal-banquet/"
touch "$TMP/.nojekyll"

cd "$TMP"
git init -b gh-pages >/dev/null
git add .
git -c user.name="WBmaker2" -c user.email="wbmaker2@users.noreply.github.com" \
    commit -m "Deploy 네 개의 깃발 + 왕의 만찬" >/dev/null
git remote add origin "$REMOTE"
git push --force origin gh-pages

echo "Deployed to:"
echo "  https://wbmaker2.github.io/claw-and-blade/"
echo "  https://wbmaker2.github.io/claw-and-blade/royal-banquet/"
