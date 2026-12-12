# Google Sans

`GoogleSans-Latin.ttf` 是供花信主题使用的 [Google Sans 可变字体](https://github.com/google/fonts/tree/main/ofl/googlesans)子集，保留拉丁字母、数字、常用标点、箭头和可变轴。字体遵循 [SIL Open Font License 1.1](OFL.txt)，仅随源码提供。

在仓库根目录运行以下命令可重新生成子集。

```bash
mkdir -p build/bloom/fonts
curl -fL 'https://raw.githubusercontent.com/google/fonts/main/ofl/googlesans/GoogleSans%5BGRAD,opsz,wght%5D.ttf' -o build/bloom/fonts/GoogleSans.ttf
echo 'd0a87d835a944b8b40d0e82a5651bb59ab97b936a2aeed5946eb57e7b2a3a90a  build/bloom/fonts/GoogleSans.ttf' | sha256sum -c -
uvx --from fonttools==4.60.1 pyftsubset build/bloom/fonts/GoogleSans.ttf \
  --output-file=fonts/google-sans/GoogleSans-Latin.ttf \
  --unicodes='U+0000-024F,U+0300-036F,U+1E00-1EFF,U+2000-206F,U+20A0-20CF,U+2100-214F,U+2190-21FF,U+2212,U+FEFF,U+FFFD' \
  --layout-features='*' --name-IDs='*' --name-languages='*'
```
