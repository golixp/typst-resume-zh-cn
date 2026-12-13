"""在临时的 Typst 包目录里验证模板和文档。"""

import os
import re
import subprocess
from pathlib import Path
from tempfile import TemporaryDirectory

from package import NAME, ROOT, SPEC, THEMES, VERSION, build, use_project_fonts

from fonts import THEMES as FONT_THEMES

missing_fonts = set()


def render(code, output, *, root=ROOT, option=None, error=None):
    command = ["typst", "compile", "--diagnostic-format", "short", "--root", "."]
    if option:
        command.extend(["--input", option])
    result = subprocess.run(
        [*command, "-", output], cwd=root, input=code, encoding="utf-8", stderr=subprocess.PIPE, check=False
    )
    if error:
        if result.returncode and error in result.stderr:
            return
        raise SystemExit(f"应报错「{error}」\n{code}\n{result.stderr}")
    if result.returncode:
        raise SystemExit(f"编译检查失败 {option or ''}\n{code}\n{result.stderr}")
    for warning in result.stderr.splitlines():
        _, marker, family = warning.partition("unknown font family: ")
        if marker:
            missing_fonts.add(family)
        else:
            print(warning)


def check_examples(tmp):
    web = f"https://typst.app/app?template={NAME}&version={VERSION}"
    for doc in ("README.md", "README_en.md"):
        text = (ROOT / doc).read_text(encoding="utf-8")
        if f"]({web})" not in text or f"typst init {SPEC} " not in text:
            raise SystemExit(f"{doc} 的 Web App 链接和 typst init 应使用 {SPEC}")
        links = re.findall(r"\]\(([^)]+)\)", text)
        links.extend(re.findall(r'\b(?:href|src)="([^"]+)"', text))
        for link in links:
            if not link.startswith(("https://", "#")) and not (ROOT / link).is_file():
                raise SystemExit(f"{doc} 链接的文件不存在 {link}")
        covers = re.findall(r'<a\s+href="docs/([^"]+)\.webp">\s*<img\s+src="docs/([^"]+)-cover\.webp"', text)
        if sorted(covers) != sorted((name, name) for name in THEMES):
            raise SystemExit(f"{doc} 每个主题都应有一张链接到对应整页的封面")
        samples = re.findall(r"^```typst[ \t]*\n(.*?)^```[ \t]*$", text, re.MULTILINE | re.DOTALL)
        if not samples or len(samples) != text.count("```typst"):
            raise SystemExit(f"{doc} 缺少完整的 Typst 示例")
        for sample in samples:
            if f'#import "{SPEC}"' not in sample or "@preview/" in sample.replace(SPEC, ""):
                raise SystemExit(f"{doc} 示例应导入 {SPEC}")
            render(sample, tmp / "example.pdf", root=tmp)


def check_errors(tmp):
    for code, message in [
        ('#resume(theme: "typo")', "、".join(THEMES)),
        ('#resume(theme: (base: "typo"))', "未知主题"),
        ('#resume(theme: (entry: red))', "主题字段 entry 需要函数"),
        ('#resume(data: (sections: ((id: "jobs", title: [工作], items: ((period: "2026"),)),)))',
         "entry 缺少 title"),
        ('#let s = (id: "jobs", title: [工作], items: ()); #resume(data: (sections: (s, s)))',
         "章节 id 重复"),
    ]:
        render('#import "lib.typ": resume\n' + code, tmp / "error.pdf", error=message)


def check_themes(tmp, project):
    (project / "photo.svg").write_text(
        '<svg xmlns="http://www.w3.org/2000/svg" width="20" height="28"><rect width="20" height="28"/></svg>',
        encoding="utf-8",
    )
    content = (project / "content.typ").read_text(encoding="utf-8")
    (project / "portrait.typ").write_text(
        content.replace('// photo: path("photo.jpg")', 'photo: path("photo.svg")'), encoding="utf-8"
    )
    main = (project / "main.typ").read_text(encoding="utf-8")
    portrait = main.replace('"content.typ"', '"portrait.typ"') + """
#context assert.eq(query(image.where(source: path("photo.svg"), width: 100%)).len(), 1)
#context assert.eq(counter(page).final().first(), 1)
"""
    sample = """
#include "main.typ"
#context {
  let titles = query(heading.where(level: 1)).map(h => h.body)
  let expected = ([工作经历], [开源项目], [专业技能], [教育经历])
  assert.eq(titles.sorted(key: repr), expected.sorted(key: repr))
  assert.eq(counter(page).final().first(), 1)
}
"""
    # 用源码中的主题字典渲染，检查改名后仍与安装包中同名预设一致。
    copy = """
#import "lib.typ": resume
#import "template/content.typ": data
#import "src/theme.typ": presets
#resume(theme: (..presets.at(sys.inputs.theme), name: "copy"), data: data)
"""
    render('#include "main.typ"', tmp / "default.svg", root=project)
    previews = set()
    for theme in THEMES:
        print(f"检查主题 {theme}", flush=True)
        option = f"theme={theme}"
        render('#include "tests/entries.typ"', tmp / "entries.pdf", option=option)
        render(sample, tmp / "template.svg", root=project, option=option)
        render(portrait, tmp / "portrait.pdf", root=project, option=option)
        render(copy, tmp / "copy.svg", option=option)
        preview = (tmp / "template.svg").read_bytes()
        if theme == "teal" and preview != (tmp / "default.svg").read_bytes():
            raise SystemExit("初始化后默认主题应为 teal")
        if preview != (tmp / "copy.svg").read_bytes() or preview in previews:
            raise SystemExit(f"{theme} 和主题字典排版不同，或与其他预设排版重复")
        previews.add(preview)

        render('#include "tests/pagination.typ"', tmp / f"{theme}-{{p}}.svg", option=option)
        for page in tmp.glob(f"{theme}-*.svg"):
            timeline = re.search(rb'd="M 0 0v [0-9.]+ *"', page.read_bytes())
            if bool(timeline) != (theme == "teal"):
                raise SystemExit(f"{page.name} 时间轴竖线异常")


def check(tmp):
    if set(THEMES) != set(FONT_THEMES):
        raise SystemExit("请同步 src/theme.typ 和 scripts/fonts.py 中的主题")
    packages = tmp / "packages"
    project = tmp / "resume"
    os.environ["TYPST_PACKAGE_PATH"] = str(packages)
    use_project_fonts()
    subprocess.run(["typst", "--version"], check=True)
    fonts = subprocess.check_output(["typst", "fonts"], encoding="utf-8").splitlines()
    required = {"Google Sans", "Noto Sans", "Noto Sans CJK SC", "Noto Serif CJK SC"}
    if missing := required.difference(fonts):
        raise SystemExit("缺少测试字体 " + "、".join(sorted(missing)))
    nerd = "true" if "Symbols Nerd Font" in fonts else "false"
    for name in (*THEMES, "custom", "minimal", "contract"):
        render(f'#include "tests/{name}.typ"', tmp / "test.pdf", option=f"nerd={nerd}")
    check_errors(tmp)

    build(packages)
    subprocess.run(["typst", "init", SPEC, project], check=True)
    subprocess.run(["typst", "compile", "--diagnostic-format", "short", "main.typ"], cwd=project, check=True)
    check_themes(tmp, project)
    check_examples(tmp)
    if missing_fonts:
        print("以下字体未安装，本次测试使用后备字体 " + "、".join(sorted(missing_fonts)))
    print("主题、接口、分页、打包和文档检查通过。")


if __name__ == "__main__":
    with TemporaryDirectory() as directory:
        check(Path(directory))
