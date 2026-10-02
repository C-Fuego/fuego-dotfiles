# 命令习惯映射(对应 fish conf.d/01-aliases.fish)

cat()  { command bat --theme="base16" -- "$@"; }

# 原 fish: nu -c "ls ..."; 本机没装 nu,回退到 eza
ls() {
    if command -v nu >/dev/null 2>&1; then
        command nu -c "ls $*"
    else
        command eza --icons=auto -- "$@"
    fi
}

lt()   { command eza --icons=auto --tree -- "$@"; }
la()   { command eza -l --icons=auto -- "$@"; }
vim()  { command nvim "$@"; }
yay()  { command paru "$@"; }

sl() {
    if command -v dotacat >/dev/null 2>&1; then
        command sl | dotacat
    else
        command sl
    fi
}

滚()   { sysup; }
