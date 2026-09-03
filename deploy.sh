#!/usr/bin/env bash
set -euo pipefail

# fuego-dotfiles 部署脚本（互斥模式）
# 把指定"环境"目录的内容逐条软链接到 $HOME。
# 关键特性：部署前会【先清除所有已部署的软链接】（目标指向本仓库的），
# 保证 home 里同一时刻只有一套环境配置，切换环境不会叠加残留。
#
# 目录结构 (结构学习自 shorin-arch-setup, 部署用软连接而非 cp/stow):
#   fuego-dotfiles/
#   ├── <发行版>/<合成器>-<shell>/
#   │   ├── .bashrc .gitconfig .gitignore .gtkrc-2.0 ...   # $HOME 顶层
#   │   ├── .config/<app>/...                              # 逐条链到 ~/.config
#   │   └── .local/...                                     # 逐条链到 ~/.local
#
# 用法:
#   deploy.sh list                        # 列出可用环境
#   deploy.sh clean                       # 清除所有已部署软链接
#   deploy.sh CachyOS/umbriel-noctalia    # 部署(先清旧后建新)
#   deploy.sh -n CachyOS/umbriel-noctalia # 试运行, 不实际修改

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
HOME_DIR="$HOME"
DRY_RUN=0

log()  { printf '\033[1;36m[deploy]\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[!]\033[0m %s\n' "$*"; }

list_envs() {
    log "可用环境:"
    local found=0
    while IFS= read -r dir; do
        [[ -z "$dir" ]] && continue
        printf '  \033[1;32m%s\033[0m\n' "${dir#$REPO_DIR/}"
        found=1
    done < <(find "$REPO_DIR" -mindepth 2 -maxdepth 2 -type d -not -path '*/.git*' | sort)
    [[ "$found" -eq 0 ]] && warn "未找到任何环境 (需 <发行版>/<合成器>-<shell>/ 两级目录)"
}

resolve_env() {
    local arg="$1"
    local env_dir
    if [[ "$arg" == /* ]]; then
        env_dir="$arg"
    else
        env_dir="$REPO_DIR/$arg"
    fi
    if [[ ! -d "$env_dir" ]]; then
        warn "环境不存在: $arg"
        list_envs
        exit 1
    fi
    printf '%s' "$env_dir"
}

# ─────────────────────────── 互斥清除 ───────────────────────────
# 扫描 $HOME 下所有指向本仓库的符号链接并移除。
# 只删"目标以 $REPO_DIR/ 开头"的链接 —— 这些必然是由本脚本部署的。
# 不受管的真实目录、以及指向其它位置的链接，一律不碰。
clean_deployed() {
    log "清除当前已部署的软链接..."
    local cleaned=0
    local removed=0
    while IFS= read -r -d '' link; do
        local target
        target="$(readlink "$link")"
        case "$target" in
            "$REPO_DIR"/*)
                local rel="${link#$HOME_DIR/}"
                printf '  移除: %s\n' "$rel"
                [[ "$DRY_RUN" -eq 0 ]] && rm -f "$link"
                removed=1
                ;;
            *)
                cleaned=0
                ;;
        esac
    done < <(find "$HOME_DIR" -maxdepth 4 -type l -print0 2>/dev/null)

    # 清理部署产生的空目录(.config/.local 下若只剩空壳)
    if [[ "$DRY_RUN" -eq 0 ]]; then
        [[ -d "$HOME_DIR/.config" ]] && find "$HOME_DIR/.config" -type d -empty -depth -delete 2>/dev/null || true
    fi

    if [[ "$removed" -eq 1 ]]; then
        log "已清除之前的部署"
    else
        log "没有需要清除的链接"
    fi
}

link_entry() {
    local src="$1"
    local dst="$2"
    local rel="${src#$REPO_DIR/}"

    if [[ -L "$dst" ]]; then
        if [[ "$(readlink "$dst")" == "$src" ]]; then
            log "已链接: $rel"
        else
            log "替换链接: $rel"
            if [[ "$DRY_RUN" -eq 0 ]]; then
                rm -f "$dst"
                ln -s "$src" "$dst"
            fi
        fi
        return
    fi

    if [[ -e "$dst" ]]; then
        warn "覆盖(直接丢弃旧目标): $rel"
        if [[ "$DRY_RUN" -eq 0 ]]; then
            rm -rf "$dst"
            ln -s "$src" "$dst"
        fi
        return
    fi

    log "链接: $rel"
    if [[ "$DRY_RUN" -eq 0 ]]; then
        ln -s "$src" "$dst"
    fi
}

deploy_env() {
    local env_dir="$1"
    [[ "$DRY_RUN" -eq 1 ]] && log "试运行模式 (不会真正修改)"

    # 互斥: 先清掉上一环境的全部软链接
    clean_deployed

    log "部署环境: ${env_dir#$REPO_DIR/}"

    # 1. $HOME 顶层条目 (.bashrc .gitconfig 顶层文件等)
    for entry in "$env_dir"/.[!.]* "$env_dir"/*; do
        [[ -e "$entry" || -L "$entry" ]] || continue
        local name; name="$(basename "$entry")"
        case "$name" in .config|.local)
            continue ;;
        esac
        link_entry "$entry" "$HOME_DIR/$name"
    done

    # 2. .config 逐条 (只链环境树里存在的子项, 不受管的保持真实目录)
    if [[ -d "$env_dir/.config" ]]; then
        local cfg_dst="$HOME_DIR/.config"
        [[ "$DRY_RUN" -eq 0 && ! -d "$cfg_dst" ]] && mkdir -p "$cfg_dst"
        for entry in "$env_dir/.config"/.[!.]* "$env_dir/.config"/*; do
            [[ -e "$entry" || -L "$entry" ]] || continue
            link_entry "$entry" "$cfg_dst/$(basename "$entry")"
        done
    fi

    # 3. .local 递归链文件叶子 (只链受管文件, 排除运行时数据)
    if [[ -d "$env_dir/.local" ]]; then
        while IFS= read -r entry; do
            [[ -f "$entry" || -L "$entry" ]] || continue
            # 排除运行时数据 (会持续写入, 不应软链进 git 环境树)
            case "$entry" in
                */fcitx5/rime/build/*|*/fcitx5/rime/sync/*|*/fcitx5/rime/*.userdb/*|*/nwg-look/gsettings)
                    continue ;;
            esac
            local rel; rel="${entry#$env_dir/}"        # 如 .local/share/fcitx5/rime/user.yaml
            local dst="$HOME_DIR/$rel"
            local parent; parent="$(dirname "$dst")"
            if [[ "$DRY_RUN" -eq 0 && ! -d "$parent" ]]; then
                mkdir -p "$parent"
            fi
            link_entry "$entry" "$dst"
        done < <(find "$env_dir/.local" -type f -o -type l | sort)
    fi
}

main() {
    if [[ $# -eq 0 ]]; then
        list_envs
        exit 0
    fi

    if [[ "$1" == "-n" ]]; then
        DRY_RUN=1
        shift
    fi

    case "${1:-}" in
        list)   list_envs ;;
        clean)  clean_deployed ; log "目录已清理" ;;
        help|-h|--help)
            echo "用法: deploy.sh [-n] list|clean|<发行版>/<合成器>-<shell>"
            echo "  list         列出可用环境"
            echo "  clean        清除所有已部署软链接"
            echo "  -n           试运行, 不实际修改"
            ;;
        *)
            if [[ $# -ne 1 ]]; then
                warn "只能指定一个环境"
                exit 1
            fi
            deploy_env "$(resolve_env "$1")"
            log "完成. 环境已互斥地软链接到 \033[1;32m$HOME_DIR\033[0m"
            ;;
    esac
}

main "$@"
