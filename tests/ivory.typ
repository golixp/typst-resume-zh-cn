#import "../lib.typ": resume

// 简介与姓名并排。两节同名，标题、日期和正文仍各自对齐。
#let data = (
  profile: (
    name: [
      #context {
        assert.eq(page.fill, rgb("#faf9f5"))
        assert.eq(text.fill, rgb("#141413"))
      }
      #box[林青]<name>
    ],
    contacts: (
      (icon: "phone", content: [#box[电话]<phone>]),
      (icon: "email", content: [#box[邮箱]<email>], link: "mailto:lin@example.org"),
      (icon: "website", content: [#box[主页]<site>]),
    ),
  ),
  summary: [#box[专注信息设计。]<lead>],
  sections: (
    (id: "skills", title: [设计], items: (
      (category: [#box[工具]<tools>], items: ([#box[Figma]<skill>],), width: 3cm),
    )),
    (id: "portfolio", title: [设计], items: ((
      title: [#box[导览地图]<title>], period: [#box[2025]<date>],
      body: {
        for i in range(85) {
          [Paragraph #i]
          parbreak()
        }
        [#box[结束]<last>]
      },
    ),)),
  ),
)
#resume(theme: "ivory", data: data)
#context {
  let pos = label => locate(label).position()
  let headings = query(heading.where(level: 1).before(here()))
  assert.eq(headings.map(h => h.body), ([设计], [设计]))
  assert(pos(<name>).x < pos(<lead>).x and pos(<lead>).y < pos(<phone>).y)
  assert.eq(pos(<phone>).y, pos(<email>).y)
  assert.eq(pos(<email>).y, pos(<site>).y)
  for h in headings { assert.eq(h.location().position().x, pos(<name>).x) }
  assert(pos(<title>).x > pos(<name>).x and pos(<date>).x > pos(<title>).x)
  assert.eq(pos(<tools>).x, pos(<title>).x)
  assert(pos(<skill>).x >= pos(<tools>).x + 3cm)
  assert(pos(<last>).page >= 3)
  assert(pos(<last>).y < 297mm)
  assert.eq(pos(<last>).x, pos(<title>).x)
  assert.eq(query(link).map(it => it.dest), ("mailto:lin@example.org",))
}

// 页尾只够放图形时，章节标题与第一条经历一起移到下一页。
#resume(theme: "ivory", margin: 1cm, data: (
  summary: block(height: 277mm - 84pt)[],
  sections: ((id: "experience", title: [#box[经历]<section>], items: ((
    title: [#box[工作室]<studio>], body: [负责展览策划。],
  ),)),),
))
#context assert.eq(locate(<section>).page(), locate(<studio>).page())
