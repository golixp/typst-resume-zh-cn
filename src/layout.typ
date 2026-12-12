// 默认网格的正文起点也用于页眉分割线、章节横线和技能列。
#let side-width = 19%
#let gutter = 1em
#let body-start = side-width + 2 * gutter

// 仅将标题与首段保持在一起，让正文能自然跨页。
#let _stack(label, body, theme) = {
  block(sticky: body != none, below: theme.spacing * 0.8, label)
  body
}

// 日期在左栏，正文与章节横线共用同一个起点。
#let timeline-entry(period, label, body, theme) = {
  if period == none {
    _stack(label, body, theme)
  } else {
    grid(
      columns: (side-width, 1fr),
      column-gutter: gutter,
      grid.vline(x: 1, stroke: if body != none { 0.6pt + theme.rule }),
      {
        // 节点与日期只出现一次，竖线由网格负责跨页续接。
        place(right + top, dx: gutter + 0.38em, dy: -0.02em, context box(
          width: 0.76em, height: 0.96em,
          fill: if page.fill in (auto, none) { white } else { page.fill },
          align(center + horizon, circle(radius: 0.2em, fill: theme.accent)),
        ))
        pad(top: 0.08em, period)
      },
      grid.cell(inset: (left: gutter), _stack(label, body, theme)),
    )
  }
}

// 日期在标题右侧，正文使用整行宽度。
#let inline-entry(period, label, body, theme) = {
  let row = if period == none {
    label
  } else {
    grid(
      columns: (1fr, auto),
      column-gutter: gutter,
      label,
      align(right, pad(top: 0.08em, period)),
    )
  }
  _stack(row, body, theme)
}
