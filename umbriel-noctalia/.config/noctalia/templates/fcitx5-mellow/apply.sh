#!/usr/bin/env bash
set -euo pipefail

data_home="${XDG_DATA_HOME:-$HOME/.local/share}"
config_home="${XDG_CONFIG_HOME:-$HOME/.config}"
theme_dir="$data_home/fcitx5/themes/noctalia-mellow"
classicui="$config_home/fcitx5/conf/classicui.conf"
umbriel_config="$config_home/umbriel/config.toml"
theme=noctalia-mellow

[ -f "$theme_dir/theme.conf" ] || exit 0

read_toml() {
    local file="$1" section="$2" key="$3"
    [ -f "$file" ] || return 0
    awk -v target="[$section]" -v key="$key" '
        /^\[/ { in_section = ($0 == target); next }
        in_section && $0 ~ "^[[:space:]]*" key "[[:space:]]*=" {
            value = $0
            sub(/^[^=]*=[[:space:]]*/, "", value)
            sub(/[[:space:]]*#.*$/, "", value)
            gsub(/^["'"'"']|["'"'"']$/, "", value)
            print value
            exit
        }
    ' "$file"
}

# Squared corners only when Umbriel's window corner radius is 0 or 1;
# otherwise keep mellow's default rounded corners.
corner=$(read_toml "$umbriel_config" "appearance" "corner_radius")
case "$corner" in
    0|1) radius=0 ;;
    *) radius=9.5 ;;
esac

for f in "$theme_dir/panel.svg" "$theme_dir/highlight.svg"; do
    [ -f "$f" ] || continue
    sed -i -E "s/rx=\"[0-9.]*\"/rx=\"$radius\"/g; s/ry=\"[0-9.]*\"/ry=\"$radius\"/g" "$f"
done

mkdir -p "$(dirname "$classicui")"
touch "$classicui"

# 让正在运行的 fcitx5 重载主题（优雅内部重启，不打断进程、不丢输入法状态）。
# classicui 只在启动/重启时读取 theme.conf，壁纸换色后 theme.conf 被重写，
# 但进程仍缓存旧主题——必须触发 ReloadConfig / Restart 才会重绘。
reload_fcitx5() {
    command -v dbus-send >/dev/null 2>&1 || return 0
    if dbus-send --session --print-reply --dest=org.fcitx.Fcitx5 /controller \
        org.fcitx.Fcitx.Controller1.Restart >/dev/null 2>&1; then
        return 0
    fi
    # 回退：fcitx5-remote -r（老版本 / Restart 不可用时）
    command -v fcitx5-remote >/dev/null 2>&1 && fcitx5-remote -r >/dev/null 2>&1 || true
}

# Theme 名没变时仍要重载（颜色变了），所以不能提前 exit——统一在末尾 reload。
if ! { grep -q "^Theme=$theme$" "$classicui" && grep -q "^DarkTheme=$theme$" "$classicui"; }; then
    tmp="$(mktemp)"
    trap 'rm -f "$tmp"' EXIT
    awk -v t="$theme" '
        /^Theme=/ { print "Theme=" t; theme_set = 1; next }
        /^DarkTheme=/ { print "DarkTheme=" t; dark_set = 1; next }
        { print }
        END {
            if (!theme_set) print "Theme=" t
            if (!dark_set) print "DarkTheme=" t
        }
    ' "$classicui" >"$tmp"
    cat "$tmp" >"$classicui"
fi

reload_fcitx5

# 同时重生成 Qt6CT 的全局 QSS（让 Qt 应用跟随当前调色板；下次启动 Qt 应用生效）。
# 调色板是壁纸动态取色，QSS 里是写死十六进制，必须每次换壁纸同步重生成。
qss_regen="$config_home/qt6ct/qss/regenerate-qss.sh"
[ -x "$qss_regen" ] && bash "$qss_regen" >/dev/null 2>&1 || true

# Thunar 重载：其他 GTK 应用能自动跟随调色板变化，但 Thunar 会缓存旧 CSS，
# 需要退出守护再拉起才重读（实测换壁纸后 Thunar 保持旧色，重启后正确）。
# 只针对 Thunar，不影响其他 GTK 应用。
if pgrep -x thunar >/dev/null 2>&1; then
    thunar -q >/dev/null 2>&1 || true
    sleep 0.5
    setsid thunar </dev/null >/dev/null 2>&1 &
    disown 2>/dev/null || true
fi
