# 应用终端配色序列（caelestia 生成的 sequences.txt；兼容旧的 noctalia 缓存路径）
if [ -t 1 ]; then
    _seq=""
    [ -f "$HOME/.local/state/caelestia/sequences.txt" ] && _seq="$HOME/.local/state/caelestia/sequences.txt"
    if [ -z "$_seq" ] && [ -f "$HOME/.cache/terminal-sequences" ]; then
        _seq="$HOME/.cache/terminal-sequences"
    fi
    [ -n "$_seq" ] && command cat "$_seq"
    unset _seq
fi
