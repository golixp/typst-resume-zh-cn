#import "layout.typ": body-start

// 短标题的横线与正文列对齐，长标题按实际宽度将横线向右推。
#let _section(theme, title) = {
  set text(size: theme.size)
  let label = text(
    font: theme.display-font, fill: theme.accent, weight: 740,
    size: 1.42em, tracking: 0.1em, title,
  )
  block(
    width: 100%, above: theme.spacing * 1.82, below: theme.spacing * 1.2,
    sticky: true,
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
          label, line(length: 100%, stroke: 0.55pt + theme.rule),
        )
      }
    }),
  )
}

#let document(theme, body) = {
  set page(paper: "a4", margin: theme.margin)
  set text(font: theme.font, size: theme.size, fill: theme.ink, lang: "zh", region: "CN")
  set par(leading: theme.leading, spacing: theme.spacing, justify: theme.justify)
  set list(
    marker: box(baseline: -0.23em, circle(radius: 0.13em, fill: theme.accent)),
    body-indent: 0.6em,
    spacing: theme.leading * 0.94,
  )
  show raw: set text(font: theme.mono)
  show link: set text(fill: theme.accent)
  show heading.where(level: 1): _section.with(theme)
  body
}
