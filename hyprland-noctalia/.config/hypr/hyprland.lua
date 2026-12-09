-- Hyprland 主配置入口，按 Umbriel 的模块职责拆分
-- 命名与 ~/.config/umbriel/{monitor,environment,input,animations,appearance,binds,windowrules}.toml 对应
require("monitor")
require("environment")
require("input")
require("layout")
require("animations")
require("appearance")
require("overview")
require("binds")
require("windowrules")
require("autostart")
require("cua")

-- Noctalia 动态主题最后应用，覆盖 general / group 的颜色
require("noctalia").apply_theme()
