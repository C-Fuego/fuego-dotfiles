#
# ~/.bashrc
#

# 非交互式直接返回
[[ $- != *i* ]] && return

# 模块化配置(对应原 fish 的 conf.d/,按文件名顺序加载)
if [ -d "$HOME/.config/bash/conf.d" ]; then
    for _f in "$HOME/.config/bash/conf.d/"*.sh; do
        [ -r "$_f" ] && . "$_f"
    done
    unset _f
fi
