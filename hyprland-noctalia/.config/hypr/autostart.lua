-- 自动启动（Umbriel 对应 config.toml [general].autostart + scripts/autostart.sh）
hl.on("hyprland.start", function()
    -- 插件必须在启动后重新加载
    hl.exec_cmd("hyprpm reload")
    hl.exec_cmd("noctalia -d")
    -- 壁纸：同层按 surface 创建顺序绘制，waywallen 必须晚于 noctalia 的壁纸层出现。
    -- 这里不等固定秒数，而是轮询到 noctalia-wallpaper 一出现就立即启动（最多 5s）。
    hl.exec_cmd("sh -c 'for i in $(seq 1 50); do hyprctl layers 2>/dev/null | grep -q noctalia-wallpaper && break; sleep 0.1; done; waywallen --no-ui'")
    -- 把当前 waywallen 壁纸的一帧同步给 noctalia，让配色跟着壁纸走
    hl.exec_cmd("sh -c 'command -v waywallen-theme-sync >/dev/null && (pgrep -f waywallen-theme-sync >/dev/null || waywallen-theme-sync --watch)'")
    hl.exec_cmd("/usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1")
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
