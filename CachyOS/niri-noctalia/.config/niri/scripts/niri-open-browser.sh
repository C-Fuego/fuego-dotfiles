#!/usr/bin/env bash
# 按优先级打开已安装的 Firefox 变体
# 优先级: developer-edition > nightly > 默认 firefox

# 这里按你的使用习惯调整优先级顺序
BROWSERS=(
    "firefox-developer-edition"
    "firefox-nightly"
    "firefox"
)

for cmd in "${BROWSERS[@]}"; do
    if command -v "$cmd" >/dev/null 2>&1; then
        exec "$cmd" "$@"
    fi
done

# 兜底：若以上都没有安装，提示并退出
notify-send "打开浏览器" "未检测到任何已安装的 Firefox 变体" 2>/dev/null || true
echo "Error: 未检测到已安装的 Firefox。请安装 firefox、firefox-developer-edition 或 firefox-nightly。"
exit 1