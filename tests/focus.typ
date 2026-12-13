#import "../lib.typ": resume

#let pos = label => locate(label).position()
#let web = "https://example.org"
#let email = "mailto:lin@example.org"
#let accent = rgb("#35568a")
#let secondary = rgb("#656569")
#show regex("↗"): it => context [#metadata(text.fill)<arrow>#it]
#show regex("专注信息设计。"): it => context [#metadata((text.size, text.fill))<lead>#it]

// 只突出短首句。成果在简介下方，经历标题与技能分类对齐。
#resume(theme: "focus", accent: accent, secondary: secondary, data: (
  profile: (
    name: [#box[林青]<name>], role: [#box[设计师]<role>], details: ("北京",),
    contacts: ((icon: "email", content: [#box[邮箱]<mail>], link: email),),
    highlights: (
      (value: [#box[5 → 3]<first>], label: [#box[预约步骤]<label>]),
      (value: [#box[12 个]<second>], label: [展览项目]),
    ),
  ),
  summary: [专注信息设计。负责展厅导览和线上预约。],
  sections: (
    (id: "work", title: [项目], items: (
      (title: [#box[展厅导览]<project>], subtitle: [设计师], location: [北京],
       period: [#box[2026]<year>], tags: ([#box[SVG]<tag>],), link: web,
       body: [#box[交互设计]<description>]),
      (title: [#box(width: 8cm)[长项目名称]<long>], period: [#box[2025]<date>],
       body: [#box[通栏正文]<wide>]),
    )),
    (id: "tools", title: [技能], items: (
      (category: [#box[工具]<tools>], items: ([#box[Git]<git>],)),
    )),
  ),
))
#context {
  let lead = query(<lead>).first()
  assert.eq(lead.value.last(), secondary)
  assert(lead.value.first() > 20pt)
  assert(pos(<name>).x < pos(<mail>).x)
  assert(pos(<name>).y < pos(<role>).y and pos(<role>).y < lead.location().position().y)
  assert(lead.location().position().y < pos(<first>).y)
  assert.eq(pos(<first>).y, pos(<second>).y)
  assert(pos(<first>).x < pos(<second>).x)
  assert(pos(<first>).y < pos(<label>).y and pos(<label>).y < pos(<project>).y)
  assert.eq(pos(<project>).x, pos(<year>).x)
  assert(pos(<year>).y > pos(<project>).y and pos(<year>).y < pos(<tag>).y)
  assert(pos(<project>).x < pos(<description>).x)
  assert.eq(pos(<tools>).x, pos(<project>).x)
  assert.eq(pos(<git>).x, pos(<description>).x)
  assert.eq(pos(<long>).x, pos(<wide>).x)
  assert(pos(<long>).x < pos(<date>).x)
  assert.eq(query(selector(link).before(here())).map(it => it.dest), (email, web))
  assert.eq(query(<arrow>).map(it => it.value), (accent,))
}

// 没有选填内容时不调用成果组件。覆盖页头或使用富文本简介时，保留内容与链接。
#let empty = (base: "focus", highlights: (t, items) => panic("不应显示空成果"))
#resume(theme: empty, data: (
  profile: (name: "Alex", highlights: ()),
  summary: [负责 *#box[交易系统]<rich>*。#link(web)[作品]],
))
#resume(theme: (..empty, header: (t, p) => [#box(p.name)<custom>]),
  data: (profile: (name: "Lin"), summary: [#box[简介]<summary>]))
#context {
  assert.eq(query(<rich>).len(), 1)
  assert.eq(query(link.where(dest: web).before(here())).len(), 2)
  assert.eq(query(<custom>).len(), 1)
  assert.eq(query(<summary>).len(), 1)
}

// 照片和单项成果不依赖职位、简介。
#resume(theme: "focus", data: (profile: (
  name: [#box[林青]<person>], photo: [#rect(width: 100%, height: 3.5cm)<photo>],
  highlights: ((value: 0, label: [#box[服务中断次数]<only>]),),
),))
#context {
  assert(pos(<person>).x < pos(<photo>).x)
  assert(pos(<only>).y > pos(<photo>).y + 3.5cm)
  assert.eq(query(<only>).len(), 1)
}

// 四项成果均分成两行，留空的数值不占列。
#resume(theme: "focus", data: (profile: (
  name: "Lin",
  highlights: (
    (value: [#box[1]<one>]), (value: [#box[2]<two>]),
    (value: "", label: [#box[忽略]<skip>]),
    (value: [#box[3]<three>]), (value: [#box[4]<four>]),
  ),
),))
#context {
  assert.eq(query(<skip>).len(), 0)
  assert.eq(pos(<one>).y, pos(<two>).y)
  assert.eq(pos(<three>).y, pos(<four>).y)
  assert(pos(<one>).y < pos(<three>).y)
  assert.eq(pos(<one>).x, pos(<three>).x)
}

// 多页正文沿右栏续排，左栏的公司和日期只出现一次。
#resume(theme: "focus", data: (sections: ((
  id: "jobs", title: [工作], items: ((
    title: [#box[团队]<team>], period: [#box[2022]<period>],
    body: {
      [#box[起点]<start>]
      for i in range(85) { parbreak(); [段落 #i] }
      parbreak()
      [#box[终点]<end>]
    },
  ),),
),)))
#context {
  assert.eq(query(<team>).len(), 1)
  assert.eq(query(<period>).len(), 1)
  assert(pos(<end>).page > pos(<start>).page)
  assert.eq(pos(<start>).x, pos(<end>).x)
  assert(pos(<start>).x > pos(<team>).x)
}

// 手写入口也支持可选成果。窄栏先放照片，再放姓名，各项成果独占一行。
#let (doc, header, entry, skills) = resume(theme: "focus", icons: none)
#show: doc
#block(width: 6cm, breakable: false)[
  #header([#box[林青]<narrow>], photo: [#rect(width: 100%, height: 1cm)<headshot>],
    highlights: ((value: [#box[甲]<a>]), (value: [#box[乙]<b>])))
  #entry(title: [#box[导览]<map>], link: web, body: [#box[说明]<body>])
  #skills([#box[技能]<group>], [#box[排版]<value>])
  #skills([#box[工具]<fixed>], [#box[Git]<tool>], width: 2cm)
]
#context {
  assert(pos(<headshot>).y < pos(<narrow>).y)
  assert(pos(<narrow>).y < pos(<a>).y and pos(<a>).y < pos(<b>).y)
  assert.eq(pos(<map>).x, pos(<body>).x)
  assert.eq(pos(<group>).x, pos(<value>).x)
  assert(pos(<fixed>).x + 2cm <= pos(<tool>).x)
  assert.eq(query(<arrow>).len(), 1)
  assert.eq(query(link.where(dest: web)).len(), 3)
}
