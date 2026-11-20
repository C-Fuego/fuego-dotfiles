#!/usr/bin/env bash
# Umbriel 会话启动脚本（迁移自 niri spawn.kdl 的 spawn-at-startup / spawn-sh-at-startup）
# 由 config.toml [general] autostart 调用：spawn 各程序 + 执行一次性环境设置。

# ---- 一次性会话设置 ----
# dbus / portal 激活环境
dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP=umbriel 2>/dev/null
/usr/lib/xdg-desktop-portal-gtk 2>/dev/null &
# GNOME tracker 修复
systemctl --user set-environment XDG_SESSION_CLASS=user 2>/dev/null
# 允许 root 通过用户 xwayland 打开窗口
xhost +si:localuser:root 2>/dev/null

# ---- 常驻程序 ----
# Noctalia 外壳
command -v noctalia     >/dev/null 2>&1 && noctalia &
# 输入法
command -v fcitx5       >/dev/null 2>&1 && fcitx5 -d &
# 截图音效守护
# X11<->剪贴板同步（QQ）
systemctl --user start linuxqq-clipsync 2>/dev/null
# Wallpaper Engine 取色兜底（Noctalia 主题同步）
( sleep 12 && ~/.local/bin/we-theme-sync --force ) &
# 神经水印
command -v activate-linux >/dev/null 2>&1 && activate-linux -t "激活CachyOS" -m "转到“设置”以激活CachyOS" &
# EasyEffects 音频效果（隐藏窗口）
command -v easyeffects >/dev/null 2>&1 && easyeffects -w &
