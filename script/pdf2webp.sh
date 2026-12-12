#!/usr/bin/env bash
# 仅用公开示例更新 GitHub README 中的两张预览图。
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

tmp="$(mktemp -d)"
trap 'rm -rf -- "$tmp"' EXIT
mkdir -p docs
for layout in timeline compact; do
  typst compile --input "layout=$layout" --format png --pages 1 --ppi 144 \
    example.typ "$tmp/$layout.png"
  if command -v cwebp >/dev/null; then
    cwebp -quiet -lossless "$tmp/$layout.png" -o "docs/$layout.webp"
  else
    magick "$tmp/$layout.png" -define webp:lossless=true "docs/$layout.webp"
  fi
done
