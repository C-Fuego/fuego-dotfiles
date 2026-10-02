#!/usr/bin/env bash
# 依据 Noctalia 渲染出的 fcitx5 theme.conf 动态生成圆角半透明 PNG（panel/highlight）。
# 用法: generate-macos-png.sh <主题目录>
# 读取 theme.conf 中 [InputPanel/Background].Color（面板底色）与
# [InputPanel/Highlight].Color（高亮色），用 PIL 生成带透明通道的圆角图，
# 使 fcitx5 在无原生圆角的情况下也能得到 macOS 风格圆角玻璃面板。
set -euo pipefail

THEME_DIR="${1:-}"
if [ -z "$THEME_DIR" ]; then
    echo "usage: $0 <theme-dir>" >&2
    exit 1
fi

CONF="$THEME_DIR/theme.conf"
PY=$(command -v python3 || true)
if [ -z "$PY" ]; then
    echo "python3 not found" >&2
    exit 1
fi

"$PY" - "$CONF" "$THEME_DIR" <<'PYEOF'
import os
import re
import sys

if len(sys.argv) != 3:
    sys.exit("usage: python generate <theme.conf> <theme-dir>")

conffile, themdir = sys.argv[1], sys.argv[2]

panel_color = None
highlight_color = None
current_section = None

with open(conffile) as fh:
    for line in fh:
        line = line.strip()
        if not line:
            continue
        sm = re.match(r'^\[(.+)\]$', line)
        if sm:
            current_section = sm.group(1)
            continue
        km = re.match(r'^(\w+)\s*=\s*(.+)$', line)
        if not km:
            continue
        key, val = km.group(1), km.group(2).strip()
        if current_section == 'InputPanel/Background' and key == 'Color' and not panel_color:
            panel_color = val
        if current_section == 'InputPanel/Highlight' and key == 'Color' and not highlight_color:
            highlight_color = val


def parse_hex(s):
    s = s.strip().lstrip('#')
    if len(s) == 6:
        r, g, b = int(s[0:2], 16), int(s[2:4], 16), int(s[4:6], 16)
        return r, g, b
    return None


from PIL import Image, ImageDraw


def make_rounded(size, rgba, radius, path):
    img = Image.new('RGBA', size, (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    d.rounded_rectangle([0, 0, size[0] - 1, size[1] - 1], radius=radius, fill=rgba)
    # 圆角在四角(四周 margin 区), 中间整片不透明以便 fcitx5 九宫格拉伸。
    img.save(path)

panel_rgb = parse_hex(panel_color) if panel_color else (37, 35, 32)
highlight_rgb = parse_hex(highlight_color) if highlight_color else (208, 91, 33)


def relative_luminance(rgb):
    def f(c):
        c = c / 255.0
        return c / 12.92 if c <= 0.03928 else ((c + 0.055) / 1.055) ** 2.4
    return 0.2126 * f(rgb[0]) + 0.7152 * f(rgb[1]) + 0.0722 * f(rgb[2])


# 依据高亮块(壁纸主色)亮度动态选选中文字色, 保证对比度可读
lum = relative_luminance(highlight_rgb)
# WCAG 对比度: 白/黑 与背景比较, 选对比度更高者
def contrast(a, b):
    la, lb = relative_luminance(a), relative_luminance(b)
    hi, lo = max(la, lb), min(la, lb)
    return (hi + 0.05) / (lo + 0.05)

lbl = (0, 0, 0)
lblw = (255, 255, 255)
# 也考虑对候选块下方背景的兼容, 用色相一致的深/浅: 白或黑取对比更大
if contrast(lbl, highlight_rgb) >= contrast(lblw, highlight_rgb):
    candidate_text = lbl
else:
    candidate_text = lblw
candidate_text_hex = '#%02x%02x%02x' % candidate_text

# 写回 theme.conf: 选中文字颜色 = 动态对比色 (输入面板 + 菜单)
base = open(conffile).read()
base = re.sub(r'(HighlightCandidateColor=)[^\n]+', r'\g<1>%s' % candidate_text_hex, base)
open(conffile, 'w').write(base)
print("candidate text color ->", candidate_text_hex, "for bg", '#%02x%02x%02x' % highlight_rgb)

# panel 半透明玻璃底（alpha ~0.86，需能透过壁纸）
make_rounded((64, 64), (*panel_rgb, 219), 5, os.path.join(themdir, 'panel.png'))
# highlight 不透明圆角（macOS 强调块）
make_rounded((64, 64), (*highlight_rgb, 255), 5, os.path.join(themdir, 'highlight.png'))

print(f"panel={panel_rgb} highlight={highlight_rgb}")
print("generated panel.png / highlight.png in", themdir)
PYEOF

# 让 fcitx5 重读主题与 PNG。
# 不要 pkill fcitx5：Wayland 下输入法连接是合成器（KWin/niri 等）交给 fcitx5 进程的，
# 杀掉进程会连同那条通道一起丢掉（原生 Wayland 客户端如 kitty 会立刻打不出中文）。
# 用 DBus 切换主题值即可让 classicui 重新读取 theme.conf 与 PNG。
if pgrep -x fcitx5 >/dev/null 2>&1; then
    THEME_NAME="$(basename "$THEME_DIR")"
    theme_set() {
        gdbus call --session --dest org.fcitx.Fcitx5 --object-path /controller \
            --method org.fcitx.Fcitx.Controller1.SetConfig \
            "fcitx://config/addon/classicui" "<{'Theme': <'$1'>}>" >/dev/null 2>&1 || true
    }
    theme_set default
    sleep 1
    theme_set "$THEME_NAME"
fi
exit 0
