# Smart Arch Package Manager Wrapper(对应 fish functions/apt.fish)
# 路由:paru > yay > pacman;update/upgrade -> -Syu;remove -> -Rns;
# install/remove ui -> shorin(若存在);自动处理 sudo。
apt() {
    local is_zh=0
    case "${LC_ALL:-}${LC_MESSAGES:-}${LANG:-}" in
        zh_*) is_zh=1 ;;
    esac

    local has_shorin=0
    command -v shorin >/dev/null 2>&1 && has_shorin=1

    local action="help" exit_code=0
    if [ $# -eq 0 ]; then
        exit_code=1
    else
        action="$1"; shift
    fi

    local c_cmd=$'\e[36m' c_hl=$'\e[33m' c_rst=$'\e[0m'

    case "$action" in
        help|-h|--help)
            if [ "$is_zh" -eq 1 ]; then
                echo "Arch 包管理器包装器 (优先级: ${c_hl}paru > yay > pacman${c_rst})"
                echo "用法: ${c_hl}apt${c_rst} <命令> [软件包...]"
                echo ""
                echo "命令:"
                echo "  ${c_cmd}update(upgrade)${c_rst}  同步数据库并更新系统 (-Syu)"
                echo "  ${c_cmd}install        ${c_rst}  安装软件包 (-S)"
                [ "$has_shorin" -eq 1 ] && echo "  ${c_cmd}install ui     ${c_rst}  打开交互式界面安装 (依赖: shorin-contrib-git)"
                echo "  ${c_cmd}remove         ${c_rst}  彻底卸载软件包、依赖及配置文件 (-Rns)"
                [ "$has_shorin" -eq 1 ] && echo "  ${c_cmd}remove ui      ${c_rst}  打开交互式界面卸载 (依赖: shorin-contrib-git)"
                echo "  ${c_cmd}search         ${c_rst}  搜索软件包 (-Ss)"
                echo "  ${c_cmd}show           ${c_rst}  显示软件包详细信息 (-Si)"
                echo "  ${c_cmd}autoremove     ${c_rst}  安全地清理系统中的孤立软件包"
                echo "  ${c_cmd}clean          ${c_rst}  清理下载缓存 (-Sc)"
                echo "  ${c_cmd}help, -h       ${c_rst}  显示此帮助信息"
            else
                echo "Smart Arch Package Wrapper (Routing: ${c_hl}paru > yay > pacman${c_rst})"
                echo "Usage: ${c_hl}apt${c_rst} <command> [package...]"
                echo ""
                echo "Commands:"
                echo "  ${c_cmd}update(upgrade)${c_rst}  Sync databases and update system (Safe -Syu)"
                echo "  ${c_cmd}install        ${c_rst}  Install packages (-S)"
                [ "$has_shorin" -eq 1 ] && echo "  ${c_cmd}install ui     ${c_rst}  Open interactive installation UI (shorin pac)"
                echo "  ${c_cmd}remove         ${c_rst}  Remove packages, unneeded dependencies, and configs (-Rns)"
                [ "$has_shorin" -eq 1 ] && echo "  ${c_cmd}remove ui      ${c_rst}  Open interactive removal UI (shorin pacr)"
                echo "  ${c_cmd}search         ${c_rst}  Search for packages (-Ss)"
                echo "  ${c_cmd}show           ${c_rst}  Show package details (-Si)"
                echo "  ${c_cmd}autoremove     ${c_rst}  Remove orphaned packages safely"
                echo "  ${c_cmd}clean          ${c_rst}  Clean package cache (-Sc)"
                echo "  ${c_cmd}help, -h       ${c_rst}  Show this help message"
            fi
            return "$exit_code"
            ;;
    esac

    local pkg_mgr needs_sudo="no"
    if command -v paru >/dev/null 2>&1; then
        pkg_mgr=paru
    elif command -v yay >/dev/null 2>&1; then
        pkg_mgr=yay
    else
        pkg_mgr=pacman
        needs_sudo=yes
    fi

    local cmd
    if [ "$needs_sudo" = yes ]; then cmd="sudo $pkg_mgr"; else cmd="$pkg_mgr"; fi

    local msg_err_pkg="Error: Specify packages."
    local msg_err_search="Error: Specify search term."
    local msg_err_show="Error: Specify package to show."
    if [ "$is_zh" -eq 1 ]; then
        msg_err_pkg="错误：请指定要操作的软件包。"
        msg_err_search="错误：请指定搜索词。"
        msg_err_show="错误：请指定要查看的软件包。"
    fi

    case "$action" in
        update|upgrade)
            $cmd -Syu
            ;;
        install)
            if [ $# -eq 0 ]; then echo "$msg_err_pkg"; return 1; fi
            if [ "$1" = ui ] && [ $# -eq 1 ] && [ "$has_shorin" -eq 1 ]; then shorin pac; return 0; fi
            $cmd -S "$@"
            ;;
        remove)
            if [ $# -eq 0 ]; then echo "$msg_err_pkg"; return 1; fi
            if [ "$1" = ui ] && [ $# -eq 1 ] && [ "$has_shorin" -eq 1 ]; then shorin pacr; return 0; fi
            $cmd -Rns "$@"
            ;;
        search)
            if [ $# -eq 0 ]; then echo "$msg_err_search"; return 1; fi
            $pkg_mgr -Ss "$@"
            ;;
        show)
            if [ $# -eq 0 ]; then echo "$msg_err_show"; return 1; fi
            $pkg_mgr -Si "$@"
            ;;
        autoremove)
            local orphans
            orphans=$(pacman -Qtdq)
            if [ -n "$orphans" ]; then
                local n
                n=$(printf '%s\n' $orphans | wc -l)
                if [ "$is_zh" -eq 1 ]; then
                    echo "找到 $n 个孤立的软件包。正在通过 $pkg_mgr 卸载..."
                else
                    echo "Found $n orphaned package(s). Removing via $pkg_mgr..."
                fi
                $cmd -Rns $orphans
            else
                if [ "$is_zh" -eq 1 ]; then
                    echo "系统很干净，没有需要清理的孤立软件包。"
                else
                    echo "System is clean. No orphaned packages to remove."
                fi
            fi
            ;;
        clean)
            $cmd -Sc
            ;;
        *)
            if [ "$is_zh" -eq 1 ]; then
                echo "错误：不支持的 apt 命令映射: $action"
                echo "运行 'apt -h' 查看可用命令。"
            else
                echo "Error: Unsupported apt command mapped: $action"
                echo "Run 'apt -h' for valid commands."
            fi
            return 1
            ;;
    esac
}
