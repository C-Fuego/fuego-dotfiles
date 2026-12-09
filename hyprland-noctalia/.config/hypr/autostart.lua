-- 自动启动（Umbriel 对应 config.toml [general].autostart + scripts/autostart.sh）
hl.on("hyprland.start", function()
    -- 插件必须在启动后重新加载
    hl.exec_cmd("hyprpm reload")
    hl.exec_cmd("noctalia -d")
    hl.exec_cmd("/usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1")
    hl.exec_cmd("sh -c 'systemctl --user set-environment XDG_SESSION_CLASS=user'")
    hl.exec_cmd("fcitx5")
    hl.exec_cmd("sh -c 'command -v easyeffects >/dev/null 2>&1 && easyeffects -w'")
    hl.exec_cmd("sh -c 'sleep 12 && ~/.config/noctalia/templates/wallpaperd/we-theme-sync --force'")
    hl.exec_cmd("xhost +si:localuser:root")
end)
