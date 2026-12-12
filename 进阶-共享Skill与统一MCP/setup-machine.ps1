param(
  [string]$MemoryRoot = (Split-Path -Parent $PSScriptRoot),
  [string]$SharedSkillsLink = (Join-Path (Split-Path -Parent $PSScriptRoot) '..\AI-Skills'),
  [string]$SecretsPath = (Join-Path (Split-Path -Parent $PSScriptRoot) '..\AI-Memory-Private\mcp-secrets.json'),
  [switch]$SkipSkills
)

$ErrorActionPreference = 'Stop'
$MemoryRoot = [System.IO.Path]::GetFullPath($MemoryRoot)
$SharedSkillsLink = [System.IO.Path]::GetFullPath($SharedSkillsLink)
$SecretsPath = [System.IO.Path]::GetFullPath($SecretsPath)
$skillsTarget = Join-Path $MemoryRoot 'skills'

if (-not (Test-Path -LiteralPath $skillsTarget)) {
  $repoSkillsTarget = Join-Path $PSScriptRoot 'skills'
  if (Test-Path -LiteralPath $repoSkillsTarget) {
    $skillsTarget = $repoSkillsTarget
  } elseif (-not $SkipSkills) {
    Write-Warning "找不到共享 Skills 目录，跳过 Skills 挂载。可创建 $skillsTarget 后重新运行，或使用 -SkipSkills。"
    $SkipSkills = $true
  }
}

Write-Output "=== 1. 建立共享 Skills 快捷入口 ==="
if (-not $SkipSkills -and -not (Test-Path -LiteralPath $SharedSkillsLink)) {
  New-Item -ItemType Junction -Path $SharedSkillsLink -Target $skillsTarget | Out-Null
  Write-Output "已创建 $SharedSkillsLink -> $skillsTarget"
} elseif (-not $SkipSkills) {
  Write-Output "$SharedSkillsLink 已存在"
}

Write-Output "`n=== 2. 挂载各 AI 工具技能目录 ==="
$toolSkillPaths = @(
  "$env:USERPROFILE\.agents\skills",
  "$env:USERPROFILE\.gemini\config\skills",
  "$env:USERPROFILE\.workbuddy\skills",
  "$env:USERPROFILE\.claude\skills",
  "$env:USERPROFILE\.codebuddy\skills"
)

if (-not $SkipSkills) {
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
        throw "技能目录已有其他链接，未自动删除: $p"
      } else {
        $stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
        Rename-Item -LiteralPath $p -NewName "skills.bak-$stamp"
        Write-Output "已备份原目录: $p.bak-$stamp"
      }
    }
    New-Item -ItemType Junction -Path $p -Target $skillsTarget | Out-Null
    Write-Output "已挂载: $p -> $skillsTarget"
  }
}

Write-Output "`n=== 3. 同步共享 MCP 配置 ==="
$syncScript = Join-Path $PSScriptRoot 'sync-mcp.ps1'
$registryPath = Join-Path $MemoryRoot 'mcp\mcp-registry.json'
if (-not (Test-Path -LiteralPath $registryPath)) {
  $registryPath = Join-Path $PSScriptRoot 'mcp-registry.example.json'
}
& powershell -NoProfile -ExecutionPolicy Bypass -File $syncScript -RegistryPath $registryPath -SecretsPath $SecretsPath
