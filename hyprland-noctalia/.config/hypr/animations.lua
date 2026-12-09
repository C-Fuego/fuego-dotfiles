-- 动画（对应 niri animations.kdl）
-- niri spring damping-ratio/stiffness 换算为 hyprland spring damping：
-- damping = 2 * sqrt(stiffness * mass) * ratio (mass = 1)
-- workspace-switch: 0.8/523 -> 36.6
-- view-movement:    0.85/423 -> 35.0
-- window-movement:  0.75/323 -> 27.0
-- window-resize:    0.85/423 -> 35.0

hl.curve("niri-switch",  { type = "spring", mass = 1, stiffness = 523, damping = 36.6 })
hl.curve("niri-move",    { type = "spring", mass = 1, stiffness = 423, damping = 35.0 })
hl.curve("niri-winmove", { type = "spring", mass = 1, stiffness = 323, damping = 27.0 })
hl.curve("niri-resize",  { type = "spring", mass = 1, stiffness = 423, damping = 35.0 })
hl.curve("easeOutExpo",  { type = "bezier", points = { {0.16, 1}, {0.3, 1} } })
hl.curve("linear",       { type = "bezier", points = { {0, 0}, {1, 1} } })

hl.animation({ leaf = "global",     enabled = true,  speed = 10,  bezier = "linear" })
-- niri workspace-switch spring 0.8/523
hl.animation({ leaf = "workspaces",       enabled = true,  speed = 10,  spring = "niri-switch",  style = "slidevert" })
hl.animation({ leaf = "workspacesIn",     enabled = true,  speed = 10,  spring = "niri-switch",  style = "slidevert" })
hl.animation({ leaf = "workspacesOut",    enabled = true,  speed = 10,  spring = "niri-switch",  style = "slidevert" })
-- niri window-open 150ms ease-out-expo
hl.animation({ leaf = "windowsIn",  enabled = true,  speed = 1.5, bezier = "easeOutExpo", style = "popin 87%" })
-- niri window-close 150ms ease-out-quad
hl.animation({ leaf = "windowsOut", enabled = true,  speed = 1.5, bezier = "linear",      style = "popin 87%" })
-- 滚动带平移（点击切换窗口）走 windows，对应 niri horizontal-view-movement 0.85/423
hl.animation({ leaf = "windows",    enabled = true,  speed = 10,  spring = "niri-move" })
-- niri horizontal-view-movement spring 0.85/423
hl.animation({ leaf = "fade",       enabled = true,  speed = 3,   bezier = "linear" })
-- niri window-resize spring 0.85/423
hl.animation({ leaf = "border",     enabled = true,  speed = 3,   bezier = "linear" })
hl.animation({ leaf = "layers",     enabled = true,  speed = 3,   bezier = "linear" })

-- niri overview-open-close 无对应（Hyprland 核心没有概览界面）
