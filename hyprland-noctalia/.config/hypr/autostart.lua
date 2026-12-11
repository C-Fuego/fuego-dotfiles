-- 自动启动（Umbriel 对应 config.toml [general].autostart + scripts/autostart.sh）
hl.on("hyprland.start", function()
    -- 插件必须在启动后重新加载
    hl.exec_cmd("hyprpm reload")
    hl.exec_cmd("caelestia shell -d")
    -- 壁纸：caelestia 的壁纸层已关（shell.json background.wallpaperEnabled=false），
    -- 等它的背景层出现后再启动 waywallen，避免层顺序抢位（最多 5s）。
    hl.exec_cmd("sh -c 'for i in $(seq 1 50); do hyprctl layers 2>/dev/null | grep -q caelestia-background && break; sleep 0.1; done; waywallen --no-ui'")
    -- 把当前 waywallen 壁纸的一帧喂给 caelestia 取色
    hl.exec_cmd("sh -c 'command -v waywallen-theme-sync-caelestia >/dev/null && (pgrep -f waywallen-theme-sync-caelestia >/dev/null || waywallen-theme-sync-caelestia --watch)'")
    -- polkit 认证代理（需 pacman -S polkit-gnome；caelestia 不自带）
    hl.exec_cmd("sh -c 'test -x /usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1 && exec /usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1'")
    hl.exec_cmd("sh -c 'systemctl --user set-environment XDG_SESSION_CLASS=user'")
    hl.exec_cmd("fcitx5")
    -- 代理客户端：只留 FlClash。用 pgrep -x 匹配进程名，避免 pgrep -f 匹配到 sh -c 自己
    hl.exec_cmd("sh -c 'pgrep -x flclash >/dev/null || exec /usr/lib/flclash/FlClash'")
    -- 托盘工具（对应 .desktop 的 Exec=magpie tray）
    hl.exec_cmd("sh -c 'pgrep -x magpie >/dev/null || exec magpie tray'")
    hl.exec_cmd("sh -c 'command -v easyeffects >/dev/null 2>&1 && easyeffects -w'")
    -- 系统 autostart 条目（Hyprland 不读 /etc/xdg/autostart）
    -- 打印队列小程序按原 .desktop 延迟 30 秒启动
    hl.exec_cmd("sh -c 'sleep 30; exec system-config-printer-applet'")
    hl.exec_cmd("limine-snapper-notify")
    hl.exec_cmd("xhost +si:localuser:root")
    -- XWayland 不再由合成器缩放，X11 程序的 DPI 由 X 资源提供（见 ~/.Xresources）。
    hl.exec_cmd("sh -c 'command -v xrdb >/dev/null 2>&1 && xrdb -merge ~/.Xresources'")
end)
