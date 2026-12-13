# Simplified Chinese résumé for Typst

[中文](README.md) · [Download fonts](docs/fonts.md) · [MIT](LICENSE) · Typst 0.15.0+

Edit `content.typ` to fill in your résumé. In `main.typ`, replace `teal` with any theme name below. Click a preview to see the full page.

<p align="center">
  <a href="docs/teal.webp"><img src="docs/teal-cover.webp" width="99%" alt="Teal résumé theme"></a><br>
  <a href="docs/ivory.webp"><img src="docs/ivory-cover.webp" width="49%" alt="Ivory résumé theme"></a>
  <a href="docs/clay.webp"><img src="docs/clay-cover.webp" width="49%" alt="Clay résumé theme"></a><br>
  <a href="docs/sidebar.webp"><img src="docs/sidebar-cover.webp" width="49%" alt="Sidebar résumé theme"></a>
  <a href="docs/index.webp"><img src="docs/index-cover.webp" width="49%" alt="Index résumé theme"></a><br>
  <a href="docs/print.webp"><img src="docs/print-cover.webp" width="49%" alt="Print résumé theme"></a>
  <a href="docs/bloom.webp"><img src="docs/bloom-cover.webp" width="49%" alt="Bloom résumé theme"></a>
</p>

## Quick start

**Typst Web App** · [Start from the template](https://typst.app/app?template=golixp-resume-zh-cn&version=0.2.0) and upload any missing [theme fonts](docs/fonts.md) to your project.

**Typst package** · Save [fonts.py](scripts/fonts.py) to your working directory. To switch themes, replace `teal` in both `main.typ` and the font download command.

```sh
typst init @preview/golixp-resume-zh-cn:0.2.0 my-resume
python3 fonts.py teal
typst compile --font-path fonts my-resume/main.typ
```

<details>
<summary>Use the package in an existing project</summary>

Pass `data` to `resume` for a complete résumé or omit it to get the `doc`, `header`, `entry`, and `skills` components.

```typst
#import "@preview/golixp-resume-zh-cn:0.2.0": resume

#resume(theme: "teal", data: (
  profile: (name: "张三", role: [Backend engineer]),
  sections: (
    (id: "experience", title: [Experience], items: (
      (title: [Acme], period: [2021 – Present], body: [Cut order lookup time from 200 ms to 50 ms.]),
    )),
  ),
))
```

</details>
