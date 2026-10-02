# 只在终端模拟器直接启动时运行 fastfetch（排除在 shell 内再开 pwsh 等场景）
if (-not [Console]::IsInputRedirected) {
    $ppid = (ps -o ppid= -p $PID 2>$null | Out-String).Trim()
    $comm = if ($ppid) { (ps -o comm= -p $ppid 2>$null | Out-String).Trim() } else { '' }
    if ($comm -and $comm -notmatch '^(bash|zsh|fish|dash|sh|pwsh|powershell)$') {
        fastfetch
    }
}

# starship
Invoke-Expression (starship init powershell)