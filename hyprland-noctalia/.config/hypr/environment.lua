-- 环境变量与光标（Umbriel 对应 environment.toml）
-- Wayland 会话变量由 Hyprland 管理，这里不覆盖

hl.env("LANGUAGE", "zh_CN:en")
hl.env("LANG", "zh_CN.UTF-8")

-- 输入法
hl.env("XMODIFIERS", "@im=fcitx")
hl.env("QT_IM_MODULES", "wayland;fcitx")
hl.env("QT_IM_MODULE", "fcitx")
hl.env("SDL_IM_MODULE", "fcitx")

-- Qt 主题（Qt5/Qt6 均用 qtengine，调色板由 caelestia 生成）
hl.env("QT_QPA_PLATFORMTHEME", "qtengine")
hl.env("QT_QPA_PLATFORMTHEME_QT6", "qtengine")

-- Noctalia 图标主题与 Electron Wayland
hl.env("QS_ICON_THEME", "Papirus")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")
hl.env("EDITOR", "nvim")

-- 光标主题和尺寸
hl.env("XCURSOR_THEME", "Adwaita")
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")

-- N 卡双显卡时可按需启用
hl.env("GSK_RENDERER", "gl")

hl.config({
	cursor = {
		inactive_timeout = 15,
	},
})

-- XWayland 缩放。eDP-1 是 2560x1600、scale=1.6；默认行为下 X11 程序按 1 倍
-- 绘制（X 屏幕只有 1600x1000），再由合成器放大 1.6 倍——非整数放大，文字和 UI
-- 全部发虚，Steam 这种纯 X11 程序最明显。关掉合成器对 XWayland 的放大后，X
-- 屏幕变成物理分辨率 2560x1600，X11 程序满分辨率绘制、1:1 显示；缩放改由各
-- toolkit 自己负责（Xft.dpi 见 ~/.Xresources，Steam 见下面那行）。
hl.config({
	xwayland = {
		force_zero_scaling = true,
	},
})

-- Steam 的 UI 是 CEF（Chromium），在 X11 下从 X 资源数据库读 Xft.dpi（见
-- ~/.Xresources 的 154），所以不需要额外的环境变量。注意：
-- STEAM_FORCE_DESKTOPUI_SCALING 在当前的 steamclient.so 里不存在（grep 结果为
-- 0），设了也是空转；真正被认的是 Chromium 的 --force-device-scale-factor，
-- 需要时写在启动参数里而不是环境变量。

-- Flatpak 应用导出目录（否则新装的 Flatpak 应用本会话内看不到）
hl.env(
	"XDG_DATA_DIRS",
	"/usr/local/share:/usr/share:/var/lib/flatpak/exports/share:/home/ignacio/.local/share/flatpak/exports/share"
)

hl.env("http_proxy", "http://127.0.0.1:7890")
hl.env("https_proxy", "http://127.0.0.1:7890")
hl.env("all_proxy", "socks5://127.0.0.1:7890")
hl.env("no_proxy", "localhost,127.0.0.1,10.0.0.0/8,192.168.0.0/16")
