#
# ~/.bashrc
#

# If not running interactively, don't do anything
[[ $- != *i* ]] && return

# alias ls='ls --color=auto'
# alias grep='grep --color=auto'
# PS1='[\u@\h \W]\$ '
eval "$(starship init bash)"

# 只在终端模拟器直接启动时运行 fastfetch（排除在 bash 内再开 bash 等场景）
if [[ $- == *i* ]] && [[ -n "$PPID" ]] && ! [[ "$(ps -o comm= -p "$PPID" 2>/dev/null)" =~ ^(bash|zsh|fish|dash|sh)$ ]]; then
    fastfetch
fi

# 应用 Noctalia 终端配色序列（壁纸取色变化时由 noctalia user 模板生成）
if [[ -t 1 ]] && [[ -f ~/.cache/terminal-sequences ]]; then
    cat ~/.cache/terminal-sequences
fi
