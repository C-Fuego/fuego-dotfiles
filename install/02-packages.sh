#!/usr/bin/env bash
# 02-packages.sh — 按环境安装所有软件包
# 依赖: 00-utils.sh 已 source, ENV 已设置

install_packages() {
    section "Packages" "安装 $ENV 依赖"

    local distro="${ENV%%/*}"          # CachyOS / Artix-openrc
    local sub="${ENV#*/}"               # niri-noctalia / umbriel-noctalia
    local wm="${sub%%-*}"               # niri / umbriel

    local PKG_DIR="$REPO_DIR/install/packages"
    local official=() aur=()
    local file

    # 汇总官方包: common + 发行版 + 合成器
    for file in \
        "$PKG_DIR/common.txt" \
        "$PKG_DIR/$distro.txt" \
        "$PKG_DIR/$wm.txt" ; do
        [[ -f "$file" ]] || continue
        while IFS= read -r p; do
            [[ -n "$p" ]] && official+=("$p")
        done < <(read_pkg_list "$file")
    done

    # 汇总 AUR 包
    if [[ -f "$PKG_DIR/aur.txt" ]]; then
        while IFS= read -r p; do
            [[ -n "$p" ]] && aur+=("$p")
        done < <(read_pkg_list "$PKG_DIR/aur.txt")
    fi

    log "官方包: ${#official[@]} 个, AUR 包: ${#aur[@]} 个"

    [[ ${#official[@]} -gt 0 ]] && pacman_install "${official[@]}"
    [[ ${#aur[@]} -gt 0 ]] && aur_install "${aur[@]}"

    success "包安装完成"
}
