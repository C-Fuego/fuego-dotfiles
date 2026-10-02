# 应用 Noctalia 终端配色序列（壁纸取色变化时由 noctalia user 模板生成）
if status is-interactive; and test -t 1; and test -f ~/.cache/terminal-sequences
    command cat ~/.cache/terminal-sequences
end
