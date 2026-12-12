#import "base.typ": defaults, document, flow, heading-block
#import "../shared/components.typ": balanced-row, contact, inline-items, portrait
#import "../shared/entries.typ": linked-title, stack

#let _document(theme, body) = {
  set list(
    marker: box(baseline: -0.24em, circle(radius: 0.13em, fill: theme.accent)),
    body-indent: 0.64em, spacing: theme.leading * 1.16,
  )
  show strong: set text(fill: theme.strong)
  document(theme, body)
}

#let _identity(theme, person) = {
  let (name, role, details, photo, ..) = person
  let size = if photo == none { theme.name-size } else { theme.name-size * 0.84 }
  let display(size) = {
    set par(leading: 0.48em)
    text(font: theme.display-font, size: size, weight: 700, fill: theme.strong, {
      show regex("\\p{Han}+"): set text(tracking: theme.name-tracking)
      name
    })
  }
  layout(region => {
    let width = measure(display(size)).width
    let scale = if width > region.width { calc.max(0.72, region.width / width) } else { 1 }
    display(size * scale)
  })
  if role == none and details.len() == 0 { return }
  v(theme.spacing * (if photo == none { theme.role-gap } else { 1.16 }), weak: true)
  set text(fill: theme.secondary)
  let dot = (theme.separator)(theme)
  let job = if role != none {
    text(size: 1.14em, weight: "medium", tracking: theme.role-tracking, fill: theme.accent, role)
  }
  // 放不下时让职位独占一行，城市、年限等补充信息单独折行。
  layout(region => {
    let line = (job, ..details).filter(x => x != none).join(dot)
    if measure(line).width <= region.width { return line }
    job
    if details.len() > 0 {
      v(theme.spacing * 0.8, weak: true)
      balanced-row(details, dot)
    }
  })
}

#let _panel(theme, body) = block(
  width: 100%, fill: white, stroke: 0.65pt + theme.rule, radius: 1em,
  inset: (x: 1.5em, y: 1.35em), above: theme.spacing * 1.62, body,
)

#let _header(theme, person, summary: none) = {
  set par(justify: false)
  let has-photo = person != none and person.photo != none
  let has-lead = summary not in (none, "", [])
  let contacts = if person != none { person.contacts } else { () }
  let info = if person != none { _identity(theme, person) }
  let intro = {
    if has-lead {
      set text(size: 1.09em, weight: 500, font: theme.display-font, fill: theme.strong)
      set par(leading: 0.78em, linebreaks: "optimized")
      // 短简介跟随页头居中，换行后各行左对齐。
      block(align(start, summary))
    }
    if contacts.len() > 0 {
      v(theme.spacing * 1.16, weak: true)
      set text(size: 0.94em, fill: theme.secondary)
      show link: set text(fill: theme.secondary)
      let gap = if has-photo { 1.35em } else { theme.contact-columns }
      balanced-row(contacts.map(c => contact(theme, c)), h(gap), first-align: left)
    }
  }
  if not has-photo {
    set align(center)
    info
    if has-lead { _panel(theme, intro) } else { intro }
    return
  }

  // 照片与整组信息并排，避免照片单独撑高姓名行。
  let width = if person.photo-width == auto { theme.photo-width } else { person.photo-width }
  let bio = {
    info
    if has-lead { v(theme.spacing * 1.04, weak: true) }
    intro
  }
  _panel(theme, layout(region => {
    let photo-width = measure(box(width: width), width: region.width).width
    if region.width < photo-width + (theme.photo-gap + 20em).to-absolute() {
      align(center, block(width: width, below: theme.spacing * 1.5, portrait(person.photo)))
      align(center, bio)
    } else {
      grid(columns: (1fr, width), column-gutter: theme.photo-gap, align: left + horizon,
        bio, portrait(person.photo))
    }
  }))
}

#let _layout(theme, data, render) = {
  // 自定义 header 时由调用方处理联系方式，简介仍按输入顺序输出。
  if theme.header != _header { return flow(theme, data, render) }
  _header(theme, data.profile, summary: data.summary)
  for group in data.sections { (render.section)(group) }
}

#let _section(theme, title) = {
  set par(justify: false)
  let label = text(
    font: theme.display-font, size: 1.5em, weight: 700, fill: theme.strong, tracking: 0.035em, title,
  )
  heading-block(theme, layout(region => {
    if measure(label).width + 6em.to-absolute() > region.width { return label }
    grid(columns: (auto, 1fr), column-gutter: 1.15em, align: horizon,
      label, line(length: 100%, stroke: 0.6pt + theme.rule))
  }), above: 2.28, below: 1.42)
}

#let _tags(theme, tags) = tags.map(tag => box(
  inset: theme.tag-inset, radius: 0.34em, baseline: -0.035em,
  stroke: 0.55pt + theme.rule, fill: white, text(size: 0.86em, fill: theme.secondary, tag),
)).join(h(0.45em, weak: true))

// 优先留出日期的宽度。副标题与标签按组换行，过长的标题可独占一行。
#let _title(theme, item, width) = {
  set par(justify: false)
  let name = linked-title(theme, item, 1.18em)
  let details = (item.subtitle, item.location).filter(value => value != none)
  let meta = if details.len() > 0 {
    text(size: 0.96em, fill: theme.secondary, details.join((theme.separator)(theme)))
  }
  let tags = if item.tags.len() > 0 { _tags(theme, item.tags) }
  let date = if item.period != none {
    text(size: 0.94em, number-width: "tabular", fill: theme.secondary, item.period)
  }
  let room = width
  if date != none { room -= measure(date).width + 1em.to-absolute() }
  let first = name
  let rest = ()
  for value in (meta, tags).filter(x => x != none) {
    let line = first + h(1em) + value
    if rest.len() == 0 and measure(line).width <= room { first = line }
    else { rest.push(value) }
  }
  let gap = theme.spacing * 0.8
  first
  if date != none {
    if measure(first).width > room {
      v(gap, weak: true)
      if rest.len() > 0 and measure(rest.first()).width <= room { rest.remove(0) }
    }
    h(1fr)
    date
  }
  if rest.len() > 0 {
    v(gap, weak: true)
    rest.join(h(1em, weak: true))
  }
}

#let _entry(theme, item) = {
  let title = layout(region => _title(theme, item, region.width))
  block(above: theme.spacing * 1.74, below: theme.spacing, stack(title, item.body, theme.spacing))
}

#let _skills(theme, group) = {
  set par(justify: false)
  let label = text(weight: "medium", fill: theme.strong, group.category)
  let values = if type(group.items) == array { inline-items(theme, group.items) } else { group.items }
  block(spacing: theme.spacing * 1.18, layout(region => {
    if group.width == auto and region.width < 20em.to-absolute() {
      return stack(label, values, theme.spacing * 0.75)
    }
    let width = if group.width == auto { theme.side-width } else { group.width }
    grid(columns: (width, 1fr), column-gutter: 1.55em, label, values)
  }))
}

#let clay = (
  ..defaults,
  accent: rgb("#b54f32"), secondary: rgb("#625f59"), rule: rgb("#dcd9d0"),
  strong: rgb("#252420"), ink: rgb("#383731"), background: rgb("#faf9f6"),
  display-font: ("Libertinus Serif", "Noto Serif CJK SC"),
  leading: 0.92em, spacing: 1.05em, margin: (x: 2.05cm, top: 1.9cm, bottom: 1.6cm),
  name-size: 3.14em, name-tracking: 0.14em, role-tracking: 0.04em, role-gap: 1.48,
  contact-columns: 2.55em, side-width: 5.6em, photo-gap: 1.65em,
  tag-inset: (x: 0.58em, top: 0.27em, bottom: 0.39em),
  separator: t => h(0.68em) + box(baseline: -0.26em, circle(radius: 0.09em, fill: t.secondary.lighten(36%))) + h(0.68em),
  decorate-icon: (t, icon) => { icon; h(0.46em) },
  layout: _layout, document: _document, header: _header, section: _section, entry: _entry, skills: _skills,
)
