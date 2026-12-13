"""按主题下载 golixp-resume-zh-cn 字体。可独立运行，无需安装 Python 包。"""

import argparse
import hashlib
import shutil
import subprocess
import sys
import tempfile
import zipfile
from http.client import HTTPException
from pathlib import Path
from urllib.parse import quote, unquote
from urllib.request import urlopen

GOOGLE = "https://raw.githubusercontent.com/google/fonts/97b86ff6f36da243cc5de16185f9e82eebec2970/ofl/"
CJK = "https://raw.githubusercontent.com/notofonts/noto-cjk/f8d157532fbfaeda587e826d4cd5b21a49186f7c/"
SARASA = "https://github.com/be5invis/Sarasa-Gothic/releases/download/v1.0.44/"
MISANS_LICENSE = "https://hyperos.mi.com/font/zh/download/"


# 每项仅列出模板用到的文件。校验的是实际交给 Typst 的字体。
def font(url, digest):
    return quote(url, safe=":/,"), {url.rsplit("/", 1)[-1]: digest}


SOURCES = {
    "noto": font(GOOGLE + "notosans/NotoSans[wdth,wght].ttf",
                 "bfb7bb691513f12e734dc346c03a03f784912432d7e3fa8e56efcf906fe86b3d"),
    "sans": font(CJK + "Sans/Variable/OTF/NotoSansCJKsc-VF.otf",
                 "2745e9681cb9d8a5c8901b62c9e1bd98c9c774365fc3b84dd467621013b51cd3"),
    "serif": font(CJK + "Serif/Variable/OTF/NotoSerifCJKsc-VF.otf",
                  "eff651e003e5b6a9cb40412db7e6618ebb709d4aca6d03f9d150984660860b5d"),
    "plex": font(GOOGLE + "ibmplexsans/IBMPlexSans[wdth,wght].ttf",
                 "3b031aa4216174205bd8471f88a49b91f093169e9e87bd5262242bc5967fe2e3"),
    "wenyuan": font("https://github.com/takushun-wu/WenYuanFonts/releases/download/v1.110/WenYuanSansSCVF.otf",
                    "5f0ff8c5752bf47f0ea806803479443f9bdd889f16a51ba8409819dc55751701"),
    "source": font(GOOGLE + "sourceserif4/SourceSerif4[opsz,wght].ttf",
                   "97b2d4da6e3cb494b5a1e66ae176914d852ccabef49e0c02c0df25f3e39aca0b"),
    "wenkai": font("https://github.com/lxgw/LxgwWenKai/releases/download/v1.522/LXGWWenKai-Medium.ttf",
                   "d4bdeb38a39151d74d084cba5090f8cb7d20bf83eedb78c35939ae70b9f4e3f6"),
    "zhisong": font("https://github.com/lxgw/LxgwNeoZhiSong/releases/download/v1.071/LXGWNeoZhiSong.ttf",
                    "fd5856f9e43513ab1ed6e50abd057b37b50f15faae1ff292c028049f168cb44f"),
    "inter": font(GOOGLE + "inter/Inter[opsz,wght].ttf",
                  "29160a80ff49ddcab2c97711247e08b1fab27a484a329ce8b813d820dc559031"),
    "misans": ("https://hyperos.mi.com/font-download/MiSans.zip", {
        "MiSansVF.ttf": "0ddef90648998900175cfdca9a6f087a2544c182f130b0ad4f7e94a03a115e79",
    }),
    "google": font(GOOGLE + "googlesans/GoogleSans[GRAD,opsz,wght].ttf",
                   "d0a87d835a944b8b40d0e82a5651bb59ab97b936a2aeed5946eb57e7b2a3a90a"),
    "yuan": font("https://github.com/lxgw/975Yuan/releases/download/26.07.26/LXGW975YuanSC-700W.ttf",
                 "f392de4cba941f3c44c7770cfed7ac3c658b46b7e3a4b2546fe155010109d403"),
    "glow": ("https://github.com/welai/glow-sans/releases/download/v0.93/GlowSansSC-Condensed-v0.93.zip", {
        "GlowSansSC-Condensed-Medium.otf": "a2a96ec2ef63e9c72ae4d305cf94e0bc90c83d2cf389b0cd934880856ae40005",
        "GlowSansSC-Condensed-ExtraBold.otf": "7ccb05130248e48b178500bbbc875d572f5fef862499305a70f2bfab96d65e8c",
        "GlowSansSC-Condensed-Heavy.otf": "d364c68d72c98e04bd01d21ebfee6bafd9787f5bb60409ddf288ed745218806f",
    }),
    "ui": (SARASA + "SarasaUiSC-TTF-1.0.44.7z", {
        "SarasaUiSC-Regular.ttf": "d353d39e948f6f826a9db6cf86ee93a68c435fc7133c33fbf29ff9d0e2edd2c0",
        "SarasaUiSC-SemiBold.ttf": "7b880eb9a55b4446f3991d5cc82423c1df164cb8cc0a3fb584398400cfdf7bac",
        "SarasaUiSC-Bold.ttf": "c147f2e5b512ea864b3b011e2e97c35d38e084c5800a48428340327bbd7f55fc",
    }),
    "mono": (SARASA + "SarasaMonoSC-TTF-1.0.44.7z", {
        "SarasaMonoSC-Regular.ttf": "5b772d5570ca1f09e478c530ef3570934c3979a139e0d018e3fa7e6a8716105d",
    }),
    "nerd": font("https://raw.githubusercontent.com/ryanoasis/nerd-fonts/adbd16ab7ca911eaca7ce3b0f2b7994207c7ecae/"
                 "patched-fonts/NerdFontsSymbolsOnly/SymbolsNerdFont-Regular.ttf",
                 "2839f0a572d4559f3f17a6fb74b8772e183f0c0a47150998ab194932cad55829"),
}

BASE = ("noto", "sans", "serif")
THEMES = {
    "teal": (*BASE, "plex", "wenyuan"),
    "clay": (*BASE, "source", "wenkai"),
    "ivory": (*BASE, "source", "zhisong"),
    "print": (*BASE, "source"),
    "index": ("noto", "sans", "inter", "misans"),
    "bloom": ("noto", "sans", "google", "yuan"),
    "sidebar": ("noto", "sans", "glow", "ui", "mono"),
}

# 调用外部解压程序前先核对压缩包。
SEVEN_ZIP_HASHES = {
    "SarasaUiSC-TTF-1.0.44.7z": "690fcaa6f872fcde520268c307cca6c37993223fadf6c9ff128bdb74c1fc92d2",
    "SarasaMonoSC-TTF-1.0.44.7z": "202e7dc6edf6edc8b289be28784e2b92e4fcff6e77d3df5ffe780073d9abd2d7",
}


def verify(path, expected):
    digest = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(1024 * 1024), b""):
            digest.update(chunk)
    if digest.hexdigest() != expected:
        raise ValueError(f"{path} 的 SHA-256 不匹配，未覆盖本地文件。请检查来源或更换输出目录。")


def install(url, files, output, sevenzip):
    missing = []
    for name, digest in files.items():
        if (output / name).exists():
            verify(output / name, digest)
        else:
            missing.append(name)
    if not missing:
        return

    with tempfile.TemporaryDirectory(dir=output) as tmp:
        folder = Path(tmp)
        source = folder / unquote(url.rsplit("/", 1)[-1])
        print(f"下载 {url}", flush=True)
        with urlopen(url, timeout=90) as response, source.open("wb") as f:
            shutil.copyfileobj(response, f)

        # 只写入清单中的文件名，不使用压缩包内的路径。
        if source.suffix == ".zip":
            with zipfile.ZipFile(source) as archive:
                members = {Path(item.filename).name: item for item in archive.infolist()}
                for name in missing:
                    if name not in members:
                        raise ValueError(f"{source.name} 中未找到 {name}")
                    with archive.open(members[name]) as src, (folder / name).open("wb") as dst:
                        shutil.copyfileobj(src, dst)
        elif source.suffix == ".7z":
            verify(source, SEVEN_ZIP_HASHES[source.name])
            subprocess.run([sevenzip, "e", "-y", source.name, *missing], cwd=folder,
                           stdout=subprocess.DEVNULL, check=True)

        for name in missing:
            verify(folder / name, files[name])
            (folder / name).replace(output / name)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    choices = {**THEMES, "base": BASE, "all": tuple(SOURCES), "nerd": ("nerd",)}
    parser.add_argument("themes", nargs="*", metavar="THEME", default=["teal"],
                        help="可多选，默认 teal。可选 " + ", ".join(choices))
    parser.add_argument("-o", "--output", type=Path, default=Path("fonts"), help="输出目录，默认 ./fonts")
    parser.add_argument("--skip-base", action="store_true", help="跳过 Noto 基础字体")
    parser.add_argument("--accept-misans", action="store_true", help="已阅读并同意 MiSans 许可 " + MISANS_LICENSE)
    parser.add_argument("--dry-run", action="store_true", help="仅列出来源和文件")
    args = parser.parse_args()
    selected = set()
    for theme in args.themes:
        if theme not in choices:
            parser.error(f"未知主题 {theme}，可选 {', '.join(choices)}")
        selected.update(choices[theme])
    if args.skip_base:
        selected.difference_update(BASE)
    if not selected:
        parser.error("base 不能单独搭配 --skip-base 使用")
    if "misans" in selected and not args.accept_misans:
        selected.remove("misans")
        print(f"跳过 MiSans。阅读并同意 {MISANS_LICENSE} 后可加 --accept-misans 下载。")

    sources = [source for key, source in SOURCES.items() if key in selected]
    if args.dry_run:
        for url, files in sources:
            print(url, *files, sep="\n  ")
        return

    sevenzip = shutil.which("7z") or shutil.which("7zz")
    if not sevenzip and any(not (args.output / name).is_file()
                            for url, files in sources if url.endswith(".7z") for name in files):
        parser.error("sidebar 需要 7-Zip。请将 7z 或 7zz 加入 PATH 后重试。")
    args.output.mkdir(parents=True, exist_ok=True)
    for url, files in sources:
        install(url, files, args.output, sevenzip)
    print(f"字体已就绪 {args.output.resolve()}")


if __name__ == "__main__":
    try:
        main()
    except (OSError, ValueError, HTTPException, zipfile.BadZipFile, subprocess.CalledProcessError) as error:
        sys.exit(f"字体下载失败，{error}")
