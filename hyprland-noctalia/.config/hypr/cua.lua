-- CUA Hyprland 插件：本机按 Hyprland 0.57.2 编译的实验输入版
-- 升级 Hyprland 后必须重新编译，不能复用旧模块
hl.plugin.load("/home/ignacio/Projects/cua-hyprland/libs/cua-driver/hyprland-plugin/build-input/cua-hyprland-plugin.so")

-- 插件首次加载前，配置键尚未注册；下一次配置评估再开启 transport
local function cua_loaded()
    for _, plugin in ipairs(hl.get_loaded_plugins()) do
        if plugin.name == "cua-hyprland-plugin" then
            return true
        end
    end
    return false
end

if cua_loaded() then
    hl.config({
        plugin = {
            cua = {
                enabled = true,
            },
        },
    })
end
