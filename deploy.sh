#!/usr/bin/env bash
set -euo pipefail

# fuego-dotfiles 部署脚本
# 把指定"环境"目录的内容逐条软链接到 $HOME
#
# 目录结构 (结构学习自 shorin-arch-setup, 部署用软连接而非 cp/stow):
#   fuego-dotfiles/
#   ├── <发行版>/<合成器>-<shell>/
#   │   ├── .bashrc .gitconfig .gitignore .gtkrc-2.0 ...   # $HOME 顶层
#   │   ├── .config/<app>/...                              # 逐条链到 ~/.config
#   │   └── .local/...                                     # 逐条链到 ~/.local
#
# 用法:
#   deploy.sh list                      # 列出可用环境
#   deploy.sh CachyOS/umbriel-noctalia  # 软链该环境到 $HOME
#   deploy.sh -n CachyOS/umbriel-noctalia  # 试运行(dry-run)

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
        help|-h|--help)
            echo "用法: deploy.sh [-n] list|<发行版>/<合成器>-<shell>"
            echo "  list         列出可用环境"
            echo "  -n           试运行, 不实际修改"
            ;;
        *)
            if [[ $# -ne 1 ]]; then
                warn "只能指定一个环境"
                exit 1
            fi
            deploy_env "$(resolve_env "$1")"
            log "完成. 环境已软链接到 \033[1;32m$HOME_DIR\033[0m"
            ;;
    esac
}

main "$@"
