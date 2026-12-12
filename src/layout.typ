// 所有布局接收相同的四个参数。日期已套用文字样式，标题包含可选标签。
// 仅将标题与首段保持在一起，让正文能自然跨页。
#let _stack(label, body, theme) = {
  block(sticky: body != none, below: theme.spacing * 0.65, label)
  body
}

/// 日期置于左栏。用 timeline.with(width: 22%) 或绝对长度调整列宽。
#let timeline(period, label, body, theme, width: 19%, gap: 0.85em) = {
  if period == none {
    _stack(label, body, theme)
  } else {
    grid(
      columns: (width, 1fr),
      column-gutter: gap,
      grid.vline(x: 1, stroke: 0.7pt + theme.accent.lighten(30%)),
      align(right, period),
      grid.cell(inset: (left: gap), _stack(label, body, theme)),
    )
  }
}

/// 日期与标题同行，正文使用整行宽度。
#let compact(period, label, body, theme, gap: 1em) = {
  let row = if period == none {
    label
  } else {
    grid(
      columns: (1fr, auto),
      column-gutter: gap,
      label,
      align(right, period),
    )
  }
  _stack(row, body, theme)
}
