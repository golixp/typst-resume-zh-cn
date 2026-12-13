#import "../lib.typ": resume

#let ink = cmyk(0%, 0%, 0%, 100%)
#let label-font = ("noto sans", "noto sans cjk sc")
#let url = "https://example.org/scheduler"
#let query-url = "https://example.org/?id=1"
#let long-url = "https://example.org/" + "project/" * 12
#let email = "mailto:lin@example.org"

// 在实际排版位置检查黑版、线条与标签，覆盖标题、链接及正文。
#show text: it => context { assert.eq(text.fill, ink); it }
#show line: it => { assert.eq(it.stroke.paint, ink); it }
#show box: it => { assert(it.fill in (none, ink)); it }
#show regex("1 / 1"): it => panic("单页无需页码")

#resume(theme: "print", data: (
  profile: (
    name: [#box(width: 4cm)[林青]<name>],
    role: [工程师], details: ("上海",),
    contacts: (
      (icon: "email", content: [#box(width: 4.5cm, "lin@example.org")<email>], link: email),
      [#box(width: 4.5cm)[电话]<phone>],
      [#box(width: 4.5cm)[个人主页]<site>],
      [#box(width: 4.5cm)[作品集]<portfolio>],
    ),
  ),
  summary: [
    #context {
      assert.eq(page.fill, auto)
      assert.eq(text.size, 11pt)
      assert.eq(text.font, ((name: "source serif 4", covers: "latin-in-cjk"), "noto serif cjk sc"))
    }
    #box(width: 4cm)[个人简介]<summary>
  ],
  sections: ((
    id: "work", title: [#context assert.eq(text.weight, "bold")工作与项目经历],
    items: (
      // 固定宽度使副标题换行，日期仍和标题同排。
      (
        title: [#context assert.eq(text.font, label-font)#box(width: 9cm)[调度平台]<title>],
        subtitle: [#box(width: 6cm)[项目负责人]<role>], location: [上海],
        period: [#context assert.eq(text.font, label-font)#box(width: 3cm)[2025–2026]<date>], link: url,
        tags: ("Go", "etcd"), body: [开发 *任务队列*。],
      ),
      // 标题与日期不能并排时，日期另起一行，仍靠右。
      (
        title: [#box(width: 15cm)[另一个项目]<long>],
        period: [#box(width: 3cm)[2024]<wrapped>], link: query-url,
      ),
      (title: [个人网站], link: long-url),
      (category: [开发工具], items: ("Typst", "Git")),
    ),
  ),),
))

#context {
  let pos = label => locate(label).position()
  assert.eq(counter(page).final().first(), 1)
  assert.eq(query(image).len(), 0)
  assert.eq(query(link).map(it => it.dest), (email, url, url, query-url, long-url))
  assert.eq(query(link.where(dest: url)).last().body.text, "example.org/scheduler")
  assert.eq(pos(<name>).x, pos(<summary>).x)
  assert(pos(<name>).x > pos(<title>).x)
  assert.eq(pos(<email>).y, pos(<phone>).y)
  assert.eq(pos(<site>).y, pos(<portfolio>).y)
  assert(pos(<phone>).y < pos(<site>).y)
  assert.eq(pos(<role>).x, pos(<title>).x)
  assert(pos(<role>).y > pos(<date>).y)
  assert(pos(<wrapped>).y > pos(<long>).y)
  assert.eq(pos(<date>).x, pos(<wrapped>).x)
}
