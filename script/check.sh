#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
tmp="$(mktemp -d)"
trap 'rm -rf -- "$tmp"' EXIT
fail() { echo "检查失败：$*" >&2; exit 1; }

typst --version
typst compile --root . examples/minimal.typ "$tmp/minimal.pdf"
nerd=false
if typst fonts | grep -Fx 'Symbols Nerd Font' >/dev/null; then nerd=true; fi
typst compile --root . --input "nerd=$nerd" tests/contract.typ "$tmp/contract.pdf"
typst compile --root . - "$tmp/example.pdf" <<'TYP'
#include "example.typ"
#context assert.eq(query(heading.where(level: 1)).len(), 6)
#context assert.eq(counter(page).final().first(), 1)
TYP

for layout in timeline compact; do
  typst compile --root . --input "layout=$layout" -f svg --pages 1 example.typ "$tmp/$layout.svg"
  typst compile --root . --input "layout=$layout" tests/pagination.typ "$tmp/$layout-{p}.svg"
  for page in "$tmp/$layout-"*.svg; do
    if grep -Eq 'd="M 0 0v [0-9.]+ *"' "$page"; then
      [[ "$layout" == timeline ]] || fail "${page##*/} 出现多余竖线"
    else
      [[ "$layout" == compact ]] || fail "${page##*/} 缺少时间轴竖线"
    fi
  done
done

if cmp -s "$tmp/timeline.svg" "$tmp/compact.svg"; then
  fail "完整示例未切换布局"
fi

id="$(bash script/publish.sh --package-id)"
pkg="$tmp/packages/preview/$id"
bash script/publish.sh "$pkg"
diff -u <(printf '%s\n' ./LICENSE ./README.md ./lib.typ ./typst.toml ./thumbnail.png \
  ./template/main.typ ./src/{theme,layout,icons,components,resume}.typ | LC_ALL=C sort) \
  <(cd "$pkg" && find . ! -type d -print | LC_ALL=C sort)

# 在本地包路径编译每个独立示例。先拒绝旧版本导入，避免自动下载。
spec="@preview/${id/\//:}"
compile_sample() {
  local file="$1" code
  code="$(<"$file")"
  [[ $code == *"#import \"$spec\""* && ${code//"$spec"/} != *@preview/* ]] || fail "${file##*/} 应导入 $spec"
  typst compile --package-path "$tmp/packages" "$file" "$tmp/sample.pdf"
}
# 按使用者的流程初始化一份独立文档，比较相同编译器下的本地与包内排版。
typst init --package-path "$tmp/packages" "$spec" "$tmp/installed"
compile_sample "$tmp/installed/main.typ"
typst compile --package-path "$tmp/packages" -f svg --pages 1 "$tmp/installed/main.typ" "$tmp/installed.svg"
cmp -s "$tmp/timeline.svg" "$tmp/installed.svg" || fail "初始化后的模板与仓库示例排版不同"

# 用户照片要从用户目录加载，即使模板包中不存在这份文件。
cat > "$tmp/installed/photo.svg" <<'SVG'
<svg xmlns="http://www.w3.org/2000/svg" width="20" height="28"><rect width="20" height="28"/></svg>
SVG
# 在初始化的示例里启用 2.5 × 3.5 cm 证件照，两个布局都应保持单页。
sed 's|// photo: image("photo.jpg"|photo: image("photo.svg"|' \
  "$tmp/installed/main.typ" > "$tmp/installed/photo.typ"
cat >> "$tmp/installed/photo.typ" <<'TYP'

#context assert.eq(query(image.where(width: 100%)).len(), 1)
#context assert.eq(counter(page).final().first(), 1)
TYP
for layout in timeline compact; do
  typst compile --package-path "$tmp/packages" --input "layout=$layout" \
    "$tmp/installed/photo.typ" "$tmp/photo-$layout.pdf"
done

for doc in README.md README_en.md; do
  awk -v dir="$tmp" '
    /^```typst[[:space:]]*$/ { out = dir "/" FILENAME "-" NR ".typ"; next }
    out && /^```[[:space:]]*$/ { close(out); out = ""; count++; next }
    out { print > out }
    END { if (out || !count) exit 1 }
  ' "$doc" || fail "$doc 缺少完整的 Typst 代码块"
  for sample in "$tmp/$doc-"*.typ; do compile_sample "$sample"; done
done
echo "示例、接口、分页、打包和文档检查通过。"
