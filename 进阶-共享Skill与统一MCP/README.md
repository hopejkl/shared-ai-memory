# 跨工具共享 Skills 与 MCP 使用说明

这套目录把本机所有 AI 工具（Antigravity、Codex、WorkBuddy、Claude、CodeBuddy）的 **Skills（技能）** 和 **MCP（外部工具连接）** 统一到 `D:\AI-Memory` 仓库管理，并与 GitHub 备份同步。

---

## 一、Skills（技能）日常怎么管？

- **日常入口**：直接打开 `D:\AI-Skills`（它映射到 `D:\AI-Memory\skills`）。
- **新增技能**：把技能文件夹放进 `D:\AI-Skills\<技能名>\`（里面有 `SKILL.md`），所有 AI 工具自动同时拥有，无需重复安装。
- **暂时停用某个技能（不删）**：把该技能文件夹挪到 `D:\AI-Memory\skills-disabled\`，所有工具立即不再触发它；想恢复时拖回 `D:\AI-Skills` 即可。

---

## 二、MCP（外部工具）日常怎么管？

- **脱敏总清单（进 GitHub）**：`D:\AI-Memory\mcp\mcp-registry.json`。每个 MCP 可用 `available_for` 限定兼容工具，用 `enabled_for` 分别控制各工具是否启用。
- **本机私密密钥（不进 GitHub）**：`D:\AI-Memory-Private\mcp-secrets.json`（参考同目录 `mcp-secrets.example.json`）

### 常用一键命令（在 PowerShell 中运行，或直接让 AI 帮你执行）

1. **查看所有 MCP 当前开/关状态**：
   ```powershell
   powershell -ExecutionPolicy Bypass -File D:\AI-Memory\mcp\sync-mcp.ps1 -Status
   ```
2. **修改总清单后，一键同步到所有 AI 工具**：
   ```powershell
   powershell -ExecutionPolicy Bypass -File D:\AI-Memory\mcp\sync-mcp.ps1
   ```
3. **开启某个备用 MCP（例如开启知网外国语言库 `cnki-wgyy`）**：
   ```powershell
   powershell -ExecutionPolicy Bypass -File D:\AI-Memory\mcp\sync-mcp.ps1 -Enable cnki-wgyy
   ```
4. **用完后关回备用状态**：
   ```powershell
   powershell -ExecutionPolicy Bypass -File D:\AI-Memory\mcp\sync-mcp.ps1 -Disable cnki-wgyy
   ```

> **说明**：WorkBuddy 和 Codex 支持列表内预装并关闭（`disabled: true` / `enabled = false`）；Antigravity 和 Claude 只写入各自当前开启的 MCP，避免后台进程全部自启。同步前会备份已有配置；密钥文件缺失或占位符未解析时会停止，不会把占位符写进正式配置。

> **CodeBuddy 当前边界**：本机尚未发现稳定的用户级 MCP 总配置文件，因此这版脚本暂不自动改 CodeBuddy 的 MCP；Skill 共享不受影响。确认其官方配置入口后再接入，避免误改插件自带的 `.mcp.json`。

---

## 三、换新电脑时怎么一键恢复？

在新电脑上把仓库克隆到 `D:\AI-Memory`，把私密密钥放到 `D:\AI-Memory-Private\mcp-secrets.json`，然后运行根目录下的：

```powershell
powershell -ExecutionPolicy Bypass -File D:\AI-Memory\setup-machine.ps1
```

即可一键建好 `D:\AI-Skills`、挂好所有 AI 工具的技能目录，并同步全部 MCP 配置。
