# 只在终端模拟器直接启动时运行 fastfetch(对应 conf.d/04-fastfetch.fish)
if [ -n "$PPID" ] && ! [[ "$(ps -o comm= -p "$PPID" 2>/dev/null)" =~ ^(bash|zsh|fish|dash|sh)$ ]]; then
    fastfetch
fi
