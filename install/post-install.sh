#!/usr/bin/env bash
# ==============================================================================
# post-install.sh — fuego-dotfiles 后安装脚本 (学习自 shorin-arch-setup)
#
# 功能: 在新机器上从零配置
#   1. fzf 选择目标环境 (发行版 × 合成器)
#   2. 按环境安装软件包 (pacman 官方 + AUR)
#   3. 启用核心服务 (systemd / openrc 自适应)
#   4. 调用 deploy.sh 部署 dotfiles (软链, 互斥)
#   5. 核验 (包对账 + 配置检查)
#
# 带断点续装: 已完成阶段记录在 state file, 重跑跳过
# ==============================================================================
set -euo pipefail

BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(dirname "$BASE_DIR")"          # fuego-dotfiles/
INSTALL_DIR="$BASE_DIR"

# 默认 state 文件放 /tmp (重装进程内续装); 可用 Fuego_STATE 覆盖
STATE_FILE="${FUEGO_STATE:-/tmp/fuego_install_progress}"

# 加载公共函数
# shellcheck source=00-utils.sh
source "$INSTALL_DIR/00-utils.sh"

# 环境变量 (全局)
ENV=""

# 子模块 (已 source, 提供函数)
source "$INSTALL_DIR/01-env-select.sh"     # select_env
source "$INSTALL_DIR/02-packages.sh"       # install_packages
source "$INSTALL_DIR/03-services.sh"       # enable_services
source "$INSTALL_DIR/05-verify.sh"         # verify_install

# ── 部署 dotfiles (04-deploy) ──
deploy_dotfiles() {
    section "Dotfiles" "部署 $ENV"
    if [[ ! -f "$REPO_DIR/deploy.sh" ]]; then
        error "未找到 deploy.sh"
        return 1
    fi
    bash "$REPO_DIR/deploy.sh" "$ENV"
}

show_banner() {
    cat <<EOF
${H_BLUE}╔══════════════════════════════════════════════════════╗${NC}
${H_BLUE}║${NC}  ${BOLD}fuego-dotfiles · 后安装脚本${NC}
${H_BLUE}║${NC}  ${DIM}(学习自 shorin-arch-setup)${NC}
${H_BLUE}╚══════════════════════════════════════════════════════╝${NC}
EOF
    log "发行版: $(detect_distro) | init: $(detect_init)"
    log "仓库:   $REPO_DIR"
    log "State:  $STATE_FILE"
    if [[ -f "$STATE_FILE" ]]; then
        echo ""
        warn "检测到已有安装进度，将跳过已完成阶段"
        echo "   (删除 $STATE_FILE 可强制全部重跑)"
        echo ""
    fi
}

usage() {
    cat <<EOF
用法: post-install.sh [<发行版>/<合成器>-<shell>]

参数:
  <环境路径>    直接指定目标环境 (如 CachyOS/umbriel-noctalia)
  无参数        fzf 交互选择环境

环境变量:
  FUEGO_STATE   覆盖 state 文件路径 (默认 /tmp/fuego_install_progress)
EOF
}

main() {
    show_banner

    # 1. 选择环境
    select_env "${1:-}"
    [[ -z "$ENV" ]] && { error "未能确定环境"; exit 1; }

    # 2. 各阶段 (断点续装)
    run_stage "packages"  install_packages
    run_stage "services"  enable_services
    run_stage "deploy"    deploy_dotfiles
    run_stage "verify"    verify_install

    echo ""
    section "Completion" "安装完成"
    success "环境 $ENV 已就绪！"
    echo ""
    # 提示
    if ! state_contains "notice_shown"; then
        echo "   ${DIM}提示: 重新登录或重启以加载新环境。${NC}"
        state_done "notice_shown"
    fi
}

main "$@"
