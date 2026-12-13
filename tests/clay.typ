#import "../lib.typ": resume

#let email = "mailto:lin@example.org"
#let project = "https://example.org/studio"
#let pos = label => locate(label).position()
#let latin = (name: "source serif 4", covers: "latin-in-cjk")
#let check-wenkai = context {
  assert.eq(text.font, (latin, "lxgw wenkai", "noto serif cjk sc"))
  assert.eq(text.weight, "medium")
}

// 短简介与姓名居中。四项联系方式放不下一行时，各列的图标对齐。
#resume(theme: "clay", data: (
  profile: (
    name: [#check-wenkai#box(width: 3cm)[#box[林青]<name>]],
    role: [#context assert.eq(text.fill, rgb("#ad5034"))设计师],
    contacts: (
      (icon: "email", content: [#box(width: 5cm, "lin@example.org")<mail>], link: email),
      (icon: "phone", content: [#box(width: 4cm)[电话]<phone>]),
      (icon: "link", content: [#box(width: 4cm)[主页]<site>]),
      (icon: "website", content: [#box(width: 5cm)[作品集]<portfolio>]),
    ),
  ),
  summary: [
    #check-wenkai
    #context {
      assert.eq(page.fill, rgb("#faf9f5"))
      assert.eq(page.background, none)
    }
    #box(width: 3cm)[#box[专注信息设计。]<lead>]
  ],
  sections: ((
    id: "work", title: [#context assert.eq(text.font, (latin, "noto serif cjk sc"))项目经历], items: (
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
  assert.eq(query(selector(link).before(here())).map(it => it.dest), (email, project))
  // 四个联系方式和一枚章节图标均作为装饰，不写入替代文本。
  let drawings = query(selector(image).before(here()))
  assert.eq(drawings.len(), 5)
  assert(drawings.all(it => it.alt == ""))
}

// 可单独改成白底。关闭装饰仍然保留照片、标题和链接。
#metadata(none) <plain>
#resume(theme: "clay", background: white, icons: none, data: (
  profile: (
    name: [#box[林青]<person>], photo: [#rect(width: 100%, height: 3.5cm)<photo>],
    contacts: ((icon: "phone", content: [#box[电话]<number>]),),
  ),
  summary: [
    #context {
      assert.eq(page.fill, white)
      assert.eq(page.background, none)
    }
    #box[专注信息设计。]<intro>
  ],
  sections: ((id: "open-source", title: [作品], items: ((title: "Map", link: project),)),),
))
#context {
  assert.eq(pos(<person>).x, pos(<intro>).x)
  assert.eq(pos(<number>).x, pos(<intro>).x)
  assert(pos(<number>).x < pos(<photo>).x)
  assert.eq(query(<photo>).len(), 1)
  assert.eq(query(selector(image).after(<plain>).before(here())).len(), 0)
  assert.eq(query(selector(link).after(<plain>).before(here())).first().dest, project)
}

// 同名章节按 id 选择图标，不改动原生标题。覆盖页头不影响简介和图标。
#let ids = ("skills", "experience", "open-source", "education", "other")
#metadata(none) <custom-start>
#resume(theme: (base: "clay", header: (t, person) => [#box(person.name)<custom>]),
  data: (
    profile: (name: "Lin"), summary: [#check-wenkai#box[简介]<summary>],
    sections: ids.map(id => (id: id, title: [Section], items: ("Item",))),
  ),
)
#context {
  assert.eq(query(<custom>).len(), 1)
  assert.eq(query(<summary>).len(), 1)
  let marks = query(selector(image).after(<custom-start>).before(here()))
  assert.eq(marks.len(), ids.len())
  assert(marks.all(it => it.width.length <= 1.7em))
  assert.eq(marks.map(it => it.source).dedup().len(), ids.len())
  let headings = query(selector(heading).after(<custom-start>).before(here()))
  assert.eq(headings.map(it => it.body), ([Section],) * ids.len())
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
