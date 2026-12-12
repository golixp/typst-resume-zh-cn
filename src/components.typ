#import "icons.typ": render-icon

#let icon(theme, name, color: auto, size: 1em) = render-icon(
  name,
  mode: theme.icons,
  color: if color == auto { theme.accent } else { color },
  size: size,
)

// 图标和间距同时消失，关闭图标不影响联系方式和技能名称。
#let _prefix(theme, item) = {
  let name = item.at("icon", default: none)
  if theme.icons != none and name != none {
    icon(theme, name)
    h(0.3em)
  }
}

#let _contact(theme, item) = box({
  if type(item) == dictionary {
    _prefix(theme, item)
    let url = item.at("link", default: none)
    if url == none { item.content } else { link(url, item.content) }
  } else {
    item
  }
})

/// 照片由调用者构造，图片路径始终相对用户的文档解析。
#let header(theme, name, role: none, contacts: (), photo: none, photo-width: 2.5cm) = {
  let info = {
    set par(justify: false)
    text(size: 2em, weight: "bold", name)
    if role != none {
      h(0.95em)
      text(size: 1.12em, fill: theme.accent, weight: "medium", role)
    }
    if contacts.len() > 0 {
      v(theme.spacing, weak: true)
      text(size: 0.94em, fill: theme.secondary, contacts.map(item => _contact(theme, item)).join(
        h(1.2em, weak: true),
      ))
    }
  }
  if photo == none {
    block(info)
  } else {
    grid(
      columns: (1fr, photo-width),
      column-gutter: 1em,
      align(horizon, info),
      box(width: photo-width, photo),
    )
  }
}

#let render-tags(theme, items) = {
  set par(justify: false)
  items.map(item => box(
    fill: theme.accent.lighten(92%),
    radius: 0.2em,
    inset: (x: 0.5em, y: 0.18em),
    text(size: 0.86em, fill: theme.accent, item),
  )).join(h(0.4em, weak: true))
}

/// 命名参数也可从字典展开，手写和循环渲染共用同一套字段。
#let entry(
  theme,
  title: none,
  subtitle: none,
  period: none,
  location: none,
  link: none,
  tags: (),
  body: none,
  layout: auto,
) = {
  assert(title != none, message: "entry 缺少 title，请填写条目标题")
  let date = if period != none {
    text(size: 0.9em, fill: theme.secondary, period)
  }
  let label = {
    set par(justify: false)
    let name = text(size: 1.05em, weight: "bold", title)
    if link == none { name } else { std.link(link, name) }
    if subtitle != none {
      h(0.7em)
      text(fill: theme.accent, weight: "medium", subtitle)
    }
    if location != none {
      h(0.7em)
      text(size: 0.9em, fill: theme.secondary, location)
    }
    if tags.len() > 0 {
      v(theme.spacing * 0.6, weak: true)
      render-tags(theme, tags)
    }
  }
  let render = if layout == auto { theme.layout } else { layout }
  block(
    above: theme.spacing * 1.2,
    below: theme.spacing,
    breakable: true,
    render(date, label, body, theme),
  )
}

/// 单个技能可以是普通文本、Typst 内容，或包含 name / icon / level 的记录。
#let skills(theme, category, items, width: 19%) = {
  if items.len() == 0 { return }
  let row = items.map(item => box({
    if type(item) == dictionary {
      _prefix(theme, item)
      item.name
      let level = item.at("level", default: none)
      if level not in (none, "") {
        text(size: 0.9em, fill: theme.secondary, [（#level）])
      }
    } else {
      item
    }
  }))
  set par(justify: false)
  block(above: theme.spacing * 0.7, below: theme.spacing * 0.7, grid(
    columns: (width, 1fr),
    column-gutter: 1.7em,
    strong(category),
    row.join([、]),
  ))
}
