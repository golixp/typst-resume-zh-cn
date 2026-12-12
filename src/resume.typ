#import "theme.typ": document
#import "layout.typ": timeline
#import "components.typ" as components

/// 创建相互独立的简历样式。只需解构实际使用的函数。
#let resume(
  layout: timeline,
  accent: rgb("#106562"),
  secondary: rgb("#526371"),
  font: auto,
  display-font: auto,
  mono: ("Noto Sans Mono", "Noto Sans CJK SC"),
  size: 10.5pt,
  margin: (x: 1.7cm, top: 1.75cm, bottom: 1.4cm),
  leading: 0.79em,
  spacing: 0.95em,
  justify: false,
  icons: "builtin",
) = {
  assert(type(layout) == function, message: "layout 需要布局函数，例如 timeline 或 compact")
  assert(icons in ("builtin", "nerd", none), message: "icons 需要 \"builtin\"、\"nerd\" 或 none")

  // 默认用宋体题字。只指定 font 时标题也沿用用户的字体栈。
  let theme = (
    layout: layout,
    accent: accent,
    secondary: secondary,
    ink: rgb("#263441"),
    strong: rgb("#132f3e"),
    rule: accent.lighten(68%),
    font: if font == auto { ("Noto Sans", "Noto Sans CJK SC") } else { font },
    display-font: if display-font != auto { display-font }
      else if font == auto { "Noto Serif CJK SC" }
      else { font },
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
