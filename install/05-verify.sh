#!/usr/bin/env bash
# 05-verify.sh — 安装后核验: 包对账 + 配置/软链部署验证
# 依赖: 00-utils.sh 已 source, ENV 已设置, HOME 为部署目标

verify_install() {
    section "Verification" "审计系统状态"

    local distro="${ENV%%/*}"
    local sub="${ENV#*/}"
    local wm="${sub%%-*}"

    # 1. 包清单对账 (官方 + 自建repo; AUR 包因来源多样仅核实有装)
    local PKG_DIR="$REPO_DIR/install/packages"
    local tocheck=()
    local aur_pkgs=()
    local file p
    for file in \
        "$PKG_DIR/common.txt" \
        "$PKG_DIR/$distro.txt" \
        "$PKG_DIR/$wm.txt" \
        "$PKG_DIR/aur.txt" ; do
        [[ -f "$file" ]] || continue
        while IFS= read -r p; do
            [[ -z "$p" ]] && continue
            case "$p" in
                @fuego:*) tocheck+=("${p#@fuego:}") ;;   # 自建 repo 包, pacman -Q 可查
                @*)       aur_pkgs+=("${p#@}") ;;        # AUR 包
                *)        tocheck+=("$p") ;;
            esac
        done < <(read_pkg_list "$file")
    done

    if [[ ${#tocheck[@]} -gt 0 ]]; then
        log "核对 ${#tocheck[@]} 个官方/自建repo包..."
        local missing=()
        for p in "${tocheck[@]}"; do
            pacman -Q "$p" >/dev/null 2>&1 || missing+=("$p")
        done
        if [[ ${#missing[@]} -gt 0 ]]; then
            error "以下包未安装成功:"
            printf '   \033[1;31m->\033[0m %s\n' "${missing[@]}"
            return 1
        else
            success "所有官方/自建repo包已安装"
        fi
    fi

    # AUR 包单独提示 (不强校验, 避免打断)
    if [[ ${#aur_pkgs[@]} -gt 0 ]]; then
        local aur_missing=()
        for p in "${aur_pkgs[@]}"; do
            pacman -Q "$p" >/dev/null 2>&1 || aur_missing+=("$p")
        done
        if [[ ${#aur_missing[@]} -gt 0 ]]; then
            warn "部分 AUR 包未装: ${aur_missing[*]}"
        fi
    fi

    # 2. 配置部署验证 (软链指向 REPO 或关键是配置存在)
    log "验证配置部署..."
    local conf_errors=0
    local cfg
    for cfg in \
        "$HOME/.config/fish/config.fish" \
        "$HOME/.config/fcitx5" \
        "$HOME/.config/kitty" \
        "$HOME/.config/$wm" ; do
        if [[ -e "$cfg" ]]; then
            echo "   ${H_GREEN}[OK]${NC}  $cfg"
        else
            echo "   ${H_RED}[缺失]${NC} $cfg"
            conf_errors=$((conf_errors + 1))
        fi
    done

    if [[ $conf_errors -gt 0 ]]; then
        error "有 $conf_errors 个配置缺失，请检查 deploy.sh 部署"
        return 1
    fi

    success "验证全部通过"
    return 0
}
