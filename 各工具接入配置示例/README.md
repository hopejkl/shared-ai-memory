# 各本机 AI 工具接入配置对照表

无论你在用下面哪几款本机 AI Agent，只要在它们各自的**全局配置文件**里加上指向你共享记忆根目录（Windows 推荐 `D:\AI-Memory`，macOS 推荐 `~/AI-Memory`）的几行“路标”即可。

> **⚠️ 重要提示**：如果你电脑上原本已经有这个文件且里面写过内容，请把对应示例文件里的段落**追加到原文件末尾**，不要直接覆盖原文件！

| AI 工具 | Windows 全局文件路径 / 设置入口 | macOS / Linux 全局文件路径 / 设置入口 | 参考示例文件 |
|---|---|---|---|
| **Antigravity** | `C:\Users\<用户名>\.gemini\GEMINI.md` | `~/.gemini/GEMINI.md` | `antigravity-GEMINI.md` |
| **Codex**（桌面端 / CLI） | `C:\Users\<用户名>\.codex\AGENTS.md` | `~/.codex/AGENTS.md` | `codex-AGENTS.md` |
| **WorkBuddy 桌面端** | `C:\Users\<用户名>\.workbuddy\USER.md` | `~/.workbuddy/USER.md` | `workbuddy-USER.md` |
| **Claude Code** | `C:\Users\<用户名>\.claude\CLAUDE.md` | `~/.claude/CLAUDE.md` | `claude-code-CLAUDE.md` |
| **Cursor / Trae / Windsurf** | 软件设置 → `Rules` → `User Rules / Global Rules` | 同左（软件内设置入口） | `cursor-trae-vscode-通用规则.md` |
| **VS Code + AI 插件**（Cline / Copilot 等） | 对应 AI 插件设置 → `Custom Instructions / Global Rules` | 同左（插件设置入口） | `cursor-trae-vscode-通用规则.md` |

## 使用小提醒

1. 若你的共享记忆放在 `~/AI-Memory`（如 macOS）或其他盘符，请把示例中的 `D:\AI-Memory` 替换为你实际存放的路径。
2. **WorkBuddy 桌面端额外说明**：
   - 若 `.workbuddy\` 下同时存在类似 `user-<uid>-personal\USER.md` 的个人子目录文件，建议把相同内容也同步更新进去；
   - 日常对话如需跨目录读取 `D:\AI-Memory`，请在输入框下方保持开启「允许完全访问」权限。
3. **关于技能文件夹（Skills）**：
   - 自己写好的通用 `skills/` 如果也放在共享记忆库里，之后可以按各工具习惯复制到全局技能目录，或在提示词中说明位置即可。
