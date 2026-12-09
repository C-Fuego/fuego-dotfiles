-- scrolling 布局参数（对应 niri layout.kdl）
-- https://wiki.hypr.land/configuring/layouts/scrolling-layout/
hl.config({
	scrolling = {
		column_width = 0.5,
		explicit_column_widths = "0.33333, 0.5, 0.66667",
		focus_fit_method = 1,
		wrap_focus = false,
		fullscreen_on_one_column = true,
		-- 点击始终跟随；恢复默认可见阈值，避免窗口点选迟钝
		follow_focus = 1,
		follow_min_visible = 1,
	},
})
