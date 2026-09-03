#!/usr/bin/env bash
# 02-packages.sh — 按环境安装所有软件包 (官方 + 自建repo + AUR)
# 依赖: 00-utils.sh 已 source, ENV 已设置
# 清单语法: 每行一个包
#   无前缀        官方仓库 (pacman)
#   @fuego:name   自建仓库 fuego-artix-repo (pacman, 需先配置 repo)
#   @name         AUR helper

install_packages() {
    section "Packages" "安装 $ENV 依赖"

    local distro="${ENV%%/*}"          # CachyOS / Artix-openrc
    local sub="${ENV#*/}"               # niri-noctalia / umbriel-noctalia
    local wm="${sub%%-*}"               # niri / umbriel

    local PKG_DIR="$REPO_DIR/install/packages"
    local official=() repo=() aur=()
    local file p

    # 汇总清单: common + 发行版 + 合成器
    for file in \
        "$PKG_DIR/common.txt" \
        "$PKG_DIR/$distro.txt" \
        "$PKG_DIR/$wm.txt" \
        "$PKG_DIR/aur.txt" ; do
        [[ -f "$file" ]] || continue
        while IFS= read -r p; do
            [[ -z "$p" ]] && continue
            case "$p" in
                @fuego:*) repo+=("${p#@fuego:}") ;;
                @*)       aur+=("${p#@}") ;;
                *)        official+=("$p") ;;
            esac
        done < <(read_pkg_list "$file")
    done

    log "官方包: ${#official[@]} | 自建repo包: ${#repo[@]} | AUR包: ${#aur[@]}"

    # 若有自建 repo 包, 需先配置 repo
    if [[ ${#repo[@]} -gt 0 ]]; then
        configure_repo || return 1
    fi

    [[ ${#official[@]} -gt 0 ]] && pacman_install "${official[@]}"
    [[ ${#repo[@]} -gt 0 ]] && repo_install "${repo[@]}"
    [[ ${#aur[@]} -gt 0 ]] && aur_install "${aur[@]}"

    success "包安装完成"
}
