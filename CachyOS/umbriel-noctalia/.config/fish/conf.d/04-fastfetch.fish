if status is-interactive
    # 只在终端模拟器直接启动时运行 fastfetch（排除在 shell 内再开 fish 等场景）
    set -l ppid (ps -o ppid= -p $fish_pid 2>/dev/null | string trim)
    if test -n "$ppid"; and not string match -q -r '^(bash|zsh|fish|dash|sh)$' (ps -o comm= -p $ppid 2>/dev/null)
        fastfetch
    end
end