-- 自动启动（Umbriel 对应 config.toml [general].autostart + scripts/autostart.sh）
hl.on("hyprland.start", function()
    -- 插件必须在启动后重新加载
    hl.exec_cmd("hyprpm reload")
    hl.exec_cmd("noctalia -d")
    -- 壁纸、输入法、代理客户端、EasyEffects 统一交给 XDG autostart
    -- （~/.config/autostart/*.desktop，由 systemd-xdg-autostart-generator 启动）。
    -- waywallen 等待 noctalia 壁纸层的逻辑写在它自己的 .desktop Exec 里。
    -- 把当前 waywallen 壁纸的一帧同步给 noctalia，让配色跟着壁纸走
    hl.exec_cmd("sh -c 'command -v waywallen-theme-sync >/dev/null && (pgrep -f waywallen-theme-sync >/dev/null || waywallen-theme-sync --watch)'")
    hl.exec_cmd("/usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1")
    hl.exec_cmd("sh -c 'systemctl --user set-environment XDG_SESSION_CLASS=user'")
    hl.exec_cmd("xhost +si:localuser:root")
    -- XWayland 不再由合成器缩放，X11 程序的 DPI 由 X 资源提供（见 ~/.Xresources）。
    hl.exec_cmd("sh -c 'command -v xrdb >/dev/null 2>&1 && xrdb -merge ~/.Xresources'")
end)
