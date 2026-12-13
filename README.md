# Typst 中文简历

**[在线新建](https://typst.app/app?template=golixp-resume-zh-cn&version=0.2.0)** · [下载字体](docs/fonts.md) · [English](README_en.md) · [MIT](LICENSE) · Typst&nbsp;0.15.0+

在 `content.typ` 写简历，在 `main.typ` 里用英文名切换七种主题。点击封面查看整页。

<p align="center">
  <a href="docs/teal.webp"><img src="docs/teal-cover.webp" width="99%" alt="查看默认主题「墨青」的整页简历"></a>
</p>

**墨青** `teal` · 宋体标题配青色时间轴，串起每段工作经历，适合日常求职。

<p align="center">
  <a href="docs/ivory.webp"><img src="docs/ivory-cover.webp" width="49%" alt="查看「象牙白」整页简历"></a>
  <a href="docs/clay.webp"><img src="docs/clay-cover.webp" width="49%" alt="查看「陶土」整页简历"></a>
</p>

**象牙白** `ivory` · 借鉴 Anthropic 研究页的杂志版式，用大号宋体在页首点明研究方向。<br>
**陶土** `clay` · 暖白纸面和手绘线条的灵感来自 Claude，适合写作与编辑岗位。

<p align="center">
  <a href="docs/pine.webp"><img src="docs/pine-cover.webp" width="49%" alt="查看「松绿」整页简历"></a>
  <a href="docs/graphite.webp"><img src="docs/graphite-cover.webp" width="49%" alt="查看「石墨」整页简历"></a>
</p>

**松绿** `pine` · 参考 GitHub 个人主页，左栏列技术栈，右栏展示项目和开源贡献。<br>
**石墨** `graphite` · 借鉴 OpenAI 与 ChatGPT 的灰阶网格和留白，便于对照各岗位的成果。

<p align="center">
  <a href="docs/print.webp"><img src="docs/print-cover.webp" width="49%" alt="查看「黑白打印」整页简历"></a>
  <a href="docs/bloom.webp"><img src="docs/bloom-cover.webp" width="49%" alt="查看「花信」整页简历"></a>
</p>

**黑白打印** `print` · 单黑排印，保留简短的项目网址，适合招聘会和现场面试。<br>
**花信** `bloom` · 圆角和明快的配色呼应 Material Design 3，适合随作品集投递。

## 快速开始

**Typst Web App** · [从模板新建简历](https://typst.app/app?template=golixp-resume-zh-cn&version=0.2.0)，将缺少的[主题字体](docs/fonts.md)上传到项目。

**Typst 包** · 将 [fonts.py](scripts/fonts.py) 保存到当前目录。换主题时，同时替换 `main.typ` 和下方命令中的 `teal`。

```sh
typst init @preview/golixp-resume-zh-cn:0.2.0 my-resume
python3 fonts.py teal
typst compile --font-path fonts my-resume/main.typ
```

<details>
<summary>在已有项目中导入模板</summary>

向 `resume` 传入 `data` 即可排版整份简历。省略 `data` 则返回 `doc`、`header`、`entry` 和 `skills` 四个组件。

```typst
#import "@preview/golixp-resume-zh-cn:0.2.0": resume

#resume(theme: "teal", data: (
  profile: (name: "张三", role: [后端工程师]),
  sections: (
    (id: "experience", title: [工作经历], items: (
      (
        title: [某科技公司],
        period: [2021 – 至今],
        body: [将订单查询耗时从 200 ms 降至 50 ms。],
      ),
    )),
  ),
))
```

</details>
