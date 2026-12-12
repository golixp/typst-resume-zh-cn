#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
tmp="$(mktemp -d)"
trap 'rm -rf -- "$tmp"' EXIT
fail() { echo "检查失败：$*" >&2; exit 1; }

typst --version
typst compile --root . examples/minimal.typ "$tmp/minimal.pdf"
typst compile --root . tests/classic.typ "$tmp/classic.pdf"
nerd=false
if typst fonts | grep -Fx 'Symbols Nerd Font' >/dev/null; then nerd=true; fi
typst compile --root . --input "nerd=$nerd" tests/contract.typ "$tmp/contract.pdf"

themes=(classic clay mono)
for theme in "${themes[@]}"; do
  typst compile --root . --input "theme=$theme" - "$tmp/entries-$theme.pdf" <<'TYP'
#include "examples/entries.typ"
#context assert.eq(query(heading.where(level: 1)).map(h => h.body), ([教育经历], [实习与项目经历]))
TYP
  typst compile --root . --input "theme=$theme" -f svg --pages 1 - "$tmp/$theme.svg" <<'TYP'
#include "example.typ"
#context assert.eq(query(heading.where(level: 1)).map(h => h.body), ([工作与项目经历], [专业技能], [教育经历]))
#context assert.eq(counter(page).final().first(), 1)
TYP
  for previous in "${themes[@]}"; do
    [[ "$previous" == "$theme" ]] && break
    if cmp -s "$tmp/$previous.svg" "$tmp/$theme.svg"; then
      fail "$previous 和 $theme 主题的渲染结果相同"
    fi
  done
  typst compile --root . --input "theme=$theme" tests/pagination.typ "$tmp/$theme-{p}.svg"
  for page in "$tmp/$theme-"*.svg; do
    if grep -Eq 'd="M 0 0v [0-9.]+ *"' "$page"; then
      [[ "$theme" == classic ]] || fail "${page##*/} 出现多余竖线"
    else
      [[ "$theme" != classic ]] || fail "${page##*/} 缺少时间轴竖线"
    fi
  done
done
if typst compile --input theme=typo example.typ "$tmp/typo.pdf" 2>"$tmp/typo.log"; then
  fail "未知主题应报错"
fi
grep -q '未知主题.*classic.*clay.*mono' "$tmp/typo.log" || fail "主题错误缺少可选项"

id="$(bash script/publish.sh --package-id)"
pkg="$tmp/packages/preview/$id"
bash script/publish.sh "$pkg"
if grep -q 'docs/.*\.webp' "$pkg/README.md"; then fail "包内文档引用了仓库预览图"; fi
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
cmp -s "$tmp/classic.svg" "$tmp/installed.svg" || fail "初始化后的模板与仓库示例排版不同"

# 用户照片要从用户目录加载，即使模板包中不存在这份文件。
cat > "$tmp/installed/photo.svg" <<'SVG'
<svg xmlns="http://www.w3.org/2000/svg" width="20" height="28"><rect width="20" height="28"/></svg>
SVG
# 在初始化的示例里启用 2.5 × 3.5 cm 证件照，各主题都应保持单页。
sed 's|// photo: path("photo.jpg")|photo: path("photo.svg")|' \
  "$tmp/installed/main.typ" > "$tmp/installed/photo.typ"
cat >> "$tmp/installed/photo.typ" <<'TYP'

#context assert.eq(query(image.where(source: path("photo.svg"), width: 100%)).len(), 1)
#context assert.eq(counter(page).final().first(), 1)
TYP
for theme in "${themes[@]}"; do
  typst compile --package-path "$tmp/packages" --input "theme=$theme" \
    "$tmp/installed/photo.typ" "$tmp/photo-$theme.pdf"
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
echo "主题、接口、分页、打包和文档检查通过。"
