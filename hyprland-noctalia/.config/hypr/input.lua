-- 输入设备（Umbriel 对应 input.toml）
hl.config({
    input = {
        repeat_delay = 250,
        repeat_rate  = 35,
        follow_mouse = 1,
        touchpad = {
            tap_to_click   = true,
            natural_scroll = true,
        },
    },
})

-- niri 的 mouse accel-profile flat，只对真实鼠标生效
-- 设备名来自 hyprctl devices，换鼠标后要修改
hl.device({
    name          = "sigmachip-usb-mouse",
    accel_profile = "flat",
})
