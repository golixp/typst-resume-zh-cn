// 正文遵循 Typst 的作用域，局部 set / show 可以直接覆盖这些默认值。
#let document(theme, body) = {
  set page(paper: "a4", margin: theme.margin)
  set text(font: theme.font, size: theme.size, fill: rgb("#202933"), lang: "zh", region: "CN")
  set par(leading: theme.leading, spacing: theme.spacing, justify: theme.justify)
  set list(marker: [–], body-indent: 0.5em, spacing: theme.leading * 0.88)
  show raw: set text(font: theme.mono)
  show link: set text(fill: theme.accent)
  show heading.where(level: 1): set text(fill: theme.accent, size: 0.93em)
  show heading.where(level: 1): set block(
    width: 100%,
    above: theme.spacing * 1.65,
    below: theme.spacing * 0.95,
    inset: (bottom: 0.38em),
    stroke: (bottom: 0.55pt + theme.accent.lighten(45%)),
    sticky: true,
  )
  body
}
