#import "icons.typ": contact-icon
#import "layout.typ": side-width, timeline-grid

#let _contact(theme, item) = box({
  if type(item) == dictionary {
    let name = item.at("icon", default: none)
    if theme.icons != none and name != none {
      let icon = contact-icon(name, theme.icons, theme.accent)
      if theme.name == "classic" {
        box(radius: 100%, fill: theme.accent.lighten(91%), inset: 0.32em, icon)
        h(0.48em)
      } else {
        icon
        h(0.35em)
      }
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
    column-gutter: theme.header.contact-columns, row-gutter: theme.spacing * theme.header.contact-rows,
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
  let style = theme.header
  let identity = {
    text(
      font: theme.display-font, size: style.name-size, tracking: style.name-tracking,
      weight: 800, fill: theme.strong, name,
    )
    if role != none {
      v(theme.spacing * style.role-gap, weak: true)
      text(size: 1.12em, fill: theme.accent, tracking: style.role-tracking, weight: "medium", role)
    }
  }
  let info = _profile(theme, identity, contacts)
  block(width: 100%, breakable: false, {
    if photo == none {
      info
    } else {
      assert(type(photo) in (path, content), message: "photo 请传入 path(\"photo.jpg\") 或 Typst 内容")
      grid(
        columns: (1fr, photo-width), column-gutter: style.photo-gap, align: horizon,
        info,
        if type(photo) == path { image(photo, width: 100%) } else { photo },
      )
    }
    v(theme.spacing * (if photo == none { style.divider-gap } else { 0.82 }), weak: true)
    (theme.divider)(theme)
  })
}

#let _tags(theme, items) = {
  if items.len() == 0 { return none }
  let classic = theme.name == "classic"
  items.map(item => box(
    fill: theme.accent.lighten(if classic { 91% } else { 93% }),
    radius: 0.2em,
    inset: if classic { (x: 0.45em, y: 0.28em) } else { (x: 0.5em, y: 0.18em) },
    text(size: 0.86em, fill: theme.accent, weight: "medium", item),
  )).join(h(0.4em, weak: true))
}

#let _label(theme, name, subtitle, location) = {
  set par(justify: false)
  let classic = theme.name == "classic"
  let sub = if subtitle != none {
    text(fill: theme.secondary, size: if classic { 1em } else { 0.97em }, weight: "medium", subtitle)
  }
  let city = if location != none {
    box(text(size: 0.9em, fill: theme.secondary, {
      if classic and theme.icons != none {
        contact-icon("location", theme.icons, theme.secondary)
        h(0.28em)
      }
      location
    }))
  }
  let row = {
    name
    if sub != none {
      h(0.82em, weak: true)
      box({
        box(height: 0.8em, width: 0.6pt, fill: theme.secondary.lighten(55%))
        h(0.82em)
        sub
      })
    }
  }
  let with-city(line) = {
    line
    if city != none { h(1fr); city }
  }
  if not classic or sub == none { return with-city(row) }

  // 一行放不下时，副标题单独成行，行首不留分隔线。
  layout(region => {
    let room = region.width
    if city != none { room -= measure(city).width + 0.82em.to-absolute() }
    if measure(row).width <= room {
      with-city(row)
    } else if measure(name).width <= room {
      with-city(name)
      v(theme.spacing * 0.7, weak: true)
      sub
    } else {
      name
      v(theme.spacing * 0.7, weak: true)
      with-city(sub)
    }
  })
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
  let classic = theme.name == "classic"
  let (title-size, gap) = if not classic {
    (1.13em, 1.4)
  } else if body == none {
    (1.1em, 1.12)
  } else {
    (1.2em, 1.6)
  }
  let date = if period != none {
    text(
      size: if classic { 0.92em } else { 0.9em }, weight: "medium",
      fill: theme.secondary, number-width: "tabular", period,
    )
  }
  let name = text(size: title-size, weight: "bold", fill: theme.strong, title)
  if link != none {
    name = std.link(link, {
      name
      if theme.icons != none {
        h(0.32em)
        text(size: 0.86em, fill: theme.accent)[↗]
      }
    })
  }
  let label = _label(theme, name, subtitle, location)
  block(
    above: theme.spacing * gap,
    below: theme.spacing,
    breakable: true,
    (theme.entry)(date, label, _tags(theme, tags), body, theme),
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
  let classic = theme.name == "classic"
  let gap = theme.spacing * (if classic { 1.13 } else { 0.9 })
  let separator = if classic {
    h(0.75em) + box(baseline: -0.26em, circle(radius: 0.09em, fill: theme.accent)) + h(0.75em)
  } else {
    h(0.5em) + text(fill: theme.accent, [·]) + h(0.5em)
  }
  // 多行时用空白分组，避免行首或行尾遗留分隔点。
  let values = layout(region => {
    let inline = row.join(separator)
    if measure(inline).width <= region.width { inline }
    else { row.join(h(1.25em, weak: true)) }
  })
  block(above: gap, below: gap, {
    if classic {
      timeline-grid(
        width: width, stroke: 0.11em + theme.rule,
        align(right, text(fill: theme.strong, weight: "medium", tracking: 0.025em, category)),
        values,
      )
    } else {
      grid(
        columns: (width, 1fr), column-gutter: 2em,
        text(fill: theme.secondary, weight: "bold", category), values,
      )
    }
  })
}
