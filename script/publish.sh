#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."

usage() {
  echo "用法: publish.sh [--force] <目标目录> | --package-id | --themes"
  echo "目标目录以 <包名>/<版本> 结尾。--force 允许替换已有版本目录。"
}

fail() { echo "错误: $*" >&2; exit 1; }

# 由 Typst 解析清单，两个发布入口共用同一个包名和版本。
package_id="$(typst eval --format yaml '{
  let pkg = toml("typst.toml").package
  pkg.name + "/" + pkg.version
}')"
[[ "$package_id" =~ ^[a-z0-9-]+/[0-9]+\.[0-9]+\.[0-9]+$ ]] || fail "typst.toml 中的包名或版本无效"

# 用注册表生成打包清单，避免把未注册的本地主题或私人简历带入包中。
registered_themes() {
  typst eval --format yaml '{
    import "src/theme.typ": presets
    presets.keys().join(" ")
  }'
}

force=0
target=""
for arg in "$@"; do
  case "$arg" in
    -h|--help) usage; exit 0 ;;
    --package-id) echo "$package_id"; exit 0 ;;
    --themes) registered_themes; exit 0 ;;
    --force) force=1 ;;
    -*) fail "未知选项 $arg" ;;
    *) [[ -z "$target" ]] || fail "只能指定一个目标目录"; target="${arg%/}" ;;
  esac
done
[[ -n "$target" ]] || { usage >&2; exit 1; }
[[ "$target" == "$package_id" || "$target" == */"$package_id" ]] || fail "目标目录必须以 $package_id 结尾"
if [[ -e "$target" || -L "$target" ]]; then
  (( force )) || fail "目录已存在，请使用 --force 重新生成 $target"
fi

# 在独立目录中只打包公开文件。编译成功后再替换目标，避免夹带照片或本地简历。
parent="$(dirname "$target")"
mkdir -p "$parent"
stage="$(mktemp -d "$parent/.publish.XXXXXXXX")"
trap 'rm -rf -- "$stage"' EXIT
pkg="$stage/preview/$package_id"
mkdir -p "$pkg/src/"{core,shared,themes} "$pkg/template"
cp LICENSE typst.toml lib.typ "$pkg/"
cp template/content.typ "$pkg/template/"
cp src/{theme,resume}.typ "$pkg/src/"
cp src/core/{model,render}.typ "$pkg/src/core/"
cp src/shared/{components,entries,icons}.typ "$pkg/src/shared/"
cp src/themes/base.typ "$pkg/src/themes/"
names="$(registered_themes)"
read -r -a themes <<< "$names"
for theme in "${themes[@]}"; do
  [[ "$theme" =~ ^[[:alnum:]_-]+$ ]] || fail "主题名无法用作文件名：$theme"
  cp "src/themes/$theme.typ" "$pkg/src/themes/"
done

awk -v path="@preview/${package_id/\//:}" '
  NR == 1 && !sub(/^#import "\.\.\/lib\.typ"/, "#import \"" path "\"") { exit 1 }
  { print }
  END { if (!NR) exit 1 }
' template/main.typ > "$pkg/template/main.typ" || fail 'template/main.typ 首行应从 "../lib.typ" 导入'

awk '
  FNR == 1 {
    if (NR > 1) print ""
    print "<a id=\"" (FILENAME == "README.md" ? "zh" : "en") "\"></a>"
    skip = 0
  }
  FNR == 3 { print "[中文](#zh) | [English](#en)"; next }
  # 包已有 thumbnail.png，仓库内的预览图和开发命令仅供源码读者使用。
  /^## / { skip = ($0 ~ /^## (主题预览|Theme previews|从源码运行|From source|开发与验证|Development)$/) }
  !skip
' README.md README_en.md > "$pkg/README.md"

typst compile --font-path fonts --package-path "$stage" -f png --pages 1 --ppi 300 \
  "$pkg/template/main.typ" "$pkg/thumbnail.png"

if (( force )); then rm -rf -- "$target"; fi
mv "$pkg" "$target"
echo "Typst 包已生成到 $target"
