# 中文简历模板 · Typst

[English](README_en.md) | 中文

一份简历可以切换时间轴、单栏、侧边栏和索引式排版。用 `theme` 选择内置主题，也可以在自己的 Typst 文件中定义配色、组件和整页布局。内置 6 个联系方式图标，无需安装图标字体。

需要 [Typst](https://typst.app/) 0.15.0 或更高版本。

## 主题预览

| 墨青 `teal` | 象牙白 `ivory` | 陶土 `clay` |
| --- | --- | --- |
| [![墨青主题](docs/teal.webp)](docs/teal.webp) | [![象牙白主题](docs/ivory.webp)](docs/ivory.webp) | [![陶土主题](docs/clay.webp)](docs/clay.webp) |

| 黑白打印 `print` | 技能速览 `sidebar` | 索引 `index` | 花信 `bloom` |
| --- | --- | --- | --- |
| [![黑白打印主题](docs/print.webp)](docs/print.webp) | [![技能速览主题](docs/sidebar.webp)](docs/sidebar.webp) | [![索引主题](docs/index.webp)](docs/index.webp) | [![花信主题](docs/bloom.webp)](docs/bloom.webp) |

## 从源码运行

先安装基础字体 Noto Sans、Noto Sans CJK SC 和 Noto Serif CJK SC。要复现上面的预览，请按[各主题的字体依赖](docs/fonts.md)下载所需字体，解压到仓库根目录的 `fonts/` 下，再从仓库根目录运行以下命令。

```bash
typst compile --font-path fonts example.typ
typst compile --font-path fonts --input theme=ivory example.typ ivory.pdf
typst compile --font-path fonts --input theme=clay example.typ clay.pdf
typst compile --font-path fonts --input theme=print example.typ print.pdf
typst compile --font-path fonts --input theme=sidebar example.typ sidebar.pdf
typst compile --font-path fonts --input theme=index example.typ index.pdf
typst compile --font-path fonts --input theme=bloom example.typ bloom.pdf
typst compile --font-path fonts --root . examples/minimal.typ minimal.pdf
typst compile --font-path fonts --root . examples/entries.typ entries.pdf
```

在 [template/content.typ](template/content.typ) 编辑简历，在 [template/main.typ](template/main.typ) 选择主题。编译时的 `--input theme=…` 参数优先。用 `typst watch --font-path fonts example.typ` 实时预览。

[条目示例](examples/entries.typ) 展示了设计专业学生如何整理实习与项目经历、添加作品链接、把奖项写进对应项目。可以单独复制其中任意一条 `#entry(...)`。

想单独维护自己的简历，可以把 [最小示例](examples/minimal.typ) 复制到仓库根目录，首行的路径改为 `"lib.typ"`。也可以在私有项目中安装本地包，使用 `@local/golixp-resume-zh-cn:0.2.0` 导入。不要把个人资料写入准备公开发布的模板。

还可以把当前版本装到临时包目录，在仓库外创建简历。下面的命令仅使用本地生成的包，首次运行时请确保目标目录不存在。

```bash
bash script/publish.sh "build/preview/$(bash script/publish.sh --package-id)"
typst init --package-path build @preview/golixp-resume-zh-cn:0.2.0 ../my-resume
typst compile --font-path fonts --package-path build ../my-resume/main.typ
```

## 使用 Typst 包

对应版本上架后，可在 [Typst Web App](https://typst.app/app?template=golixp-resume-zh-cn&version=0.2.0) 新建项目，或运行 `typst init @preview/golixp-resume-zh-cn:0.2.0 my-resume`。初始化后，在 `content.typ` 编辑内容，在 `main.typ` 选择主题。

Typst 包不含字体。请在本机安装所用字体，或将它们上传到网页项目。缺少主题字体时，Typst 会提示缺少的字体族，并尝试使用 Noto 系列。换字体后请检查换行和页数。

### 整份简历交给主题排版

将数据传给 `resume(data: …)` 即可生成文档，省略 `#show: doc`。切换成 `"teal"` 可以把下面的双栏简历改为时间轴，数据保持不变。

```typst
#import "@preview/golixp-resume-zh-cn:0.2.0": resume

#let data = (
  profile: (name: "张三", role: [后端工程师], contacts: ("zhangsan@example.com",)),
  summary: [专注交易系统与分布式调度。],
  sections: (
    (id: "work", title: [工作经历], items: (
      (title: [任务调度平台], period: [2021 – 至今], link: "https://example.org/tasks",
       tags: ("Go", "gRPC"), body: [为定时任务增加失败重试和状态追踪。]),
    )),
    (id: "skills", title: [专业技能], items: (
      (category: [编程语言], items: ("Go", "Python")),
    )),
  ),
)
#resume(theme: "sidebar", data: data)
```

- `profile`、`summary`、`sections` 均可省略。`profile` 使用下文 `header` 的字段，姓名写作 `name`。`summary` 接受字符串或 Typst 内容。
- 每个章节包含唯一的非空字符串 `id`、显示标题 `title` 和数组 `items`。每项可以是经历字典（含 `title`）、技能字典（含 `category` 和 `items`）、字符串或 Typst 内容。章节标题可以翻译，排版依据是 `id`。
- `ivory` 把短简介排在姓名右侧，空间不足时移到页头下方。章节图标与标题首行并排，左栏按标题长度调整宽度，各节正文保持对齐。`"experience"`、`"skills"` 和 `"education"` 分别用书脊、拼片和展开的书页作标记，其他章节用叠页。窄版或手写 Typst 时，叠页和标题一起排在正文上方。
- `clay` 将姓名、职位、短简介和联系方式居中排列。省略简介时，联系方式直接排在职位下方。添加照片后，个人信息靠左，照片靠右。空间不足时，照片移到姓名上方。
- `sidebar` 默认将个人信息和 `id` 为 `"skills"` 的章节放在左栏，简介和其他章节放在右栏。两栏各自保留原顺序，可以分别跨页。只有一栏有内容或页面过窄时，整份简历按原顺序排成单栏。

### 手写 Typst 正文

也可以保留原生标题、段落和组件调用。此时正文按书写顺序排版，主题仍然控制各组件的样式。需要将章节移入侧边栏时，请使用上面的 `data` 写法。

```typst
#import "@preview/golixp-resume-zh-cn:0.2.0": resume

#let (doc, header, entry, skills) = resume()
#show: doc

#header(
  "张三",
  role: [后端开发工程师],
  details: ([7 年工作经验], [北京], [两周内到岗]),
  contacts: (
    (icon: "email", content: "zhangsan@example.com", link: "mailto:zhangsan@example.com"),
  ),
)

专注交易系统与分布式调度，曾带领 5 人团队完成订单服务拆分。

= 工作与项目经历

#entry(
  title: [某科技公司],
  subtitle: [高级后端工程师],
  period: [2021.06 – 至今],
  location: [北京],
  body: [
    *订单系统*
    - 优化 PostgreSQL 索引，将订单查询耗时从 200 ms 降至 *50 ms*，获公司技术创新奖。

    *支付系统*
    - 为支付回调增加幂等校验，避免重复通知导致订单多次入账。
  ],
)

#entry(
  title: [日志分析工具],
  subtitle: [开源项目维护者],
  link: "https://example.org/logs",
  tags: ("Go", "SQLite"),
  body: [按请求 ID 关联多个服务的日志，按时间顺序展示完整调用过程。],
)

= 专业技能

#skills([编程语言], ("Go（熟练）", "Python", "Java"))
#skills([数据库])[能分析 PostgreSQL 执行计划，针对慢查询调整索引。]
#skills([运维])[
  - 用 Docker 构建镜像，在 Kubernetes 上发布和回退版本。
  - 通过 Prometheus 监控请求延迟和错误率。
]
```

墨青主题正文优先使用 IBM Plex Sans 和文渊黑体（WenYuan Sans SC），缺少时可回退到 Noto Sans 和 Noto Sans CJK SC。姓名和一级标题中的中文使用 Noto Serif CJK SC，西文使用 Typst 自带的 Libertinus Serif。若只安装了黑体，可在 `resume(...)` 中加入 `display-font: "Noto Sans CJK SC"`。

## 组件与配置

省略 `data` 时，`resume(...)` 返回共享同一主题的四个函数，按需解构即可。`#show: doc` 应放在简历正文之前。

| 函数 | 用法 |
| --- | --- |
| `doc` | 设置 A4 页面、正文、列表、链接和原生一级标题的样式。可在后面添加局部 `set` 或 `show` 规则。 |
| `header(name)` | 可选 `role`、`details`、`contacts`、`photo` 和 `photo-width`。 |
| `entry(title: …)` | 仅标题必填。可选 `subtitle`、`period`、`location`、`link`、`tags` 和 `body`。无日期时使用整行。单个标签写成 `tags: ("Go",)`。 |
| `skills(category, items)` | 右栏可以写关键词数组、字符串或 Typst 内容。`width` 控制分类列宽。 |

### 个人信息与简介

在 `details` 中填写工作年限、城市、到岗时间等短语，每项用字符串或 Typst 内容表示。只有一项时写成 `details: ([北京],)`。年龄、性别等信息可自行选择是否填写。

`contacts` 单独排列电话、邮箱和个人主页等联系方式。每项可以是普通内容或带 `content` 的记录，`icon` 和 `link` 可省略。长网址可用简短的 `content` 配合完整的 `link`。

墨青主题把职位和补充信息排在姓名右侧，与经历正文左对齐。姓名较长或空间不足时，两项会移到姓名下方。四项联系方式优先排在右侧两列，放不下时尝试单列。右侧仍放不下或联系方式超过四项时，整组移到个人信息下方。

在 `header` 中传入 `photo: path("photo.jpg")` 即可添加照片。路径相对于调用 `path` 的文件，照片会自动填满 `photo-width` 指定的列宽（默认 `2.5cm`）。如需自定义裁剪或边框，也可以直接传入 Typst 内容。

想写简介时，直接在 `#header(...)` 后写一两句普通正文即可。省略这段话就会直接进入第一个章节。

### 联系方式图标

在 `resume(...)` 中选择图标模式，在 `header` 的 `contacts` 中填写图标名。

- 除 `print` 外，其他主题默认使用 `icons: "builtin"`，支持 `phone`、`email`、`location`、`link`、`website` 和 `github`。其中 `github` 使用分支图案。
- `icons: "nerd"` 还支持 `wechat`、`qq`、`zhihu`、`weibo`、`gitlab`、`linkedin`、`twitter` 和 `blog`。此模式需要自行安装 Symbols Nerd Font，包内只保存字符映射。
- `icons: none` 隐藏图标和条目标题旁的箭头，保留文字与链接。这是 `print` 的默认设置。

### 如何组织经历

完整示例把工作与项目放在同一节，当前工作排在最前，其余条目按结束时间倒序排列。

| 经历 | `title` | `subtitle` | `body` |
| --- | --- | --- | --- |
| 工作或实习 | 公司名称 | 职位 | 职责、个人贡献和成果 |
| 独立项目 | 项目名称 | 担任的角色 | 解决的问题、做法和结果 |
| 教育 | 学校名称 | 专业与学历 | 课程、成绩、研究方向或竞赛荣誉 |

- 同一份工作涉及多个项目时，可以在一个 `body` 中用 `*项目名*` 和列表分组，组间留一个空行。任职时间只写一次，墨青主题下也只显示一条时间轴。
- 需要单独展示项目周期或作品链接时，另写一条 `entry`。用 `period` 标明时间，用 `link` 给标题添加链接，用 `tags` 列出工具或技术栈。
- 将公司奖项写进对应工作，作品奖项写进项目，奖学金和竞赛荣誉写进教育经历。

墨青主题中，同时填写日期和正文时，能在左栏排成一行的标签会放在日期下方。其余情况，标签排在条目标题下方。长副标题会自动换行。

### 专业技能的写法
在窄栏中，如果时间轴右侧放不下 12 个汉字，墨青主题会将日期移到条目标题上方，技能分类也会移到内容上方。给 `skills` 指定 `width` 可以保留并排布局。


- **关键词**用数组，如 `#skills([语言], ("英语（C1）", "日语（N2）"))`。技能速览主题将每一项排成标签。其他内置主题在单行内用间隔点分隔，换行时改用空白。
- **分类描述**可以直接写字符串，也可以用 `#skills([数据库])[熟悉索引设计和慢查询分析。]`。长句在栏内自然换行。
- **列表**在 `#skills([运维])[...]` 的内容块中用 `-` 分项。若无需分类，直接在章节下写 Typst 列表即可。

### 主题切换

在 `resume(...)` 中修改 `theme` 即可切换整份简历的配色、标题和日期位置，正文无需改动。

| `theme` | 日期位置 | 样式 |
| --- | --- | --- |
| `"teal"`（默认） | 左侧时间轴 | 白底、墨青宋体标题。日期与技能分类沿时间轴右对齐，正文中的加粗文字使用强调色。 |
| `"ivory"` | 标题右侧，数字等宽 | 参考 [Anthropic 研究页](https://www.anthropic.com/research) 的配色。象牙白底，宋体姓名与霞鹜新致宋导语搭配 Source Serif 4。传入 `data` 时，黑体章名和几何图形排在左栏。 |
| `"clay"` | 右对齐，数字等宽 | 暖白底，霞鹜文楷姓名与简介、宋体章名和陶土色细线图标。经历通栏排列，技术标签用浅灰底色，放不下时自动换行。 |
| `"print"` | 右对齐，数字等宽 | 黑白打印。姓名与章节标题居中，宋体正文配黑体条目标题。用线宽和留白区分层次。 |
| `"sidebar"` | 右侧等宽日期，空间不足时移到标题下方 | 技能速览。左栏集中展示个人信息和技能，右栏展示经历和成果。项目标题统一用炭黑色，绿色 ↗ 表示整个标题均可点击。 |
| `"index"` | 职务下方，数字等宽 | 索引。白底、黑灰无衬线字体。左侧列出职务和日期，右侧对齐公司、项目和成果。浅灰圆角底色标记可点击的联系方式。 |
| `"bloom"` | 右对齐，数字等宽 | 花信。浅蓝页头、彩色章节标记和圆角标签。项目标题统一用深蓝色，蓝色 ↗ 表示整个标题可点击。 |

在 `resume(...)` 中显式指定的参数优先于主题。例如，在白纸上打印时，可以用 `resume(theme: "ivory", background: white)` 去掉底色，保留原有的排版和图形。

### 陶土

陶土主题参考 [Claude 产品页](https://claude.com/product/overview) 的字体搭配与留白。姓名与短简介使用 LXGW WenKai Medium，西文使用 Source Serif 4。暖灰细线分隔章节，标题旁的图标用略带弧度的轮廓保留一点手绘感。联系方式使用灰色图标。

- 用 `resume(theme: "clay", data: data)` 时，章节的 `id` 决定图标。`"experience"` 或 `"work"` 用公文包，`"open-source"` 或 `"projects"` 用纸飞机，`"skills"` 用铅笔，`"education"` 用书页。其他章节和手写的一级标题用星芒。
- 打印时可用 `background: white` 去掉底色。设置 `icons: none` 可以隐藏章节图标、联系方式图标和链接箭头，保留可点击的文字。

### 索引

用 `resume(theme: "index", data: data)` 生成索引式简历。版式参考 [OpenAI 研究索引](https://openai.com/zh-Hans-CN/research/index/) 和 [ChatGPT](https://chatgpt.com/)。中文使用 MiSans 可变字体，西文和数字使用 Inter。姓名与求职方向优先排在同一行，简介放在联系方式上方。带有 `link` 的联系方式整项可点击。

- 左栏默认占正文宽度的 23%。把职务填在 `subtitle`，任职时间填在 `period`。短标签排在日期下方，放不下一行或省略正文时，标签移到项目标题下方。项目名称较长时，可以用 `theme: (base: "index", side-width: 21%)` 给右栏多留些空间。
- 省略日期或版面过窄时，条目使用整行宽度。相邻经历之间的细线在换页时自动隐藏。多页简历在右下角显示当前页和总页数。

### 花信

用 `resume(theme: "bloom", data: data)` 生成参考 Material Design 3 的单栏简历。提供照片后，照片会替换页头插画。设置 `icons: none` 可以隐藏插画、标记和箭头，链接仍可点击。

章节标记按 `id` 选择。`"experience"` 或 `"work"` 用圆角公文包，`"open-source"` 或 `"projects"` 用 Git 分支，`"skills"` 用新芽，`"education"` 用书页。其他章节和手写的一级标题用花朵。

中文姓名和章名使用霞鹜 975 圆体 SC 的 700W 字重，正文与标签使用 Noto Sans CJK SC。西文和数字优先使用 [Google Sans](https://fonts.google.com/specimen/Google+Sans)，缺少时回退到 Noto Sans。

### 技能速览

用 `resume(theme: "sidebar", data: data)` 生成双栏简历。布局参考 GitHub 个人主页，左栏默认占正文宽度的 27%。姓名、职位和章名用未来荧黑 SC 窄体，正文用 Sarasa UI SC，日期用 Sarasa Mono SC。建议把简短的技能关键词放在左栏，在右栏用 `tags` 标出每个项目用到的工具，再用一两句话说明成果。

- 姓名旁的像素图案由姓名在本地生成。姓名较长、提供照片或设置 `icons: none` 时自动隐藏。用 `theme: (base: "sidebar", avatar: none)` 可以只关闭图案。
- 用 `sidebar-sections` 指定左栏章节的 `id`，用 `sidebar-width` 调整栏宽。例如，要把教育经历也移到左栏并缩小段间距，可用 `theme: (base: "sidebar", sidebar-sections: ("skills", "education"), sidebar-width: 34%, spacing: 1em)`。

### 黑白打印

用 `resume(theme: "print", data: data)` 排版。正文使用 11 pt 的 Noto Serif CJK SC 和 Source Serif 4，条目标题、日期和联系方式使用 Noto Sans 与 Noto Sans CJK SC。多页简历会在页脚居中显示当前页和总页数。

- 模板的文字和线条只用黑版（K 100%），标签没有底色。照片和自定义内容保留原色，若需整份文件都为黑白，请使用灰度照片并避免自行指定彩色文字。
- 条目标题保留 PDF 链接。简短的 HTTP 或 HTTPS 网址还会印在标题下方，省略协议前缀。过长或带查询参数、片段的地址只保留为链接。联系方式按 `content` 原样显示，建议直接写出邮箱和个人主页地址。

### 编写自己的主题

`theme` 也接受字典。`base` 选择基础主题，默认是 `"teal"`。优先级从高到低为 `resume` 的显式参数、主题字典、基础主题。可以把字典单独保存在 `my-theme.typ`，用 `#import "my-theme.typ": custom` 导入，无需修改包源码。

主题字典中，`heading-font` 控制一级标题，`clay` 和 `ivory` 的 `summary-font` 控制短简介，`print` 的 `label-font` 控制条目标题、日期和联系方式。仅替换某一处时，例如 `theme: (base: "clay", heading-font: "Noto Sans CJK SC")`，姓名和简介保持不变。

下面的示例沿用黑白打印主题的排版，将条目标题改用与姓名相同的字体。

```typst
#import "@preview/golixp-resume-zh-cn:0.2.0": resume

#let custom = (
  base: "print",
  entry: (t, job) => (t.base.entry)(t, (..job, title: text(font: t.display-font, job.title))),
)
#let (doc, entry, ..) = resume(theme: custom)
#show: doc
= 工作经历
#entry(title: [某科技公司], subtitle: [工程师], period: [2021 – 至今])
```

每个渲染函数的第一个参数 `t` 是合并后的主题。可以像上例那样调用基础主题的函数，也可以直接排列原始字段，如 `job.title`、`job.subtitle`、`job.period`、`job.location` 和 `job.tags`。未指定的可选文字字段为 `none`，数组默认为 `()`，组件宽度默认为 `auto`，由主题决定。

| 可覆盖的函数 | 输入与职责 |
| --- | --- |
| `document(t, body)` | 设置页面、字体和列表等样式，输出正文 `body`。 |
| `header(t, person)` | 用姓名、职位、联系方式、照片等字段排版个人信息。 |
| `section(t, heading)` | 处理原生一级标题元素，标题内容为 `heading.body`。 |
| `entry(t, job)` | 接收一条完整的经历，自行排版日期、标题、标签和正文。 |
| `skills(t, group)` | 接收 `category`、`items`、`width`，自动跳过空技能组。 |
| `layout(t, data, render)` | 仅用于结构化写法。可按 `data.sections` 的 `id` 分栏、排序，也可以直接使用 Typst 的 `grid`。 |

在 `layout` 中用 `(render.profile)(data.profile)` 输出个人信息，直接插入 `data.summary`。用 `(render.section)(s)` 输出整个章节，或用 `(render.item)(item)` 单独排版一项。所有辅助函数都沿用当前主题。

### 默认配置

| 参数 | 默认值 |
| --- | --- |
| `theme` | `"teal"` |
| `accent` | `rgb("#08665f")` |
| `font` | IBM Plex Sans 和文渊黑体，回退到 Noto Sans 和 Noto Sans CJK SC |
| `display-font` | Libertinus Serif，中文回退到 Noto Serif CJK SC。只指定 `font` 时，姓名和一级标题跟随正文字体。 |
| `size`、`leading`、`spacing` | `10.5pt`、`0.91em`、`1.08em`，分别控制字号、行间距、段落与组件间距 |
| `margin` | `(x: 1.75cm, top: 2cm, bottom: 1.5cm)` |

如需微调，可用 `secondary` 修改次要文字颜色（默认 `rgb("#50636e")`），用 `justify: true` 开启正文两端对齐。

### 批量生成

用数组保存多条记录，筛选或排序后交给同一个 `entry`。下面的例子将工作与项目一起排成黑白打印稿。

```typst
#import "@preview/golixp-resume-zh-cn:0.2.0": resume

#let (doc, entry, ..) = resume(theme: "print")
#show: doc

= 工作与项目经历
#let entries = (
  (title: [某科技公司], subtitle: [后端工程师], period: [2021.06 – 至今], body: [开发任务调度平台。]),
  (title: [日志分析工具], subtitle: [开源项目维护者], link: "https://example.org", body: [串联跨服务日志。]),
)
#for item in entries { entry(..item) }
```

## 从 0.1.x 迁移

0.2.0 更换了公开 API。要继续编译原来的简历，可以保留原来的包版本。迁移时先改导入和 `#show`，再逐个替换章节。

| 旧版 | 0.2.0 |
| --- | --- |
| `resume-doc.with(overrides: ...)`、`resume-init` | 将配置传给 `resume(...)`，解构返回值并写 `#show: doc` |
| `get-config`、`with-config` | 用普通变量保存主题参数，用局部 `set` / `show` 覆盖样式 |
| `personal-header`、`info-items` | 用 `header`，把补充信息放进 `details`，联系方式放进 `contacts` |
| `section-header`、`summary-paragraph`、`summary-list` | 使用原生标题、段落和列表，简短的简介直接写在页头下方 |
| `work-item`、`education-item`、`project-item` | `entry` 的 `title` 表示公司、学校或项目，`subtitle` 放职位、专业或角色，`tech-stack` 改为 `tags`，描述、职责和成果放进 `body` |
| `work-list`、`education-list`、`project-list` | 将记录字段改为新名称，使用 `#for item in items { entry(..item) }` |
| `award-item`、`award-list` | 把奖项和获奖时间写进对应经历的 `body` |
| `skill-category`、`skill-list`、`skill-cloud` | 用 `skills` 分类写关键词、段落或列表。某段经历用到的技术可放进 `entry` 的 `tags`。 |
| `icon`、`icon-label`、`tech-icon` | 联系方式图标改用 `contacts` 中的 `icon` 字段，章节和技能直接写文字。 |
| `two-col`、`three-col`、卡片和间距辅助函数 | 使用原生 `grid`、`block`、`box`、`v` 和 `h` |

## 开发与验证

- 新增内置主题时，在 [src/themes](src/themes) 创建与主题名相同的 `.typ` 文件，在 [src/theme.typ](src/theme.typ) 导入并加入 `presets`。可参考 [print.typ](src/themes/print.typ) 和 [sidebar.typ](src/themes/sidebar.typ)。检查、预览和打包脚本共用此注册表。
- `bash script/check.sh` 检查所有内置主题、字典主题、分栏、分页、带照片的模板、组件接口、打包模板和两份 README 的代码块。临时目录会自动清理。
- `bash script/pdf2webp.sh` 从公开示例重新生成预览图，需要 `cwebp` 或 ImageMagick。
- `script/publish.sh` 仅在本地生成包。打包时根据 `typst.toml` 替换模板导入，只复制清单内的文件。提交前仍应核对示例正文和缩略图。
- GitHub Actions 在分支推送和 PR 时执行测试。手动运行 `release.yml` 可下载预览，推送标签会发布 PDF。复制该工作流到自己的仓库时，可修改 `TYPST_SOURCE`，路径不含扩展名。

## 许可证

[MIT](LICENSE) · 部分代码和文档由 AI 辅助编写。
