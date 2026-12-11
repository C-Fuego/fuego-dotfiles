-- 键位（对应 niri binds.kdl + supertab.kdl）
-- 标注“待验证”的地方跑起来后可能要微调

local M = "SUPER"
local terminal = "kitty"

-- 1. 应用启动

hl.bind(M .. " + T",        hl.dsp.exec_cmd("kitty --single-instance"), { description = "终端（单实例）" })
hl.bind(M .. " + return",   hl.dsp.exec_cmd("kitty"), { description = "终端" })
hl.bind(M .. " + slash",    hl.dsp.exec_cmd("kitty --single-instance --class quickterminal"), { description = "终端（下拉）" })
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
hl.bind(M .. " + B", hl.dsp.exec_cmd(browser), { description = "浏览器" })
hl.bind(M .. " + E",        hl.dsp.exec_cmd("sh -c 'thunar || env GSK_RENDERER=gl nautilus'"), { description = "文件管理器" })
hl.bind(M .. " + ALT + E",  hl.dsp.exec_cmd("env GSK_RENDERER=gl nautilus --new-window"), { description = "文件管理器（新窗口）" })
hl.bind(M .. " + ALT + O",  hl.dsp.exec_cmd("kitty --class opencode -e opencode"), { description = "打开 opencode" })

-- 2. 特殊功能

hl.bind(M .. " + ALT + mouse_up", function()
    local current = hl.get_config("cursor.zoom_factor")
    hl.config({ cursor = { zoom_factor = math.min(10, (current or 1) + 0.2) } })
end, { mouse = true, description = "光标放大" })
hl.bind(M .. " + ALT + mouse_down", function()
    local current = hl.get_config("cursor.zoom_factor")
    hl.config({ cursor = { zoom_factor = math.max(1, (current or 1) - 0.2) } })
end, { mouse = true, description = "光标缩小" })
hl.bind(M .. " + SHIFT + Z", function()
    local current = hl.get_config("cursor.zoom_factor") or 1
    hl.config({ cursor = { zoom_factor = current > 1 and 1 or 3 } })
end, { description = "切换光标缩放 1x/3x" })

hl.bind(M .. " + F1", hl.dsp.exec_cmd("sh -c 'pkill fcitx5 || fcitx5'"), { description = "重启输入法" })
hl.bind(M .. " + F2", hl.dsp.exec_cmd("qs -c caelestia ipc call nexus open"), { description = "caelestia 设置" })
-- 录屏：omareel record（拖选区/点窗口/点空白录整屏；再按一次或 omareel record --stop 结束）
hl.bind(M .. " + F3", hl.dsp.exec_cmd("omareel record"), { description = "录屏" })
-- 截图：caelestia 内置（区域/冻结由 cli 的 grim+slurp+swappy 完成）
--   Print       区域截图（冻结屏幕 + 可标注）
--   SUPER+SHIFT+S  冻结整屏并直接标注
--   SUPER+SHIFT+W  当前焦点窗口
hl.bind("Print", hl.dsp.exec_cmd("caelestia screenshot -r"), { description = "区域截图" })
hl.bind(M .. " + SHIFT + S", hl.dsp.exec_cmd("caelestia screenshot -r -f"), { description = "冻结区域截图" })
hl.bind(M .. " + SHIFT + W", hl.dsp.exec_cmd("omasnap windows"), { description = "窗口截图" })
-- 键位速查表（从 binds.lua 提取 description，fuzzel 展示）
hl.bind(M .. " + SHIFT + slash", hl.dsp.exec_cmd("/home/ignacio/.config/hypr/scripts/keybinds-menu"), { description = "键位速查表" })
hl.bind(M .. " + F5", hl.dsp.exec_cmd("quicksave"), { description = "快照保存（quicksave）" })
hl.bind(M .. " + F8", hl.dsp.exec_cmd("quickload"), { description = "快照恢复（quickload）" })
-- 拾取焦点窗口信息 / 屏幕颜色到剪贴板（Hyprland 版，脚本在 ~/.config/hypr/scripts/hypr-pick）
hl.bind(M .. " + P",  hl.dsp.exec_cmd("/home/ignacio/.config/hypr/scripts/hypr-pick focus"), { description = "拾取窗口信息/取色" })

-- 3. caelestia

hl.bind("ALT + tab",          hl.dsp.exec_cmd("qs -c caelestia ipc call drawers toggle launcher"), { description = "启动器" })
hl.bind(M .. " + Z",          hl.dsp.exec_cmd("sh -c 'qs -c caelestia ipc call drawers toggle launcher || fuzzel'"), { description = "启动器（fuzzel 回退）" })
hl.bind(M .. " + SHIFT + P",  hl.dsp.exec_cmd("qs -c caelestia ipc call drawers toggle session"), { description = "会话菜单" })
hl.bind(M .. " + ALT + V",    hl.dsp.exec_cmd("caelestia clipboard"), { description = "剪贴板历史" })
hl.bind(M .. " + ALT + L",    hl.dsp.exec_cmd("qs -c caelestia ipc call lock lock"), { description = "锁屏" })
hl.bind(M .. " + ALT + P",    hl.dsp.exec_cmd("sh -c 'hyprctl dispatch dpms off; qs -c caelestia ipc call lock lock; systemctl suspend'"), { description = "锁屏并挂起" })

-- 媒体控制
hl.bind("XF86AudioRaiseVolume",  hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+"), { repeating = true , description = "音量 +"})
hl.bind("XF86AudioLowerVolume",  hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), { repeating = true , description = "音量 -"})
hl.bind("XF86AudioMute",         hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), { description = "静音" })
hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("brightnessctl set 5%+"), { description = "亮度 +" })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl set 5%-"), { description = "亮度 -" })

-- 4. 窗口操作

hl.bind(M .. " + Q", hl.dsp.window.close(), { description = "关闭窗口" })
-- mod+鼠标中键 关闭窗口
hl.bind(M .. " + mouse:274", hl.dsp.window.close(), { mouse = true , description = "关闭窗口（中键）"})
-- 强制杀死：原为脚本调 niri msg，直接用 kill dispatcher
hl.bind("ALT + F4",          hl.dsp.window.kill(), { description = "强制结束进程" })
-- 杀进程树 Hyprland 无对应 dispatcher，待补脚本
-- hl.bind("ALT + SHIFT + F4", ...)

hl.bind(M .. " + V",         hl.dsp.window.float({ action = "toggle" }), { description = "浮动切换" })
hl.bind(M .. " + SHIFT + V", hl.dsp.window.cycle_next({ floating = true }), { description = "切换浮动窗口" })    -- 待验证
hl.bind(M .. " + N",         hl.dsp.window.cycle_next({ floating = true }), { description = "切换浮动窗口" })    -- 待验证
hl.bind("ALT + grave",       hl.dsp.window.cycle_next({ floating = true }), { description = "切换浮动窗口" })    -- 待验证
hl.bind(M .. " + ALT + N",   hl.dsp.window.cycle_next({ floating = true }), { description = "切换浮动窗口" })    -- 待验证

-- niri maximize-column 只是把列拉满宽，不是全屏；用 maximized 状态会让 hymission 的滚动手势失效
hl.bind(M .. " + F",         hl.dsp.layout("colresize 1.0"), { description = "列占满宽度" })
hl.bind(M .. " + ALT + F",   hl.dsp.window.fullscreen({ action = "toggle", layout_aware = true }), { description = "全屏切换" })
hl.bind(M .. " + ESCAPE",    hl.dsp.global("toggle"), { description = "禁用/恢复全部快捷键" })    -- 对应 toggle-keyboard-shortcuts-inhibit
-- niri quit 无对应（hyprshutdown 负责）

-- 5. 滚动列

-- 聚焦（scroller 带面的 focus 会 wrap）
hl.bind(M .. " + Left",  hl.dsp.layout("focus l"), { description = "聚焦左列" })
hl.bind(M .. " + Right", hl.dsp.layout("focus r"), { description = "聚焦右列" })
hl.bind(M .. " + H",     hl.dsp.layout("focus l"), { description = "聚焦左列" })
hl.bind(M .. " + L",     hl.dsp.layout("focus r"), { description = "聚焦右列" })
hl.bind(M .. " + Down",  hl.dsp.focus({ direction = "down" }), { description = "聚焦下方窗口" })
hl.bind(M .. " + Up",    hl.dsp.focus({ direction = "up" }), { description = "聚焦上方窗口" })
hl.bind(M .. " + J",     hl.dsp.focus({ direction = "down" }), { description = "聚焦下方窗口" })
hl.bind(M .. " + K",     hl.dsp.focus({ direction = "up" }), { description = "聚焦上方窗口" })
hl.bind(M .. " + W",     hl.dsp.focus({ direction = "up" }), { description = "聚焦上方窗口" })
hl.bind(M .. " + S",     hl.dsp.focus({ direction = "down" }), { description = "聚焦下方窗口" })

-- 预设宽度（niri switch-preset-column-width）
hl.bind(M .. " + R",         hl.dsp.layout("colresize +conf"), { description = "预设列宽（循环）" })
-- 增减宽度 ±5%（niri set-column-width ±5%）
hl.bind(M .. " + minus",     hl.dsp.layout("colresize -0.05"), { description = "列宽 -5%" })
hl.bind(M .. " + equal",     hl.dsp.layout("colresize +0.05"), { description = "列宽 +5%" })
-- 展开占满空闲空间（niri expand-column-to-available-width）
hl.bind(M .. " + CTRL + F",  hl.dsp.layout("fit expand"), { description = "列填满剩余空间" })
-- 居中当前列（niri center-column）
hl.bind(M .. " + C",         hl.dsp.layout("center"), { description = "当前列居中" })
-- 居中可见列（niri center-visible-columns）
hl.bind(M .. " + CTRL + C",  hl.dsp.layout("fit visible"), { description = "可见列居中" })

-- 高度调整：scrolling 布局列内垂直方向是 dwindle 式分屏，暂无等价物
-- hl.bind(M .. " + SHIFT + R", ...) -- niri switch-preset-window-height
-- hl.bind(M .. " + CTRL + R", ...)  -- niri reset-window-height

-- 列首列尾（niri focus-column-first/last）：先滚到开头/结尾再聚焦
hl.bind(M .. " + home", hl.dsp.layout("fit tobeg"), { description = "跳到首列" })    -- 待验证
hl.bind(M .. " + end",  hl.dsp.layout("fit toend"), { description = "跳到末列" })    -- 待验证
-- niri move-column-to-first/last 无对应 dispatcher

-- 合并/踢出列（niri consume-or-expel 等）
hl.bind(M .. " + bracketleft",  hl.dsp.layout("consume_or_expel prev"), { description = "合并/踢出：向左" })
hl.bind(M .. " + bracketright", hl.dsp.layout("consume_or_expel next"), { description = "合并/踢出：向右" })
hl.bind(M .. " + A",            hl.dsp.layout("consume_or_expel prev"), { description = "合并/踢出：向左" })
hl.bind(M .. " + D",            hl.dsp.layout("consume_or_expel next"), { description = "合并/踢出：向右" })
hl.bind(M .. " + comma",        hl.dsp.layout("consume"), { description = "合并到左列" })
hl.bind(M .. " + period",       hl.dsp.layout("expel"), { description = "踢出到右列" })
hl.bind(M .. " + SHIFT + A",    hl.dsp.layout("consume"), { description = "合并到左列" })
hl.bind(M .. " + SHIFT + D",    hl.dsp.layout("expel"), { description = "踢出到右列" })

-- 列内交换（niri move-column-left/right 的近似）
hl.bind(M .. " + CTRL + Left",  hl.dsp.layout("swapcol l"), { description = "列向左交换" })
hl.bind(M .. " + CTRL + Right", hl.dsp.layout("swapcol r"), { description = "列向右交换" })
hl.bind(M .. " + CTRL + H",     hl.dsp.layout("swapcol l"), { description = "列向左交换" })
hl.bind(M .. " + CTRL + L",     hl.dsp.layout("swapcol r"), { description = "列向右交换" })
hl.bind(M .. " + CTRL + A",     hl.dsp.layout("swapcol l"), { description = "列向左交换" })
hl.bind(M .. " + CTRL + D",     hl.dsp.layout("swapcol r"), { description = "列向右交换" })

-- 列内窗口上下移动（niri move-window-up/down）
hl.bind(M .. " + CTRL + J", hl.dsp.window.swap({ direction = "down" }), { description = "窗口下移" })
hl.bind(M .. " + CTRL + K", hl.dsp.window.swap({ direction = "up" }), { description = "窗口上移" })
hl.bind(M .. " + CTRL + S", hl.dsp.window.swap({ direction = "down" }), { description = "窗口下移" })
hl.bind(M .. " + CTRL + W", hl.dsp.window.swap({ direction = "up" }), { description = "窗口上移" })

-- 列标签页模式（niri toggle-column-tabbed-display）映射为 hyprland 分组
hl.bind(M .. " + SHIFT + X", hl.dsp.group.toggle(), { description = "列标签页分组" })

-- 6. 工作区

for i = 1, 9 do
    hl.bind(M .. " + " .. i,          hl.dsp.focus({ workspace = i }), { description = "切换工作区 " .. i })
    hl.bind(M .. " + CTRL + " .. i,   hl.dsp.window.move({ workspace = i }), { description = "移动窗口到工作区 " .. i })
end

hl.bind(M .. " + U",   hl.dsp.focus({ workspace = "e+1" }), { description = "下一个工作区" })
hl.bind(M .. " + I",   hl.dsp.focus({ workspace = "e-1" }), { description = "上一个工作区" })
hl.bind(M .. " + page_down", hl.dsp.focus({ workspace = "e+1" }), { description = "下一个工作区" })
hl.bind(M .. " + page_up",   hl.dsp.focus({ workspace = "e-1" }), { description = "上一个工作区" })
hl.bind(M .. " + CTRL + U",  hl.dsp.window.move({ workspace = "e+1" }), { description = "移动窗口到下一个工作区" })
hl.bind(M .. " + CTRL + I",  hl.dsp.window.move({ workspace = "e-1" }), { description = "移动窗口到上一个工作区" })
-- niri move-workspace-up/down（调整工作区顺序）Hyprland 无对应 dispatcher，待找
-- hl.bind(M .. " + SHIFT + U", ...)
-- hl.bind(M .. " + SHIFT + I", ...)
-- hl.bind(M .. " + SHIFT + page_down", ...)
-- hl.bind(M .. " + SHIFT + page_up", ...)

-- mod+shift+滚轮 切换工作区（niri cooldown 150 → binds.scroll_event_delay）
hl.config({ binds = { scroll_event_delay = 150 } })
hl.bind(M .. " + SHIFT + mouse_down", hl.dsp.focus({ workspace = "e+1" }), { mouse = true , description = "滚轮：下一个工作区"})
hl.bind(M .. " + SHIFT + mouse_up",   hl.dsp.focus({ workspace = "e-1" }), { mouse = true , description = "滚轮：上一个工作区"})
-- mod+滚轮 左右切换聚焦
hl.bind(M .. " + mouse_down", hl.dsp.layout("focus r"), { mouse = true , description = "滚轮：聚焦右列"})
hl.bind(M .. " + mouse_up",   hl.dsp.layout("focus l"), { mouse = true , description = "滚轮：聚焦左列"})
-- mod+ctrl+滚轮 移动列
hl.bind(M .. " + CTRL + SHIFT + mouse_down", hl.dsp.window.move({ workspace = "e+1" }), { mouse = true , description = "滚轮：窗口移到下一个工作区"})
hl.bind(M .. " + CTRL + SHIFT + mouse_up",   hl.dsp.window.move({ workspace = "e-1" }), { mouse = true , description = "滚轮：窗口移到上一个工作区"})
hl.bind(M .. " + CTRL + mouse_down", hl.dsp.layout("move +col"), { mouse = true , description = "滚轮：列向右移"})
hl.bind(M .. " + CTRL + mouse_up",   hl.dsp.layout("move -col"), { mouse = true , description = "滚轮：列向左移"})

-- 鼠标侧键上下切换聚焦
hl.bind(M .. " + mouse:275", hl.dsp.focus({ direction = "up" }),   { mouse = true , description = "侧键：聚焦上方窗口"})
hl.bind(M .. " + mouse:276", hl.dsp.focus({ direction = "down" }), { mouse = true , description = "侧键：聚焦下方窗口"})

-- 拖动/缩放窗口
hl.bind(M .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true , description = "拖动窗口"})
hl.bind(M .. " + mouse:273", hl.dsp.window.resize(), { mouse = true , description = "缩放窗口"})

-- 7. 概览与侧边栏

-- niri-fork 的 grid-overview / supertab(recent-windows) 为 fork 专属功能，Hyprland 无对应
-- 概览：只保留 Mod+O，避免单按 Mod 误触
hl.bind(M .. " + O", function() hl.plugin.hymission.toggle("onlycurrentworkspace") end, { description = "工作区概览" })

-- niri-sidebar 扩展是 niri 专属，待移植
-- hl.bind(M .. " + ALT + S", ...)  -- toggle-window
-- hl.bind(M .. " + M", ...)        -- toggle-window
-- hl.bind(M .. " + ALT + Z", ...)  -- toggle-visibility
-- hl.bind(M .. " + ALT + X", ...)  -- flip
-- hl.bind(M .. " + ALT + R", ...)  -- reorder

-- 8. scratchpad

-- niri 的 scratchpad 窗口规则映射为 special workspace
hl.bind(M .. " + grave",       hl.dsp.workspace.toggle_special("scratchpad"), { description = "切换暂存区" })
hl.bind(M .. " + SHIFT + grave", hl.dsp.window.move({ workspace = "special:scratchpad" }), { description = "把窗口移到暂存区" })
