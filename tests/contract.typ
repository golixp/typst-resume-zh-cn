#import "../lib.typ" as api
#assert.eq(dictionary(api).keys(), ("resume",))

#let components = api.resume(
  theme: "ivory", icons: none,
  accent: red, secondary: navy, background: white,
  font: "Libertinus Serif",
  margin: 1cm, size: 11pt, leading: 0.77em, spacing: 0.94em, justify: true,
)
#assert.eq(components.keys().sorted(), ("doc", "entry", "header", "skills"))
#let (doc, header, entry, skills) = components
#let (header: alternate, ..) = api.resume(
  theme: "ivory", font: "Libertinus Serif", display-font: "DejaVu Sans Mono",
)
#show: doc

// 检查排版实际使用的样式，避免只验证传给模板的参数。
#context {
  assert.eq(page.margin, 1cm)
  assert.eq(page.fill, white)
  assert.eq(text.fill, rgb("#30302e"))
  assert.eq(text.size, 11pt)
  assert.eq(text.font, "libertinus serif")
  assert.eq(par.leading, 0.77em)
  assert.eq(par.spacing, 0.94em)
  assert.eq(par.justify, true)
}

// 自定义正文字体默认延伸到姓名，也可单独覆盖标题字体。
#header(
  [#context assert.eq(text.font, "libertinus serif")Alex],
  role: [#context assert.eq(text.fill, red)Engineer],
)
#let common = ("phone", "email", "location", "link", "website", "github")
#let contact(name) = (icon: name, content: name)
// 第一份简历的颜色覆盖不能改变下一份简历的同名主题。
#alternate(
  [#context assert.eq(text.font, "dejavu sans mono")Alex],
  role: [#context assert.eq(text.fill, rgb("#141413"))Engineer],
  contacts: common.map(contact),
)
#header("Alex", role: [Engineer], photo: [#rect(width: 100%, height: 2cm)<portrait>], contacts: (
  [Shanghai],
  (icon: "email", content: [Email], link: "mailto:alex@example.org"),
))
#context assert.eq(query(<portrait>).len(), 1)

// 只有内置图标生成图片。关闭图标后联系方式和链接仍然可用。
#if sys.inputs.at("nerd", default: "false") == "true" {
  let (header, ..) = api.resume(icons: "nerd")
  let extra = ("gitlab", "linkedin", "twitter", "blog", "wechat", "qq", "zhihu", "weibo")
  header("Alex", contacts: (common + extra).map(contact))
}
#context assert.eq(query(image).len(), common.len())

= Experience

#entry(title: [Title only])
#entry(title: [Local overrides], body: [
  #set text(size: 9pt)
  #context assert.eq(text.size, 9pt)
  Small print
])
#context assert.eq(text.size, 11pt)
#let jobs = (
  (title: [Team A], period: [#context assert.eq(text.fill, navy)2021–2023]),
  (
    title: [Team B], period: [2023–], subtitle: [Engineer], location: [Shanghai],
    link: "https://example.org", tags: ("Rust", [Go]), body: [Built *tools*.],
  ),
)
#for job in jobs { entry(..job) }
#skills("Tools", ("Git", [*Linux*]))
#skills("Languages", ("English (B2)", [French]), width: 3cm)

// 窄栏内的补充信息按项折行，联系方式排在整组信息之后。
#block(width: 7cm, breakable: false)[
  #header(
    "Alex",
    details: ([#box[Shanghai]<city>], "Full-time", "Remote", [#box[Available in two weeks]<notice>]),
    contacts: ([#box[Email]<email>],),
  )
  #skills("Tools", "Git and Linux")
  #skills("Data")[
    #box[Analyze]<start> slow queries and choose indexes for the most frequent #box[lookups.]<end>
  ]
  #skills("Ops")[
    - #box[Deploy services.]<deploy>
    - #box[Monitor latency.]<monitor>
  ]
]
#for empty in ((), "", []) { skills([#box[Empty]<empty>], empty) }

#context {
  assert(locate(<city>).position().y < locate(<notice>).position().y)
  assert(locate(<notice>).position().y < locate(<email>).position().y)
  assert(locate(<start>).position().y < locate(<end>).position().y)
  assert(locate(<deploy>).position().y < locate(<monitor>).position().y)
  assert.eq(query(<empty>).len(), 0)
  assert.eq(query(heading.where(level: 1)).len(), 1)
  assert.eq(query(link).map(it => it.dest), ("mailto:alex@example.org", "https://example.org"))
}
