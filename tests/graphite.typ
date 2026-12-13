#import "../lib.typ": resume

#let pos = label => locate(label).position()
#let project = "https://example.org/projects/map"
#let email = "mailto:lin@example.org"
#let accent = rgb("#295987")
#let check-font = context assert.eq(text.font, (
  (name: "inter", covers: "latin-in-cjk"), "misans", "noto sans", "noto sans cjk sc",
))
#show regex("↗"): it => context [#metadata(text.fill)<arrow>#it]
#show line: it => [#metadata("line")<divider>#it]
#show box.where(fill: rgb("#f3f3f3")): it => [#metadata("pill")<pill>#it]

// 同一条目的职务、日期、短标签靠左，项目标题和正文与技能值共用右栏。
#resume(theme: "graphite", accent: accent, data: (
  profile: (
    name: [#box[林青]<name>], role: [#box[设计师]<role>], details: ([#box[上海]<city>],),
    contacts: (
      (icon: "email", content: [#box[邮箱]<mail>], link: email),
      (icon: "phone", content: [#box[电话]<phone>]), "作品集",
    ),
  ),
  summary: [#check-font#box[关注公共空间中的信息设计。]<summary>],
  sections: (
    (id: "projects", title: [作品], items: (
      (
        title: [#context assert.eq(text.fill, rgb("#111111"))#box[城市地图]<title>],
        subtitle: [#box[项目负责人]<job>], period: [#box[2024 – 至今]<date>],
        tags: ([#box[GIS]<short>], "SVG"), link: project,
        location: [#box[上海]<location>], body: [#box[设计步行指引。]<body>],
      ),
      (
        title: [#box[公共导视]<second>], period: [#box[2023]<year>],
        tags: ([#box(width: 5cm)[城市标识系统]<wide>],), body: [#box[完善无障碍指引。]<result>],
      ),
      (title: [#box[个人网站]<full>], subtitle: [设计师], tags: ("Figma",)),
    )),
    (id: "tools", title: [工具], items: (
      (category: [#box[语言]<category>], items: ([#box[Go]<value>], "Python")),
    )),
  ),
))
#context {
  let main = pos(<title>).x
  assert(pos(<name>).x < pos(<role>).x and pos(<role>).x < pos(<city>).x)
  assert(pos(<city>).y < pos(<summary>).y and pos(<summary>).y < pos(<mail>).y)
  assert.eq(pos(<mail>).y, pos(<phone>).y)
  assert.eq(query(selector(<pill>).before(here())).len(), 1)
  assert.eq(query(selector(image).before(here())).len(), 2)
  assert.eq(query(selector(link).before(here())).map(it => it.dest), (email, project))
  assert.eq(query(<arrow>).map(it => it.value), (accent,))
  assert.eq(query(<divider>).len(), 2)
  assert(pos(<job>).y < pos(<date>).y and pos(<date>).y < pos(<short>).y)
  assert(pos(<job>).x < main and main < pos(<location>).x)
  for label in (<date>, <short>, <year>, <full>, <category>, <summary>) {
    assert.eq(pos(label).x, pos(<job>).x)
  }
  for label in (<body>, <second>, <wide>, <result>, <value>) { assert.eq(pos(label).x, main) }
  assert(pos(<second>).y < pos(<wide>).y and pos(<wide>).y < pos(<result>).y)
}

// 带照片时右栏保留给照片，四项联系方式分两行，关闭图标不影响链接。
#resume(theme: "graphite", icons: none, data: (
  profile: (
    name: [#box(width: 8cm)[林青]<long-name>], role: [#box(width: 8cm)[设计师]<long-role>],
    photo: [#rect(width: 100%, height: 3.5cm)<photo>],
    contacts: (
      (icon: "email", link: email, content: [#box(width: 4cm)[邮箱]<one>]),
      [#box(width: 4cm)[电话]<two>], [#box(width: 4cm)[主页]<three>], [#box(width: 4cm)[作品集]<four>],
    ),
  ),
  sections: ((id: "work", title: [经历], items: ((title: [地图], link: project),)),),
))
#context {
  assert.eq(query(<photo>).len(), 1)
  assert(pos(<long-name>).y < pos(<long-role>).y and pos(<long-role>).x < pos(<photo>).x)
  assert.eq(pos(<one>).y, pos(<two>).y)
  assert.eq(pos(<three>).y, pos(<four>).y)
  assert(pos(<one>).y < pos(<three>).y and pos(<four>).x < pos(<photo>).x)
  assert.eq(query(<arrow>).len(), 1)
  assert.eq(query(selector(image).before(here())).len(), 2)
  assert.eq(query(selector(link).before(here())).map(it => it.dest), (email, project, email, project))
}

#resume(theme: (base: "graphite", header: (t, p) => [#box(p.name)<custom>]),
  data: (profile: (name: "Lin"), summary: [#box[简介]<intro>]))
#context {
  assert.eq(query(<custom>).len(), 1)
  assert.eq(query(<intro>).len(), 1)
}

// MiSans 的字重轴只调默认中文，不改西文、显式指定的字体和自定义轴值。
#{
  let expected = (林: 630, A: none, 章: 520, 职: 450, 文: 330, 粗: 630, 宋: none, 调: 380)
  show regex("[林A章职文粗宋调]"): it => context {
    assert.eq(text.variations.at("wght", default: none), expected.at(it.text))
    it
  }
  resume(theme: "graphite", data: (
    profile: (name: [林青], role: [AI 设计师]),
    sections: ((id: "work", title: [章节], items: ((
      title: [职位], body: [正文 *加粗* #text(font: "Noto Serif CJK SC")[宋体] #text(variations: (wght: 380))[调节]],
    ),)),),
  ))
}

// 手写窄栏按标题、职务和日期、正文排列，显式指定的技能列宽优先。
#let (doc, header, skills, entry) = resume(theme: "graphite")
#show: doc
#block(width: 7cm, breakable: false)[
  #header([#box[林青]<person>], photo: [#rect(width: 100%, height: 2cm)<portrait>])
  #entry(title: [#box[展览]<narrow>], period: [#box[2024]<period>], body: [展览策划。])
  #skills([#box[绘图]<drawing>], ([#box[GIS]<gis>],))
  #skills([#box[语言]<language>], [#box[英语]<english>], width: 2cm)
]
#context {
  assert(pos(<portrait>).y < pos(<person>).y)
  assert.eq(pos(<narrow>).x, pos(<period>).x)
  assert(pos(<narrow>).y < pos(<period>).y)
  assert.eq(pos(<drawing>).x, pos(<gis>).x)
  assert(pos(<drawing>).y < pos(<gis>).y)
  assert(pos(<english>).x >= pos(<language>).x + 2cm)
}

// 单个长地址、英文项目名和技能关键词都能在窄栏内换行。
#let word = "InfrastructureCluster" * 4
#block(width: 7cm)[
  #header("李青", contacts: ((
    icon: "email", link: email,
    content: [#box[lin.]<local>#("portfolio" * 7)#box[#box("@example.org")<domain>]],
  ),))
  #entry(title: [#box[Cloud]<prefix>#word#box[#box[Project]<suffix>]], period: [2024])
  #skills("SDK", ([#box[Cloud]<service>#word#box[#box[API]<api>]],))
]
#context {
  for (first, last) in ((<local>, <domain>), (<prefix>, <suffix>), (<service>, <api>)) {
    assert(pos(last).y > pos(first).y)
    assert(pos(last).x < pos(first).x + 7cm)
  }
  assert.eq(pos(<local>).x, pos(<domain>).x)
}

// 换页时不要把分隔线留在页首。长条目只标注一次日期，续页正文不偏移。
#pagebreak()
#entry(title: [第一家公司], period: "2022", body: [独立项目。])
#pagebreak()
#entry(title: [#box[第二家公司]<start>], period: [#box[2021]<once>], body: {
  for i in range(65) { [Paragraph #i]; parbreak() }
  [#box[结束]<end>]
})
#context {
  assert.eq(query(<divider>).len(), 2)
  assert.eq(query(<once>).len(), 1)
  assert.eq(pos(<once>).page, pos(<start>).page)
  assert(pos(<end>).page > pos(<start>).page)
  assert.eq(pos(<start>).x, pos(<end>).x)
}
