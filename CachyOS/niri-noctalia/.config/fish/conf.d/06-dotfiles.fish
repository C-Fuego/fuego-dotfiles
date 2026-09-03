# dotfiles 仓库别名（stow 仓库 ~/dotfiles）
function dfs
    if test "$argv[1]" = push
        ~/.config/dotfiles-sync.sh
    else
        git -C $HOME/.dotfiles $argv
    end
end