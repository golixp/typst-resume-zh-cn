# Typst 中文简历

[English](README_en.md) · [MIT](LICENSE) · Typst 0.15.0+

在 `content.typ` 填写简历，在 `main.typ` 选择主题。默认使用墨青（`teal`），文末可预览全部七种主题。

## Typst Web App

[从模板新建简历](https://typst.app/app?template=golixp-resume-zh-cn&version=0.2.0)。要复现预览效果，按[字体说明](docs/fonts.md)下载主题字体，将网页端缺少的字体文件上传到项目。

## Typst 包

将 [fonts.py](scripts/fonts.py) 保存到当前目录。把 `teal` 换成所选主题，脚本会将[所需字体](docs/fonts.md)下载到 `fonts/`。编译结果为 `my-resume/main.pdf`。

```sh
typst init @preview/golixp-resume-zh-cn:0.2.0 my-resume
python3 fonts.py teal
typst compile --font-path fonts my-resume/main.typ
```

已有项目可以直接导入 `resume`。传入 `data` 排版整份简历，省略它则返回 `doc`、`header`、`entry` 和 `skills` 四个组件。

```typst
#import "@preview/golixp-resume-zh-cn:0.2.0": resume

#resume(theme: "teal", data: (
  profile: (name: "张三", role: [后端工程师]),
  sections: (
    (id: "experience", title: [工作经历], items: (
      (title: [某科技公司], period: [2021 – 至今], body: [将订单查询耗时从 200 ms 降至 50 ms。]),
    )),
  ),
))
```

## 主题预览

| 墨青 `teal` | 象牙白 `ivory` | 陶土 `clay` |
| --- | --- | --- |
| [![墨青主题](docs/teal.webp)](docs/teal.webp) | [![象牙白主题](docs/ivory.webp)](docs/ivory.webp) | [![陶土主题](docs/clay.webp)](docs/clay.webp) |

| 黑白打印 `print` | 技能速览 `sidebar` | 索引 `index` | 花信 `bloom` |
| --- | --- | --- | --- |
| [![黑白打印主题](docs/print.webp)](docs/print.webp) | [![技能速览主题](docs/sidebar.webp)](docs/sidebar.webp) | [![索引主题](docs/index.webp)](docs/index.webp) | [![花信主题](docs/bloom.webp)](docs/bloom.webp) |
