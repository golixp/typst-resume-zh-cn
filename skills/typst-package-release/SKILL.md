---
name: typst-package-release
description: 在本仓库准备、检查或向 typst/packages 提交 golixp-resume-zh-cn 的 Typst Universe 版本更新。适用于发布演练、生成提交目录和跟进上游 PR。
---

# 发布到 Typst Universe

在源码仓库根目录操作。先看 `git status --short --branch` 和目标版本相对上次发布的变化。核对上游[提交指南](https://github.com/typst/packages/blob/main/docs/README.md)和 [PR 模板](https://github.com/typst/packages/blob/main/.github/pull_request_template.md)。

## 本地准备

1. 以 `typst.toml` 为准，同步 `template/main.typ`、两份 README 的 Web 链接、初始化命令和导入版本。检查 `template/content.typ` 只含公开示例。
2. 使用 Python 3.11+ 和清单要求的 Typst 版本。缺少默认字体时运行 `python3 scripts/fonts.py teal`。若版式、示例或 `scripts/gallery.typ` 有变化，按[字体说明](../../docs/fonts.md)备齐各主题字体，运行 `python3 scripts/package.py --previews` 并检查七个主题的展示图和整页原图。需要 cwebp 或 ImageMagick。
3. 在 Bash 中构建并检查本次产物。可用 [typst-package-check](https://github.com/typst/package-check) 的本机命令在 `$package` 内运行 `typst-package-check check`，或使用下面的容器。

```bash
set -eu
python3 scripts/check.py
package=$(python3 scripts/package.py --packages "$(mktemp -d)/packages")
docker run --rm -v "$package:/data:ro" ghcr.io/typst/package-check:0.8.0 check
```

检查缩略图与默认主题一致，目录里无字体、个人资料、PDF 和开发文件。仅要求整理、演练或打包时，到这里报告产物路径和检查结果。

## 提交更新

包内文档链接固定到源码的 `HEAD`。正式提交前确认构建所用的源码改动已提交且该提交可在源仓库访问。若有变动，从目标提交重新构建、检查。不要覆盖已发布版本。

从上游 `main` 稀疏检出，在独立分支只暂存新版本。沿用上一步已验证的 `$package`。

```bash
name=$(basename "$(dirname "$package")")
version=$(basename "$package")
path="packages/preview/$name/$version"
branch="codex/$name-$version"
registry=$(mktemp -d)
git clone --depth 1 --filter=blob:none --sparse --branch main https://github.com/typst/packages.git "$registry"
git -C "$registry" sparse-checkout set "packages/preview/$name"
git -C "$registry" switch -c "$branch"
mkdir "$registry/$path"
cp -R "$package/." "$registry/$path/"
git -C "$registry" add -- "$path"
git -C "$registry" diff --cached --stat
```

确认差异只新增 `$path`。核实 `gh auth status`、fork 归属和已有 PR。此仓库此前使用 `golixp/typst-official-packages-repo`。若已有同版本 PR，跟进原 PR。

## 起草并确认官方 PR

标题用 `$name:$version`。按上游更新模板，用自然、简短的英文向维护者说明这次更新对使用者有什么影响。通常一小段就够了。若有不兼容变化，直接说清升级时需要做什么。省略逐文件的 diff、提交清单、测试流水账和客套话。

**先在对话中展示准备发送的完整标题和正文，等用户明确确认这版文案。** 用户要求发布不代表已确认文案。确认前不得向 `typst/packages` 创建 PR（包括草稿）或修改已有 PR 的标题和正文。文案有改动时，重新展示全文并确认。

新建 PR 时，确认后再将提交推送到 fork，向 `typst/packages:main` 原样提交已确认的文案。按用户要求设置 PR 状态，默认草稿。跟进已有 PR 时，若仅更新代码且标题和正文不变，无需重复确认文案。

## 核对审查状态

创建或跟进 PR 后，用 `gh pr view <编号> -R typst/packages --json url,baseRefName,state,isDraft` 核对链接、目标和状态，用 `gh pr checks <编号> -R typst/packages` 查看检查结果。

- 如果 PR 仍是草稿，发送链接时务必提醒用户，**草稿不能合并，需先切换为 Ready for review**。即使检查全部通过或已有 `waiting-on-review` 标签，也要提醒。若用户尚未指定，主动询问是否现在切换。
- 用户已要求切换时，直接执行 `gh pr ready <编号> -R typst/packages`。重新核实 `state=OPEN` 且 `isDraft=false` 后，告知用户可以等待维护者审核。

上游合并并完成发布后，用隔离的包目录和缓存验证远程 `typst init`，核对 Universe 页面。区分已提交和已上架。
