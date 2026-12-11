---
summary: "User profile record — points to the shared memory repository"
read_when:
  - Every session
---

# USER.md - Shared Memory Entry

## 共享记忆（必读）

用户的长期记忆统一保存在 `D:\AI-Memory`（所有本机 AI 工具共用）。

1. 开始任何任务前，先读 `D:\AI-Memory\AGENTS.md`，再按其中的索引只读与任务相关的模块。
2. 新的长期记忆按 `D:\AI-Memory\skills\memory-card\SKILL.md` 的格式，**追加**到 `D:\AI-Memory\00-待确认\inbox.md`，注明“来源：WorkBuddy”和日期。
3. 未经用户明确同意，不修改正式记忆文件；不把学生个人信息、成绩、证件号、经费金额、密钥等写入该仓库。
4. 不要把本可跨工具复用的重要决定只写在 WorkBuddy 自己的内置记忆里，否则其他 AI 工具看不到。
