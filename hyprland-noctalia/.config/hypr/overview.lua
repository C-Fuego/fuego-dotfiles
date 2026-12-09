-- Hymission 概览和手势
-- 主题色与 Noctalia / Hyprland 描边共用 primary
local noctalia = require("noctalia")
local missionAccent = noctalia.colors.primary:gsub("^rgb%((%x+)%)$", "rgba(%1ff)")

hl.config({
    plugin = {
        hymission = {
            layout_engine = "expose",
            only_active_workspace = 1,
            workspace_change_keeps_overview = 1,
            overview_focus_follows_mouse = 1,
            -- 概览打开后方向键直接导航预览，按 / 进入搜索
            vim_keys = 1,
            -- 静音 vim_keys 启动警告
            vim_keys_warn = 0,
            selected_expand_scale = 1.0,
            show_focus_indicator = 1,
            focus_hover_color = missionAccent,
            focus_selected_color = missionAccent,
            focus_hover_thickness = 3,
            focus_selected_thickness = 3,
            outer_padding_top = 40,
            outer_padding_right = 40,
            outer_padding_bottom = 40,
            outer_padding_left = 40,
            row_spacing = 24,
            column_spacing = 24,
            max_preview_scale = 0.82,
            workspace_overview_max_preview_scale = 0.82,
            workspace_strip_anchor = "top",
        },
    },
})

-- 三指上下滑切工作区；概览内保持打开
hl.gesture({ fingers = 3, direction = "vertical", action = "workspace" })

-- 四指上下滑打开/关闭概览
hl.plugin.hymission.gesture({ fingers = 4, direction = "vertical", action = "toggle" })

-- 三指左右滑动滚动切换窗口
hl.plugin.hymission.gesture({ fingers = 3, direction = "horizontal", action = "scroll", mode = "layout" })
