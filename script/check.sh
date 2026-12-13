#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
tmp="$(mktemp -d)"
trap 'rm -rf -- "$tmp"' EXIT
fail() { echo "检查失败：$*" >&2; exit 1; }

typst --version
typst compile --root . examples/minimal.typ "$tmp/minimal.pdf"
for test in classic ivory clay custom print sidebar focus; do
  typst compile --root . "tests/$test.typ" "$tmp/$test.pdf"
done
nerd=false
if typst fonts | grep -Fx 'Symbols Nerd Font' >/dev/null; then nerd=true; fi
typst compile --root . --input "nerd=$nerd" tests/contract.typ "$tmp/contract.pdf"

names="$(bash script/publish.sh --themes)"
read -r -a themes <<< "$names"
for theme in "${themes[@]}"; do
  typst compile --root . --input "theme=$theme" - "$tmp/entries-$theme.pdf" <<'TYP'
#include "examples/entries.typ"
#context assert.eq(query(heading.where(level: 1)).map(h => h.body), ([教育经历], [实习与项目经历]))
TYP
  typst compile --root . --input "theme=$theme" -f svg --pages 1 - "$tmp/$theme.svg" <<'TYP'
#include "example.typ"
#context {
  let titles = query(heading.where(level: 1)).map(h => h.body)
  assert.eq(titles.sorted(key: repr), ([工作与项目经历], [专业技能], [教育经历]).sorted(key: repr))
}
#context assert.eq(counter(page).final().first(), 1)
TYP
  # 改用外部字典并另起名字，主题的实际渲染结果必须保持一致。
  typst compile --root . --input "theme=$theme" -f svg --pages 1 - "$tmp/copy.svg" <<'TYP'
#import "lib.typ": resume
#import "template/content.typ": data
#import "src/theme.typ": presets
#resume(theme: (..presets.at(sys.inputs.theme), name: "copy"), data: data)
TYP
  cmp -s "$tmp/$theme.svg" "$tmp/copy.svg" || fail "$theme 复制为字典后排版不同"
  for previous in "${themes[@]}"; do
    [[ "$previous" == "$theme" ]] && break
    if cmp -s "$tmp/$previous.svg" "$tmp/$theme.svg"; then
      fail "$previous 和 $theme 主题的渲染结果相同"
    fi
  done
  typst compile --root . --input "theme=$theme" tests/pagination.typ "$tmp/$theme-{p}.svg"
  # 竖线只在已有的时间轴与行内排版之间比较，其他主题可自行决定。
  case "$theme" in
    classic) timeline=yes ;;
    ivory|clay|print|sidebar|focus) timeline=no ;;
    *) continue ;;
  esac
  for page in "$tmp/$theme-"*.svg; do
    if grep -Eq 'd="M 0 0v [0-9.]+ *"' "$page"; then
      [[ "$timeline" == yes ]] || fail "${page##*/} 出现多余竖线"
    else
      [[ "$timeline" == no ]] || fail "${page##*/} 缺少时间轴竖线"
    fi
  done
done

# 加入三项成果仍能排成一页。省略成果和传入空数组应生成完全相同的版面。
typst compile --root . - "$tmp/highlights.pdf" <<'TYP'
#include "examples/highlights.typ"
#context assert.eq(counter(page).final().first(), 1)
TYP
typst compile --root . -f svg --pages 1 - "$tmp/empty-highlights.svg" <<'TYP'
#import "lib.typ": resume
#import "template/content.typ": data
#resume(theme: "focus", data: (..data, profile: (..data.profile, highlights: ())))
TYP
cmp -s "$tmp/focus.svg" "$tmp/empty-highlights.svg" || fail "空成果改变了聚焦主题排版"

if typst compile --input theme=typo example.typ "$tmp/typo.pdf" 2>"$tmp/typo.log"; then
  fail "未知主题应报错"
fi
grep -Fq "${names// /、}" "$tmp/typo.log" || fail "主题错误缺少可选项"

check_error() {
  local expected="$1" code="$2"
  if printf '%s\n' '#import "lib.typ": resume' "$code" | typst compile --root . - "$tmp/error.pdf" 2>"$tmp/error.log"; then
    fail "无效输入未报错：$code"
  fi
  grep -Fq "$expected" "$tmp/error.log" || fail "缺少报错：$expected"
}
check_error "未知主题" '#resume(theme: (base: "typo"))'
check_error "主题字段 entry 需要函数" '#resume(theme: (entry: red))'
check_error "entry 缺少 title" '#resume(data: (sections: ((id: "jobs", title: [工作], items: ((period: "2026"),)),)))'
check_error "highlights 请传入成果数组" '#resume(theme: "focus", data: (profile: (name: "Lin", highlights: "50 ms"),))'
check_error "每项成果请填写 value" '#resume(theme: "focus", data: (profile: (name: "Lin", highlights: ((label: [响应时间]),)),))'
check_error "章节 id 重复" '#let s = (id: "jobs", title: [工作], items: ()); #resume(data: (sections: (s, s)))'

id="$(bash script/publish.sh --package-id)"
pkg="$tmp/packages/preview/$id"
bash script/publish.sh "$pkg"
if grep -q 'docs/.*\.webp' "$pkg/README.md"; then fail "包内文档引用了仓库预览图"; fi
diff -u <({
  printf '%s\n' ./LICENSE ./README.md ./lib.typ ./typst.toml ./thumbnail.png ./template/{main,content}.typ \
    ./src/{theme,resume}.typ ./src/core/{model,render}.typ ./src/shared/{components,entries,icons}.typ ./src/themes/base.typ
  printf './src/themes/%s.typ\n' "${themes[@]}"
} | LC_ALL=C sort) \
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
  "$tmp/installed/content.typ" > "$tmp/installed/with-photo.typ"
sed 's|"content.typ"|"with-photo.typ"|' "$tmp/installed/main.typ" > "$tmp/installed/photo.typ"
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
