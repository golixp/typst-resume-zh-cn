#import "icons.typ": contact-icon
#import "layout.typ": side-width, gutter

#let _contact(theme, item) = box({
  if type(item) == dictionary {
    let name = item.at("icon", default: none)
    if theme.icons != none and name != none {
      contact-icon(name, theme.icons, theme.accent)
      h(0.35em)
    }
    let url = item.at("link", default: none)
    if url == none { item.content } else { link(url, item.content) }
  } else {
    item
  }
})

// 仅在两组信息都能完整放下时并排，否则让联系方式在姓名下方自然折行。
#let _profile(theme, identity, contacts) = {
  if contacts.len() == 0 { return identity }
  let items = contacts.map(item => _contact(theme, item))
  let contact-text = text.with(size: 0.94em, fill: theme.secondary)
  let group = contact-text(grid(
    columns: if items.len() <= 3 { (auto,) } else { (auto, auto) },
    column-gutter: 2em, row-gutter: theme.spacing * 1.08,
    ..items,
  ))
  layout(region => {
    if items.len() <= 4 and measure(identity).width + measure(group).width + 2em.to-absolute() <= region.width {
      grid(columns: (1fr, auto), align: horizon, column-gutter: 2em, identity, group)
    } else {
      identity
      v(theme.spacing, weak: true)
      contact-text(items.join(h(1.2em, weak: true)))
    }
  })
}

/// 用 path 在用户文档中定位照片，也可传入自定义排版的内容。
#let header(theme, name, role: none, contacts: (), photo: none, photo-width: 2.5cm) = {
  set par(justify: false)
  show link: set text(fill: theme.secondary)
  let identity = {
    text(font: theme.display-font, size: 2.7em, weight: 800, fill: theme.strong, tracking: 0.14em, name)
    if role != none {
      v(theme.spacing * 1.15, weak: true)
      text(size: 1.12em, fill: theme.accent, tracking: 0.05em, weight: "medium", role)
    }
  }
  let info = _profile(theme, identity, contacts)
  block(width: 100%, breakable: false, {
    if photo == none {
      info
    } else {
      assert(type(photo) in (path, content), message: "photo 请传入 path(\"photo.jpg\") 或 Typst 内容")
      grid(
        columns: (1fr, photo-width), column-gutter: 1.2em, align: horizon,
        info,
        if type(photo) == path { image(photo, width: 100%) } else { photo },
      )
    }
    v(theme.spacing * (if photo == none { 1.45 } else { 0.82 }), weak: true)
    (theme.divider)(theme)
  })
}

#let _tags(theme, items) = {
  items.map(item => box(
    fill: theme.accent.lighten(93%),
    radius: 0.2em,
    inset: (x: 0.5em, y: 0.18em),
    text(size: 0.86em, fill: theme.accent, weight: "medium", item),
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
) = {
  assert(title != none, message: "entry 缺少 title，请填写条目标题")
  let date = if period != none {
    text(size: 0.9em, weight: "medium", fill: theme.secondary, number-width: "tabular", period)
  }
  let label = {
    set par(justify: false)
    let name = text(size: 1.13em, weight: "bold", fill: theme.strong, title)
    if link == none {
      name
    } else {
      std.link(link, {
        name
        if theme.icons != none {
          h(0.32em)
          text(size: 0.86em, fill: theme.accent)[↗]
        }
      })
    }
    if subtitle != none {
      h(0.82em, weak: true)
      box({
        box(height: 0.8em, width: 0.6pt, fill: theme.secondary.lighten(55%))
        h(0.82em)
        text(fill: theme.secondary, size: 0.97em, weight: "medium", subtitle)
      })
    }
    if location != none {
      h(1fr)
      box(text(size: 0.9em, fill: theme.secondary, location))
    }
    if tags.len() > 0 {
      v(theme.spacing * 0.87, weak: true)
      _tags(theme, tags)
    }
  }
  block(
    above: theme.spacing * 1.4,
    below: theme.spacing,
    breakable: true,
    (theme.entry)(date, label, body, theme),
  )
}

/// 技能直接写成字符串或 Typst 内容，熟练度可随名称一起填写。
#let skills(theme, category, items, width: side-width) = {
  if items.len() == 0 { return }
  let row = items.map(item => {
    assert(type(item) in (str, content), message: "请用字符串或 Typst 内容填写技能，例如 [Go（熟练）]")
    box(item)
  })
  set par(justify: false)
  block(above: theme.spacing * 0.9, below: theme.spacing * 0.9, grid(
    columns: (width, 1fr),
    column-gutter: 2 * gutter,
    text(fill: theme.secondary, weight: "bold", category),
    // 多行时用空白分组，避免行首或行尾遗留分隔点。
    layout(region => {
      let inline = row.join(h(0.5em) + text(fill: theme.accent, [·]) + h(0.5em))
      if measure(inline).width <= region.width { inline }
      else { row.join(h(1.25em, weak: true)) }
    }),
  ))
}
