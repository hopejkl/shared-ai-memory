# 跨工具共享 Skills 与 MCP 使用说明

这套目录把本机所有 AI 工具（Antigravity、Codex、WorkBuddy、Claude、CodeBuddy）的 **Skills（技能）** 和 **MCP（外部工具连接）** 统一到个人记忆库管理，并与 GitHub 备份同步。脚本默认按自身所在目录和安装时传入的路径工作，不要求记忆库位于 D 盘。

---

## 一、Skills（技能）日常怎么管？

- **日常入口**：直接打开安装时指定的共享 Skills 快捷目录。Windows 默认会在记忆库同级目录建立 `AI-Skills`。
- **新增技能**：把技能文件夹放进共享 Skills 目录的 `<技能名>\` 子目录（里面有 `SKILL.md`），所有已挂载的 AI 工具自动同时拥有，无需重复安装。
- **暂时停用某个技能（不删）**：把该技能文件夹挪到记忆库中的 `skills-disabled\`，所有工具立即不再触发它；恢复时再移回共享 Skills 目录。

---

## 二、MCP（外部工具）日常怎么管？

- **脱敏总清单（进 GitHub）**：安装后的 `mcp\mcp-registry.json`。每个 MCP 可用 `available_for` 限定兼容工具，用 `enabled_for` 分别控制各工具是否启用。
- **本机私密密钥（不进 GitHub）**：记忆库同级的 `AI-Memory-Private\mcp-secrets.json`（参考仓库中的 `mcp-secrets.example.json`）

### 常用一键命令（在 PowerShell 中运行，或直接让 AI 帮你执行）

1. **查看所有 MCP 当前开/关状态**：
   ```powershell
   powershell -ExecutionPolicy Bypass -File <记忆库>\进阶-共享Skill与统一MCP\sync-mcp.ps1 -Status
   ```
2. **修改总清单后，一键同步到所有 AI 工具**：
   ```powershell
   powershell -ExecutionPolicy Bypass -File <记忆库>\进阶-共享Skill与统一MCP\sync-mcp.ps1
   ```
3. **开启某个备用 MCP（例如开启知网外国语言库 `cnki-wgyy`）**：
   ```powershell
   powershell -ExecutionPolicy Bypass -File <记忆库>\进阶-共享Skill与统一MCP\sync-mcp.ps1 -Enable cnki-wgyy
   ```
4. **用完后关回备用状态**：
   ```powershell
   powershell -ExecutionPolicy Bypass -File <记忆库>\进阶-共享Skill与统一MCP\sync-mcp.ps1 -Disable cnki-wgyy
   ```

> **说明**：WorkBuddy 和 Codex 支持列表内预装并关闭（`disabled: true` / `enabled = false`）；Antigravity 和 Claude 只写入各自当前开启的 MCP，避免后台进程全部自启。同步前会备份已有配置；密钥文件缺失或占位符未解析时会停止，不会把占位符写进正式配置。

> **CodeBuddy 当前边界**：本机尚未发现稳定的用户级 MCP 总配置文件，因此这版脚本暂不自动改 CodeBuddy 的 MCP；Skill 共享不受影响。确认其官方配置入口后再接入，避免误改插件自带的 `.mcp.json`。

---

## 三、换新电脑时怎么一键恢复？

在新电脑上把仓库克隆到任意目录，把私密密钥放到记忆库同级的 `AI-Memory-Private\mcp-secrets.json`，然后运行进阶目录下的：

```powershell
powershell -ExecutionPolicy Bypass -File <记忆库>\进阶-共享Skill与统一MCP\setup-machine.ps1
```

脚本会按当前路径建立共享 Skills 目录（如果存在），备份已有技能目录，并同步 MCP 配置。首次运行建议先使用 `-SkipSkills`，确认基础 MCP 配置无误后再挂载技能目录。
