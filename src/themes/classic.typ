#import "base.typ": defaults, document, heading-block
#import "../shared/components.typ": inline-items
#import "../shared/entries.typ": parts, tagged, stack

#let _document(theme, body) = {
  set list(
    marker: box(baseline: -0.3em, rect(width: 0.46em, height: 0.09em, fill: theme.accent)),
    body-indent: 0.55em, spacing: theme.leading * 1.08,
  )
  show strong: set text(fill: theme.accent)
  document(theme, body)
}

// 时间轴、技能列、页眉和章节分割线共用同一组尺寸。
#let _body-start(theme) = theme.side-width + 2 * theme.gutter

#let _absolute(width, region) = {
  let rel = width + 0% + 0pt
  rel.ratio * region.width + rel.length.to-absolute()
}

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
      _absolute(_body-start(theme), region),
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
  columns: (_body-start(theme), 1fr), align: horizon,
  line(length: 100%, stroke: 2.6pt + theme.accent),
  line(length: 100%, stroke: 0.8pt + theme.rule),
)

// 时间轴与技能分隔线使用同一条网格线，随内容高度伸展。
#let _timeline-grid(theme, side, main, width: auto, stroke: none) = grid(
  columns: (if width == auto { theme.side-width } else { width }, 1fr), column-gutter: theme.gutter,
  grid.vline(x: 1, stroke: stroke),
  side, grid.cell(inset: (left: theme.gutter), main),
)

// 日期在左栏，正文与章节横线共用同一个起点。
#let _timeline(theme, period, label, tags, body) = {
  if period == none {
    return stack(tagged(label, tags, theme), body, theme.spacing)
  }
  layout(region => {
    // 只把能完整放在一行的标签移到日期下面，其余留在较宽的标题栏。
    let width = _absolute(theme.side-width, region)
    let beside = tags != none and body != none and measure(tags).width <= width
    let date = {
      // 日期范围换行时，保持同一组年月完整。
      show regex("\\d{4} *年 *\\d{1,2} *月"): it => box(text(spacing: 0.15em, it))
      period
    }
    _timeline-grid(
      theme,
      stroke: if body != none { 0.6pt + theme.rule },
      {
        // 节点与日期只出现一次，竖线由网格负责跨页续接。
        place(right + top, dx: theme.gutter + 0.4em, dy: -0.06em, box(
          width: 0.8em, height: 1em,
          fill: if page.fill in (auto, none) { white } else { page.fill },
          align(center + horizon, circle(
            radius: 0.29em, fill: theme.accent, stroke: 0.16em + theme.accent.lighten(83%),
          )),
        ))
        align(right, pad(top: 0.1em, tagged(date, if beside { tags }, theme)))
      },
      stack(tagged(label, if not beside { tags }, theme), body, theme.spacing),
    )
  })
}

#let _entry(theme, item) = {
  let (title-size, gap) = if item.body == none { (1.1em, 1.12) } else { (1.2em, 1.6) }
  let (period, label, tags) = parts(
    theme, item, title-size: title-size, period-size: 0.92em, subtitle-size: 1em,
    location-icon: true, wrap-subtitle: true,
  )
  block(
    above: theme.spacing * gap, below: theme.spacing, breakable: true,
    _timeline(theme, period, label, tags, item.body),
  )
}

#let _skills(theme, group) = {
  set par(justify: false)
  let gap = theme.spacing * 1.13
  let values = if type(group.items) == array { inline-items(theme, group.items) } else { group.items }
  block(above: gap, below: gap, _timeline-grid(
    theme, width: group.width, stroke: 0.11em + theme.rule,
    align(right, text(fill: theme.strong, weight: "medium", tracking: 0.025em, group.category)),
    values,
  ))
}

#let classic = (
  ..defaults,
  accent: rgb("#106562"), secondary: rgb("#526371"),
  ink: rgb("#263441"), strong: rgb("#132f3e"),
  name-size: 3.32em, name-tracking: 0.18em, role-tracking: 0.095em,
  role-gap: 1.36, divider-gap: 1.82, photo-gap: 2.5em,
  contact-columns: 2.25em, contact-rows: 0.74, four-contact-columns: (2, 1),
  gutter: 1.15em, tag-inset: (x: 0.45em, y: 0.28em), tag-lighten: 91%, tag-leading: 0.5,
  decorate-icon: (theme, icon) => {
    box(radius: 100%, fill: theme.accent.lighten(91%), inset: 0.32em, icon)
    h(0.48em)
  },
  separator: theme => h(0.75em) + box(baseline: -0.26em, circle(radius: 0.09em, fill: theme.accent)) + h(0.75em),
  document: _document, entry: _entry, skills: _skills, divider: _split-line,
  section: (theme, title) => heading-block(theme, _ruled(theme, title), above: 2.1, below: 1.3),
)
