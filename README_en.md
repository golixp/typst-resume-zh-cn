# Typst resume template for Simplified Chinese

English | [中文](README.md)

Write your resume once and switch between timeline and compact layouts. Serif headings contrast with sans-serif body text, and tabular numerals keep dates aligned. The template includes 12 vector icons that work without an icon font.

## Layout previews

| Timeline · dates on the left | Compact · dates at the top right |
| --- | --- |
| [![Timeline resume](docs/timeline.webp)](docs/timeline.webp) | [![Compact resume](docs/compact.webp)](docs/compact.webp) |

## From source

Install [Typst](https://typst.app/) 0.14.0 or later, Noto Sans, Noto Sans CJK SC, and Noto Serif CJK SC. Run these commands from the repository root. They also work before a version is available on Typst Universe.

```bash
typst compile example.typ
typst compile --input layout=compact example.typ compact.pdf
typst compile --root . examples/minimal.typ minimal.pdf
```

Edit [template/main.typ](template/main.typ) to change the full example. [example.typ](example.typ) is the entry point. Run `typst watch example.typ` to preview changes as you work.

To keep your resume separate, copy the [minimal example](examples/minimal.typ) to the repository root and change the import path on the first line to `"lib.typ"`. You can also install the package locally and import `@local/golixp-resume-zh-cn:0.2.0` from a private project. Keep personal details out of any template you plan to publish.

To create a private resume outside this repository before publication, build a package locally. Run these commands with fresh destination directories.

```bash
bash script/publish.sh "build/preview/$(bash script/publish.sh --package-id)"
typst init --package-path build @preview/golixp-resume-zh-cn:0.2.0 ../my-resume
typst compile --package-path build ../my-resume/main.typ
```

## Using the Typst package

Once version 0.2.0 is available on Typst Universe, create a project in the [Typst Web App](https://typst.app/app?template=golixp-resume-zh-cn&version=0.2.0) or run `typst init @preview/golixp-resume-zh-cn:0.2.0 my-resume`. You can also paste this example into an existing document.

```typst
#import "@preview/golixp-resume-zh-cn:0.2.0": resume, timeline, compact

#let (doc, header, entry, skills, ..) = resume(layout: timeline)
#show: doc

#header(
  "Zhang San",
  role: [Backend Engineer],
  contacts: (
    (icon: "email", content: "zhangsan@example.com", link: "mailto:zhangsan@example.com"),
    (icon: "location", content: [Beijing]),
  ),
)

= Work experience

#entry(
  title: [Example Tech],
  subtitle: [Senior Backend Engineer],
  period: [Jun 2021 – Present],
  tags: ("Go", "PostgreSQL"),
  body: [
    - Optimized order queries to cut API response time from 200 ms to *50 ms*.
    - Split the transaction system into services and migrated the data.
  ],
)

= Skills

#skills([Languages], ((name: "Go", level: [Expert]), "Python", "Java"))
```

The default fonts are Noto Sans, Noto Sans CJK SC, and Noto Serif CJK SC. If you only have the sans-serif fonts, add `display-font: "Noto Sans CJK SC"` to `resume(...)`.

Change `layout: timeline` to `layout: compact` to move dates to the right. To resize the date column, use `timeline.with(width: 22%)` or `timeline.with(width: 3.5cm)`. You can also set `layout` on individual entries.

## Components and configuration

`resume(...)` returns six functions that share a theme. Destructure the ones you need and place `#show: doc` before the resume content.

| Function | Usage |
| --- | --- |
| `doc` | Sets up A4 pages and styles body text, code, lists, links, and native level-one headings. Add local `set` or `show` rules afterward to override the defaults. |
| `header(name)` | Accepts optional `role`, `contacts`, `photo`, and `photo-width`. Each contact can be plain content or a dictionary with `content` and optional `icon` and `link` fields. |
| `entry(title: …)` | Only `title` is required. Optional fields include `subtitle`, `period`, `location`, `link`, `tags`, `body`, and `layout`. Omit `period` to use the full width. |
| `skills(category, items)` | Mix strings, Typst content, and dictionaries with a `name` field. Each skill can have its own `level` and `icon`. Set `width` to resize the category column. |
| `tags(items)` | Renders tags that wrap across lines. For a single tag, use `("Go",)`. |
| `icon(name)` | Inserts an icon with optional `color` and `size`. |

To include a photo, pass `photo: image("photo.jpg", width: 100%)` to `header`. Adjust the column width with `photo-width: 2.5cm`. Typst resolves the path relative to the file that calls `image`. Contacts move below the name and role if there are more than four or if the two groups cannot fit side by side. For long URLs in narrow columns, use a short label for `content` and keep the full URL in `link`.

### Default theme

| Parameter | Default |
| --- | --- |
| `layout` | `timeline` |
| `accent`, `secondary` | `rgb("#106562")`, `rgb("#526371")` |
| `display-font` | Noto Serif CJK SC for the name and level-one headings. If you set only `font`, headings use that same font. |
| `font`, `mono` | Noto Sans and Noto Sans Mono. Both fall back to Noto Sans CJK SC for Chinese text. |
| `size`, `leading`, `spacing` | `10.5pt` for text size, `0.79em` between lines, and `0.95em` between paragraphs and components |
| `margin`, `justify` | `(x: 1.7cm, top: 1.75cm, bottom: 1.4cm)`, `false` |
| `icons` | `"builtin"`. Use `none` to hide icons or install Symbols Nerd Font and use `"nerd"`. |

Built-in icons include `phone`, `email`, `location`, `link`, `website`, `github`, `code`, `calendar`, `work`, `graduation`, `project`, and `award`. The `github` icon depicts a branch. The `"nerd"` mode adds names such as `go`, `rust`, and `docker`.

### Generating entries from an array

Store entries in an array so you can filter or sort them before passing each one to `entry`. This example uses the compact layout with a blue accent and sans-serif headings.

```typst
#import "@preview/golixp-resume-zh-cn:0.2.0": resume, compact

#let (doc, entry, ..) = resume(
  layout: compact,
  accent: rgb("#23558a"),
  display-font: "Noto Sans CJK SC",
  icons: none,
)
#show: doc

= Projects
#let projects = (
  (title: [Task scheduler], period: [Mar 2022 – Aug 2022], body: [Scheduled tasks in dependency order.]),
  (title: [Log analyzer], link: "https://example.org", body: [Correlated logs across services.]),
)
#for project in projects { entry(..project) }
```

## Migrating from 0.1.x

Version 0.2.0 changes the public API. You can keep your current package version to compile an existing resume unchanged. To migrate, update the import and `#show` rule first, then convert one section at a time.

| Previous API | 0.2.0 |
| --- | --- |
| `resume-doc.with(overrides: ...)`, `resume-init` | Pass settings to `resume(...)`, destructure the result, and add `#show: doc`. |
| `get-config`, `with-config` | Store theme settings in ordinary variables. Apply local overrides with `set` or `show`. |
| `personal-header`, `info-items` | Use `header` and `contacts`. |
| `section-header`, `summary-paragraph`, `summary-list` | Use native headings such as `= Work experience`, paragraphs, and lists. |
| `work-item`, `education-item`, `project-item`, `award-item` | Use `entry`. Put the company, school, project, or award in `title` and the role or major in `subtitle`. Rename `tech-stack` to `tags`. Move descriptions, responsibilities, and achievements into `body`. |
| `work-list`, `education-list`, `project-list`, `award-list` | Rename the fields in each dictionary and loop with `#for item in items { entry(..item) }`. |
| `skill-category`, `skill-list`, `skill-cloud` | Use `skills` or `tags`. Store the icon and proficiency level in the same dictionary as the skill name. |
| `two-col`, `three-col`, card and spacing helpers | Use Typst's built-in `grid`, `block`, `box`, `v`, and `h`. |

## Development

- `bash script/check.sh` compiles both layouts, the minimal example, API and pagination tests, the packaged template, and the Typst snippets in both README files. It removes temporary files on exit.
- `bash script/pdf2webp.sh` regenerates the preview images from the public example. It requires `cwebp` or ImageMagick.
- `script/publish.sh` builds a local package. The script rewrites the template import using `typst.toml` and copies only the listed files. Review the sample resume and thumbnail before submitting the package.
- GitHub Actions runs tests on branch pushes and pull requests. Run `release.yml` manually to download a preview. Pushing a tag publishes the PDF. If you copy the workflow to your own repository, set `TYPST_SOURCE` to your document path without the extension.

## License

[MIT](LICENSE) · AI tools helped write parts of the code and documentation.
