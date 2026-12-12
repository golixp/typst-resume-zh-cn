#import "../lib.typ": resume, compact, timeline

#let (doc, header, entry, tags, skills, icon) = resume(
  layout: compact, icons: none, accent: red, secondary: navy,
  font: "Libertinus Serif", mono: "DejaVu Sans Mono",
  margin: 1cm, size: 11pt, leading: 0.77em, spacing: 0.94em, justify: true,
)
#let (icon: builtin, ..) = resume()
#let (header: alternate, ..) = resume(display-font: "DejaVu Sans Mono")
#show: doc

// 检查排版实际使用的样式，避免只验证传给模板的参数。
#context {
  assert.eq(page.margin, 1cm)
  assert.eq(text.size, 11pt)
  assert.eq(text.font, "libertinus serif")
  assert.eq(par.leading, 0.77em)
  assert.eq(par.spacing, 0.94em)
  assert.eq(par.justify, true)
  for name in (
    "phone", "email", "location", "link", "website", "github",
    "code", "calendar", "work", "graduation", "project", "award",
  ) {
    assert.eq(measure([#builtin(name, color: red, size: 12pt)]).width, 12pt)
  }
  assert.eq(measure([#icon("email")]).width, 0pt)
}

// 自定义正文字体默认延伸到姓名，也可单独覆盖标题字体。
#header([#context assert.eq(text.font, "libertinus serif")Alex])
#alternate([#context assert.eq(text.font, "dejavu sans mono")Alex])
#header("Alex", role: [Engineer], photo: rect(width: 100%, height: 2cm), contacts: (
  [Shanghai],
  (icon: "email", content: [Email], link: "mailto:alex@example.org"),
))

= Experience

#entry(title: [Title only])
#entry(title: [Local overrides], body: [
  #set text(size: 9pt)
  #context assert.eq(text.size, 9pt)
  Small print
])
#context assert.eq(text.size, 11pt)
#let jobs = (
  (title: [Team A], period: [2021–2023], layout: timeline.with(width: 3cm)),
  (
    title: [Team B], period: [2023–], subtitle: [Engineer], location: [Shanghai],
    link: "https://example.org", tags: ("Rust", [Go]), body: [Built *tools*.],
  ),
)
#for job in jobs { entry(..job) }
#tags(("Git", [Linux]))
#skills("Tools", ("Git", [Linux], (name: "Rust", icon: "code", level: "B2")))

#context {
  assert.eq(query(heading.where(level: 1)).len(), 1)
  assert.eq(query(link).map(it => it.dest), ("mailto:alex@example.org", "https://example.org"))
}
