-- 窗口规则与图层规则（对应 niri windowrules.kdl）
-- Hyprland 的 class ≈ niri 的 app-id

--------------------
---- 全局 ----
--------------------

-- 全局透明与模糊在 hyprland.lua 的 decoration 里：0.9 / 未聚焦 0.85 / blur 3 pass

--------------------
---- shell 相关 ----
--------------------

-- quickshell 浮动窗口（设置面板、文件选择器等）
hl.window_rule({
    name  = "quickshell-float",
    match = { class = "^org\\.quickshell$" },
    float = true,
})

-- 设置窗口尺寸自适应（nyxuri-settings / Noctalia）
hl.window_rule({
    name  = "shell-settings-size",
    match = { class = "^dev\\.noctalia\\.Noctalia$|org\\.quickshell$" },
    float = true,
    size  = "65% 75%",
})

-- 图层：noctalia 状态栏不加模糊
hl.layer_rule({
    name  = "noctalia-bar",
    match = { namespace = "^noctalia-bar-bar$" },
    blur  = false,
})

-- 壁纸 backdrop（wallpaperd/mpvpaper/noctalia-wallpaper/nyxuri-wallpaper）：
-- Hyprland 没有 place-within-backdrop 概念，noctalia 的 hyprland 后端自己处理壁纸
hl.layer_rule({
    name  = "nyxuri-shell-xray-off",
    match = { namespace = "^nyxuri-shell-" },
    xray  = false,
})

--------------------
---- 常规应用 ----
--------------------

-- 设置类应用保持平铺、半宽
hl.window_rule({
    name  = "settings-half",
    match = { class = "^gnome-control-center$|^pavucontrol$|^nm-connection-editor$" },
    float = false,
    size  = "50% 100%",
})

-- 小工具浮动
hl.window_rule({
    name  = "tools-float",
    match = { class = "^org\\.gnome\\.Calculator$|^gnome-calculator$|^galculator$|^blueman-manager$|^xdg-desktop-portal-gtk$|^xdg-desktop-portal-gnome$|^xdg-desktop-portal-hyprland$|^hyprland-share-picker$" },
    float = true,
})

-- steam 通知不抢焦点、右下角
hl.window_rule({
    name  = "steam-toasts",
    match = { class = "^steam$", title = "^notificationtoasts_\\d+_desktop$" },
    float = true,
    no_focus = true,
    move  = "(100%-w)-10 (100%-h)-10",
})

hl.window_rule({
    name  = "zoom-float",
    match = { class = "^zoom$" },
    float = true,
})

-- wine
hl.window_rule({
    name  = "wine-float",
    match = { class = "^wine$" },
    float = true,
})

-- wine/explorer 托盘窗口隐藏（防占位横幅）
hl.window_rule({
    name  = "wine-tray-hide",
    match = { class = "(?i)^explorer\\.exe$", title = "(?i)^$|^Wine$|Wine System Tray|(?i)^(wineboot|services)\\.exe$" },
    float = true,
    no_focus = true,
    opacity = 0.0,
    move  = "999999 999999",
    no_shadow = true,
})

-- 特定应用透明度（其余走全局）
hl.window_rule({
    name  = "zathura-opacity",
    match = { class = "^org\\.pwmt\\.zathura$" },
    opacity = "0.8 0.8",
})

hl.window_rule({
    name  = "codium-opacity",
    match = { class = "^codium$" },
    opacity = "0.85 0.85",
})

hl.window_rule({
    name  = "steam-opacity",
    match = { class = "^steam$" },
    opacity = "0.9 0.9",
})

hl.window_rule({
    name  = "obsidian-opacity",
    match = { class = "^obsidian$" },
    opacity = "0.9 0.9",
})

-- zen 浏览器
hl.window_rule({
    name  = "zen-browser",
    match = { class = "^app\\.zen_browser\\.zen$" },
})

-- nautilus 浮动 + 黄金比例
hl.window_rule({
    name  = "nautilus-float",
    match = { class = "^org\\.gnome\\.Nautilus$|^nautilus$" },
    float = true,
    size  = "40% 44%",
})

--------------------
---- 游戏 / VRR ----
--------------------

-- VRR 已全局开启（misc.vrr=1），浏览器无需排除规则；
-- 浏览器不撕裂靠它们不触发 immediate 即可

-- 游戏与模拟器：强制不透明、关模糊、直角、免阴影，允许撕裂
hl.window_rule({
    name  = "games-vrr",
    match = {
        class = "^steam_app_.*|^gamescope$|^com\\.valvesoftware\\.Steam\\.Utility\\.gamescope$"
            .. "|^org\\.(duckstation\\.DuckStation|ppsspp\\.PPSSPP|libretro\\.RetroArch|DolphinEmu\\.dolphin-emu|citra_emu\\.citra|azahar_emu\\.Azahar|desmume\\.DeSmuME|wesnoth\\.Wesnoth)$"
            .. "|^net\\.(pcsx2\\.PCSX2|rpcs3\\.RPCS3|shadps4\\.shadPS4|kuribo64\\.melonDS|veloren\\.veloren)$"
            .. "|^io\\.(mgba\\.mGBA|openrct2\\.OpenRCT2|anuke\\.Mindustry)$"
            .. "|^io\\.github\\.(simple64\\.simple64|lime3ds\\.Lime3DS|ryubing\\.Ryujinx|streetpea\\.Chiaki4deck)$"
            .. "|^(info\\.cemu\\.Cemu|app\\.xemu\\.xemu|com\\.fightcade\\.Fightcade2|com\\.mamedev\\.MAME|com\\.wildfiregames\\.0ad|dev\\.goats\\.xivlauncher|com\\.github\\.Anuken\\.Mindustry|org\\.openmw\\.OpenMW|org\\.openttd\\.OpenTTD|org\\.cataclysmdda\\.CataclysmDDA)$"
            .. "|^(duckstation-(qt|nogui)|pcsx2(-qt)?|rpcs3|shadps4|PPSSPP(Qt|SDL)|Vita3K|Ryujinx|suyu|sudachi|torzu|yuzu|cemu|dolphin-emu|lime3ds|citra(-qt)?|melonDS|mgba(-qt)?|simple64-gui|RMG|xemu|retroarch|mame|ggpofba|fbneo|snes9x)$"
            .. "|^((genshinimpact|yuanshen|starrail|zenlesszonezero|client-win64-shipping|wuthering waves|endfield|ffxiv_dx11|ffxiv|wow|wowclassic|league of legends|pathofexile|pathofexile_x64|pathofexile2|warframe\\.x64|r5apex|overwatch|marvelrivals|deadlock|project8)\\.exe)$"
            .. "|^(cs2|dota2|wine)$"
            .. "|^(net-minecraft-client-main-Main|Minecraft.*|factorio|RimWorldLinux|Terraria\\.bin\\.x86_64|StardewValley\\.bin\\.x86_64|Hollow_Knight\\.x86_64|deadcells|Celeste|victoria3|hoi4|ck3|stellaris|eu4|openmw|openra-(ra|cnc|d2k)|openrct2|openttd|spring|Beyond-All-Reason|mindustry|pyrogenesis|veloren-voxygen|cataclysm-tiles|wesnoth)$"
            .. "|^((RimWorldWin64|Balatro|noita|noita_dev|Hades|Hades2|xenia|xenia_canary|Cemu)\\.exe)$"
            .. "|^(com\\.moonlight_stream\\.Moonlight|moonlight|chiaki|chiaki-ng|com\\.parsecgaming\\.parsec|parsecd)$",
        title = "^Minecraft [0-9]+\\.[0-9]+(\\.[0-9]+)?.*$|^Steam Big Picture Mode$|(?i)genshin impact|zenless zone zero|honkai: star rail|wuthering waves|minecraft|victoria 3|endfield",
    },
    opacity   = "1 1",
    no_blur   = true,
    rounding  = 0,
    no_shadow = true,
    immediate = true,
})

-- 游戏启动器壳体排除（防止误伤管理界面）
hl.window_rule({
    name  = "launchers-keep-decor",
    match = { class = "^(heroic|lutris|com\\.usebottles\\.bottles|org\\.prismlauncher\\.PrismLauncher|com\\.lunarclient\\.LunarClient|openmw-launcher|dowser\\.exe|Battle\\.net\\.exe|LeagueClientUx\\.exe)$" },
    no_blur = false,
    immediate = false,
})

-- wine 日常办公工具排除
hl.window_rule({
    name  = "wine-office-exclude",
    match = { class = "^(WeChat|QQ|wps|wpscloudsvr|notepad|winword|excel|powerpnt|dingtalk|AliWangWang|Foxmail|Feishu)\\.exe$" },
    immediate = false,
})

--------------------
---- 视频与图片 ----
--------------------

-- 画中画：浮动右下角
hl.window_rule({
    name  = "pip-float",
    match = { title = "(画中画|Picture-in-Picture)" },
    float = true,
    opacity = "1 1",
    move  = "(100%-w)-20 (100%-h)-20",
})

-- 视频软件保持全不透明
hl.window_rule({
    name  = "video-players",
    match = { class = "^org\\.kde\\.kdenlive$|^mpv$|^kazumi$|^celluloid$|^virt-manager$" },
    opacity = "1 1",
})

-- 图片/视频查看器：浮动、适中尺寸、最小尺寸
hl.window_rule({
    name  = "image-viewers",
    match = {
        title  = "(图像查看器|图片查看器|Image Viewer|图片和视频|Image and Video Viewer|视频播放器|Video Player|Videos)",
        class  = "^org\\.gnome\\.Loupe$|^org\\.gnome\\.eog$|^org\\.gnome\\.Totem$|^org\\.gnome\\.Photos$|^imv$",
    },
    float = true,
    opacity = "1 1",
    size = "65% 70%",
    min_size = "1100 750",
})

--------------------
---- QQ ----
--------------------

hl.window_rule({
    name  = "qq-no-focus",
    match = { class = "^QQ$", title = "^资料卡$|^天气$" },
    no_focus = true,
})

hl.window_rule({
    name  = "qq-history-float",
    match = { class = "^QQ$", title = "^群聊的聊天记录$" },
    float = true,
})

hl.window_rule({
    name  = "qq-image-viewer",
    match = { class = "^QQ$", title = "^图片查看器$" },
    float = true,
    size  = "65% 70%",
    min_size = "1100 750",
})

--------------------
---- 工具类 ----
--------------------

hl.window_rule({
    name  = "ente-auth",
    match = { class = "^io\\.ente\\.auth$" },
    float = true,
    size  = "532 925",
})

hl.window_rule({
    name  = "mission-center",
    match = { class = "^io\\.missioncenter\\.MissionCenter$" },
    float = true,
    size  = "65% 70%",
})

hl.window_rule({
    name  = "bluetui-impala",
    match = { class = "^bluetui$|^impala$" },
    float = true,
    size  = "800 800",
})

hl.window_rule({
    name  = "clipse",
    match = { class = "^clipse$" },
    float = true,
    size  = "625 700",
})

-- shorinclip 剪贴板 TUI：浮动顶部居中
hl.window_rule({
    name  = "shorinclip",
    match = { class = "^shorinclip$" },
    float = true,
    size  = "625 700",
    move  = "((100%-w)/2) 18",
})

-- 快速终端：浮动顶部
hl.window_rule({
    name  = "quickterminal",
    match = { class = "^quickterminal$" },
    float = true,
    move  = "20 20",
})

-- scratchpad 终端：特殊工作区，中上方
hl.window_rule({
    name  = "scratchpad",
    match = { class = "^scratchpad$" },
    float = true,
    workspace = "special:scratchpad",
    size  = "50% 45%",
    move  = "((100%-w)/2) 40",
})

-- waydroid / gsr ui：全屏浮动
hl.window_rule({
    name  = "waydroid-fs",
    match = { title = "^gsr ui$", class = "^waydroid$" },
    fullscreen = true,
    float = true,
    rounding = 0,
    no_shadow = true,
})
