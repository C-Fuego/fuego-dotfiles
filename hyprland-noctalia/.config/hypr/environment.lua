-- 环境变量与光标（Umbriel 对应 environment.toml）
-- Wayland 会话变量由 Hyprland 管理，这里不覆盖

hl.env("LANGUAGE", "zh_CN:en")
hl.env("LANG", "zh_CN.UTF-8")

-- 输入法
hl.env("XMODIFIERS", "@im=fcitx")
hl.env("QT_IM_MODULES", "wayland;fcitx")
hl.env("QT_IM_MODULE", "fcitx")
hl.env("SDL_IM_MODULE", "fcitx")

-- Qt 主题
hl.env("QT_QPA_PLATFORMTHEME", "gtk3")
hl.env("QT_QPA_PLATFORMTHEME_QT6", "gtk3")

-- Noctalia 图标主题与 Electron Wayland
hl.env("QS_ICON_THEME", "Papirus")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")
hl.env("EDITOR", "nvim")

-- 光标主题和尺寸
hl.env("XCURSOR_THEME", "Adwaita")
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")

-- N 卡双显卡时可按需启用
-- hl.env("GSK_RENDERER", "gl")

hl.config({
    cursor = {
        inactive_timeout = 15,
    },
})
