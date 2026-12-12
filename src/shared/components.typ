#import "icons.typ": contact-icon

#let contact(theme, item) = {
  if type(item) == dictionary {
    let name = item.at("icon", default: none)
    if theme.icons != none and name != none {
      let icon = contact-icon(name, theme.icons, theme.accent)
      (theme.decorate-icon)(theme, icon)
    }
    let url = item.at("link", default: none)
    if url == none { item.content } else { link(url, item.content) }
  } else {
    item
  }
}

// 仅在两组信息都能完整放下时并排，否则让联系方式在姓名下方自然折行。
#let _profile(theme, identity, contacts) = {
  if contacts.len() == 0 { return identity }
  let items = contacts.map(item => box(contact(theme, item)))
  let contact-text = text.with(size: 0.94em, fill: theme.secondary)
  let choices = if items.len() < 4 { (1,) }
    else if items.len() > 4 { () }
    else { theme.four-contact-columns }
  layout(region => {
    for columns in choices {
      let group = contact-text(grid(
        columns: columns, column-gutter: theme.contact-columns,
        row-gutter: theme.spacing * theme.contact-rows, ..items,
      ))
      if measure(identity).width + measure(group).width + 2em.to-absolute() <= region.width {
        return grid(columns: (1fr, auto), align: horizon, column-gutter: 2em, identity, group)
      }
    }
    identity
    v(theme.spacing, weak: true)
    contact-text(items.join(h(1.2em, weak: true)))
  })
}

// 补充信息和技能短语共用分隔点。多行时改用空白，避免行首或行尾出现分隔点。
#let inline-items(theme, items) = {
  let row = items.map(item => {
    assert(type(item) in (str, content), message: "每项请填写字符串或 Typst 内容")
    box(item)
  })
  let separator = (theme.separator)(theme)
  layout(region => {
    let inline = row.join(separator)
    if measure(inline).width <= region.width { inline }
    else { row.join(h(1.25em, weak: true)) }
  })
}

#let portrait(photo) = if type(photo) == path { image(photo, width: 100%) } else { photo }

#let header(theme, person) = {
  let (name, role, details, contacts, photo, photo-width) = person
  let width = if photo-width == auto { theme.photo-width } else { photo-width }
  set par(justify: false)
  show link: set text(fill: theme.secondary)
  let identity = {
    text(
      font: theme.display-font, size: theme.name-size, tracking: theme.name-tracking,
      weight: 800, fill: theme.strong, name,
    )
    if role != none {
      v(theme.spacing * theme.role-gap, weak: true)
      text(size: 1.12em, fill: theme.accent, tracking: theme.role-tracking, weight: "medium", role)
    }
    if details.len() > 0 {
      v(theme.spacing * 0.85, weak: true)
      text(size: 0.94em, fill: theme.secondary, inline-items(theme, details))
    }
  }
  let info = _profile(theme, identity, contacts)
  block(width: 100%, breakable: false, {
    if photo == none {
      info
    } else {
      grid(
        columns: (1fr, width), column-gutter: theme.photo-gap, align: horizon,
        info,
        portrait(photo),
      )
    }
    v(theme.spacing * (if photo == none { theme.divider-gap } else { 0.82 }), weak: true)
    (theme.divider)(theme)
  })
}

#let skills(theme, group) = {
  let (category, items, width) = group
  let width = if width == auto { theme.side-width } else { width }
  set par(justify: false)
  let gap = theme.spacing * 0.9
  let values = if type(items) == array { inline-items(theme, items) } else { items }
  block(above: gap, below: gap, grid(
    columns: (width, 1fr), column-gutter: 2em,
    text(fill: theme.secondary, weight: "bold", category), values,
  ))
}
