# Simplified Chinese résumé for Typst

[中文](README.md) · [MIT](LICENSE) · Typst 0.15.0+

Edit `content.typ` to fill in your résumé. To switch layouts, replace `teal` in `main.typ` with any theme name below.

## Typst Web App

[Start from the template](https://typst.app/app?template=golixp-resume-zh-cn&version=0.2.0). To match the previews, download your [theme’s fonts](docs/fonts.md) and upload any missing ones to your project.

## Typst package

Save [fonts.py](scripts/fonts.py) to your working directory. Replace `teal` with your theme name. The commands below download the [required fonts](docs/fonts.md) to `fonts/` and create `my-resume/main.pdf`.

```sh
typst init @preview/golixp-resume-zh-cn:0.2.0 my-resume
python3 fonts.py teal
typst compile --font-path fonts my-resume/main.typ
```

In an existing project, import `resume` directly. Pass `data` for a complete résumé or omit it to get the `doc`, `header`, `entry`, and `skills` components.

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

## Theme previews

| Teal `teal` | Ivory `ivory` | Clay `clay` |
| --- | --- | --- |
| [![Teal theme](docs/teal.webp)](docs/teal.webp) | [![Ivory theme](docs/ivory.webp)](docs/ivory.webp) | [![Clay theme](docs/clay.webp)](docs/clay.webp) |

| Black and white `print` | Skills overview `sidebar` | Index `index` | Bloom `bloom` |
| --- | --- | --- | --- |
| [![Black-and-white print theme](docs/print.webp)](docs/print.webp) | [![Skills overview theme](docs/sidebar.webp)](docs/sidebar.webp) | [![Index theme](docs/index.webp)](docs/index.webp) | [![Bloom theme](docs/bloom.webp)](docs/bloom.webp) |
