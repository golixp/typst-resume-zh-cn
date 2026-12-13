# Simplified Chinese résumé for Typst

**[Open in Typst](https://typst.app/app?template=golixp-resume-zh-cn&version=0.2.0)** · [Fonts](docs/fonts.md) · [中文](README.md) · [MIT](LICENSE) · Typst&nbsp;0.15.0+

Edit `content.typ` and pick one of seven themes in `main.typ`. Click any cover to see the full page.

<p align="center">
  <a href="docs/teal.webp"><img src="docs/teal-cover.webp" width="99%" alt="View the full résumé in the default Teal theme"></a><br>
  <a href="docs/ivory.webp"><img src="docs/ivory-cover.webp" width="49%" alt="View the full résumé in Ivory"></a>
  <a href="docs/clay.webp"><img src="docs/clay-cover.webp" width="49%" alt="View the full résumé in Clay"></a><br>
  <a href="docs/pine.webp"><img src="docs/pine-cover.webp" width="49%" alt="View the full résumé in Pine"></a>
  <a href="docs/graphite.webp"><img src="docs/graphite-cover.webp" width="49%" alt="View the full résumé in Graphite"></a><br>
  <a href="docs/print.webp"><img src="docs/print-cover.webp" width="49%" alt="View the full résumé in Print"></a>
  <a href="docs/bloom.webp"><img src="docs/bloom-cover.webp" width="49%" alt="View the full résumé in Bloom"></a>
</p>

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
