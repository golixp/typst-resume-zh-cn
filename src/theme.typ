#import "layout.typ": body-start, timeline-entry, inline-entry

// 短标题的横线与正文列对齐，长标题按实际宽度将横线向右推。
#let _ruled(theme, title) = {
  let label = grid(
    columns: (0.22em, auto), column-gutter: 0.74em,
    grid.cell(fill: theme.accent)[],
    pad(y: 0.07em, text(
      font: theme.display-font, fill: theme.accent, weight: 800,
      size: 1.46em, tracking: 0.065em, title,
    )),
  )
  layout(region => {
    let start = calc.max(
      body-start.ratio * region.width + body-start.length.to-absolute(),
      measure(label).width + 1em.to-absolute(),
    )
    if start + 2em.to-absolute() > region.width {
      label
    } else {
      grid(
        columns: (start, 1fr), align: left + horizon,
        label, line(length: 100%, stroke: 0.65pt + theme.rule),
      )
    }
  })
}

#let _split-line(theme) = grid(
  columns: (body-start, 1fr), align: horizon,
  line(length: 100%, stroke: 2.6pt + theme.accent),
  line(length: 100%, stroke: 0.8pt + theme.rule),
)

// 用矢量笔画绘制小星号，不依赖字体是否含有装饰符号。
#let _starred(theme, title) = {
  let star = box(width: 1.1em, height: 1.1em, {
    for angle in (0deg, 45deg, 90deg, 135deg) {
      place(center + horizon, rotate(angle, line(
        length: 1em, stroke: (paint: theme.accent, thickness: 0.15em, cap: "round"),
      )))
    }
  })
  grid(
    columns: (auto, 1fr), column-gutter: 0.6em, align: left + horizon,
    star,
    text(font: theme.display-font, size: 1.42em, weight: 700, fill: theme.strong, tracking: 0.05em, title),
  )
}

#let _underlined(theme, title) = block(
  width: 100%, inset: (bottom: 0.45em), stroke: (bottom: 0.55pt + theme.rule),
  text(font: theme.display-font, size: 1.25em, weight: 800, fill: theme.accent, title),
)

#let _sans = ("Noto Sans", "Noto Sans CJK SC")
#let _base = (
  font: _sans, display-font: "Noto Serif CJK SC",
  background: auto, leading: 0.79em, spacing: 0.95em,
  header: (
    name-size: 2.7em, name-tracking: 0.14em, role-tracking: 0.05em,
    role-gap: 1.15, divider-gap: 1.45, photo-gap: 1.2em,
    contact-columns: 2em, contact-rows: 1.08,
  ),
)

// 每个主题固定一种条目排版，与标题和页眉样式一起定义。
#let presets = (
  classic: (
    .._base,
    accent: rgb("#106562"), secondary: rgb("#526371"),
    ink: rgb("#263441"), strong: rgb("#132f3e"),
    header: (
      name-size: 3.32em, name-tracking: 0.18em, role-tracking: 0.095em,
      role-gap: 1.36, divider-gap: 1.82, photo-gap: 2.5em,
      contact-columns: 2.25em, contact-rows: 0.74,
    ),
    entry: timeline-entry, section: _ruled, divider: _split-line,
  ),
  clay: (
    .._base,
    accent: rgb("#ad4e30"), secondary: rgb("#655f58"),
    ink: rgb("#37342f"), strong: rgb("#26231f"), background: rgb("#faf9f5"),
    leading: 0.86em, spacing: 1.06em,
    entry: inline-entry, section: _starred,
    divider: theme => line(length: 100%, stroke: 0.75pt + theme.rule),
  ),
  mono: (
    .._base,
    accent: rgb("#171717"), secondary: rgb("#525252"),
    ink: rgb("#262626"), strong: rgb("#111111"),
    display-font: _sans, spacing: 1em,
    entry: inline-entry, section: _underlined,
    divider: theme => line(length: 100%, stroke: 1.2pt + theme.accent),
  ),
)

#let _section(theme, title) = {
  set text(size: theme.size)
  let (above, below) = if theme.name == "classic" { (2.1, 1.3) } else { (1.82, 1.2) }
  block(
    width: 100%, above: theme.spacing * above, below: theme.spacing * below,
    sticky: true,
    (theme.section)(theme, title),
  )
}

#let document(theme, body) = {
  set page(paper: "a4", margin: theme.margin)
  set page(fill: theme.background) if theme.background != auto
  set text(font: theme.font, size: theme.size, fill: theme.ink, lang: "zh", region: "CN")
  set par(leading: theme.leading, spacing: theme.spacing, justify: theme.justify)
  show link: set text(fill: theme.accent)
  show heading.where(level: 1): _section.with(theme)
  if theme.name == "classic" {
    set list(
      marker: box(baseline: -0.3em, rect(width: 0.46em, height: 0.09em, fill: theme.accent)),
      body-indent: 0.55em, spacing: theme.leading * 1.08,
    )
    show strong: set text(fill: theme.accent)
    body
  } else {
    set list(
      marker: box(baseline: -0.23em, circle(radius: 0.13em, fill: theme.accent)),
      body-indent: 0.6em, spacing: theme.leading * 0.94,
    )
    body
  }
}
