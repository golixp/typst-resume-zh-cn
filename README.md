# 中文简历模板 · Typst

[English](README_en.md) | 中文

同一份 Typst 简历，用 `theme` 切换墨青、陶土或黑白主题。每个主题自带固定排版。日期按等宽数字对齐，内置 6 个联系方式图标，无需安装图标字体。

需要 [Typst](https://typst.app/) 0.15.0 或更高版本。

## 主题预览

| 墨青 `classic` | 陶土 `clay` | 黑白 `mono` |
| --- | --- | --- |
| [![墨青主题](docs/classic.webp)](docs/classic.webp) | [![陶土主题](docs/clay.webp)](docs/clay.webp) | [![黑白主题](docs/mono.webp)](docs/mono.webp) |

## 从源码运行

安装 Noto Sans、Noto Sans CJK SC 和 Noto Serif CJK SC 字体。下面的命令在仓库根目录运行，适用于尚未发布到 Typst Universe 的版本。

```bash
typst compile example.typ
typst compile --input theme=clay example.typ clay.pdf
typst compile --input theme=mono example.typ mono.pdf
typst compile --root . examples/minimal.typ minimal.pdf
typst compile --root . examples/entries.typ entries.pdf
```

完整示例只维护在 [template/main.typ](template/main.typ)。可在文件开头修改 `theme` 的默认值，编译时的 `--input theme=…` 参数优先。[example.typ](example.typ) 是编译入口。开发时用 `typst watch example.typ` 实时预览。

[条目示例](examples/entries.typ) 展示了设计专业学生如何整理实习与项目经历、添加作品链接、把奖项写进对应项目。可以单独复制其中任意一条 `#entry(...)`。

想单独维护自己的简历，可以把 [最小示例](examples/minimal.typ) 复制到仓库根目录，首行的路径改为 `"lib.typ"`。也可以在私有项目中安装本地包，使用 `@local/golixp-resume-zh-cn:0.2.0` 导入。不要把个人资料写入准备公开发布的模板。

还可以把当前版本装到临时包目录，在仓库外创建简历。下面的命令仅使用本地生成的包，首次运行时请确保目标目录不存在。

```bash
bash script/publish.sh "build/preview/$(bash script/publish.sh --package-id)"
typst init --package-path build @preview/golixp-resume-zh-cn:0.2.0 ../my-resume
typst compile --package-path build ../my-resume/main.typ
```

## 使用 Typst 包

对应版本上架后，可在 [Typst Web App](https://typst.app/app?template=golixp-resume-zh-cn&version=0.2.0) 新建项目，或运行 `typst init @preview/golixp-resume-zh-cn:0.2.0 my-resume`。也可以在现有文档中直接使用下面的代码。

```typst
#import "@preview/golixp-resume-zh-cn:0.2.0": resume

#let (doc, header, entry, skills) = resume(theme: "classic")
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

默认字体为 Noto Sans、Noto Sans CJK SC 和 Noto Serif CJK SC。若只安装了黑体，可在 `resume(...)` 中加入 `display-font: "Noto Sans CJK SC"`。

## 组件与配置

`resume(...)` 返回共享同一主题的四个函数，按需解构即可。`#show: doc` 应放在简历正文之前。

| 函数 | 用法 |
| --- | --- |
| `doc` | 设置 A4 页面、正文、列表、链接和原生一级标题的样式。可在后面添加局部 `set` 或 `show` 规则。 |
| `header(name)` | 可选 `role`、`details`、`contacts`、`photo` 和 `photo-width`。 |
| `entry(title: …)` | 仅标题必填。可选 `subtitle`、`period`、`location`、`link`、`tags` 和 `body`。无日期时使用整行。单个标签写成 `tags: ("Go",)`。 |
| `skills(category, items)` | 右栏可以写关键词数组、字符串或 Typst 内容。`width` 控制分类列宽。 |

### 个人信息与简介

在 `details` 中填写工作年限、城市、到岗时间等短语，每项用字符串或 Typst 内容表示。它们显示在姓名和职位下方。只有一项时写成 `details: ([北京],)`。年龄、性别等信息可自行选择是否填写。

`contacts` 单独排列电话、邮箱和个人主页等联系方式。每项可以是普通内容或带 `content` 的记录，`icon` 和 `link` 可省略。长网址可用简短的 `content` 配合完整的 `link`。

墨青主题优先把四项联系方式排在右侧两列，宽度不足时尝试单列。右侧仍放不下或联系方式超过四项时，整组移到个人信息下方。

在 `header` 中传入 `photo: path("photo.jpg")` 即可添加照片。路径相对于调用 `path` 的文件，照片会自动填满 `photo-width` 指定的列宽（默认 `2.5cm`）。如需自定义裁剪或边框，也可以直接传入 Typst 内容。

想写简介时，直接在 `#header(...)` 后写一两句普通正文即可。省略这段话就会直接进入第一个章节。

### 联系方式图标

在 `resume(...)` 中选择图标模式，在 `header` 的 `contacts` 中填写图标名。

- 默认的 `icons: "builtin"` 支持 `phone`、`email`、`location`、`link`、`website` 和 `github`。其中 `github` 使用分支图案。
- `icons: "nerd"` 还支持 `wechat`、`qq`、`zhihu`、`weibo`、`gitlab`、`linkedin`、`twitter` 和 `blog`。此模式需要自行安装 Symbols Nerd Font，包内只保存字符映射。
- `icons: none` 隐藏图标和条目标题旁的箭头，保留文字与链接。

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

- **关键词**用数组，如 `#skills([语言], ("英语（C1）", "日语（N2）"))`。单行用间隔点分隔，换行时改用空白。
- **分类描述**可以直接写字符串，也可以用 `#skills([数据库])[熟悉索引设计和慢查询分析。]`。长句会在右栏自然换行。
- **列表**在 `#skills([运维])[...]` 的内容块中用 `-` 分项。若无需分类，直接在章节下写 Typst 列表即可。

### 主题切换

在 `resume(...)` 中修改 `theme` 即可切换整份简历的配色、标题和日期位置，正文无需改动。

| `theme` | 日期位置 | 样式 |
| --- | --- | --- |
| `"classic"`（默认） | 左侧时间轴 | 白底、墨青宋体标题。日期与技能分类沿时间轴右对齐，正文中的加粗文字使用强调色。 |
| `"clay"` | 标题右侧 | 灵感来自 Claude 页面。暖白底、深色宋体标题、陶土色星号，行距和段间距略宽。 |
| `"mono"` | 标题右侧 | 白底、黑体标题、灰色细分隔线，适合黑白打印。 |

在 `resume(...)` 中显式指定的参数优先于主题。例如，打印陶土版时可用 `resume(theme: "clay", background: white)` 去掉暖白底色，保留标题和强调色。

### 默认配置

| 参数 | 默认值 |
| --- | --- |
| `theme` | `"classic"` |
| `accent` | `rgb("#106562")` |
| `font` | Noto Sans，中文回退到 Noto Sans CJK SC |
| `display-font` | 姓名和一级标题默认使用 Noto Serif CJK SC。只指定 `font` 时，标题跟随正文字体。 |
| `size`、`leading`、`spacing` | `10.5pt`、`0.79em`、`0.95em`，分别控制字号、行间距、段落与组件间距 |
| `margin` | `(x: 1.7cm, top: 1.75cm, bottom: 1.4cm)` |

如需微调，可用 `secondary` 修改次要文字颜色（默认 `rgb("#526371")`），用 `justify: true` 开启正文两端对齐。

### 批量生成

用数组保存多条记录，筛选或排序后交给同一个 `entry`。下面的例子基于黑白主题，将强调色改为蓝色。

```typst
#import "@preview/golixp-resume-zh-cn:0.2.0": resume

#let (doc, entry, ..) = resume(
  theme: "mono",
  accent: rgb("#23558a"),
  icons: none,
)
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

- `bash script/check.sh` 检查三种主题的条目示例、有无照片的完整示例、日期位置和跨页排版，也会验证最小示例、组件接口、打包模板和两份 README 的代码块。临时目录会自动清理。
- `bash script/pdf2webp.sh` 从公开示例重新生成预览图，需要 `cwebp` 或 ImageMagick。
- `script/publish.sh` 仅在本地生成包。打包时根据 `typst.toml` 替换模板导入，只复制清单内的文件。提交前仍应核对示例正文和缩略图。
- GitHub Actions 在分支推送和 PR 时执行测试。手动运行 `release.yml` 可下载预览，推送标签会发布 PDF。复制该工作流到自己的仓库时，可修改 `TYPST_SOURCE`，路径不含扩展名。

## 许可证

[MIT](LICENSE) · 部分代码和文档由 AI 辅助编写。
