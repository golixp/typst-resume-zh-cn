# 中文简历模板 · Typst

[English](README_en.md) | 中文

用同一份 Typst 正文生成时间轴或紧凑版简历。姓名和章节采用宋体，正文用黑体，日期按等宽数字对齐。内置 12 个矢量图标，无需安装图标字体。

## 布局预览

| 时间轴 · 日期在左侧 | 紧凑版 · 日期在右上角 |
| --- | --- |
| [![时间轴简历](docs/timeline.webp)](docs/timeline.webp) | [![紧凑版简历](docs/compact.webp)](docs/compact.webp) |

## 从源码运行

安装 [Typst](https://typst.app/) 0.14.0 或更高版本，以及 Noto Sans、Noto Sans CJK SC 和 Noto Serif CJK SC。下面的命令在仓库根目录运行，适用于尚未发布到 Typst Universe 的版本。

```bash
typst compile example.typ
typst compile --input layout=compact example.typ compact.pdf
typst compile --root . examples/minimal.typ minimal.pdf
```

完整示例只维护在 [template/main.typ](template/main.typ)。[example.typ](example.typ) 是编译入口。开发时用 `typst watch example.typ` 实时预览。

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
#import "@preview/golixp-resume-zh-cn:0.2.0": resume, timeline, compact

#let (doc, header, entry, skills, ..) = resume(layout: timeline)
#show: doc

#header(
  "张三",
  role: [后端开发工程师],
  contacts: (
    (icon: "email", content: "zhangsan@example.com", link: "mailto:zhangsan@example.com"),
    (icon: "location", content: [北京]),
  ),
)

= 工作经历

#entry(
  title: [某科技公司],
  subtitle: [高级后端工程师],
  period: [2021.06 – 至今],
  tags: ("Go", "PostgreSQL"),
  body: [
    - 优化订单查询，将接口响应时间从 200 ms 降至 *50 ms*。
    - 负责交易系统的服务拆分和数据迁移。
  ],
)

= 专业技能

#skills([编程语言], ((name: "Go", level: [精通]), "Python", "Java"))
```

默认字体为 Noto Sans、Noto Sans CJK SC 和 Noto Serif CJK SC。若只安装了黑体，可在 `resume(...)` 中加入 `display-font: "Noto Sans CJK SC"`。

把 `layout: timeline` 换成 `layout: compact` 即可将日期移到右侧。使用 `timeline.with(width: 22%)` 或 `timeline.with(width: 3.5cm)` 调整时间栏。单条记录也能指定 `layout`。

## 组件与配置

`resume(...)` 返回已绑定同一主题的六个函数，按需解构即可。`#show: doc` 应放在简历正文之前。

| 函数 | 用法 |
| --- | --- |
| `doc` | 设置 A4 页面、正文、代码、列表、链接和原生一级标题的样式。可在后面添加局部 `set` 或 `show` 规则。 |
| `header(name)` | 可选 `role`、`contacts`、`photo` 和 `photo-width`。联系方式接受普通内容或带 `content` 的记录，`icon` 和 `link` 可省略。 |
| `entry(title: …)` | 仅标题必填。可选 `subtitle`、`period`、`location`、`link`、`tags`、`body` 和 `layout`。无日期时使用整行。 |
| `skills(category, items)` | 接受字符串、Typst 内容及含 `name` 的记录。`level` 和 `icon` 跟随各自的技能，`width` 控制分类列宽。 |
| `tags(items)` | 显示可换行的标签组。单个标签写成 `("Go",)`。 |
| `icon(name)` | 插入图标。可指定 `color` 和 `size`。 |

照片由用户文档加载。在 `header` 中传入 `photo: image("photo.jpg", width: 100%)`，并按需设置 `photo-width: 2.5cm`。文件路径相对于调用 `image` 的文件。联系方式多于四项，或与姓名并排时宽度不够，模板会把联系方式移到姓名和职位下方。列宽较小时，长网址可用简短的 `content` 配合完整的 `link`。

### 默认主题

| 参数 | 默认值 |
| --- | --- |
| `layout` | `timeline` |
| `accent`、`secondary` | `rgb("#106562")`、`rgb("#526371")` |
| `display-font` | 姓名和一级标题默认使用 Noto Serif CJK SC。只指定 `font` 时，标题跟随正文字体。 |
| `font`、`mono` | Noto Sans、Noto Sans Mono，中文均回退到 Noto Sans CJK SC |
| `size`、`leading`、`spacing` | `10.5pt`、`0.79em`、`0.95em`，分别控制字号、行间距、段落与组件间距 |
| `margin`、`justify` | `(x: 1.7cm, top: 1.75cm, bottom: 1.4cm)`、`false` |
| `icons` | `"builtin"`。传入 `none` 关闭图标，或安装 Symbols Nerd Font 后使用 `"nerd"`。 |

内置名称有 `phone`、`email`、`location`、`link`、`website`、`github`、`code`、`calendar`、`work`、`graduation`、`project`、`award`。`github` 使用分支图案。`"nerd"` 模式还支持 `go`、`rust`、`docker` 等扩展名称。

### 批量生成

用数组保存多条记录，筛选或排序后交给同一个 `entry`。下面的例子把紧凑版改成蓝色主题，并使用黑体标题。

```typst
#import "@preview/golixp-resume-zh-cn:0.2.0": resume, compact

#let (doc, entry, ..) = resume(
  layout: compact,
  accent: rgb("#23558a"),
  display-font: "Noto Sans CJK SC",
  icons: none,
)
#show: doc

= 项目经历
#let projects = (
  (title: [任务调度平台], period: [2022.03 – 2022.08], body: [支持任务依赖编排。]),
  (title: [日志分析工具], link: "https://example.org", body: [串联跨服务日志。]),
)
#for project in projects { entry(..project) }
```

## 从 0.1.x 迁移

0.2.0 更换了公开 API。要继续编译原来的简历，可以保留原来的包版本。迁移时先改导入和 `#show`，再逐个替换章节。

| 旧版 | 0.2.0 |
| --- | --- |
| `resume-doc.with(overrides: ...)`、`resume-init` | 将配置传给 `resume(...)`，解构返回值并写 `#show: doc` |
| `get-config`、`with-config` | 用普通变量保存主题参数，用局部 `set` / `show` 覆盖样式 |
| `personal-header`、`info-items` | `header`、`contacts` |
| `section-header`、`summary-paragraph`、`summary-list` | 原生标题 `= 工作经历`、段落和列表 |
| `work-item`、`education-item`、`project-item`、`award-item` | `entry` 的 `title` 表示公司、学校、项目或奖项，`subtitle` 放职位或专业，`tech-stack` 改为 `tags`，描述、职责和成果放进 `body` |
| `work-list`、`education-list`、`project-list`、`award-list` | 将记录字段改为新名称，使用 `#for item in items { entry(..item) }` |
| `skill-category`、`skill-list`、`skill-cloud` | `skills` 或 `tags`。图标和级别写进同一条技能记录。 |
| `two-col`、`three-col`、卡片和间距辅助函数 | 使用原生 `grid`、`block`、`box`、`v` 和 `h` |

## 开发与验证

- `bash script/check.sh` 编译两种布局、最小示例、接口与跨页用例、打包模板和两份 README 的代码块。临时目录会自动清理。
- `bash script/pdf2webp.sh` 从公开示例重新生成预览图，需要 `cwebp` 或 ImageMagick。
- `script/publish.sh` 仅在本地生成包。打包时根据 `typst.toml` 替换模板导入，只复制清单内的文件。提交前仍应核对示例正文和缩略图。
- GitHub Actions 在分支推送和 PR 时执行测试。手动运行 `release.yml` 可下载预览，推送标签会发布 PDF。复制该工作流到自己的仓库时，可修改 `TYPST_SOURCE`，路径不含扩展名。

## 许可证

[MIT](LICENSE) · 部分代码和文档由 AI 辅助编写。
