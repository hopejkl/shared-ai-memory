$ErrorActionPreference = 'Stop'
$skillsTarget = Join-Path $PSScriptRoot 'skills'

Write-Output "=== 1. 建立 D:\AI-Skills 快捷入口 ==="
if (-not (Test-Path -LiteralPath 'D:\AI-Skills')) {
  New-Item -ItemType Junction -Path 'D:\AI-Skills' -Target $skillsTarget | Out-Null
  Write-Output "已创建 D:\AI-Skills -> $skillsTarget"
} else {
  Write-Output "D:\AI-Skills 已存在"
}

Write-Output "`n=== 2. 挂载各 AI 工具技能目录 ==="
$toolSkillPaths = @(
  "$env:USERPROFILE\.agents\skills",
  "$env:USERPROFILE\.gemini\config\skills",
  "$env:USERPROFILE\.workbuddy\skills",
  "$env:USERPROFILE\.claude\skills",
  "$env:USERPROFILE\.codebuddy\skills"
)

foreach ($p in $toolSkillPaths) {
  $parent = Split-Path -Parent $p
  if (-not (Test-Path -LiteralPath $parent)) { continue }
  if (Test-Path -LiteralPath $p) {
    $it = Get-Item -LiteralPath $p -Force
    if ($it.LinkType) {
      if (($it.Target -join ',') -eq $skillsTarget) {
        Write-Output "已就绪: $p -> $skillsTarget"
        continue
      }
      cmd /c rmdir "$p"
    } else {
      $stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
      Rename-Item -LiteralPath $p -NewName "skills.bak-$stamp"
      Write-Output "已备份原目录: $p.bak-$stamp"
    }
  }
  New-Item -ItemType Junction -Path $p -Target $skillsTarget | Out-Null
  Write-Output "已挂载: $p -> $skillsTarget"
}

Write-Output "`n=== 3. 同步所有工具的 MCP 配置 ==="
$syncScript = Join-Path $PSScriptRoot 'mcp\sync-mcp.ps1'
& powershell -NoProfile -ExecutionPolicy Bypass -File $syncScript
