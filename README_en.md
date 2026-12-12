# Typst resume template for Simplified Chinese

English | [中文](README.md)

Write your resume once and use `theme` to switch between Classic, Clay, and Mono. Each theme has its own fixed layout. Tabular numerals keep dates aligned. The template includes six contact icons that work without an icon font.

Requires [Typst](https://typst.app/) 0.15.0 or later.

## Theme previews

| Teal `classic` | Terracotta `clay` | Black and white `mono` |
| --- | --- | --- |
| [![Classic theme](docs/classic.webp)](docs/classic.webp) | [![Clay theme](docs/clay.webp)](docs/clay.webp) | [![Mono theme](docs/mono.webp)](docs/mono.webp) |

## From source

Install Noto Sans, Noto Sans CJK SC, and Noto Serif CJK SC. Run these commands from the repository root. They also work before a version is available on Typst Universe.

```bash
typst compile example.typ
typst compile --input theme=clay example.typ clay.pdf
typst compile --input theme=mono example.typ mono.pdf
typst compile --root . examples/minimal.typ minimal.pdf
typst compile --root . examples/entries.typ entries.pdf
```

Edit the default `theme` at the top of [template/main.typ](template/main.typ) to change the full example. The command-line option `--input theme=…` takes precedence. [example.typ](example.typ) is the entry point. Run `typst watch example.typ` to preview changes as you work.

The [entry examples](examples/entries.typ) show how a design student can list a degree, group projects under an internship, link to a portfolio project, and name an award in one line. You can copy any individual `#entry(...)` into your resume.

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
#import "@preview/golixp-resume-zh-cn:0.2.0": resume

#let (doc, header, entry, skills) = resume(theme: "classic")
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
  location: [Beijing],
  body: [
    *Orders*
    - Optimized PostgreSQL indexes to cut order lookup time from 200 ms to *50 ms*.

    *Payments*
    - Added idempotency checks to prevent duplicate callbacks from crediting an order twice.
  ],
)

= Projects

#entry(
  title: [Log analyzer],
  subtitle: [Open-source maintainer],
  link: "https://example.org/logs",
  tags: ("Go", "SQLite"),
  body: [Grouped logs from multiple services by request ID to show events in chronological order.],
)

= Skills

#skills([Languages], ("Go (advanced)", "Python", "Java"))
```

The default fonts are Noto Sans, Noto Sans CJK SC, and Noto Serif CJK SC. If you only have the sans-serif fonts, add `display-font: "Noto Sans CJK SC"` to `resume(...)`.

## Components and configuration

`resume(...)` returns four functions that share a theme. Destructure the ones you need and place `#show: doc` before the resume content.

| Function | Usage |
| --- | --- |
| `doc` | Sets up A4 pages and styles body text, lists, links, and native level-one headings. Add local `set` or `show` rules afterward to override the defaults. |
| `header(name)` | Accepts optional `role`, `contacts`, `photo`, and `photo-width`. Each contact can be plain content or a dictionary with `content` and optional `icon` and `link` fields. |
| `entry(title: …)` | Only `title` is required. Optional fields include `subtitle`, `period`, `location`, `link`, `tags`, and `body`. Omit `period` to use the full width. For one tag, use `tags: ("Go",)`. |
| `skills(category, items)` | Use strings or Typst content. Include proficiency in the item itself, such as `[English (C1)]`. Set `width` to resize the category column. |

To include a photo, pass `photo: path("photo.jpg")` to `header`. Typst resolves the path relative to the file that calls `path`. The photo fills the column set by `photo-width`, which defaults to `2.5cm`. You can also pass Typst content for a custom crop or border.

Contacts move below the name and role if there are more than four or if the two groups cannot fit side by side. For long URLs in narrow columns, use a short label for `content` and keep the full URL in `link`.

### Contact icons

Select a mode in `resume(...)` and specify the icon name in each contact in `header`.

- The default `icons: "builtin"` supports `phone`, `email`, `location`, `link`, `website`, and `github`. The GitHub icon depicts a branch.
- `icons: "nerd"` also supports `wechat`, `qq`, `zhihu`, `weibo`, `gitlab`, `linkedin`, `twitter`, and `blog`. Install Symbols Nerd Font separately. The package stores only the character mappings for this mode.
- `icons: none` hides the icons and the arrows next to linked titles while keeping all text and links.

### Organizing entries

Start with a `title` and add a `subtitle`, dates, location, or details as needed. An award can be as short as `#entry(title: [Outstanding Graduation Project])`.

| Entry | `title` | `subtitle` | `body` |
| --- | --- | --- | --- |
| Job or internship | Employer | Job title | Responsibilities, individual contributions, and results |
| Standalone project | Project name | Your role | Problem, approach, and outcome |
| Education | School | Major and degree | Coursework, grades, or research interests |
| Award | Award name | Issuing organization | Winning work or selection criteria |

- To group several projects under one job, use `*Project name*` and a list for each project inside a single `body`. Leave a blank line between groups. This shows the employment dates once and keeps a single timeline in Classic.
- If a project needs its own dates or portfolio link, give it a separate `entry`. Use `period` for the dates, `link` to make the title clickable, and `tags` for tools or technologies.

In Classic, entries with both a date and body text show tags below the date when they fit on one line in the left column. Otherwise, tags appear below the entry title. Long subtitles move to a separate line.

### Switching themes

Change `theme` in `resume(...)` to update colors, headings, and date placement while keeping the same content.

| `theme` | Dates | Style |
| --- | --- | --- |
| `"classic"` (default) | Timeline on the left | Teal serif headings on white. Dates and skill categories align to the right along the timeline. Bold text uses the accent color. |
| `"clay"` | Right of the title | Inspired by Claude's warm palette, with an ivory background, dark serif headings, terracotta asterisks, and slightly more space between lines and paragraphs. |
| `"mono"` | Right of the title | Bold sans-serif headings and thin gray rules on white for black-and-white printing. |

Explicit settings in `resume(...)` override the theme. For example, `resume(theme: "clay", background: white)` keeps the Clay headings and accents on white paper.

### Default settings

| Parameter | Default |
| --- | --- |
| `theme` | `"classic"` |
| `accent` | `rgb("#106562")` |
| `font` | Noto Sans with Noto Sans CJK SC for Chinese |
| `display-font` | Noto Serif CJK SC for the name and level-one headings. If you set only `font`, headings use that same font. |
| `size`, `leading`, `spacing` | `10.5pt` for text size, `0.79em` between lines, and `0.95em` between paragraphs and components |
| `margin` | `(x: 1.7cm, top: 1.75cm, bottom: 1.4cm)` |

Use `secondary` to change the secondary text color (default `rgb("#526371")`) and `justify: true` to justify body text.

### Generating entries from an array

Store entries in an array so you can filter or sort them before passing each one to `entry`. This example gives the Mono theme a blue accent.

```typst
#import "@preview/golixp-resume-zh-cn:0.2.0": resume

#let (doc, entry, ..) = resume(
  theme: "mono",
  accent: rgb("#23558a"),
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
| `skill-category`, `skill-list`, `skill-cloud` | Group skills with `skills` and include proficiency in the name. Use the `tags` field of `entry` for technologies used in a specific role or project. |
| `icon`, `icon-label`, `tech-icon` | Set `icon` on individual contacts in `contacts`. Write headings and skills as text. |
| `two-col`, `three-col`, card and spacing helpers | Use Typst's built-in `grid`, `block`, `box`, `v`, and `h`. |

## Development

- `bash script/check.sh` checks the entry examples, date placement, pagination, and full resumes with and without photos for each theme. It also checks the minimal example, the API, the packaged template, and the Typst snippets in both README files. It removes temporary files on exit.
- `bash script/pdf2webp.sh` regenerates the preview images from the public example. It requires `cwebp` or ImageMagick.
- `script/publish.sh` builds a local package. The script rewrites the template import using `typst.toml` and copies only the listed files. Review the sample resume and thumbnail before submitting the package.
- GitHub Actions runs tests on branch pushes and pull requests. Run `release.yml` manually to download a preview. Pushing a tag publishes the PDF. If you copy the workflow to your own repository, set `TYPST_SOURCE` to your document path without the extension.

## License

[MIT](LICENSE) · AI tools helped write parts of the code and documentation.
