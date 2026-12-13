# Typst 中文简历

[English](README_en.md) · [下载字体](docs/fonts.md) · [MIT](LICENSE) · Typst 0.15.0+

在 `content.typ` 填写简历，在 `main.typ` 用图中的英文名切换主题。点击预览图查看整页。

<p align="center">
  <a href="docs/teal.webp"><img src="docs/teal-cover.webp" width="99%" alt="墨青主题（teal）"></a><br>
  <a href="docs/ivory.webp"><img src="docs/ivory-cover.webp" width="49%" alt="象牙白主题（ivory）"></a>
  <a href="docs/clay.webp"><img src="docs/clay-cover.webp" width="49%" alt="陶土主题（clay）"></a><br>
  <a href="docs/sidebar.webp"><img src="docs/sidebar-cover.webp" width="49%" alt="技能速览主题（sidebar）"></a>
  <a href="docs/index.webp"><img src="docs/index-cover.webp" width="49%" alt="索引主题（index）"></a><br>
  <a href="docs/print.webp"><img src="docs/print-cover.webp" width="49%" alt="黑白打印主题（print）"></a>
  <a href="docs/bloom.webp"><img src="docs/bloom-cover.webp" width="49%" alt="花信主题（bloom）"></a>
</p>

## 快速开始

**Typst Web App** · [从模板新建简历](https://typst.app/app?template=golixp-resume-zh-cn&version=0.2.0)，将网页端缺少的[主题字体](docs/fonts.md)上传到项目。

**Typst 包** · 将 [fonts.py](scripts/fonts.py) 保存到当前目录。换主题时，同时修改 `main.typ` 和下载命令中的 `teal`。

```sh
typst init @preview/golixp-resume-zh-cn:0.2.0 my-resume
python3 fonts.py teal
typst compile --font-path fonts my-resume/main.typ
```

<details>
<summary>在已有项目中导入模板</summary>

将 `data` 传给 `resume` 排版整份简历，省略它则返回 `doc`、`header`、`entry` 和 `skills` 四个组件。

```typst
#import "@preview/golixp-resume-zh-cn:0.2.0": resume

#resume(theme: "teal", data: (
  profile: (name: "张三", role: [后端工程师]),
  sections: (
    (id: "experience", title: [工作经历], items: (
      (title: [某科技公司], period: [2021 – 至今], body: [将订单查询耗时从 200 ms 降至 50 ms。]),
    )),
  ),
))
```

</details>
