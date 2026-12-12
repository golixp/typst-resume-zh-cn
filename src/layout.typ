// 默认网格的正文起点也用于页眉分割线、章节横线和技能列。
#let side-width = 19%
#let gutter = 1.15em
#let body-start = side-width + 2 * gutter

// 时间轴与技能分隔线使用同一条网格线，随内容高度伸展。
#let timeline-grid(side, main, width: side-width, stroke: none) = grid(
  columns: (width, 1fr), column-gutter: gutter,
  grid.vline(x: 1, stroke: stroke),
  side, grid.cell(inset: (left: gutter), main),
)

#let _tagged(line, tags, theme) = {
  set par(justify: false)
  line
  if tags != none {
    v(theme.spacing * 0.87, weak: true)
    set par(leading: theme.leading * 0.5) if theme.name == "classic"
    tags
  }
}

// 仅将标题与首段保持在一起，让正文能自然跨页。
#let _stack(label, body, gap) = {
  block(sticky: body != none, below: gap, label)
  body
}

// 日期在左栏，正文与章节横线共用同一个起点。
#let timeline-entry(period, label, tags, body, theme) = {
  if period == none {
    return _stack(_tagged(label, tags, theme), body, theme.spacing)
  }
  layout(region => {
    // 只把能完整放在一行的标签移到日期下面，其余留在较宽的标题栏。
    let beside = tags != none and body != none and measure(tags).width <= region.width * side-width
    let date = {
      // 日期范围换行时，保持同一组年月完整。
      show regex("\\d{4} *年 *\\d{1,2} *月"): it => box(text(spacing: 0.15em, it))
      period
    }
    timeline-grid(
      stroke: if body != none { 0.6pt + theme.rule },
      {
        // 节点与日期只出现一次，竖线由网格负责跨页续接。
        place(right + top, dx: gutter + 0.4em, dy: -0.06em, box(
          width: 0.8em, height: 1em,
          fill: if page.fill in (auto, none) { white } else { page.fill },
          align(center + horizon, circle(
            radius: 0.29em, fill: theme.accent, stroke: 0.16em + theme.accent.lighten(83%),
          )),
        ))
        align(right, pad(top: 0.1em, _tagged(date, if beside { tags }, theme)))
      },
      _stack(_tagged(label, if not beside { tags }, theme), body, theme.spacing),
    )
  })
}

// 日期在标题右侧，正文使用整行宽度。
#let inline-entry(period, label, tags, body, theme) = {
  let label = _tagged(label, tags, theme)
  let row = if period == none {
    label
  } else {
    grid(
      columns: (1fr, auto),
      column-gutter: 1em,
      label,
      align(right, pad(top: 0.08em, period)),
    )
  }
  _stack(row, body, theme.spacing * 0.8)
}
