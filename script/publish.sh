#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."

usage() {
  echo "用法: publish.sh [--force] <目标目录> | --package-id"
  echo "目标目录以 <包名>/<版本> 结尾。--force 允许替换已有版本目录。"
}

fail() { echo "错误: $*" >&2; exit 1; }

# 两个发布入口共用同一个包名和版本。
package_id="$(awk -F '"' '
  /^\[/ { pkg = ($0 ~ /^\[package\]/) }
  pkg && /^name[[:space:]]*=/ { name = $2 }
  pkg && /^version[[:space:]]*=/ { version = $2 }
  END { print name "/" version }
' typst.toml)"
[[ "$package_id" =~ ^[a-z0-9-]+/[0-9]+\.[0-9]+\.[0-9]+$ ]] || fail "typst.toml 中的包名或版本无效"

force=0
target=""
for arg in "$@"; do
  case "$arg" in
    -h|--help) usage; exit 0 ;;
    --package-id) echo "$package_id"; exit 0 ;;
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
mkdir -p "$pkg/src" "$pkg/template"
cp LICENSE typst.toml lib.typ "$pkg/"
cp src/{theme,layout,icons,components,resume}.typ "$pkg/src/"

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
  /^## / { skip = ($0 ~ /^## (布局预览|Layout previews|从源码运行|From source|开发与验证|Development)$/) }
  !skip
' README.md README_en.md > "$pkg/README.md"

typst compile --package-path "$stage" -f png --pages 1 --ppi 300 \
  "$pkg/template/main.typ" "$pkg/thumbnail.png"

if (( force )); then rm -rf -- "$target"; fi
mv "$pkg" "$target"
echo "Typst 包已生成到 $target"
