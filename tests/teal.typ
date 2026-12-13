#import "../lib.typ": resume

#let accent = rgb("#36507a")
#let body-font = (
  (name: "ibm plex sans", covers: "latin-in-cjk"), "wenyuan sans sc", "noto sans", "noto sans cjk sc",
)
#let (doc, header, entry, skills) = resume(accent: accent, icons: none)
#show: doc

// 宽页头的职位和补充信息与正文同列，联系方式占右侧两列。
#header(
  "林青",
  role: [#box[设计师]<headline>],
  details: ([#box[上海]<city-detail>],),
  contacts: ([#box[邮箱]<left>], [#box[电话]<right>], [主页], [作品集]),
)
// 放入照片后，职位移到姓名下方，联系方式改排为一列。
#header(
  [#context assert.eq(text.weight, "black")#box[林青]<name>],
  role: [#box[交互设计师]<stacked-role>],
  details: ([#box(width: 6cm)[上海 · 两周内到岗]<details>],),
  contacts: (
    (icon: "email", content: [#box(width: 4cm, "lin@example.org")<email>]),
    [#box(width: 4cm)[138-0000-0000]<phone>],
    [个人主页],
    [#box[作品集]<portfolio>],
  ),
  photo: rect(width: 100%, height: 3.5cm),
)

= #context assert.eq(text.weight, "bold")工作与项目经历

#entry(
  title: [#box[调度平台]<title>],
  period: [#context assert.eq(text.font, body-font)#box[2024.05]<date>],
  tags: ([#box[Go]<short>],),
  body: [#context assert.eq(text.font, body-font)开发 *#context assert.eq(text.fill, accent)任务队列*。],
)

// 用确定的宽度触发折行，避免测试依赖本机安装的字体。
#entry(
  title: [#box(width: 8cm)[城市公共服务平台]<project>],
  subtitle: [#box(width: 6cm)[交互设计负责人]<role>],
  location: [#box[上海]<city>],
  period: [2023.06],
  tags: ([#box(width: 4cm)[交互原型设计]<wide>], "Figma"),
  body: [负责交互设计。],
)
#entry(title: [#box[独立作品]<full>], tags: ([#box[SVG]<single>],))

= 专业技能

#skills([开发工具], ([#box(width: 9cm)[Git]<skill>], [#box(width: 6cm)[Docker]<wrapped>]))
#skills([数据库])[#box[分析执行计划]<description>，优化慢查询。]
#skills([运维])[
  - #box[监控服务延迟]<bullet>
]

// 窄栏改为上下排列，显式指定的分类宽度仍然生效。
#block(width: 7cm, breakable: false)[
  #entry(
    period: [#box[2024.06]<narrow-date>],
    title: [#box[实习]<narrow-title>],
    tags: ([#box[SVG]<narrow-tag>],),
    body: [设计图标。],
  )
  #skills([#box[语言]<category>], ([#box[英语]<language>],))
  #skills([#box[工具]<tools>], [#box[Git]<git>], width: 2cm)
]

#context {
  let pos = label => locate(label).position()
  let main = pos(<title>).x
  assert.eq(pos(<headline>).x, main)
  assert.eq(pos(<city-detail>).x, main)
  assert.eq(pos(<left>).y, pos(<right>).y)
  assert(main < pos(<left>).x and pos(<left>).x < pos(<right>).x)
  assert.eq(pos(<name>).x, pos(<stacked-role>).x)
  assert(pos(<name>).y < pos(<stacked-role>).y)
  assert(pos(<email>).x >= pos(<details>).x + 6cm)
  assert.eq(pos(<phone>).x, pos(<email>).x)
  assert.eq(pos(<portfolio>).x, pos(<email>).x)
  assert(pos(<email>).y < pos(<phone>).y and pos(<phone>).y < pos(<portfolio>).y)
  assert(pos(<date>).x < main and pos(<short>).x < main)
  assert(pos(<short>).y > pos(<date>).y)
  assert(pos(<wide>).x >= main and pos(<wide>).y > pos(<role>).y)
  assert(pos(<role>).y > pos(<project>).y and pos(<role>).x == main)
  assert(pos(<city>).y < pos(<role>).y)
  assert(pos(<full>).x < main and pos(<single>).x < main)
  assert.eq(pos(<skill>).x, main)
  assert.eq(pos(<wrapped>).x, main)
  assert(pos(<wrapped>).y > pos(<skill>).y)
  assert.eq(pos(<description>).x, main)
  assert(pos(<bullet>).x > main)
  assert.eq(pos(<narrow-title>).x, pos(<narrow-date>).x)
  assert(pos(<narrow-date>).y < pos(<narrow-title>).y and pos(<narrow-title>).y < pos(<narrow-tag>).y)
  assert.eq(pos(<category>).x, pos(<language>).x)
  assert(pos(<category>).y < pos(<language>).y)
  assert(pos(<tools>).x < pos(<git>).x)
  assert.eq(query(image).len(), 0)
}
