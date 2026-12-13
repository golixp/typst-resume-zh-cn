#import "../lib.typ": resume

#let pos = label => locate(label).position()
#let project = "https://example.org/studio"
#let accent = rgb("#903459")
#let check-font = context assert.eq(text.font, ("google sans", "noto sans", "noto sans cjk sc"))
#let check-display = context {
  assert.eq(text.font, ("google sans", "lxgw 975 yuan sc 400w", "noto sans", "noto sans cjk sc"))
  assert.eq(text.weight, "bold")
}
#let check-title = context {
  check-font
  assert.eq(text.fill, rgb("#112e5b"))
  assert.eq(text.weight, "bold")
}
#show regex("↗"): it => context [#metadata(text.fill)<arrow>#it]

// 真实链接覆盖标题，只有箭头使用强调色。日期对齐，过宽的标签移至下一行。
#resume(theme: "bloom", accent: accent, data: (
  profile: (name: [#check-display#box[林青]<person>], role: [#check-font 设计师]),
  summary: [#check-font#box[专注信息设计。]<intro>],
  sections: ((
    id: "work", title: [#check-display 项目经历], items: (
      (title: [#check-title#box[设计工作室]<plain>], period: [#box(width: 3cm)[2026]<year>]),
      (
        title: [#check-title#box(width: 10cm)[城市导览]<linked>], link: project,
        period: [#box(width: 3cm)[2025]<date>], tags: ([#box(width: 5cm)[Figma]<tag>],),
      ),
      (
        title: [#box(width: 15cm)[长项目名]<long>], subtitle: [#box[设计师]<role>],
        period: [#box(width: 3cm)[2024]<next>],
      ),
    ),
  ),),
))
#context {
  assert(pos(<person>).y < pos(<intro>).y)
  assert.eq(pos(<plain>).x, pos(<linked>).x)
  assert.eq(pos(<year>).x, pos(<date>).x)
  assert(pos(<date>).y < pos(<tag>).y)
  assert(pos(<long>).y < pos(<role>).y)
  assert.eq(pos(<role>).x, pos(<long>).x)
  assert.eq(pos(<next>).x, pos(<date>).x)
  assert(calc.abs(pos(<next>).y - pos(<role>).y) < 2pt)
  assert.eq(query(<arrow>).map(it => it.value), (accent,))
  assert.eq(query(selector(link).before(here())).map(it => it.dest), (project,))
  assert.eq(query(selector(image).before(here())).len(), 2)
}

// 手写模式下关闭图标仍保留可点击的深色标题。窄栏中照片移至姓名上方。
#let (doc, header, entry, skills) = resume(theme: "bloom", icons: none)
#show: doc
#block(width: 7cm, breakable: false)[
  #header([#box[林青]<name>], photo: [#rect(width: 100%, height: 2cm)<photo>])
  = 其他项目
  #entry(title: [#check-title#box(width: 5cm)[作品集]<title>], link: project, period: [#box(width: 3cm)[2024]<period>])
  #skills([#box[工具]<category>], [#box[Git]<value>])
]
#context {
  assert(pos(<photo>).y < pos(<name>).y)
  assert(pos(<period>).y > pos(<title>).y)
  assert(pos(<category>).y < pos(<value>).y)
  assert.eq(query(link).map(it => it.dest), (project, project))
  assert.eq(query(<arrow>).len(), 1)
  assert.eq(query(selector(image).before(here())).len(), 2)
}

// 改名或同名的章节仍按 id 区分。装饰不进入标题正文和 PDF 书签。
#let ids = ("experience", "open-source", "skills", "education", "other", "work", "projects")
#let sections = ids.map(id => (id: id, title: [Section], items: ("Item",)))
#metadata(none) <marks-start>
#resume(theme: "bloom", data: (sections: sections,))
#context {
  let marks = query(selector(image).after(<marks-start>))
  assert.eq(marks.len(), ids.len())
  assert(marks.all(it => it.alt == ""))
  let (experience, open-source, skills, education, other, work, projects) = marks.map(it => it.source)
  assert.eq((experience, open-source, skills, education, other).dedup().len(), 5)
  assert.eq(work, experience)
  assert.eq(projects, open-source)
  let headings = query(selector(heading).after(<marks-start>))
  assert.eq(headings.map(it => it.body), ([Section],) * ids.len())
}
