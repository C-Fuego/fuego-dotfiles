#!/usr/bin/env bash
# 00-utils.sh — 后安装脚本的公共辅助函数
# 学习自 shorin-arch-setup 的 scripts/00-utils.sh

# ── 颜色 ──
NC='\033[0m'
DIM='\033[2m'
BOLD='\033[1m'
H_RED='\033[1;31m'
H_GREEN='\033[1;32m'
H_YELLOW='\033[1;33m'
H_BLUE='\033[1;34m'
H_CYAN='\033[1;36m'
H_MAGENTA='\033[1;95m'

# ── 日志 ──
log()      { printf "${H_CYAN}[post-install]${NC} %s\n" "$*"; }
warn()     { printf "${H_YELLOW}[!]${NC} %s\n" "$*"; }
error()    { printf "${H_RED}[ERROR]${NC} %s\n" "$*"; }
success()  { printf "${H_GREEN}[✔]${NC} %s\n" "$*"; }
section()  { printf "\n${H_BLUE}╔══════════════════════════════════════════════════════════════╗${NC}\n"
             printf "${H_BLUE}║${NC} ${BOLD}%s${NC} ${DIM}· %s${NC}\n" "$1" "$2"
             printf "${H_BLUE}╚══════════════════════════════════════════════════════════════╝${NC}\n"; }

exe() { # 带输出的执行，失败即退
    "$@" || { error "命令失败: $*"; exit 1; }
}

# ── 环境检测 ──
# 探测 init 系统 (systemd / openrc / others)
detect_init() {
    if [[ -d /run/systemd/system ]] || [[ "$(ps -p 1 -o comm= 2>/dev/null)" == "systemd" ]]; then
        echo "systemd"
    elif [[ -x /sbin/openrc-run ]] || [[ -d /run/openrc ]] || [[ "$(ps -p 1 -o comm= 2>/dev/null)" == "init" ]]; then
        echo "openrc"
    else
        ps -p 1 -o comm=
    fi
}

# 探测发行版
detect_distro() {
    local id=""
    [[ -f /etc/os-release ]] && id="$(awk -F= '/^ID=/{gsub(/"/,"",$2);print $2}' /etc/os-release)"
    echo "${id:-unknown}"
}

# ── 自建仓库配置 (fuego-artix-repo) ──
FUEGO_REPO_NAME="fuego-artix-repo"
FUEGO_REPO_CONF="/etc/pacman.d/${FUEGO_REPO_NAME}.conf"
# 来源: codeberg raw (与用户现有 /etc/pacman.conf 中的 Server 一致)
FUEGO_REPO_SERVER="https://codeberg.org/C-Fuego/${FUEGO_REPO_NAME}/raw/branch/main/packages/${FUEGO_REPO_NAME}/\$arch"

# 检测自建 repo 是否已配置
repo_configured() {
    grep -q "fuego-artix-repo" /etc/pacman.conf 2>/dev/null && [[ -f "$FUEGO_REPO_CONF" ]]
}

# 配置自建仓库为 pacman 源 (幂等): 写 conf + 加入 pacman.conf + pacman -Sy
configure_repo() {
    if repo_configured; then
        log "fuego-artix-repo 已配置"
        return 0
    fi
    log "配置自建仓库 $FUEGO_REPO_NAME ..."

    # 1. 写 /etc/pacman.d/fuego-artix-repo.conf
    printf '# fuego-artix-repo - 自定义软件源\n[%s]\nSigLevel = Optional TrustAll\nServer = %s\n' \
        "$FUEGO_REPO_NAME" "$FUEGO_REPO_SERVER" \
        | sudo tee "$FUEGO_REPO_CONF" > /dev/null

    # 2. 加入 pacman.conf (若还没有)
    if ! grep -q "fuego-artix-repo" /etc/pacman.conf 2>/dev/null; then
        printf '\nInclude = %s\n' "$FUEGO_REPO_CONF" | sudo tee -a /etc/pacman.conf > /dev/null
    fi

    # 3. 同步数据库
    sudo pacman -Sy >/dev/null
    success "fuego-artix-repo 配置完成"
}

# 从自建 repo 安装包 (需先 configure_repo)
repo_install() {
    local pkgs=("$@")
    [[ ${#pkgs[@]} -eq 0 ]] && return 0
    if ! repo_configured; then
        error "fuego-artix-repo 未配置, 无法安装自建包"
        return 1
    fi
    log "pacman (自建repo) 安装: ${#pkgs[@]} 个包"
    sudo pacman -S --noconfirm --needed "${pkgs[@]}" || {
        error "自建 repo 安装失败"
        return 1
    }
}

# ── AUR helper ──
AUR_HELPER=""
detect_aur_helper() {
    for h in paru yay pikaur; do
        if command -v "$h" >/dev/null 2>&1; then
            AUR_HELPER="$h"
            return 0
        fi
    done
    return 1
}

# ── 包安装 ──
# 读包清单文件 (忽略 # 注释、空行)
read_pkg_list() {
    local file="$1"
    [[ -f "$file" ]] || { warn "包清单不存在: $file"; return 1; }
    grep -vE '^\s*(#|$)' "$file" | sed 's/\s*#.*$//' | tr ' ' '\n' | sed '/^[[:space:]]*$/d' | sort -u
}

# pacman 官方包安装
pacman_install() {
    local pkgs=("$@")
    [[ ${#pkgs[@]} -eq 0 ]] && return 0
    log "pacman 安装: ${#pkgs[@]} 个包"
    sudo pacman -S --noconfirm --needed "${pkgs[@]}" || {
        error "pacman 安装失败，请检查网络/仓库"
        return 1
    }
}

# AUR 包安装 (用检测到的 AUR helper)
aur_install() {
    local pkgs=("$@")
    [[ ${#pkgs[@]} -eq 0 ]] && return 0
    if ! detect_aur_helper; then
        error "需要 AUR helper (paru/yay) 但未安装。请先安装其一。"
        return 1
    fi
    log "$AUR_HELPER 安装: ${#pkgs[@]} 个包"
    sudo "$AUR_HELPER" -S --noconfirm --needed "${pkgs[@]}" || {
        error "AUR 安装失败"
        return 1
    }
}

# ── 断点续装 / State ──
STATE_FILE="${STATE_FILE:-/tmp/fuego_install_progress}"
state_done()      { printf '%s\n' "$1" >> "$STATE_FILE"; }
state_contains()  { grep -qxF "$1" "$STATE_FILE" 2>/dev/null; }
state_finish()    { rm -f "$STATE_FILE"; }

# 阶段执行器: 若已完成则跳过, 否则执行函数并标记
run_stage() {
    local tag="$1"; shift
    local fn="$1"; shift
    if state_contains "$tag"; then
        echo "   ${DIM}跳过已完成阶段: $tag${NC}"
        return 0
    fi
    section "$tag" "执行中"
    "$fn" "$@"
    local rc=$?
    if [[ $rc -eq 0 ]]; then
        state_done "$tag"
        success "$tag 完成"
    else
        error "$tag 失败 (退出码 $rc)"
        echo "   重跑脚本可从此阶段继续 (已完成的阶段会跳过)"
        exit $rc
    fi
    return 0
}

# ── 服务启用 (按 init 系统适配) ──
enable_service() {
    local svc="$1"
    case "$(detect_init)" in
        systemd)
            log "systemctl --user enable --now $svc"
            systemctl --user enable --now "$svc" 2>/dev/null \
                || sudo systemctl enable --now "$svc" 2>/dev/null \
                || warn "无法启用 systemd 服务 $svc (可能已启用或不存在)"
            ;;
        openrc)
            log "rc-update add $svc"
            sudo rc-update add "$svc" default 2>/dev/null \
                && sudo rc-service "$svc" start 2>/dev/null \
                || warn "无法启用 OpenRC 服务 $svc"
            ;;
        *) warn "未知 init, 跳过服务 $svc" ;;
    esac
}

# ── 验证 ──
# 校验显式包清单 (用 pacman -Q 检查缺失)
verify_packages() {
    local pkgs=("$@")
    [[ ${#pkgs[@]} -eq 0 ]] && return 0
    local missing=()
    for p in "${pkgs[@]}"; do
        pacman -Q "$p" >/dev/null 2>&1 || missing+=("$p")
    done
    if [[ ${#missing[@]} -gt 0 ]]; then
        error "以下包未安装:"
        printf '   %s\n' "${missing[@]}"
        return 1
    fi
    success "共 ${#pkgs[@]} 个包已验证"
}

# 校验配置文件/软链接存在
verify_configs() {
    local paths=("$@")
    local errors=0
    for p in "${paths[@]}"; do
        if [[ -e "$p" ]]; then
            echo "   ${H_GREEN}[OK]${NC} $p"
        else
            echo "   ${H_RED}[缺失]${NC} $p"
            errors=$((errors + 1))
        fi
    done
    [[ $errors -eq 0 ]] && success "配置文件均存在" || { error "有 $errors 个配置缺失"; return 1; }
}
