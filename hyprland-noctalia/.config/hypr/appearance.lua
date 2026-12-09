-- 外观（Umbriel 对应 appearance.toml）
hl.config({
    general = {
        gaps_in     = 12,
        gaps_out    = 12,
        border_size = 2,
        col = {
            active_border   = "rgb(bbc3ff)",
            inactive_border = "rgb(121318)",
        },
        layout = "scrolling",
        allow_tearing = true,
    },
    decoration = {
        rounding = 12,
        active_opacity   = 0.9,
        inactive_opacity = 0.85,
        shadow = {
            enabled = true,
            range   = 10,
            color   = 0x70000000,
        },
        blur = {
            enabled = true,
            passes = 3,
            size   = 3,
            noise  = 0.001,
            vibrancy = 1,
            ignore_opacity = true,
        },
    },
    ecosystem = {
        -- 关闭启动时的欢迎/捐赠/更新提示
        no_donation_nag = true,
        no_update_news = true,
    },
    misc = {
        vrr = 1,
        disable_hyprland_logo = true,
        force_default_wallpaper = 0,
    },
})

-- niri 的 prefer-no-csd、热角和截图路径无直接 Hyprland 核心对应
