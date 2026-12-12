#import "base.typ": defaults, heading-block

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

#let clay = (
  ..defaults,
  accent: rgb("#ad4e30"), secondary: rgb("#655f58"),
  ink: rgb("#37342f"), strong: rgb("#26231f"), background: rgb("#faf9f5"),
  leading: 0.86em, spacing: 1.06em,
  section: (theme, title) => heading-block(theme, _starred(theme, title)),
  divider: theme => line(length: 100%, stroke: 0.75pt + theme.rule),
)
