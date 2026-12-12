#!/usr/bin/env bash
# 仅用公开示例更新 GitHub README 中各主题的预览图。
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
export TYPST_FONT_PATHS="$PWD/fonts${TYPST_FONT_PATHS:+:$TYPST_FONT_PATHS}"

tmp="$(mktemp -d)"
trap 'rm -rf -- "$tmp"' EXIT
mkdir -p docs
names="$(bash script/publish.sh --themes)"
read -r -a themes <<< "$names"
for theme in "${themes[@]}"; do
  typst compile --input "theme=$theme" --format png --pages 1 --ppi 144 \
    example.typ "$tmp/$theme.png"
  if command -v cwebp >/dev/null; then
    cwebp -quiet -lossless "$tmp/$theme.png" -o "docs/$theme.webp"
  else
    magick "$tmp/$theme.png" -define webp:lossless=true "docs/$theme.webp"
  fi
done
