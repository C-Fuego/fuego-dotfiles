# yazi 包装:退出后 cd 到 yazi 的当前目录(对应 conf.d/03-yazi.fish)
y() {
    local tmp cwd
    tmp=$(mktemp -t yazi-cwd.XXXXXX) || return 1
    command yazi "$@" --cwd-file="$tmp"
    if [ -s "$tmp" ] && IFS= read -r -d '' cwd < "$tmp" && [ -n "$cwd" ] && [ "$cwd" != "$PWD" ]; then
        builtin cd -- "$cwd" || true
    fi
    rm -f -- "$tmp"
}
