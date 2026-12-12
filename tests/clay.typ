#import "../lib.typ": resume

#let email = "mailto:lin@example.org"
#let project = "https://example.org/studio"
#let pos = label => locate(label).position()

// 短简介与姓名居中。四项联系方式放不下一行时，各列的图标对齐。
#resume(theme: "clay", data: (
  profile: (
    name: [#box(width: 3cm)[#box[林青]<name>]],
    role: [#context assert.eq(text.fill, rgb("#b54f32"))设计师],
    contacts: (
      (icon: "email", content: [#box(width: 5cm, "lin@example.org")<mail>], link: email),
      (icon: "phone", content: [#box(width: 4cm)[电话]<phone>]),
      (icon: "link", content: [#box(width: 4cm)[主页]<site>]),
      (icon: "website", content: [#box(width: 5cm)[作品集]<portfolio>]),
    ),
  ),
  summary: [#context assert.eq(page.fill, rgb("#faf9f6"))#box(width: 3cm)[#box[专注信息设计。]<lead>]],
  sections: ((
    id: "work", title: [项目经历], items: (
      (
        title: [#box[字体设计]<title>], subtitle: [设计师], link: project,
        tags: ([#box[SVG]<tag>],), period: [#box(width: 3cm)[2025]<date>],
      ),
      // 固定宽度触发折行，避免依赖本机字体。
      (
        title: [#box(width: 10cm)[城市导览]<guide>], subtitle: [#box(width: 5cm)[交互设计]<job>],
        period: [#box(width: 3cm)[2024]<year>], tags: ("Figma",),
      ),
      (
        title: [#box(width: 15cm)[联合展览]<exhibit>], subtitle: [#box[策展人]<curator>],
        period: [#box(width: 3cm)[2023]<wrapped>],
      ),
    ),
  ),),
))
#context {
  assert.eq(pos(<name>).x, pos(<lead>).x)
  assert(pos(<name>).y < pos(<lead>).y and pos(<lead>).y < pos(<mail>).y)
  assert.eq(pos(<mail>).y, pos(<phone>).y)
  assert.eq(pos(<site>).y, pos(<portfolio>).y)
  assert(pos(<site>).y > pos(<mail>).y)
  assert.eq(pos(<mail>).x, pos(<site>).x)
  assert.eq(pos(<phone>).x, pos(<portfolio>).x)
  assert(pos(<title>).x < pos(<tag>).x and pos(<tag>).x < pos(<date>).x)
  assert(pos(<job>).y > pos(<year>).y)
  assert.eq(pos(<job>).x, pos(<guide>).x)
  assert(pos(<wrapped>).y > pos(<exhibit>).y)
  assert.eq(pos(<curator>).x, pos(<exhibit>).x)
  assert.eq(pos(<curator>).y, pos(<wrapped>).y)
  for date in (<year>, <wrapped>) { assert.eq(pos(date).x, pos(<date>).x) }
  assert.eq(query(link).map(it => it.dest), (email, project))
}

// 带照片的页头只使用一次照片，个人资料和简介共用左边界。
#resume(theme: "clay", background: white, icons: none, data: (
  profile: (
    name: [#box[林青]<person>], photo: [#rect(width: 100%, height: 3.5cm)<photo>],
    contacts: ((icon: "phone", content: [#box[电话]<number>]),),
  ),
  summary: [#context assert.eq(page.fill, white)#box[专注信息设计。]<intro>],
))
#context {
  assert.eq(pos(<person>).x, pos(<intro>).x)
  assert.eq(pos(<number>).x, pos(<intro>).x)
  assert(pos(<number>).x < pos(<photo>).x)
  assert.eq(query(<photo>).len(), 1)
  assert.eq(query(image).len(), 4)
}

// 覆盖页头时，简介仍由布局输出一次。
#resume(theme: (base: "clay", header: (t, person) => [#box(person.name)<custom>]),
  data: (profile: (name: "Lin"), summary: [#box[简介]<summary>]),
)
#context {
  assert.eq(query(<custom>).len(), 1)
  assert.eq(query(<summary>).len(), 1)
}

// 手写正文的窄栏放不下照片和姓名时，照片移至上方。技能可显式指定列宽。
#let (doc, header, skills, ..) = resume(theme: "clay")
#show: doc
#block(width: 7cm, breakable: false)[
  #header([#box[林青]<narrow>], photo: [#rect(width: 100%, height: 2cm)<headshot>])
  #skills([#box[语言]<category>], [#box[中文]<value>])
  #skills([#box[工具]<tools>], [#box[Git]<git>], width: 2cm)
]
#context {
  assert(pos(<headshot>).y < pos(<narrow>).y)
  assert.eq(pos(<category>).x, pos(<value>).x)
  assert(pos(<value>).y > pos(<category>).y)
  assert(pos(<git>).x >= pos(<tools>).x + 2cm)
}
