// 外部主题只需导入公开的 resume 函数。这里直接复用完整示例的数据。
#import "../lib.typ": resume
#import "../template/content.typ": data

#let cards = (
  base: "mono",
  accent: rgb("#6b3885"),
  spacing: 0.92em,
  entry: (theme, item) => block(
    width: 100%, breakable: true, inset: 0.85em, radius: 0.4em,
    fill: theme.accent.lighten(96%), stroke: (left: 2pt + theme.accent),
    (theme.base.entry)(theme, item),
  ),
)

#resume(theme: cards, data: data)
