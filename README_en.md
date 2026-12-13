# Typst resume template for Simplified Chinese

English | [中文](README.md)

Use the same resume content for a timeline, a single column, a sidebar, or an index. Choose a built-in `theme` or define your own colors, components, and page layout in Typst. Six contact icons work without an icon font.

Requires [Typst](https://typst.app/) 0.15.0 or later.

## Theme previews

| Teal `teal` | Ivory `ivory` | Clay `clay` |
| --- | --- | --- |
| [![Teal theme](docs/teal.webp)](docs/teal.webp) | [![Ivory theme](docs/ivory.webp)](docs/ivory.webp) | [![Clay theme](docs/clay.webp)](docs/clay.webp) |

| Black and white `print` | Skills overview `sidebar` | Index `index` | Bloom `bloom` |
| --- | --- | --- | --- |
| [![Black-and-white print theme](docs/print.webp)](docs/print.webp) | [![Skills overview theme](docs/sidebar.webp)](docs/sidebar.webp) | [![Index theme](docs/index.webp)](docs/index.webp) | [![Bloom theme](docs/bloom.webp)](docs/bloom.webp) |

## From source

Install Noto Sans, Noto Sans CJK SC, and Noto Serif CJK SC. To match the previews, download the fonts for your theme from the [font guide (in Chinese)](docs/fonts.md) and extract them into `fonts/`. Run these commands from the repository root.

```bash
typst compile --font-path fonts example.typ
typst compile --font-path fonts --input theme=ivory example.typ ivory.pdf
typst compile --font-path fonts --input theme=clay example.typ clay.pdf
typst compile --font-path fonts --input theme=print example.typ print.pdf
typst compile --font-path fonts --input theme=sidebar example.typ sidebar.pdf
typst compile --font-path fonts --input theme=index example.typ index.pdf
typst compile --font-path fonts --input theme=bloom example.typ bloom.pdf
typst compile --font-path fonts --root . examples/minimal.typ minimal.pdf
typst compile --font-path fonts --root . examples/entries.typ entries.pdf
```

Edit the resume in [template/content.typ](template/content.typ) and choose a theme in [template/main.typ](template/main.typ). The command-line option `--input theme=…` takes precedence. Run `typst watch --font-path fonts example.typ` for a live preview.

The [entry examples](examples/entries.typ) show how a design student can group projects under an internship, link to a portfolio project, and mention an award alongside the work that earned it. You can copy any individual `#entry(...)` into your resume.

To keep your resume separate, copy the [minimal example](examples/minimal.typ) to the repository root and change the import path on the first line to `"lib.typ"`. You can also install the package locally and import `@local/golixp-resume-zh-cn:0.2.0` from a private project. Keep personal details out of any template you plan to publish.

To create a private resume outside this repository before publication, build a package locally. Run these commands with fresh destination directories.

```bash
bash script/publish.sh "build/preview/$(bash script/publish.sh --package-id)"
typst init --package-path build @preview/golixp-resume-zh-cn:0.2.0 ../my-resume
typst compile --font-path fonts --package-path build ../my-resume/main.typ
```

## Using the Typst package

Once version 0.2.0 is available on Typst Universe, create a project in the [Typst Web App](https://typst.app/app?template=golixp-resume-zh-cn&version=0.2.0) or run `typst init @preview/golixp-resume-zh-cn:0.2.0 my-resume`. Edit your content in `content.typ` and choose a theme in `main.typ`.

The Typst package contains no fonts. Install the fonts locally or upload them to your web project. When a theme font is missing, Typst warns about the family and tries the Noto fallbacks. Check line breaks and page count after switching fonts.

### Let the theme lay out the whole resume

Pass your data to `resume(data: …)` to generate the document directly. Omit `#show: doc` in this mode. To try a timeline with the same data, change `"sidebar"` to `"teal"`.

```typst
#import "@preview/golixp-resume-zh-cn:0.2.0": resume

#let data = (
  profile: (name: "Zhang San", role: [Backend Engineer], contacts: ("zhangsan@example.com",)),
  summary: [I work on transaction systems and distributed scheduling.],
  sections: (
    (id: "work", title: [Experience], items: (
      (title: [Task scheduler], period: [2021 – Present], link: "https://example.org/tasks",
       tags: ("Go", "gRPC"), body: [Added retries and status tracking for scheduled tasks.]),
    )),
    (id: "skills", title: [Skills], items: (
      (category: [Languages], items: ("Go", "Python")),
    )),
  ),
)
#resume(theme: "sidebar", data: data)
```

- `profile`, `summary`, and `sections` are optional. The profile uses the fields of `header` below, including `name`. The summary accepts a string or Typst content.
- Each section has a unique nonempty string `id`, a visible `title`, and an `items` array. Each item can be an entry dictionary with `title`, a skill group with `category` and `items`, a string, or Typst content. You can translate the headings without changing the IDs.
- Ivory places a short summary beside the name when space allows and below the header otherwise. Each icon sits beside the first line of its heading. The left column adjusts to the longest heading while keeping entries aligned. The `"experience"`, `"skills"`, and `"education"` sections use book spines, tiles, and an open book respectively. Other sections use stacked pages. On narrow pages and in handwritten Typst, the stacked pages and heading sit above the text.
- Clay centers the name, role, short summary, and contact details. If you omit the summary, contacts sit directly below the role. With a photo, the profile sits on the left and the photo on the right. The photo moves above the name when space is tight.
- By default, `sidebar` places the profile and the section with ID `"skills"` on the left. The summary and other sections go on the right. Each column preserves its original order and can span multiple pages. If one column is empty or the page is too narrow, the resume uses a single column in source order.

### Write the document by hand

You can also use native headings, paragraphs, and component calls. Each theme styles the components in source order. To move entire sections into a sidebar, use the `data` approach above.

```typst
#import "@preview/golixp-resume-zh-cn:0.2.0": resume

#let (doc, header, entry, skills) = resume()
#show: doc

#header(
  "Zhang San",
  role: [Backend Engineer],
  details: ("7 years of experience", [Beijing], [Available in two weeks]),
  contacts: (
    (icon: "email", content: "zhangsan@example.com", link: "mailto:zhangsan@example.com"),
  ),
)

I work on transaction systems and distributed scheduling. I led a team of five that split a monolithic order service into smaller services.

= Work experience and projects

#entry(
  title: [Example Tech],
  subtitle: [Senior Backend Engineer],
  period: [Jun 2021 – Present],
  location: [Beijing],
  body: [
    *Orders*
    - Cut order lookup time from 200 ms to *50 ms* by tuning PostgreSQL indexes, earning the company’s innovation award.

    *Payments*
    - Added idempotency checks to prevent duplicate callbacks from crediting an order twice.
  ],
)

#entry(
  title: [Log analyzer],
  subtitle: [Open-source maintainer],
  link: "https://example.org/logs",
  tags: ("Go", "SQLite"),
  body: [Grouped logs from multiple services by request ID to show events in chronological order.],
)

= Skills

#skills([Languages], ("Go (advanced)", "Python", "Java"))
#skills([Databases])[Analyze PostgreSQL execution plans and tune indexes for slow queries.]
#skills([Operations])[
  - Build Docker images and manage deployments and rollbacks on Kubernetes.
  - Monitor request latency and error rates with Prometheus.
]
```

Teal uses IBM Plex Sans and WenYuan Sans SC for body text, with Noto Sans and Noto Sans CJK SC as fallbacks. Names and section headings use Noto Serif CJK SC for Chinese and Typst's built-in Libertinus Serif for Latin text. If you only have the sans-serif fonts, add `display-font: "Noto Sans CJK SC"` to `resume(...)`.

## Components and configuration

When you omit `data`, `resume(...)` returns four functions that share a theme. Destructure the ones you need and place `#show: doc` before the resume content.

| Function | Usage |
| --- | --- |
| `doc` | Sets up A4 pages and styles body text, lists, links, and native level-one headings. Add local `set` or `show` rules afterward to override the defaults. |
| `header(name)` | Accepts optional `role`, `details`, `contacts`, `photo`, and `photo-width`. |
| `entry(title: …)` | Only `title` is required. Optional fields include `subtitle`, `period`, `location`, `link`, `tags`, and `body`. Omit `period` to use the full width. For one tag, use `tags: ("Go",)`. |
| `skills(category, items)` | Pass an array of keywords, a string, or Typst content for the right column. Set `width` to resize the category column. |

### Personal details and introduction

Use `details` for short phrases such as years of experience, location, and availability. Each item can be a string or Typst content. For a single item, use `details: ([Beijing],)`. You choose whether to include personal information such as age or gender.

Use `contacts` for phone numbers, email addresses, and websites. Each contact can be plain content or a dictionary with `content` and optional `icon` and `link` fields. For long URLs, use a short label for `content` and keep the full URL in `link`.

Teal places the role and details beside your name, aligned with the entry titles. They move below your name if it is long or space is tight. Four contacts use two columns on the right, then one column if needed. If they still don't fit or there are more than four, they move below the personal details.

To include a photo, pass `photo: path("photo.jpg")` to `header`. Typst resolves the path relative to the file that calls `path`. The photo fills the column set by `photo-width`, which defaults to `2.5cm`. You can also pass Typst content for a custom crop or border.

To introduce yourself, write one or two sentences as a normal paragraph directly after `#header(...)`. You can also skip the paragraph and start with your first section.

### Contact icons

Select a mode in `resume(...)` and specify the icon name in each contact in `header`.

- All themes except `print` default to `icons: "builtin"`. This mode supports `phone`, `email`, `location`, `link`, `website`, and `github`. The GitHub icon depicts a branch.
- `icons: "nerd"` also supports `wechat`, `qq`, `zhihu`, `weibo`, `gitlab`, `linkedin`, `twitter`, and `blog`. Install Symbols Nerd Font separately. The package stores only the character mappings for this mode.
- `icons: none` hides the icons and the arrows next to linked titles while keeping all text and links. This is the default for `print`.

### Organizing entries

The full example combines work experience and projects in one section. The current job comes first, followed by the remaining entries in descending order of end date.

| Entry | `title` | `subtitle` | `body` |
| --- | --- | --- | --- |
| Job or internship | Employer | Job title | Responsibilities, individual contributions, and results |
| Standalone project | Project name | Your role | Problem, approach, and outcome |
| Education | School | Major and degree | Coursework, grades, research interests, or academic honors |

- To group several projects under one job, use `*Project name*` and a list for each project inside a single `body`. Leave a blank line between groups. This shows the employment dates once and keeps a single timeline in Teal.
- If a project needs its own dates or portfolio link, give it a separate `entry`. Use `period` for the dates, `link` to make the title clickable, and `tags` for tools or technologies.
- Mention company awards under the relevant job, project awards alongside the work, and scholarships or competition results under education.

In Teal, entries with both a date and body text show tags below the date when they fit on one line in the left column. Otherwise, tags appear below the entry title. Long subtitles move to a separate line.

### Formatting the skills section
When the timeline would leave less than `12em` for body text, Teal places dates above entry titles and skill categories above their contents. Set `width` on `skills` to keep the category and its contents side by side.


- **Keywords** go in an array, as in `#skills([Languages], ("English (C1)", "Japanese (N2)"))`. Skills overview displays each keyword as a tag. The other built-in themes separate keywords with dots on a single line and spaces when the row wraps.
- **Descriptions** can be strings or content blocks such as `#skills([Databases])[Design indexes and analyze slow queries.]`. Long sentences wrap within the column.
- **Lists** use native Typst bullets inside `#skills([Operations])[...]`. If you don't need categories, write the list directly under the section heading.

### Switching themes

Change `theme` in `resume(...)` to update colors, headings, and date placement while keeping the same content.

| `theme` | Dates | Style |
| --- | --- | --- |
| `"teal"` (default) | Timeline on the left | Teal serif headings on white. Dates and skill categories align to the right along the timeline. Bold text uses the accent color. |
| `"ivory"` | Monospaced digits to the right of the title | Inspired by the [Anthropic research page](https://www.anthropic.com/research). A serif name and a large LXGW Neo ZhiSong summary paired with Source Serif 4. With `data`, sans-serif headings and geometric marks sit in the left column. |
| `"clay"` | Right-aligned, tabular digits | LXGW WenKai for the name and summary, serif headings and clay-colored line icons on warm white. Entries use the full width. Light gray tags wrap when space is tight. |
| `"print"` | Right-aligned, tabular digits | Centered name and section headings, serif body text and bold sans-serif entry titles. Line weight and spacing separate sections. |
| `"sidebar"` | Monospaced dates on the right, below the title when space is tight | Skills overview. Profile and skills on the left, experience and results on the right. All project titles use charcoal. A green ↗ marks a clickable title. |
| `"index"` | Tabular digits below the role | Black and gray sans-serif text on white. Roles and dates sit on the left, with employers, projects, and results on the right. Linked contacts have a rounded gray background. |
| `"bloom"` | Right-aligned, tabular digits | Bloom. A pale blue header, colorful section marks, and rounded tags. All project titles use navy. A blue ↗ marks a clickable title. |

Explicit settings in `resume(...)` override the theme. For example, use `resume(theme: "ivory", background: white)` to print on white paper while keeping the layout and section marks.

### Clay

Clay takes its typography and spacing cues from the [Claude product page](https://claude.com/product/overview). Source Serif 4 complements LXGW WenKai Medium in the name and summary. Warm gray rules separate sections. Subtle curves give the section icons a hand-drawn feel. Contact icons use the same gray as the contact text.

- With `resume(theme: "clay", data: data)`, each section's `id` determines its icon. Use `"experience"` or `"work"` for a briefcase, `"open-source"` or `"projects"` for a paper plane, `"skills"` for a pencil, and `"education"` for an open book. Other sections and native Typst headings use a four-pointed star.
- Set `background: white` to remove the page tint for printing. Set `icons: none` to hide section icons, contact icons, and link arrows while keeping the text clickable.

### Index

Use `resume(theme: "index", data: data)` for a layout inspired by the [OpenAI research index](https://openai.com/research/index/) and [ChatGPT](https://chatgpt.com/). Index pairs variable MiSans for Chinese with Inter for Latin text and numbers. Your name and target role share a line when space allows. The summary sits above your contacts. For contacts with a `link`, the entire rounded label is clickable.

- The left column takes up 23% of the text area. Use `subtitle` for the role and `period` for the dates. Short tags sit below the dates. Tags move below the project title if they need more than one line or the entry has no body. To give long project names more room, try `theme: (base: "index", side-width: 21%)`.
- Undated entries and entries in narrow spaces use the full width. Fine rules separate consecutive entries on the same page. Multi-page resumes show the current page and total page count at the bottom right.

### Bloom

Use `resume(theme: "bloom", data: data)` for a single-column layout inspired by Material Design 3. A photo replaces the header illustration. Set `icons: none` to hide the illustration, marks, and arrows while keeping the links active.

Each section's `id` determines its icon. Use `"experience"` or `"work"` for a rounded briefcase, `"open-source"` or `"projects"` for a Git branch, `"skills"` for a sprout, and `"education"` for an open book. Other sections and native level-one headings use a flower.

Bloom uses LXGW 975 Yuan SC 700W for Chinese names and headings, and Noto Sans CJK SC for body text and labels. Latin text and numbers use [Google Sans](https://fonts.google.com/specimen/Google+Sans) with Noto Sans as a fallback.

### Skills overview

Use `resume(theme: "sidebar", data: data)` for a two-column layout inspired by GitHub profiles. The left column takes up 27% of the text area by default. Glow Sans SC Condensed sets the name, role and headings. Sarasa UI SC sets body text and Sarasa Mono SC sets dates. Keep skill names short on the left. On the right, use `tags` to show which tools you used on each project and describe the results in a sentence or two.

- The theme generates a pixel pattern locally from your name. It hides the pattern if your name needs the space, you supply a photo, or you set `icons: none`. Use `theme: (base: "sidebar", avatar: none)` to hide only the pattern.
- Use `sidebar-sections` to select section IDs for the left column and `sidebar-width` to set its width. To also move education to the left and tighten paragraph spacing, use `theme: (base: "sidebar", sidebar-sections: ("skills", "education"), sidebar-width: 34%, spacing: 1em)`.

### Black-and-white printing

Use `resume(theme: "print", data: data)` for a print copy. Body text uses 11 pt Noto Serif CJK SC and Source Serif 4. Entry titles, dates and contacts use Noto Sans and Noto Sans CJK SC. On multi-page resumes, the footer shows the page number and total page count.

- The template uses black ink only (100% K) for text and rules. Tags have no background. Photos and custom content retain their colors. Use a grayscale photo and avoid color overrides for a fully black-and-white document.
- Entry titles remain clickable in the PDF. Short HTTP and HTTPS addresses also appear below the title without the protocol prefix. Long addresses and those with a query string or fragment stay in the link only. Contacts display the supplied `content`, so spell out email and website addresses.

### Write your own theme

In a theme dictionary, use `heading-font` for level-one headings. Clay and Ivory also support `summary-font` for the summary. Print uses `label-font` for entry titles, dates and contacts. To change only the headings, try `theme: (base: "clay", heading-font: "Noto Sans CJK SC")`.

Pass a dictionary to `theme`. The `base` key selects a built-in theme and defaults to `"teal"`. Explicit arguments to `resume` take precedence over the dictionary, which overrides the base theme. You can save your dictionary in `my-theme.typ` and import it with `#import "my-theme.typ": custom` without editing the package.

This example keeps the print layout and uses the same typeface for entry titles and the name.

```typst
#import "@preview/golixp-resume-zh-cn:0.2.0": resume

#let custom = (
  base: "print",
  entry: (t, job) => (t.base.entry)(t, (..job, title: text(font: t.display-font, job.title))),
)
#let (doc, entry, ..) = resume(theme: custom)
#show: doc
= Experience
#entry(title: [Example Tech], subtitle: [Engineer], period: [2021 – Present])
```

The first argument `t` contains the resolved settings. Call a base renderer as above, or lay out fields like `job.title`, `job.subtitle`, `job.period`, `job.location`, and `job.tags` yourself. Optional text fields default to `none`, arrays to `()`, and component widths to `auto` for the theme to resolve.

| Renderer | Purpose |
| --- | --- |
| `document(t, body)` | Set up the page, fonts, and lists, then place `body`. |
| `header(t, person)` | Arrange the name, role, contacts, photo, and other profile fields. |
| `section(t, heading)` | Style a native level-one heading element. Its text is in `heading.body`. |
| `entry(t, job)` | Arrange an entry's date, title, tags, and body using the raw fields. |
| `skills(t, group)` | Receive `category`, `items`, and `width`. Empty groups are skipped. |
| `layout(t, data, render)` | In data mode, group or reorder `data.sections` by ID and lay them out using Typst functions such as `grid`. |

Inside `layout`, call `(render.profile)(data.profile)` to place the profile and insert `data.summary` directly. Use `(render.section)(s)` for a whole section or `(render.item)(item)` for a single item. All helpers use the current theme.

### Default settings

| Parameter | Default |
| --- | --- |
| `theme` | `"teal"` |
| `accent` | `rgb("#08665f")` |
| `font` | IBM Plex Sans and WenYuan Sans SC, with Noto Sans and Noto Sans CJK SC as fallbacks |
| `display-font` | Libertinus Serif with Noto Serif CJK SC for Chinese. If you set only `font`, the name and level-one headings use that same font. |
| `size`, `leading`, `spacing` | `10.5pt` for text size, `0.91em` between lines, and `1.08em` between paragraphs and components |
| `margin` | `(x: 1.75cm, top: 2cm, bottom: 1.5cm)` |

Use `secondary` to change the secondary text color (default `rgb("#50636e")`) and `justify: true` to justify body text.

### Generating entries from an array

Store entries in an array so you can filter or sort them before passing each one to `entry`. This example combines work and projects in a black-and-white print copy.

```typst
#import "@preview/golixp-resume-zh-cn:0.2.0": resume

#let (doc, entry, ..) = resume(theme: "print")
#show: doc

= Work experience and projects
#let entries = (
  (title: [Example Tech], subtitle: [Backend Engineer], period: [Jun 2021 – Present], body: [Built a task scheduler.]),
  (title: [Log analyzer], subtitle: [Open-source maintainer], link: "https://example.org", body: [Correlated logs across services.]),
)
#for item in entries { entry(..item) }
```

## Migrating from 0.1.x

Version 0.2.0 changes the public API. You can keep your current package version to compile an existing resume unchanged. To migrate, update the import and `#show` rule first, then convert one section at a time.

| Previous API | 0.2.0 |
| --- | --- |
| `resume-doc.with(overrides: ...)`, `resume-init` | Pass settings to `resume(...)`, destructure the result, and add `#show: doc`. |
| `get-config`, `with-config` | Store theme settings in ordinary variables. Apply local overrides with `set` or `show`. |
| `personal-header`, `info-items` | In `header`, put personal details in `details` and contact information in `contacts`. |
| `section-header`, `summary-paragraph`, `summary-list` | Use native headings, paragraphs, and lists. Write a brief introduction directly under the header. |
| `work-item`, `education-item`, `project-item` | Use `entry`. Put the company, school, or project in `title` and the role or major in `subtitle`. Rename `tech-stack` to `tags`. Move descriptions, responsibilities, and achievements into `body`. |
| `work-list`, `education-list`, `project-list` | Rename the fields in each dictionary and loop with `#for item in items { entry(..item) }`. |
| `award-item`, `award-list` | Include awards and dates in the `body` of the relevant entry. |
| `skill-category`, `skill-list`, `skill-cloud` | Pass keywords, paragraphs, or lists to `skills`. Use the `tags` field of `entry` for technologies used in a specific role or project. |
| `icon`, `icon-label`, `tech-icon` | Set `icon` on individual contacts in `contacts`. Write headings and skills as text. |
| `two-col`, `three-col`, card and spacing helpers | Use Typst's built-in `grid`, `block`, `box`, `v`, and `h`. |

## Development

- To add a built-in theme, create a matching `.typ` file in [src/themes](src/themes), import it in [src/theme.typ](src/theme.typ), and add it to `presets`. See [print.typ](src/themes/print.typ) and [sidebar.typ](src/themes/sidebar.typ). Tests, previews, and packaging use the same registry.
- `bash script/check.sh` checks all built-in themes, dictionary themes, column placement, pagination, photos, the component API, the packaged template, and the Typst snippets in both README files. It removes temporary files on exit.
- `bash script/pdf2webp.sh` regenerates the preview images from the public example. It requires `cwebp` or ImageMagick.
- `script/publish.sh` builds a local package. The script rewrites the template import using `typst.toml` and copies only the listed files. Review the sample resume and thumbnail before submitting the package.
- GitHub Actions runs tests on branch pushes and pull requests. Run `release.yml` manually to download a preview. Pushing a tag publishes the PDF. If you copy the workflow to your own repository, set `TYPST_SOURCE` to your document path without the extension.

## License

[MIT](LICENSE) · AI tools helped write parts of the code and documentation.
