# 命令习惯映射
function cat
    command bat --theme="base16" -- $argv
end

function ls
    nu -c "ls $argv"
end

function lt
    command eza --icons=auto --tree -- $argv
end

function la
    command eza -l --icons=auto -- $argv
end

function vim
    command nvim $argv
end

function yay
    command paru $argv
end

function pwsh
    command pwsh -NoProfileLoadTime $argv
end

function sl
    command sl | dotacat
end

function 滚
    sysup
end

function raw
    command ~/.local/bin/random-anime-wallpaper-noctalia $argv
end
