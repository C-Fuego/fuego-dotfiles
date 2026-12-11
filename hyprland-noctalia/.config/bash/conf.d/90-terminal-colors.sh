# 应用 Noctalia 终端配色序列(对应 conf.d/05-terminal-colors.fish)
if [ -t 1 ] && [ -f "$HOME/.cache/terminal-sequences" ]; then
    command cat "$HOME/.cache/terminal-sequences"
fi
