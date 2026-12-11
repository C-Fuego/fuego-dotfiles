-- 键位（对应 niri binds.kdl + supertab.kdl）
-- 标注“待验证”的地方跑起来后可能要微调

local M = "SUPER"
local terminal = "kitty"

--------------------
---- 应用启动 ----
--------------------

hl.bind(M .. " + T",        hl.dsp.exec_cmd("kitty --single-instance"))
hl.bind(M .. " + return",   hl.dsp.exec_cmd("kitty"))
hl.bind(M .. " + slash",    hl.dsp.exec_cmd("kitty --single-instance --class quickterminal"))
-- 浏览器：按优先级探测本机已安装的二进制（纯 Lua，不启子进程）
local function exists(path)
    local f = io.open(path, "r")
    if f then f:close() return true end
    return false
end
local browser = "xdg-open"
for _, candidate in ipairs({
    "/usr/bin/google-chrome-stable",
    "/usr/bin/google-chrome",
    "/usr/bin/google-chrome-canary",
    "/usr/bin/chromium",
    "/usr/bin/brave-browser",
    "/usr/bin/firefox",
}) do
    if exists(candidate) then browser = candidate break end
end
hl.bind(M .. " + B", hl.dsp.exec_cmd(browser))
hl.bind(M .. " + E",        hl.dsp.exec_cmd("sh -c 'thunar || env GSK_RENDERER=gl nautilus'"))
hl.bind(M .. " + ALT + E",  hl.dsp.exec_cmd("env GSK_RENDERER=gl nautilus --new-window"))
hl.bind(M .. " + ALT + O",  hl.dsp.exec_cmd("kitty --class opencode -e opencode"))

--------------------
---- 特殊功能 ----
--------------------

hl.bind(M .. " + ALT + mouse_up", function()
    local current = hl.get_config("cursor.zoom_factor")
    hl.config({ cursor = { zoom_factor = math.min(10, (current or 1) + 0.2) } })
end, { mouse = true })
hl.bind(M .. " + ALT + mouse_down", function()
    local current = hl.get_config("cursor.zoom_factor")
    hl.config({ cursor = { zoom_factor = math.max(1, (current or 1) - 0.2) } })
end, { mouse = true })
hl.bind(M .. " + SHIFT + Z", function()
    local current = hl.get_config("cursor.zoom_factor") or 1
    hl.config({ cursor = { zoom_factor = current > 1 and 1 or 3 } })
end)

hl.bind(M .. " + F1", hl.dsp.exec_cmd("sh -c 'pkill fcitx5 || fcitx5'"))
hl.bind(M .. " + F2", hl.dsp.exec_cmd("noctalia msg settings-open"))
-- 录屏：omareel record（拖选区/点窗口/点空白录整屏；再按一次或 omareel record --stop 结束）
hl.bind(M .. " + F3", hl.dsp.exec_cmd("omareel record"))
-- 截图：noctalia 内置（与主题/剪贴板历史同一套）
--   Print       区域截图（冻结屏幕 + 可标注）
--   SUPER+SHIFT+S  冻结整屏并直接标注
--   SUPER+SHIFT+W  当前焦点窗口
hl.bind("Print", hl.dsp.exec_cmd("noctalia msg screenshot-region --freeze-screen --annotate"))
hl.bind(M .. " + SHIFT + S", hl.dsp.exec_cmd("noctalia msg screenshot-annotate"))
hl.bind(M .. " + SHIFT + W", hl.dsp.exec_cmd("noctalia msg screenshot-window"))
-- 键位速查表（noctalia 插件 kenn/keybind-cheatsheet）
hl.bind(M .. " + SHIFT + slash", hl.dsp.exec_cmd("noctalia msg panel-toggle kenn/keybind-cheatsheet:cheatsheet"))
hl.bind(M .. " + F5", hl.dsp.exec_cmd("quicksave"))
hl.bind(M .. " + F8", hl.dsp.exec_cmd("quickload"))
-- 拾取焦点窗口信息 / 屏幕颜色到剪贴板（Hyprland 版，脚本在 ~/.config/hypr/scripts/hypr-pick）
hl.bind(M .. " + P",  hl.dsp.exec_cmd("/home/ignacio/.config/hypr/scripts/hypr-pick focus"))

--------------------
---- noctalia ----
--------------------

hl.bind("ALT + tab",          hl.dsp.exec_cmd("noctalia msg panel-toggle launcher"))
hl.bind(M .. " + Z",          hl.dsp.exec_cmd("sh -c 'noctalia msg panel-toggle launcher || fuzzel'"))
hl.bind(M .. " + SHIFT + P",  hl.dsp.exec_cmd("noctalia msg panel-toggle session"))
hl.bind(M .. " + ALT + V",    hl.dsp.exec_cmd("noctalia msg panel-toggle clipboard"))
hl.bind(M .. " + ALT + L",    hl.dsp.exec_cmd("noctalia msg session lock"))
hl.bind(M .. " + ALT + P",    hl.dsp.exec_cmd("sh -c 'hyprctl dispatch dpms off && noctalia msg session lock-and-suspend'"))

-- 媒体控制
hl.bind("XF86AudioRaiseVolume",  hl.dsp.exec_cmd("noctalia msg volume-up"),     { repeating = true })
hl.bind("XF86AudioLowerVolume",  hl.dsp.exec_cmd("noctalia msg volume-down"),   { repeating = true })
hl.bind("XF86AudioMute",         hl.dsp.exec_cmd("noctalia msg volume-mute"))
hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("noctalia msg brightness-up"))
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("noctalia msg brightness-down"))

--------------------
---- 窗口操作 ----
--------------------

hl.bind(M .. " + Q", hl.dsp.window.close())
-- mod+鼠标中键 关闭窗口
hl.bind(M .. " + mouse:274", hl.dsp.window.close(), { mouse = true })
-- 强制杀死：原为脚本调 niri msg，直接用 kill dispatcher
hl.bind("ALT + F4",          hl.dsp.window.kill())
-- 杀进程树 Hyprland 无对应 dispatcher，待补脚本
-- hl.bind("ALT + SHIFT + F4", ...)

hl.bind(M .. " + V",         hl.dsp.window.float({ action = "toggle" }))
hl.bind(M .. " + SHIFT + V", hl.dsp.window.cycle_next({ floating = true }))  -- 待验证
hl.bind(M .. " + N",         hl.dsp.window.cycle_next({ floating = true }))  -- 待验证
hl.bind("ALT + grave",       hl.dsp.window.cycle_next({ floating = true }))  -- 待验证
hl.bind(M .. " + ALT + N",   hl.dsp.window.cycle_next({ floating = true }))  -- 待验证

-- niri maximize-column 只是把列拉满宽，不是全屏；用 maximized 状态会让 hymission 的滚动手势失效
hl.bind(M .. " + F",         hl.dsp.layout("colresize 1.0"))
hl.bind(M .. " + ALT + F",   hl.dsp.window.fullscreen({ action = "toggle", layout_aware = true }))
hl.bind(M .. " + ESCAPE",    hl.dsp.global("toggle"))  -- 对应 toggle-keyboard-shortcuts-inhibit
-- niri quit 无对应（hyprshutdown 负责）

--------------------
---- 滚动列 ----
--------------------

-- 聚焦（scroller 带面的 focus 会 wrap）
hl.bind(M .. " + Left",  hl.dsp.layout("focus l"))
hl.bind(M .. " + Right", hl.dsp.layout("focus r"))
hl.bind(M .. " + H",     hl.dsp.layout("focus l"))
hl.bind(M .. " + L",     hl.dsp.layout("focus r"))
hl.bind(M .. " + Down",  hl.dsp.focus({ direction = "down" }))
hl.bind(M .. " + Up",    hl.dsp.focus({ direction = "up" }))
hl.bind(M .. " + J",     hl.dsp.focus({ direction = "down" }))
hl.bind(M .. " + K",     hl.dsp.focus({ direction = "up" }))
hl.bind(M .. " + W",     hl.dsp.focus({ direction = "up" }))
hl.bind(M .. " + S",     hl.dsp.focus({ direction = "down" }))

-- 预设宽度（niri switch-preset-column-width）
hl.bind(M .. " + R",         hl.dsp.layout("colresize +conf"))
-- 增减宽度 ±5%（niri set-column-width ±5%）
hl.bind(M .. " + minus",     hl.dsp.layout("colresize -0.05"))
hl.bind(M .. " + equal",     hl.dsp.layout("colresize +0.05"))
-- 展开占满空闲空间（niri expand-column-to-available-width）
hl.bind(M .. " + CTRL + F",  hl.dsp.layout("fit expand"))
-- 居中当前列（niri center-column）
hl.bind(M .. " + C",         hl.dsp.layout("center"))
-- 居中可见列（niri center-visible-columns）
hl.bind(M .. " + CTRL + C",  hl.dsp.layout("fit visible"))

-- 高度调整：scrolling 布局列内垂直方向是 dwindle 式分屏，暂无等价物
-- hl.bind(M .. " + SHIFT + R", ...) -- niri switch-preset-window-height
-- hl.bind(M .. " + CTRL + R", ...)  -- niri reset-window-height

-- 列首列尾（niri focus-column-first/last）：先滚到开头/结尾再聚焦
hl.bind(M .. " + home", hl.dsp.layout("fit tobeg"))  -- 待验证
hl.bind(M .. " + end",  hl.dsp.layout("fit toend"))  -- 待验证
-- niri move-column-to-first/last 无对应 dispatcher

-- 合并/踢出列（niri consume-or-expel 等）
hl.bind(M .. " + bracketleft",  hl.dsp.layout("consume_or_expel prev"))
hl.bind(M .. " + bracketright", hl.dsp.layout("consume_or_expel next"))
hl.bind(M .. " + A",            hl.dsp.layout("consume_or_expel prev"))
hl.bind(M .. " + D",            hl.dsp.layout("consume_or_expel next"))
hl.bind(M .. " + comma",        hl.dsp.layout("consume"))
hl.bind(M .. " + period",       hl.dsp.layout("expel"))
hl.bind(M .. " + SHIFT + A",    hl.dsp.layout("consume"))
hl.bind(M .. " + SHIFT + D",    hl.dsp.layout("expel"))

-- 列内交换（niri move-column-left/right 的近似）
hl.bind(M .. " + CTRL + Left",  hl.dsp.layout("swapcol l"))
hl.bind(M .. " + CTRL + Right", hl.dsp.layout("swapcol r"))
hl.bind(M .. " + CTRL + H",     hl.dsp.layout("swapcol l"))
hl.bind(M .. " + CTRL + L",     hl.dsp.layout("swapcol r"))
hl.bind(M .. " + CTRL + A",     hl.dsp.layout("swapcol l"))
hl.bind(M .. " + CTRL + D",     hl.dsp.layout("swapcol r"))

-- 列内窗口上下移动（niri move-window-up/down）
hl.bind(M .. " + CTRL + J", hl.dsp.window.swap({ direction = "down" }))
hl.bind(M .. " + CTRL + K", hl.dsp.window.swap({ direction = "up" }))
hl.bind(M .. " + CTRL + S", hl.dsp.window.swap({ direction = "down" }))
hl.bind(M .. " + CTRL + W", hl.dsp.window.swap({ direction = "up" }))

-- 列标签页模式（niri toggle-column-tabbed-display）映射为 hyprland 分组
hl.bind(M .. " + SHIFT + X", hl.dsp.group.toggle())

--------------------
---- 工作区 ----
--------------------

for i = 1, 9 do
    hl.bind(M .. " + " .. i,          hl.dsp.focus({ workspace = i }))
    hl.bind(M .. " + CTRL + " .. i,   hl.dsp.window.move({ workspace = i }))
end

hl.bind(M .. " + U",   hl.dsp.focus({ workspace = "e+1" }))
hl.bind(M .. " + I",   hl.dsp.focus({ workspace = "e-1" }))
hl.bind(M .. " + page_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(M .. " + page_up",   hl.dsp.focus({ workspace = "e-1" }))
hl.bind(M .. " + CTRL + U",  hl.dsp.window.move({ workspace = "e+1" }))
hl.bind(M .. " + CTRL + I",  hl.dsp.window.move({ workspace = "e-1" }))
-- niri move-workspace-up/down（调整工作区顺序）Hyprland 无对应 dispatcher，待找
-- hl.bind(M .. " + SHIFT + U", ...)
-- hl.bind(M .. " + SHIFT + I", ...)
-- hl.bind(M .. " + SHIFT + page_down", ...)
-- hl.bind(M .. " + SHIFT + page_up", ...)

-- mod+shift+滚轮 切换工作区（niri cooldown 150 → binds.scroll_event_delay）
hl.config({ binds = { scroll_event_delay = 150 } })
hl.bind(M .. " + SHIFT + mouse_down", hl.dsp.focus({ workspace = "e+1" }), { mouse = true })
hl.bind(M .. " + SHIFT + mouse_up",   hl.dsp.focus({ workspace = "e-1" }), { mouse = true })
-- mod+滚轮 左右切换聚焦
hl.bind(M .. " + mouse_down", hl.dsp.layout("focus r"), { mouse = true })
hl.bind(M .. " + mouse_up",   hl.dsp.layout("focus l"), { mouse = true })
-- mod+ctrl+滚轮 移动列
hl.bind(M .. " + CTRL + SHIFT + mouse_down", hl.dsp.window.move({ workspace = "e+1" }), { mouse = true })
hl.bind(M .. " + CTRL + SHIFT + mouse_up",   hl.dsp.window.move({ workspace = "e-1" }), { mouse = true })
hl.bind(M .. " + CTRL + mouse_down", hl.dsp.layout("move +col"), { mouse = true })
hl.bind(M .. " + CTRL + mouse_up",   hl.dsp.layout("move -col"), { mouse = true })

-- 鼠标侧键上下切换聚焦
hl.bind(M .. " + mouse:275", hl.dsp.focus({ direction = "up" }),   { mouse = true })
hl.bind(M .. " + mouse:276", hl.dsp.focus({ direction = "down" }), { mouse = true })

-- 拖动/缩放窗口
hl.bind(M .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(M .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

--------------------
---- 概览与侧边栏 ----
--------------------

-- niri-fork 的 grid-overview / supertab(recent-windows) 为 fork 专属功能，Hyprland 无对应
-- 概览：只保留 Mod+O，避免单按 Mod 误触
hl.bind(M .. " + O", function() hl.plugin.hymission.toggle("onlycurrentworkspace") end)

-- niri-sidebar 扩展是 niri 专属，待移植
-- hl.bind(M .. " + ALT + S", ...)  -- toggle-window
-- hl.bind(M .. " + M", ...)        -- toggle-window
-- hl.bind(M .. " + ALT + Z", ...)  -- toggle-visibility
-- hl.bind(M .. " + ALT + X", ...)  -- flip
-- hl.bind(M .. " + ALT + R", ...)  -- reorder

--------------------
---- scratchpad ----
--------------------

-- niri 的 scratchpad 窗口规则映射为 special workspace
hl.bind(M .. " + grave",       hl.dsp.workspace.toggle_special("scratchpad"))
hl.bind(M .. " + SHIFT + grave", hl.dsp.window.move({ workspace = "special:scratchpad" }))
