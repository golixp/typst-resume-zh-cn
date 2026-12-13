# 字体依赖

先准备基础字体，再按主题补齐预览所用的字体。下面列的是 Typst 0.15.1 实测的字体族名。桌面版可以读取系统字体，也可以只在项目中加载字体文件。

## 本地使用

在仓库根目录的 `fonts/` 下放入解压后的字体。可以按字体建子目录，例如 `fonts/misans/MiSansVF.ttf`。编译时指定整个目录。

```bash
typst fonts --font-path fonts --variants
typst compile --font-path fonts --input theme=clay example.typ clay.pdf
```

把 `clay` 换成下表的主题名即可切换。要检查哪些字体来自项目目录，可以执行 `typst fonts --ignore-system-fonts --font-path fonts`，结果也会包含编译器内置的字体。Web 项目需将所用字体上传到自己的项目中。

## 基础字体

- [Noto Sans](https://fonts.google.com/noto/specimen/Noto+Sans) 用于西文和数字。建议安装 Regular、Medium、Bold。
- [Noto Sans CJK SC 和 Noto Serif CJK SC](https://github.com/notofonts/noto-cjk) 用于简体中文正文、标题和缺字回退。优先选 SC 版或含 SC 的合集。黑体建议准备 Regular、Medium、Bold、Black，宋体另加 SemiBold。Google Fonts 的 `Noto Sans SC` 与 `Noto Serif SC` 在 Typst 中使用不同族名。
- Libertinus Serif 和 DejaVu Sans Mono 随 Typst CLI 提供。联系方式默认使用矢量图标，只有选择 `icons: "nerd"` 时才需要 Symbols Nerd Font。

## 按主题选字体

| 主题 | 姓名与章节 | 正文、简介和辅助信息 |
| --- | --- | --- |
| 墨青 `teal` | Noto Serif CJK SC，西文用 Libertinus Serif | 文渊黑体配 IBM Plex Sans，时间轴日期与正文使用同一套字体 |
| 陶土 `clay` | 霞鹜文楷排姓名，宋体排章名 | 短简介沿用文楷，页头和章名西文用 Source Serif 4，经历用基础黑体 |
| 象牙白 `ivory` | 宋体姓名，左栏用中等字重的黑体 | 霞鹜新致宋排大号导语，姓名和导语西文用 Source Serif 4，日期用 DejaVu Sans Mono |
| 索引 `index` | MiSans 配 Inter | 同一组合区分职务、公司和正文，日期使用等宽数字 |
| 花信 `bloom` | 霞鹜 975 圆体 SC 粗体 | 中文正文和标签用基础黑体，西文与数字用 Google Sans |
| 技能速览 `sidebar` | 未来荧黑 SC 窄体排姓名、职位与章名 | 更纱黑体 UI 排正文，更纱等宽排日期 |
| 黑白打印 `print` | Noto Serif CJK SC | 11 pt 宋体正文配 Source Serif 4，条目标题、日期和联系方式用基础黑体 |

## 下载与核对

### 中文及中西文混排

| 下载来源 | Typst 字体族名 | 预览使用的文件或字重 |
| --- | --- | --- |
| [文渊黑体 1.110](https://github.com/takushun-wu/WenYuanFonts/releases/tag/v1.110) | `WenYuan Sans SC` | `WenYuanSansSCVF.otf` |
| [霞鹜文楷 1.522](https://github.com/lxgw/LxgwWenKai/releases/tag/v1.522) | `LXGW WenKai` | `LXGWWenKai-Medium.ttf`，500。1.530 版在本机识别为 `霞鶩文楷`，使用该版本时请按实际族名覆盖 |
| [霞鹜新致宋 1.071](https://github.com/lxgw/LxgwNeoZhiSong/releases/tag/v1.071) | `LXGW Neo ZhiSong` | `LXGWNeoZhiSong.ttf`，400 |
| [MiSans](https://hyperos.mi.com/font/zh/download/) | `MiSans` | 简体中文包内的 `MiSansVF.ttf`。该版本的字重轴为 150 至 700，常规字重是 330 |
| [霞鹜 975 圆体 SC 26.07.26](https://github.com/lxgw/975Yuan/releases/tag/26.07.26) | `LXGW 975 Yuan SC 400W` | `LXGW975YuanSC-700W.ttf`。700W 是 400W 家族的粗体，按 700 调用 |
| [未来荧黑 0.93](https://github.com/welai/glow-sans/releases/tag/v0.93) | `Glow Sans SC` | 选择 SC 的 Condensed 包，取 Medium、ExtraBold、Heavy，宽度为 75% |
| [更纱黑体 1.0.44](https://github.com/be5invis/Sarasa-Gothic/releases/tag/v1.0.44) | `Sarasa UI SC`、`Sarasa Mono SC` | 从 SarasaUiSC 和 SarasaMonoSC 的 TTF 包中分别取 UI 的 Regular、SemiBold、Bold 和 Mono 的 Regular |

### 西文

| 下载来源 | Typst 字体族名 | 预览使用的文件 |
| --- | --- | --- |
| [IBM Plex Sans](https://github.com/google/fonts/tree/main/ofl/ibmplexsans) | `IBM Plex Sans` | `IBMPlexSans[wdth,wght].ttf` |
| [Source Serif 4](https://github.com/google/fonts/tree/main/ofl/sourceserif4) | `Source Serif 4` | `SourceSerif4[opsz,wght].ttf` |
| [Inter](https://github.com/google/fonts/tree/main/ofl/inter) | `Inter` | `Inter[opsz,wght].ttf` |
| [Google Sans](https://github.com/google/fonts/tree/main/ofl/googlesans) | `Google Sans` | 源码预览使用 `fonts/google-sans/GoogleSans-Latin.ttf`，也可以自行安装完整字体 |

## 排查显示差异

1. 出现 `unknown font family` 时，先核对字体族名和加载目录。Typst 会按顺序尝试后续字体。只有基础字体时也可编译，字宽、换行和页数可能变化。
2. 标点或罕见姓名用字形状异常时，检查字体列表末尾是否保留了简体中文的 SC 字体。西文优先时可以通过 [Typst 的 `covers: "latin-in-cjk"`](https://typst.app/docs/reference/text/text/#parameters-font) 将部分中西文共用符号留给中文字体。
3. 若需确认 PDF 的实际用字，可用 Poppler 的 `pdffonts clay.pdf` 检查嵌入字体，再检查姓名、日期、联系方式及最后一行是否完整。

例如，若 `typst fonts` 显示的是 `霞鶩文楷`，可以在 `template/main.typ` 中导入 `resume` 和 `data` 后这样排版。姓名和简介使用本机的文楷，章名仍用宋体。

```typst
#let latin = (name: "Source Serif 4", covers: "latin-in-cjk")
#let wenkai = (latin, "霞鶩文楷", "Noto Serif CJK SC")
#resume(theme: (
  base: "clay",
  display-font: wenkai,
  summary-font: wenkai,
  heading-font: (latin, "Noto Serif CJK SC"),
), data: data)
```

本地新增字体由 Git 忽略，Typst 发布包不包含字体。下载与使用前请阅读各项目的许可条款，尤其留意 [MiSans 的许可协议](https://hyperos.mi.com/font/zh/download/)。不要将下载的字体或压缩包提交到仓库。
