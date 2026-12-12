#import "theme.typ": document
#import "layout.typ": timeline
#import "components.typ" as components

/// 创建相互独立的简历样式。只需解构实际使用的函数。
#let resume(
  layout: timeline,
  accent: rgb("#15556b"),
  secondary: rgb("#515f6b"),
  font: ("Noto Sans", "Noto Sans CJK SC"),
  mono: ("Noto Sans Mono", "Noto Sans CJK SC"),
  size: 10.5pt,
  margin: (x: 1.6cm, y: 1.35cm),
  leading: 0.67em,
  spacing: 0.95em,
  justify: false,
  icons: "builtin",
) = {
  assert(type(layout) == function, message: "layout 需要布局函数，例如 timeline 或 compact")
  assert(icons in ("builtin", "nerd", none), message: "icons 需要 \"builtin\"、\"nerd\" 或 none")
  let theme = (
    layout: layout,
    accent: accent,
    secondary: secondary,
    font: font,
    mono: mono,
    size: size,
    margin: margin,
    leading: leading,
    spacing: spacing,
    justify: justify,
    icons: icons,
  )
  (
    doc: document.with(theme),
    header: components.header.with(theme),
    entry: components.entry.with(theme),
    skills: components.skills.with(theme),
    tags: components.render-tags.with(theme),
    icon: components.icon.with(theme),
  )
}
