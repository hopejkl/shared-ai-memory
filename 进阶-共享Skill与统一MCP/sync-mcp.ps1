param(
  [string[]]$Enable = @(),
  [string[]]$Disable = @(),
  [switch]$Status,
  [switch]$DryRun,
  [string]$RegistryPath = (Join-Path $PSScriptRoot 'mcp-registry.json'),
  [string]$SecretsPath = 'D:\AI-Memory-Private\mcp-secrets.json',
  [string]$UserProfileRoot = $env:USERPROFILE
)

$ErrorActionPreference = 'Stop'
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)

function Write-Utf8NoBom([string]$Path, [string]$Content) {
  $parent = Split-Path -Parent $Path
  if ($parent -and -not (Test-Path -LiteralPath $parent)) {
    New-Item -ItemType Directory -Force -Path $parent | Out-Null
  }
  [System.IO.File]::WriteAllText($Path, $Content, $utf8NoBom)
}

function Write-ConfigWithBackup([string]$Path, [string]$Content) {
  if ($DryRun) {
    Write-Output "[DryRun] 将写入: $Path"
    return
  }
  if (Test-Path -LiteralPath $Path) {
    $current = [System.IO.File]::ReadAllText($Path, $utf8NoBom)
    if ($current -eq $Content) {
      Write-Output "未变化，跳过: $Path"
      return
    }
    $stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
    $backup = "$Path.bak-AI-Memory-$stamp"
    Copy-Item -LiteralPath $Path -Destination $backup
    Write-Output "已备份: $backup"
  }
  Write-Utf8NoBom $Path $Content
}

$usingExampleRegistry = $false
if (-not (Test-Path -LiteralPath $RegistryPath)) {
  $exampleRegistryPath = Join-Path $PSScriptRoot 'mcp-registry.example.json'
  if (Test-Path -LiteralPath $exampleRegistryPath) {
    Write-Warning "未找到 MCP 总清单 $RegistryPath，改用示例清单。正式使用前请复制并填写自己的 mcp-registry.json。"
    $RegistryPath = $exampleRegistryPath
    $usingExampleRegistry = $true
  } else {
    throw "找不到 MCP 总清单: $RegistryPath"
  }
}

$registry = [System.IO.File]::ReadAllText($RegistryPath, $utf8NoBom) | ConvertFrom-Json

# 1. 处理 -Enable / -Disable 开关切换
$changedRegistry = $false
foreach ($name in $Enable) {
  $srv = $registry.servers.PSObject.Properties[$name]
  if (-not $srv) { throw "未在总清单中找到 MCP: $name" }
  $targets = if ($srv.Value.available_for) { @($srv.Value.available_for) } else { @('antigravity', 'workbuddy', 'claude', 'codex') }
  if ($srv.Value.PSObject.Properties['enabled_for']) {
    $srv.Value.enabled_for = $targets
  } else {
    $srv.Value | Add-Member -NotePropertyName 'enabled_for' -NotePropertyValue $targets
  }
  $changedRegistry = $true
  Write-Output "[开启] $name"
}
foreach ($name in $Disable) {
  $srv = $registry.servers.PSObject.Properties[$name]
  if (-not $srv) { throw "未在总清单中找到 MCP: $name" }
  if ($srv.Value.PSObject.Properties['enabled_for']) {
    $srv.Value.enabled_for = @()
  } else {
    $srv.Value | Add-Member -NotePropertyName 'enabled_for' -NotePropertyValue @()
  }
  $changedRegistry = $true
  Write-Output "[关闭] $name"
}
if ($changedRegistry) {
  if ($usingExampleRegistry -and -not $DryRun) {
    throw "当前使用的是示例 MCP 清单，不能直接修改。请先复制为 mcp-registry.json 后再执行 -Enable 或 -Disable。"
  }
  if ($DryRun) {
    Write-Output "[DryRun] 将更新 MCP 总清单: $RegistryPath"
  } else {
    Write-Utf8NoBom $RegistryPath (($registry | ConvertTo-Json -Depth 10) + "`r`n")
  }
}

if ($Status) {
  Write-Output "=== 共享 MCP 状态清单 ($RegistryPath) ==="
  foreach ($prop in $registry.servers.PSObject.Properties) {
    $s = $prop.Value
    if ($s.PSObject.Properties['enabled_for']) {
      $targets = @($s.enabled_for | Where-Object { $_ })
      $state = if ($targets.Count -gt 0) { 'ON: ' + ($targets -join ',') } else { 'OFF (备用)' }
    } else {
      $state = if ([bool]$s.enabled) { 'ON (default)' } else { 'OFF (备用)' }
    }
    Write-Output ("  {0,-22} | {1} | {2}" -f $prop.Name, $state, $s.description)
  }
  exit 0
}

# 2. 读取本机私密密钥（D:\AI-Memory-Private\mcp-secrets.json）
$secrets = @{}
if (Test-Path -LiteralPath $SecretsPath) {
  $secObj = [System.IO.File]::ReadAllText($SecretsPath, $utf8NoBom) | ConvertFrom-Json
  foreach ($p in $secObj.PSObject.Properties) {
    $secrets[$p.Name] = [string]$p.Value
  }
} else {
  Write-Warning "未找到本机密钥文件 $SecretsPath ，含占位符的密钥将保持原样。可参考 mcp-secrets.example.json 创建。"
}

function Resolve-Placeholders([string]$Text, [switch]$AllowUnresolved) {
  if ([string]::IsNullOrEmpty($Text)) { return $Text }
  $result = $Text
  foreach ($kv in $secrets.GetEnumerator()) {
    $placeholder = '${' + $kv.Key + '}'
    if ($result.Contains($placeholder)) {
      $result = $result.Replace($placeholder, $kv.Value)
    }
  }
  if (-not $AllowUnresolved -and $result -match '\$\{[A-Za-z0-9_]+\}') {
    throw "存在未解析的密钥占位符。请先补全 $SecretsPath 后再同步。"
  }
  return $result
}

function Test-AvailableFor($Server, [string]$Tool) {
  if (-not $Server.available_for) { return $true }
  return @($Server.available_for) -contains $Tool
}

function Test-EnabledFor($Server, [string]$Tool) {
  if ($Server.PSObject.Properties['enabled_for']) { return @($Server.enabled_for) -contains $Tool }
  return [bool]$Server.enabled
}

function Format-TomlString([string]$Val) {
  if ($null -eq $Val) { return "''" }
  if (-not $Val.Contains("'") -and -not $Val.Contains("`r") -and -not $Val.Contains("`n")) {
    return "'$Val'"
  }
  $escaped = $Val.Replace('\', '\\').Replace('"', '\"')
  return "`"$escaped`""
}

# 3. 生成各工具数据结构
$agyServers = [ordered]@{}
$wbServers  = [ordered]@{}
$claudeServers = [ordered]@{}
$codexBlocks = New-Object System.Collections.Generic.List[string]
$codexServerCount = 0
$managedNames = @()

foreach ($prop in $registry.servers.PSObject.Properties) {
  $name = $prop.Name
  $managedNames += $name
  $s = $prop.Value
  $agyAvailable = Test-AvailableFor $s 'antigravity'
  $wbAvailable = Test-AvailableFor $s 'workbuddy'
  $claudeAvailable = Test-AvailableFor $s 'claude'
  $codexAvailable = Test-AvailableFor $s 'codex'
  $agyEnabled = $agyAvailable -and (Test-EnabledFor $s 'antigravity')
  $wbEnabled = $wbAvailable -and (Test-EnabledFor $s 'workbuddy')
  $claudeEnabled = $claudeAvailable -and (Test-EnabledFor $s 'claude')
  $codexEnabled = $codexAvailable -and (Test-EnabledFor $s 'codex')
  $requiresSecrets = $agyEnabled -or $wbEnabled -or $claudeEnabled -or $codexEnabled

  # 解析字段中的密钥占位符
  $allowUnresolved = -not $requiresSecrets
  $cmd = Resolve-Placeholders ([string]$s.command) -AllowUnresolved:$allowUnresolved
  $url = Resolve-Placeholders ([string]$s.url) -AllowUnresolved:$allowUnresolved
  $argsList = @()
  if ($s.args) {
    foreach ($a in $s.args) { $argsList += (Resolve-Placeholders ([string]$a) -AllowUnresolved:$allowUnresolved) }
  }
  $envMap = [ordered]@{}
  if ($s.env) {
    foreach ($ep in $s.env.PSObject.Properties) {
      $envMap[$ep.Name] = Resolve-Placeholders ([string]$ep.Value) -AllowUnresolved:$allowUnresolved
    }
  }
  $hdrMap = [ordered]@{}
  if ($s.headers) {
    foreach ($hp in $s.headers.PSObject.Properties) {
      $hdrMap[$hp.Name] = Resolve-Placeholders ([string]$hp.Value) -AllowUnresolved:$allowUnresolved
    }
  }

  # --- WorkBuddy: 全部写入，未启用的标记 disabled = true ---
  if ($wbAvailable) {
    $wbEntry = [ordered]@{}
    if ($s.workbuddyType) { $wbEntry['type'] = [string]$s.workbuddyType }
    if ($cmd) {
      $wbEntry['command'] = $cmd
      $wbEntry['args'] = $argsList
      if ($envMap.Count -gt 0) { $wbEntry['env'] = $envMap }
    } elseif ($url) {
      $wbEntry['url'] = $url
      if ($hdrMap.Count -gt 0) { $wbEntry['headers'] = $hdrMap }
    }
    if (-not $wbEnabled) { $wbEntry['disabled'] = $true }
    $wbServers[$name] = $wbEntry
  }

  # --- Antigravity & Claude: 仅写入当前启用的 MCP（避免后台自动全启动） ---
  if ($agyEnabled -or $claudeEnabled) {
    $stdEntry = [ordered]@{}
    if ($cmd) {
      $stdEntry['command'] = $cmd
      $stdEntry['args'] = $argsList
      if ($envMap.Count -gt 0) { $stdEntry['env'] = $envMap }
    } elseif ($url) {
      $stdEntry['url'] = $url
      if ($hdrMap.Count -gt 0) { $stdEntry['headers'] = $hdrMap }
    }
    if ($agyEnabled) { $agyServers[$name] = $stdEntry }
    if ($claudeEnabled) { $claudeServers[$name] = $stdEntry }
  }

  # --- Codex (config.toml): 全部写入，未启用的标记 enabled = false ---
  if ($codexAvailable) {
  $codexServerCount++
  $tomlHeader = if ($name -match '^[A-Za-z0-9_-]+$') { "[mcp_servers.$name]" } else { "[mcp_servers.`"$name`"]" }
  $codexBlocks.Add($tomlHeader)
  if ($cmd) {
    $codexBlocks.Add("command = $(Format-TomlString $cmd)")
    $tomlArgs = ($argsList | ForEach-Object { Format-TomlString $_ }) -join ', '
    $codexBlocks.Add("args = [$tomlArgs]")
    if ($s.startup_timeout_sec) {
      $codexBlocks.Add("startup_timeout_sec = $([int]$s.startup_timeout_sec)")
    }
  } elseif ($url) {
    $codexBlocks.Add("url = $(Format-TomlString $url)")
    if ($hdrMap.Count -gt 0) {
      $hdrPairs = @()
      foreach ($hk in $hdrMap.Keys) {
        $hdrPairs += "`"$hk`" = $(Format-TomlString $hdrMap[$hk])"
      }
      $codexBlocks.Add("http_headers = { $($hdrPairs -join ', ') }")
    }
  }
  if (-not $codexEnabled) {
    $codexBlocks.Add("enabled = false")
  }
  if ($cmd -and $envMap.Count -gt 0) {
    $envHeader = if ($name -match '^[A-Za-z0-9_-]+$') { "[mcp_servers.$name.env]" } else { "[mcp_servers.`"$name`".env]" }
    $codexBlocks.Add($envHeader)
    foreach ($ek in $envMap.Keys) {
      $codexBlocks.Add("$ek = $(Format-TomlString $envMap[$ek])")
    }
  }
  $codexBlocks.Add("")
  }
}

function Merge-McpJsonConfig([string]$Path, [System.Collections.IDictionary]$Managed, [string[]]$ManagedNames) {
  if (Test-Path -LiteralPath $Path) {
    $obj = [System.IO.File]::ReadAllText($Path, $utf8NoBom) | ConvertFrom-Json
  } else {
    $obj = [pscustomobject]@{}
  }
  if (-not $obj.PSObject.Properties['mcpServers']) {
    $obj | Add-Member -NotePropertyName 'mcpServers' -NotePropertyValue ([pscustomobject]@{})
  }
  foreach ($managedName in $ManagedNames) {
    if ($obj.mcpServers.PSObject.Properties[$managedName]) {
      $obj.mcpServers.PSObject.Properties.Remove($managedName)
    }
  }
  foreach ($managedName in $Managed.Keys) {
    $obj.mcpServers | Add-Member -NotePropertyName $managedName -NotePropertyValue $Managed[$managedName] -Force
  }
  return $obj
}

# 4. 写入 Antigravity (~/.gemini/config/mcp_config.json)
$agyPath = Join-Path $UserProfileRoot '.gemini\config\mcp_config.json'
$agyObj = Merge-McpJsonConfig $agyPath $agyServers $managedNames
Write-ConfigWithBackup $agyPath (($agyObj | ConvertTo-Json -Depth 10) + "`r`n")
Write-Output "已同步 Antigravity: $agyPath (启用 $($agyServers.Count) 个)"

# 5. 写入 WorkBuddy (~/.workbuddy/mcp.json)
$wbPath = Join-Path $UserProfileRoot '.workbuddy\mcp.json'
if (Test-Path -LiteralPath (Split-Path -Parent $wbPath)) {
  $wbObj = Merge-McpJsonConfig $wbPath $wbServers $managedNames
  Write-ConfigWithBackup $wbPath (($wbObj | ConvertTo-Json -Depth 10) + "`r`n")
  $wbEnabledCount = @($wbServers.GetEnumerator() | Where-Object { -not $_.Value.disabled }).Count
  Write-Output "已同步 WorkBuddy  : $wbPath (共 $($wbServers.Count) 个，启用 $wbEnabledCount 个，备用 $($wbServers.Count - $wbEnabledCount) 个)"
}

# 6. 写入 Claude (~/.claude.json，保留原有全部其它字段)
$claudePath = Join-Path $UserProfileRoot '.claude.json'
if (Test-Path -LiteralPath $claudePath) {
  $claudeObj = Merge-McpJsonConfig $claudePath $claudeServers $managedNames
  Write-ConfigWithBackup $claudePath (($claudeObj | ConvertTo-Json -Depth 20) + "`r`n")
  Write-Output "已同步 Claude     : $claudePath (启用 $($claudeServers.Count) 个)"
}

# 7. 写入 Codex (~/.codex/config.toml，保留 node_repl 及所有非托管配置)
$codexPath = Join-Path $UserProfileRoot '.codex\config.toml'
if (Test-Path -LiteralPath $codexPath) {
  $rawLines = [System.IO.File]::ReadAllLines($codexPath, $utf8NoBom)
  $keptLines = New-Object System.Collections.Generic.List[string]
  $inManagedMarker = $false
  $skipManagedSection = $false

  foreach ($line in $rawLines) {
    if ($line -eq '# >>> AI-MEMORY SHARED MCP START >>>') { $inManagedMarker = $true; continue }
    if ($line -eq '# <<< AI-MEMORY SHARED MCP END <<<')   { $inManagedMarker = $false; continue }
    if ($inManagedMarker) { continue }

    if ($line -match '^\s*\[([^\]]+)\]\s*$') {
      $secName = $Matches[1].Trim()
      $skipManagedSection = $false
      foreach ($mn in $managedNames) {
        if ($secName -eq "mcp_servers.$mn" -or $secName -eq "mcp_servers.`"$mn`"" -or
            $secName -like "mcp_servers.$mn.*" -or $secName -like "mcp_servers.`"$mn`".*") {
          $skipManagedSection = $true
          break
        }
      }
    }
    if (-not $skipManagedSection) {
      $keptLines.Add($line)
    }
  }

  while ($keptLines.Count -gt 0 -and [string]::IsNullOrWhiteSpace($keptLines[$keptLines.Count - 1])) {
    $keptLines.RemoveAt($keptLines.Count - 1)
  }

  $keptLines.Add("")
  $keptLines.Add("# >>> AI-MEMORY SHARED MCP START >>>")
  foreach ($bl in $codexBlocks) { $keptLines.Add($bl) }
  $keptLines.Add("# <<< AI-MEMORY SHARED MCP END <<<")
  $keptLines.Add("")

  Write-ConfigWithBackup $codexPath ($keptLines -join "`r`n")
  Write-Output "已同步 Codex      : $codexPath (共 $codexServerCount 个共享 + 保留其它非托管 MCP)"
}
