#!/usr/bin/env bash
# umbriel-open-browser.sh
# 按优先级打开已安装的浏览器（迁移自 fuego-dotfiles niri-open-browser.sh，扩展 Chromium/Helium 兜底）
# 优先级：Firefox 系列优先，Chromium 系列（含 Helium）兜底。

FIREFOX_BROWSERS=(
    "firefox-developer-edition"
    "firefox-nightly"
    "firefox"
)

CHROMIUM_BROWSERS=(
    "helium-browser"
    "/opt/helium-browser-bin/helium-wrapper"
    "/opt/helium-browser-bin/helium"
    "chromium"
    "chromium-browser"
    "chromium-freeworld"
    "google-chrome-stable"
    "google-chrome"
    "/opt/google/chrome/google-chrome"
    "brave"
    "brave-browser"
    "vivaldi"
    "vivaldi-stable"
    "opera"
    "microsoft-edge-stable"
    "microsoft-edge"
)

_is_available() {
    local c="$1"
    if [[ "$c" == /* ]]; then [[ -x "$c" ]]; else command -v "$c" >/dev/null 2>&1; fi
}

for cmd in "${FIREFOX_BROWSERS[@]}"; do
    if _is_available "$cmd"; then exec "$cmd" "$@"; fi
done

for cmd in "${CHROMIUM_BROWSERS[@]}"; do
    if _is_available "$cmd"; then exec "$cmd" "$@"; fi
done

notify-send "打开浏览器" "未检测到任何已安装的浏览器" 2>/dev/null || true
echo "Error: 未检测到已安装的浏览器（Firefox / Chromium / Helium 等）。" >&2
exit 1
