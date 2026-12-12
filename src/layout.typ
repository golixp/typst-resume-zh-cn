// 默认网格的正文起点也用于页眉分割线、章节横线和技能列。
#let side-width = 19%
#let gutter = 1em
#let body-start = side-width + 2 * gutter

// 仅将标题与首段保持在一起，让正文能自然跨页。
#let _stack(label, body, theme) = {
  block(sticky: body != none, below: theme.spacing * 0.8, label)
  body
}

/// 日期置于左栏。用 timeline.with(width: 22%) 或绝对长度调整列宽。
#let timeline(period, label, body, theme, width: side-width, gap: gutter) = {
  if period == none {
    _stack(label, body, theme)
  } else {
    grid(
      columns: (width, 1fr),
      column-gutter: gap,
      grid.vline(x: 1, stroke: if body != none { 0.6pt + theme.rule }),
      {
        // 节点与日期只出现一次，竖线由网格负责跨页续接。
        place(right + top, dx: gap + 0.38em, dy: -0.02em, box(
          width: 0.76em, height: 0.96em, fill: white,
          align(center + horizon, circle(radius: 0.2em, fill: theme.accent)),
        ))
        pad(top: 0.08em, period)
      },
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
      align(right, pad(top: 0.08em, period)),
    )
  }
  _stack(row, body, theme)
}
