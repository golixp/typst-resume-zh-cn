# Simplified Chinese résumé for Typst

**[Open in Typst](https://typst.app/app?template=golixp-resume-zh-cn&version=0.2.0)** · [Fonts](docs/fonts.md) · [中文](README.md) · [MIT](LICENSE) · Typst&nbsp;0.15.0+

Edit `content.typ` and pick one of seven themes in `main.typ`. Click any cover to see the full page.

<p align="center">
  <a href="docs/teal.webp"><img src="docs/teal-cover.webp" width="99%" alt="View the full résumé in the default Teal theme"></a>
</p>

**`teal`** · The default theme pairs serif headings with a teal timeline to show your career progression.

<p align="center">
  <a href="docs/ivory.webp"><img src="docs/ivory-cover.webp" width="49%" alt="View the full résumé in Ivory"></a>
  <a href="docs/clay.webp"><img src="docs/clay-cover.webp" width="49%" alt="View the full résumé in Clay"></a>
</p>

**`ivory`** · Lead with your research interests in large serif type, as on Anthropic’s research pages.<br>
**`clay`** · Warm paper tones and hand-drawn lines inspired by Claude suit writers and editors.

<p align="center">
  <a href="docs/pine.webp"><img src="docs/pine-cover.webp" width="49%" alt="View the full résumé in Pine"></a>
  <a href="docs/graphite.webp"><img src="docs/graphite-cover.webp" width="49%" alt="View the full résumé in Graphite"></a>
</p>

**`pine`** · A sidebar modeled on GitHub profiles puts your tech stack next to your open-source work.<br>
**`graphite`** · A spacious grid inspired by OpenAI and ChatGPT pairs roles with results.

<p align="center">
  <a href="docs/print.webp"><img src="docs/print-cover.webp" width="49%" alt="View the full résumé in Print"></a>
  <a href="docs/bloom.webp"><img src="docs/bloom-cover.webp" width="49%" alt="View the full résumé in Bloom"></a>
</p>

**`print`** · Black ink and short project URLs work well for handouts at job fairs and interviews.<br>
**`bloom`** · Bright colors and rounded corners echo Material Design 3 and pair well with a portfolio.

## Quick start

**Typst Web App** · [Start from the template](https://typst.app/app?template=golixp-resume-zh-cn&version=0.2.0) and upload any missing [theme fonts](docs/fonts.md) to your project.

**Typst package** · Save [fonts.py](scripts/fonts.py) in your working directory. To switch themes, replace `teal` in both `main.typ` and the font download command.

```sh
typst init @preview/golixp-resume-zh-cn:0.2.0 my-resume
python3 fonts.py teal
typst compile --font-path fonts my-resume/main.typ
```

<details>
<summary>Use the package in an existing project</summary>

Pass `data` to `resume` to typeset a complete résumé. Omit `data` to get the `doc`, `header`, `entry`, and `skills` components.

```typst
#import "@preview/golixp-resume-zh-cn:0.2.0": resume

#resume(theme: "teal", data: (
  profile: (name: "张三", role: [Backend engineer]),
  sections: (
    (id: "experience", title: [Experience], items: (
      (
        title: [Acme],
        period: [2021 – Present],
        body: [Cut order lookup time from 200 ms to 50 ms.],
      ),
    )),
  ),
))
```

</details>
