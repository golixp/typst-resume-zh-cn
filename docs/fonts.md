# 字体

将 [fonts.py](../scripts/fonts.py) 保存到当前目录，用 Python 3 运行。把 `teal` 换成所用主题，可一次指定多个。Windows 可将 `python3` 换成 `py`。

```bash
python3 fonts.py teal
```

- **Typst Web App**　在「Ag」中查看可用字体。若缺少某种字体，从 `fonts/` 中选取对应的 `.ttf` 或 `.otf` 文件[上传到项目](https://typst.app/docs/reference/text/text/#parameters-font)。
- **Typst 包**　运行 `typst compile --font-path fonts my-resume/main.typ`。用 `typst fonts --font-path fonts` 核对字体族名。

脚本会下载所选主题需要的 [Noto Sans](https://fonts.google.com/noto/specimen/Noto+Sans)、[Noto Sans CJK SC 和 Noto Serif CJK SC](https://github.com/notofonts/noto-cjk) 及下表中的字体。已有基础字体时可加 `--skip-base`。

| 主题 | 额外字体 |
| --- | --- |
| `teal` | [文渊黑体](https://github.com/takushun-wu/WenYuanFonts/releases/tag/v1.110)、[IBM Plex Sans](https://github.com/google/fonts/tree/main/ofl/ibmplexsans) |
| `clay` | [霞鹜文楷](https://github.com/lxgw/LxgwWenKai/releases/tag/v1.522)、[Source Serif 4](https://github.com/google/fonts/tree/main/ofl/sourceserif4) |
| `ivory` | [霞鹜新致宋](https://github.com/lxgw/LxgwNeoZhiSong/releases/tag/v1.071)、Source Serif 4 |
| `print` | Source Serif 4 |
| `graphite` | [Inter](https://github.com/google/fonts/tree/main/ofl/inter)、[MiSans](https://hyperos.mi.com/font/zh/download/) |
| `bloom` | [霞鹜 975 圆体 SC](https://github.com/lxgw/975Yuan/releases/tag/26.07.26)、[Google Sans](https://github.com/google/fonts/tree/main/ofl/googlesans) |
| `pine` | [未来荧黑 SC 窄体](https://github.com/welai/glow-sans/releases/tag/v0.93)、[更纱黑体 UI 和等宽 SC](https://github.com/be5invis/Sarasa-Gothic/releases/tag/v1.0.44) |

- `graphite` 和 `all` 默认跳过 MiSans，未安装时使用 Noto 回退。阅读并同意[小米许可协议](https://hyperos.mi.com/font/zh/download/)后，可运行 `python3 fonts.py graphite --accept-misans`。
- `pine` 需要 [7-Zip](https://www.7-zip.org/) 解压更纱黑体，请确保命令行能运行 `7z` 或 `7zz`。
- `base` 只下载基础字体，`nerd` 下载 `icons: "nerd"` 所需的 Symbols Nerd Font，`all` 下载全部。用 `--dry-run` 查看清单，`-o 目录` 指定保存位置。

脚本校验 SHA-256，重复运行会跳过已验证的文件。字体不随 Typst 包分发，请遵守各字体的许可条款。
