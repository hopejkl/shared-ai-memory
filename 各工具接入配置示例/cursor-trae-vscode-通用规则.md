# Cursor / Trae / Windsurf / VS Code 插件通用入口规则

如果你用的是 **Cursor、Trae、Windsurf** 这类“自带 AI 的编辑器”，或者在 **VS Code** 里安装了 **GitHub Copilot / Cline / Roo Code** 等 AI 插件，它们一般不是靠桌面隐藏目录里的 `.md` 文件生效，而是直接在软件设置里的 **「个人规则 / User Rules」** 框里填一次就能全局生效。

## 直接复制下面这段规则粘贴即可

```text
# 全局共享记忆入口
开始任何任务前，先读取 `D:\AI-Memory\AGENTS.md`（若为 macOS/Linux 则改为 `~/AI-Memory/AGENTS.md`），它是我在所有本机 AI 工具之间共享的长期记忆。
- 按其中的读取规则，只加载与当前任务相关的模块。
- 新记忆按 `D:\AI-Memory\skills\memory-card\SKILL.md` 的格式追加到 `D:\AI-Memory\00-待确认\inbox.md`。
- 未经我明确同意，不修改正式记忆文件；不得把敏感信息写入该仓库。
```

> 📌 **路径提醒**：如果你把记忆库放在其他位置，只需把上面文字里的 `D:\AI-Memory` 换成你实际的路径即可。

---

## 各软件的设置入口在哪找？

- **Cursor**：右上角齿轮 `Settings` → `Cursor Settings` → `Rules` → `User Rules`，粘贴进去保存即可。
- **Trae**：右上角设置图标 → `规则 / Rules` → `个人规则（User Rules）`（部分版本也可直接在用户主目录全局配置里管理），粘贴进去即可。
- **Windsurf**：`Settings` → `Cascade` → `Global Rules`，粘贴进去即可。
- **VS Code（本体 + AI 插件）**：VS Code 本身只是一个空白编辑器，不带 AI 大脑；装了 **Cline / Roo Code / GitHub Copilot** 等插件后，把上面规则粘贴到对应插件设置的 **`Custom Instructions`（自定义指令）** 或 **`Global Rules`（全局规则）** 里即可生效。
