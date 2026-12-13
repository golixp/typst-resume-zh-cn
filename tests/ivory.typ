#import "../lib.typ": resume

#let latin = (name: "source serif 4", covers: "latin-in-cjk")

// 简介与姓名并排。两节同名，标题、日期和正文仍各自对齐。
#let data = (
  profile: (
    name: [
      #context {
        assert.eq(page.fill, rgb("#faf9f5"))
        assert.eq(text.fill, rgb("#141413"))
        assert.eq(text.font, (latin, "noto serif cjk sc"))
      }
      #box[林青]<name>
    ],
    contacts: (
      (icon: "phone", content: [#box[电话]<phone>]),
      (icon: "email", content: [#box[邮箱]<email>], link: "mailto:lin@example.org"),
      (icon: "website", content: [#box[主页]<site>]),
    ),
  ),
  summary: [
    #context {
      assert.eq(text.font, (latin, "lxgw neo zhisong", "noto serif cjk sc"))
      assert.eq(text.weight, "regular")
    }
    #box[专注信息设计。]<lead>
  ],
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
// 用技能图标左上角的拼片定位图形，避免把装饰内容写进标题。
#show square: it => [#metadata(none)<tile>#it]
#resume(theme: "ivory", data: data)
#context {
  let pos = label => locate(label).position()
  let headings = query(heading.where(level: 1).before(here()))
  assert.eq(headings.map(h => h.body), ([设计], [设计]))
  assert(pos(<name>).x < pos(<lead>).x and pos(<lead>).y < pos(<phone>).y)
  assert.eq(pos(<phone>).y, pos(<email>).y)
  assert.eq(pos(<email>).y, pos(<site>).y)
  let tile = query(<tile>).first().location().position()
  let (first, second) = headings.map(h => h.location().position())
  assert.eq(tile.x, pos(<name>).x)
  assert(tile.x < first.x and first.x < pos(<tools>).x)
  assert(calc.abs(tile.y - first.y) < 2pt)
  assert.eq(first.x, second.x)
  assert.eq(first.y, pos(<tools>).y)
  assert.eq(second.y, pos(<title>).y)
  assert(pos(<date>).x > pos(<title>).x)
  // 短标题的左栏和栏间距合计不超过八个正文字宽。
  assert(pos(<title>).x - pos(<name>).x < 8 * 10.5pt)
  assert.eq(pos(<tools>).x, pos(<title>).x)
  assert(pos(<skill>).x >= pos(<tools>).x + 3cm)
  assert(pos(<last>).page >= 3)
  assert(pos(<last>).y < 297mm)
  assert.eq(pos(<last>).x, pos(<title>).x)
  assert.eq(query(link).map(it => it.dest), ("mailto:lin@example.org",))
}

// 页尾空间不足时，图文标题与第一条经历一起移到下一页。
#resume(theme: "ivory", margin: 1cm, data: (
  summary: block(height: 277mm - 68pt)[#metadata(none)<previous>],
  sections: ((id: "experience", title: [
    #context {
      assert.eq(text.font, ("noto sans", "noto sans cjk sc"))
      assert.eq(text.weight, "medium")
    }
    #box[经历]<section>
  ], items: ((
    title: [#box[工作室]<studio>], body: [负责展览策划。],
  ),)),),
))
#context {
  assert.eq(locate(<section>).page(), locate(<previous>).page() + 1)
  assert.eq(locate(<section>).page(), locate(<studio>).page())
}

// 达到自动栏宽上限时，非整数字号的舍入误差不能让标题内再排一个图标。
#resume(theme: "ivory", size: 11.1pt, data: (sections: ((
  id: "experience", title: [#box[工作]<start>与实习经历], items: ([#block[公司]<employer>],),
),),))
#context {
  let title = query(heading.where(level: 1).before(here())).last().location().position()
  assert.eq(locate(<start>).position().x, title.x)
  assert.eq(locate(<employer>).position().y, title.y)
}

// 长标题可借用更多空间，各节正文仍对齐。关闭图标时收回左侧留白。
#resume(theme: "ivory", icons: none, data: (sections: (
  (id: "experience", title: [#box(width: 78pt)[实习与工作]<wide>], items: ([#block[公司]<company>],)),
  (id: "skills", title: [#box[技能]<short>], items: ([#block[工具]<values>],)),
),))
#context {
  let pos = label => locate(label).position()
  assert.eq(pos(<short>).x, pos(<name>).x)
  assert(pos(<company>).x > pos(<wide>).x + 78pt)
  assert.eq(pos(<company>).x, pos(<values>).x)
  assert(calc.abs(pos(<short>).y - pos(<values>).y) < 2pt)
}

// 旧的展示字体覆盖继续作用于姓名、导语和章名。也能在主题字典里单独指定后两项。
#let sample(font) = [#context assert.eq(text.font, lower(font))Test]
#for base in ("ivory", "clay") {
  let display = "Libertinus Serif"
  let heading = "DejaVu Sans Mono"
  let lead = "Noto Sans"
  for separate in (false, true) {
    let roles = if separate { (heading-font: heading, summary-font: lead) } else { (:) }
    resume(theme: (base: base, display-font: display, ..roles), data: (
      profile: (name: sample(display),),
      summary: sample(if separate { lead } else { display }),
      sections: ((id: "work", title: sample(if separate { heading } else { display }), items: ("Job",)),),
    ))
  }
}
