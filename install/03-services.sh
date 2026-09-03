#!/usr/bin/env bash
# 03-services.sh — 按环境启用核心服务 (systemd / openrc 自适应)
# 依赖: 00-utils.sh 已 source, ENV 已设置

enable_services() {
    section "Services" "启用核心服务"

    local init
    init="$(detect_init)"
    log "检测到 init: $init"

    case "$init" in
        systemd)
            # 用户级核心服务 (pipewire 音频等)
            log "启用 systemd 用户服务..."
            systemctl --user enable --now pipewire.socket 2>/dev/null \
                && log "  [OK] pipewire.socket" \
                || warn "  跳过 pipewire.socket"
            systemctl --user enable --now wireplumber 2>/dev/null \
                && log "  [OK] wireplumber" \
                || warn "  跳过 wireplumber"
            ;;
        openrc)
            # OpenRC: 会话/电源管理 (loginctl 提供 reboot/poweroff/suspend)
            log "启用 OpenRC 服务..."
            sudo rc-update add elogind default 2>/dev/null \
                && sudo rc-update add dbus default 2>/dev/null \
                && log "  [OK] elogind + dbus" \
                || warn "  请手动检查 elogind/dbus openrc 服务"
            sudo rc-update add alsasound default 2>/dev/null \
                && log "  [OK] alsasound" || warn "  跳过 alsasound"
            # PipeWire 用户服务在 blacklist 中说明, 由合成器 autostart 拉起即可
            ;;
        *)
            warn "未知 init, 跳过服务启用"
            ;;
    esac

    success "服务处理完成"
}
