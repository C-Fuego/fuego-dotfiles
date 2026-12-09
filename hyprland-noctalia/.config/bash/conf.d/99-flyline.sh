# flyline（放最后，替换 readline）
# 只在交互式 shell 且有终端时加载
[[ $- != *i* || ! -t 0 ]] && return

# 加载 flyline
if ! enable flyline 2>/dev/null; then
  enable -f /usr/lib/bash/libflyline.so flyline 2>/dev/null
fi

# ============ flyline 配置（每会话生效） ============
# 完整终端集成码（OSC 133/633）：配合 kitty 等更精确地区分提示符/命令输出
flyline --send-shell-integration-codes full

# 提示符分隔线：把上一条命令的输出与新提示符隔开（灰细线）
PROMPT_RULER=$'\e[90m───\e[0m'

# 右提示符(默认关闭;想要右侧显示时间就取消注释)
# RPS1='\t'

# ============ 可选(按需取消注释) ============
# 不喜欢鼠标捕获(点击/拖拽移动光标),改用终端原生选择:
# flyline mouse --mode disabled

# 用 flyline 自己的历史后端(JSONL,搜索更佳)并导入现有 bash 历史:
# flyline history --backend flyline
# flyline history import "$HOME/.bash_history"

# 低配省电:关动画 / 降帧率
# flyline --show-animations false
# flyline --set-frame-rate 15

# 关闭彩蛋(如 python 等命令触发的动画)
# flyline --enable-easter-eggs false

# 光标样式(默认 flyline 自绘):例:块状反色 / 粉色
# flyline set-cursor --style "reverse"
# flyline set-cursor --style "pink on white"

# 配色(默认深色预设,跟随终端 ANSI;想自定义某类 token):
# flyline set-style recognised-command="bold green" matching-char="bold green"

# 让 Ctrl+Enter 提交/换行(示例)
# flyline key bind Ctrl+Enter always=submitOrNewline
