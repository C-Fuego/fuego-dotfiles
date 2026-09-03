#!/usr/bin/env bash
# 01-env-select.sh — fzf 选择目标环境 (发行版 × 合成器)
# 输出: 设置全局 ENV 变量为 <发行版>/<合成器>-<shell>

# 由 post-install.sh source 后调用 select_env()
# 依赖: REPO_DIR 已定义, 00-utils.sh 已 source

select_env() {
    local default_env="${1:-}"

    # 若提供了环境, 校验存在并采用
    if [[ -n "$default_env" ]] && [[ -d "$REPO_DIR/$default_env" ]]; then
        ENV="$default_env"
        log "使用指定环境: $ENV"
        return 0
    fi

    if ! command -v fzf >/dev/null 2>&1; then
        error "需要 fzf 做交互选择，请先安装"
        return 1
    fi

    local items=()
    local distro="" d sub dir rel
    while IFS= read -r dir; do
        rel="${dir#$REPO_DIR/}"
        d="${rel%%/*}"; sub="${rel#*/}"
        if [[ "$d" != "$distro" ]]; then distro="$d"; items+=("$(printf '\x1b[1;95m─ %s ─\x1b[0m\tgroup:%s')" "$d" "$d"); fi
        items+=("$(printf '\x1b[1;36m>\x1b[0m  %s\t%s')" "$sub" "$rel")
    done < <(find "$REPO_DIR" -mindepth 2 -maxdepth 2 -type d -not -path '*/.git*' | sort)

    local selected
    selected=$(printf '%b\n' "${items[@]}" | sed '/^[[:space:]]*$/d' | fzf \
        --ansi --delimiter='\t' --with-nth=1 --nth=2 --layout=reverse \
        --border="rounded" --border-label="  fuego post-install · 选择环境  " \
        --border-label-pos=5 \
        --color="marker:cyan,pointer:cyan,label:magenta,header:blue" \
        --header=" J/K 移动 | Enter 确认 " --pointer=">" \
        --bind 'j:down,k:up,ctrl-c:abort,esc:abort' --height=~18)
    [[ $? -eq 130 ]] && { echo "已取消"; exit 130; }
    [[ -z "$selected" ]] && { error "未选择环境"; return 1; }

    ENV="$(printf '%s' "$selected" | awk -F'\t' '{print $2}')"
    case "$ENV" in group:*) error "请选择具体环境"; return 1 ;; esac
    log "选择的环境: $ENV"
    return 0
}
