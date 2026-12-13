"""构建 Typst Universe 提交目录，或更新仓库中的主题预览。"""

import argparse
import json
import os
import re
import shutil
import struct
import subprocess
import sys
import tomllib
from pathlib import Path
from tempfile import TemporaryDirectory

ROOT = Path(__file__).resolve().parents[1]
with (ROOT / "typst.toml").open("rb") as manifest:
    PACKAGE = tomllib.load(manifest)["package"]
NAME, VERSION = PACKAGE["name"], PACKAGE["version"]
SPEC = f"@preview/{NAME}:{VERSION}"
THEMES = json.loads(subprocess.check_output(
    ["typst", "eval", "--format", "json", '{ import "src/theme.typ": presets; presets.keys() }'],
    cwd=ROOT,
))
if not re.fullmatch(r"[a-z0-9-]+", NAME) or not re.fullmatch(r"\d+\.\d+\.\d+", VERSION):
    raise SystemExit(f"包名或版本无效 {SPEC}")
if not all(re.fullmatch(r"[a-z0-9-]+", theme) for theme in THEMES):
    raise SystemExit("主题名只能包含小写字母、数字和连字符")

# 仅纳入公开模块和模板，避免把本地简历、照片或未注册主题带入提交目录。
FILES = [
    "typst.toml", "LICENSE", "lib.typ", "template/main.typ", "template/content.typ",
    "src/resume.typ", "src/theme.typ", "src/core/model.typ", "src/core/render.typ",
    "src/shared/components.typ", "src/shared/entries.typ", "src/shared/icons.typ",
    "src/themes/base.typ", *(f"src/themes/{name}.typ" for name in THEMES),
]
PREVIEWS = [Path("docs") / f"{name}{suffix}.webp" for name in THEMES for suffix in ("", "-cover")]


def use_project_fonts():
    extra = os.environ.get("TYPST_FONT_PATHS")
    os.environ["TYPST_FONT_PATHS"] = str(ROOT / "fonts") + (os.pathsep + extra if extra else "")


def readme():
    # 发布后，仓库独有的文件仍指向构建所用的提交。
    links = ("README_en.md", "docs/fonts.md", "scripts/fonts.py")
    revision = subprocess.check_output(["git", "rev-parse", "HEAD"], cwd=ROOT, text=True).strip()
    if subprocess.check_output(["git", "status", "--porcelain", "--", *links], cwd=ROOT):
        print(f"注意：包内链接指向 {revision[:8]}，文档或字体脚本有未提交改动。正式发布前请在源码提交后重新打包。", file=sys.stderr)
    text = (ROOT / "README.md").read_text(encoding="utf-8")
    for file in links:
        kind = "raw" if file.endswith(".py") else "blob"
        url = f"{PACKAGE['repository']}/{kind}/{revision}/{file}"
        text = text.replace(f"]({file})", f"]({url})")
    return text


def render(project, output, ppi, *, source="main.typ", theme=None):
    options = ["--input", f"theme={theme}"] if theme else []
    subprocess.run([
        "typst", "compile", "--package-path", project.parent, "--pages", "1",
        "--ppi", str(ppi), *options, project / source, output,
    ], check=True)


def webp(png):
    output = png.with_suffix(".webp")
    if shutil.which("cwebp"):
        subprocess.run(["cwebp", "-quiet", "-lossless", png, "-o", output], check=True)
    else:
        subprocess.run(["magick", png, "-define", "webp:lossless=true", output], check=True)


def previews(project):
    shutil.copyfile(ROOT / "scripts/gallery.typ", project / "gallery.typ")
    for name in THEMES:
        page = project / f"{name}.png"
        cover = project / f"{name}-cover.png"
        render(project, page, 144, theme=name)
        webp(page)
        render(project, cover, 180, source="gallery.typ", theme=name)
        webp(cover)
    for path in PREVIEWS:
        shutil.copyfile(project / path.name, ROOT / path)


def build(packages: Path, *, refresh=False) -> Path:
    target = packages / "preview" / NAME / VERSION
    if target.exists() or target.is_symlink():
        raise SystemExit(f"版本目录已存在，请换用空目录 {target}")
    if f'#import "{SPEC}": resume' not in (ROOT / "template/main.typ").read_text(encoding="utf-8"):
        raise SystemExit(f"template/main.typ 应导入 {SPEC}")
    target.parent.mkdir(parents=True, exist_ok=True)
    with TemporaryDirectory(dir=packages) as directory:
        stage = Path(directory)
        pkg = stage / "preview" / NAME / VERSION
        for file in FILES:
            (pkg / file).parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(ROOT / file, pkg / file)
        (pkg / "README.md").write_text(readme(), encoding="utf-8")

        project = stage / "resume"
        subprocess.run(["typst", "init", "--package-path", stage, SPEC, project], check=True)
        thumbnail = pkg / "thumbnail.png"
        render(project, thumbnail, 250)
        width, height = struct.unpack(">II", thumbnail.read_bytes()[16:24])
        if max(width, height) < 1080 or thumbnail.stat().st_size > 3 * 1024**2:
            raise SystemExit("缩略图长边至少为 1080 px，文件不能超过 3 MiB")
        if refresh:
            previews(project)
        (pkg / "docs").mkdir()
        for path in PREVIEWS:
            shutil.copyfile(ROOT / path, pkg / path)
        pkg.rename(target)
    return target


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--packages", type=Path, default=ROOT / "build/packages",
                      help="包根目录，默认 build/packages，已有版本不会被覆盖")
    mode.add_argument("--previews", action="store_true", help="只更新 docs 下的主题预览")
    args = parser.parse_args()
    use_project_fonts()
    if args.previews:
        with TemporaryDirectory() as directory:
            build(Path(directory), refresh=True)
    else:
        print(build(args.packages.resolve()))
