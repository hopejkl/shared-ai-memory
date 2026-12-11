# 同忆（Shared AI Memory）：零基础 3 分钟搭建跨 AI 共享记忆与技能库

> 💡 **适用对象**：平时会在电脑上同时使用 **WorkBuddy、Codex、Antigravity、Claude Code** 中两款及以上工具的人——**包括高校教师、硕博研究生、内容创作者、职场与专业顾问，以及程序员**（模板库已内置这 5 类常见角色的开箱模板）。
> **核心用途**：不管你换用哪个 AI 客户端、打开哪个文件夹，甚至更换登录账号或新电脑，所有 AI 都能共用同一份**个人记忆**（你是谁、写作规矩、课程/科研/项目进度和禁忌），并支持进阶打通共享 **Skill（技能手册）** 与 **MCP（外部工具）**。

***

## 一、这个工具为什么存在？填补了什么空白？

在动手做这套方案前，我们先系统调研了目前开源社区主流的跨 AI 记忆、Skill 同步与 MCP 管理工具。它们各自解决了特定问题，但定位与适用人群差异很大：

| 工具类型与代表软件 | 核心做法 | 最适合谁 | 对普通多角色用户的局限 |
| --- | --- | --- | --- |
| **后台自动记忆类**（claude-mem、mem0、memU、LongMemory） | 后台监听会话或接入数据库/向量库，自动抓取并压缩历史记忆 | 程序员、重度工程研发或应用开发者 | 黑盒压缩易抓偏重点，隐私与敏感信息难逐条人工把关，常需配环境或后台服务 |
| **纯文本检索记忆类**（basic-memory、Khoj、qmd） | 以本地文档/Markdown 为正本，通过检索服务或 MCP 接口供 AI 查询 | 偏技术型的本地知识库爱好者 | 只管知识与记忆检索，不管跨工具 Skill 同步、MCP 启停治理及分职业模板 |
| **规则与 Skill 同步类**（Vercel Skills CLI、Ruler、Rulesync、dotagents） | 用命令行将规则或 `SKILL.md` 分发、软链接到多款编程助手 | 在多款代码编辑器间切换的工程师 | 全程围绕代码仓库与命令行设计，不含个人长期记忆体系与非程序员模板 |
| **MCP 与渠道管理面板**（CC Switch、MCPHub、MCPM） | 用桌面面板或网关集中切换模型渠道、管理 MCP 与插件开关 | 频繁切 API 和调试多路 MCP 的开发者 | 侧重工具面板开关，不含个人记忆治理，对国内客户端及档案脱敏无专门设计 |
| **同忆（Shared AI Memory，本方案）** | 纯文本文件夹 + `inbox.md` 人工审核闸门 + 5 套职业模板 + 可选 Skill 映射与脱敏 MCP 同步 | **教师、学生、创作者、职场顾问及追求轻量可控的开发者** | 不做海量原始聊天的全自动黑盒向量检索（主打“小而精、稳而透明可控”） |

*(注：如果你有上述专业开发需求，可直接翻到本文末尾的「附录：同类开源工具导航」点击直达各软件主页。)*

**可以看到，对大多数非程序员和多角色知识工作者来说，现有工具仍留下四个真实痛点：**

1. **几乎只服务程序员**：现有开源工具大多假设用户熟悉命令行、代码工程目录甚至数据库配置，老师、学生、创作者和职场人根本难以上手。
2. **各管各的，换机依然断层**：记忆、Skill、MCP 分散在不同软件里；一旦换电脑、换账号或重装客户端，磨合好的习惯和配置还是很难完整带走。
3. **全自动抓取反而容易“记错、记乱”**：不少后台自动记记忆的工具像黑盒一样压缩历史，抓重点经常不准，还可能把随口提过的错误习惯固化进去。
4. **隐私与脱敏难掌控**：学生姓名、成绩、未公开申报书或各类 API 密钥一旦被 AI 自动写入外部云端或向量库，很难审核和撤回。

### 这套方案的 3 个独特优点

1. **记忆主权归你（纯文本 + 人工确认闸门）**：不依赖复杂数据库和黑盒压缩。你的正本就是电脑里可读可改的纯文本 Markdown（也兼容 Obsidian）；AI 想记新规律，**只能先放进待确认区 `inbox.md`**，你每周审核点头后才进入正式记忆，敏感信息独立隔离并有提交前防泄密检查。
2. **真正零代码、多受众、对话式安装**：不用自己敲复杂命令，内置 **教师 / 学生 / 工程师 / 创作者 / 职场与专业顾问** 5 套起步模板；把一段“一键搭建提示词”发给本地 AI，3 分钟就能自动装好。
3. **三合一渐进升级（记忆 → Skill → MCP）**：零基础用户只需 3 分钟用上“共享记忆”；等工具越装越多时，再按第九章把常用 **Skill 共享库** 与 **脱敏 MCP 同步脚本**（含“装好但默认不自启”机制）并入同一个 GitHub 仓库，换新电脑也能一键恢复。

> **一句话定位**：用电脑里**一个纯文本总文件夹 + 几行全局路标**，在不绑定任何 AI 平台的前提下，搭建一套**普通人也管得住的个人 AI 底座**。

***

## 二、整体长什么样？

整套方案只有 **1 个核心文件夹 + 几行路标**：

1. **电脑上的唯一正本（推荐放 `D:\AI-Memory`，Mac 放 `~/AI-Memory`）**：
    - 里面是一目了然的分类笔记：总入口 `AGENTS.md`、待确认区 `00-待确认/inbox.md`、个人档案、教学/科研/论文记录等。
    - **安全铁律**：AI 想记新东西，**只能先放进待确认区 `inbox.md`**，你点头后才会进入正式记忆；学生姓名、成绩、联系方式、账号密钥等敏感内容严禁进库。
2. **各 AI 工具里的几行“路标”**：
    - 在每个 AI 工具的全局配置文件里写几句话：“开始任何任务前，先去看一眼 `D:\AI-Memory\AGENTS.md`”。
    - 这就像给每位助手发同一本员工手册，**不绑账号、不绑具体项目文件夹**。
3. **两个完全可选的加分项**：
    - **用 Obsidian /typora 等markdown软件查看**：这个文件夹本来就是标准的 Markdown 库，随时可以用 Obsidian 直接当成 Vault 打开浏览和审核（不会破坏 AI 读取）。
    - **用 GitHub 私有仓库备份**：把文件夹同步到你自己的 **GitHub Private（私有）仓库**，换电脑时也能把记忆更新，需要时可以一键下载回来，改错了也能退回历史版本。

***

## 三、【让AI给你安装】零基础 3 分钟「一键搭建」

操作步骤（共 4 步）：

1. 打开你电脑上正在用的任意一个本机 AI（**WorkBuddy / Codex / Antigravity / Claude Code / Cursor / Trae** 都可以，注意选**本地模式（非云端模式）**，如果是 WorkBuddy 请在输入框下方开启「允许完全访问」）。
2. 新建一轮对话，复制下面任一方式的安装指令发给它：

### 方式 A（首选 · 最省事）：一句话自动读取仓库安装（电脑能访问 GitHub 时）

```text
请读取 https://github.com/hopejkl/shared-ai-memory ，按仓库里的规范先问我 5 个基本信息（身份、存放路径、常用场景、写作偏好、已装 AI 工具），等我回答后自动帮我在本机建好「同忆」跨 AI 共享记忆库、接通各工具全局配置，并给我一句验收测试词。
```

### 方式 B（离线兜底）：电脑连不上 GitHub 时，复制下面这段完整提示词

```text
请帮我在本机搭建一套可跨多个 AI 工具（WorkBuddy、Codex、Antigravity、Claude Code、Cursor、Trae 等）共享的个人长期记忆库。请按下面 4 步执行，不要跳过：

【第一步：先问我基本信息】
请先向我提问以下 5 个小问题，等我回答后再动手建文件：
1. 我的身份与主要场景？（如：教师、学生、科研人员、工程师、内容创作者、产品/运营、译者/法务/医护/咨询、创业者/职场办公，或其他任意自定义/复合身份）
2. 记忆库放在电脑哪个位置？（Windows 默认 D:\AI-Memory，Mac 默认 ~/AI-Memory）
3. 我平时最常让 AI 帮我做哪 3～5 件事？
4. 我最在意的交流与写作习惯？（如：简体中文、先给结论、去 AI 味、严谨不编造、讲解通俗直白等）
5. 我电脑上常用哪几个本机 AI 工具？（Antigravity / Codex / WorkBuddy / Claude Code / Cursor / Trae / Windsurf 等）

【第二步：按我的身份自动建好记忆库骨架】
根据我的回答创建目录与初始文件（严禁写入姓名、学号、成绩、客户信息、源码、密码或 API 密钥等敏感信息）：
- AGENTS.md：总入口（50～60 行），含身份、偏好、按需读取表、写入必先放 inbox 规则及隐私隔离说明。
- 00-待确认/inbox.md：待确认记忆卡片区。
- 01-个人档案/：身份与方向、写作/专业规范、AI纠错与禁忌，以及 AI协作偏好（默认写入：每项新任务前先推荐兼顾质量与省 token 的模型与推理档位，由我决定是否切换）。
- 业务目录（02- 起编号，末尾保留 99-归档/）：匹配仓库内置模板（教师 / 学生 / 工程师 / 创作者 / 职场与专业顾问）时优先套用其目录；若属于其他或复合身份，直接按我第 1、3 题回答自动设计 4～6 个最贴合的业务目录。
- skills/memory-card/SKILL.md：脱敏记忆卡片格式规范。

【第三步：自动接入我本机的各 AI 工具】
检查用户目录下已有全局配置，先备份原文件、以追加方式（不覆盖原内容）写入共享记忆入口：
- Antigravity：~/.gemini/GEMINI.md
- Codex：~/.codex/AGENTS.md
- WorkBuddy：~/.workbuddy/USER.md（如有 user-*-personal/USER.md 也同步追加）
- Claude Code：~/.claude/CLAUDE.md
- Cursor / Trae / Windsurf / VS Code 插件：直接给我一段可复制的入口规则，并说明粘贴到软件设置的哪个位置。

【第四步：给出 1 句验收测试词】
全部完成后，列出已写入的文件路径，并附上一句「不含路径、不含预期答案」的标准测试词，方便我去另一款 AI 工具新开对话验收。
```

3. 回答 AI 问你的 5 个问题，等待 1～2 分钟自动建好目录并接通本机工具。
4. 打开**另一款**本机 AI 工具，粘贴第五章的验收测试词确认跑通！

***

## 四、手动搭建方式（配合模板文件或 GitHub）

如果你手里已经拿到了本教程配套的 **`AI-Memory-Template` 压缩包**（或打开了 GitHub 模板仓库），也可以花 2 分钟手动配好：

### 第 1 步：放好正本文件夹

- **按身份选用模板**：从仓库中按你的角色选择 `教师版-AI-Memory`、`学生版-AI-Memory`、`工程师版-AI-Memory`、`创作者版-AI-Memory` 或 `职场与专业顾问版-AI-Memory`，将其中的**全部内容**复制到本机固定位置（Windows 建议 `D:\AI-Memory`，Mac 建议 `~/AI-Memory`）。
- **其他或复合身份**：任选最接近的一套模板，复制后直接修改 `02-`～`05-` 文件夹名称即可。
- 打开里面的 `AGENTS.md` 和 `01-个人档案/`，把方括号 `[...]` 里的占位文字替换成你自己的真实需求（注意脱敏）。

### 第 2 步：（强烈建议）建一个 GitHub 私有仓库备份

> ⚠️ **安全红线**：如果使用 GitHub 同步个人记忆，新建仓库时**一定要选 `Private`（私有仓库）**！千万不要传成公开仓库，也绝不把学生名单、成绩、密码和 API 密钥放进文件夹。

### 第 3 步：接好你电脑上的 AI 工具

打开模板里的 `各工具接入配置示例/` 文件夹，按下面对照表把对应示例段落**追加**到你电脑的全局配置文件里（如文件不存在直接新建；如原文件有内容请追加在末尾）：

| 你用的工具 | Windows 全局文件路径 | Mac 全局文件路径 | 参考文件 |
| --- | --- | --- | --- |
| **Antigravity** | `C:\Users\<你的用户名>\.gemini\GEMINI.md` | `~/.gemini/GEMINI.md` | `antigravity-GEMINI.md` |
| **Codex**（桌面端 / CLI） | `C:\Users\<你的用户名>\.codex\AGENTS.md` | `~/.codex/AGENTS.md` | `codex-AGENTS.md` |
| **WorkBuddy 桌面端** | `C:\Users\<你的用户名>\.workbuddy\USER.md` | `~/.workbuddy/USER.md` | `workbuddy-USER.md` |
| **Claude Code** | `C:\Users\<你的用户名>\.claude\CLAUDE.md` | `~/.claude/CLAUDE.md` | `claude-code-CLAUDE.md` |

> 📌 **WorkBuddy 桌面端小贴士**：部分版本在 `.workbuddy\` 下还有一个 `user-<一串编号>-personal\USER.md`，如果有的话也顺手贴一份相同的过去；聊天时保持输入框下方开启「允许完全访问」。

***

## 五、1 分钟验收：怎么确认真的跑通了？

在任一款配置好的 AI 工具里，**随便新开一轮对话**（注意不要在刚才搭建的对话里测，也**不要在测试词里告诉它你的文件夹路径**），直接发送下面这段话：

```
请先按全局入口规则读取共享记忆，然后只依据你实际读到的内容回答以下两个问题（不要猜测）：
1. 我的身份与主要工作（或研究方向）是什么？
2. 我在「AI协作偏好」和「记忆写入规则」里有哪些核心规定？
```

- ✅ **通过标准**：AI 在没有你提醒路径的情况下，主动去读了你的 `AGENTS.md` 与相关档案，并准确答出你刚才写进去的内容，未编造不存在的信息。
- ⚠️ **注意不要发到网页端**：浏览器里的 **ChatGPT 普通网页版、网页版/桌面版豆包、DeepSeek 客户端** 跑在云端，没有权限读取你电脑 D 盘，因此答不出来是正常的；要用共享记忆，请用电脑上的本机 AI Agent。

***

## 六、日常使用 3 句话口诀

1. **直接干活**：以后备课、写教材、读文献、写论文，打开任意一个接好的本机 AI 新开对话直接聊，它会自己按需翻看你的笔记本。
2. **随时存新经验**：聊出好方法、新规矩或导师的新要求时，顺口说一句：**「把这条记下来，放进 inbox」**，AI 会按卡片格式放进 `00-待确认/inbox.md`。
3. **定期审核同步**：每周或隔一阵子让任意一个 AI 帮你过一遍 `inbox.md`，你说 **「确认归档并推到 GitHub」**，所有工具就永远保持最新记忆。

***

## 七、大家最关心的 6 个问题（FAQ）

### 1. 随便聊什么都会拉取记忆库吗？会不会很费 Token？

**几乎不费 Token。** 这套结构专门设计成「先看目录、再按需翻页」：`AGENTS.md` 只有约 50 行（千把字），占主流大模型上下文不到 0.5%。日常闲聊或简单提问时 AI 只瞄一眼目录就不会翻其他文件；只有真的涉及某门课或某篇论文时，才只读那 1 个相关文件。

### 2. 我换了 OpenAI / Google 账号，原来的记忆还会记得吗？

**会！** 因为记忆正本存在你自己电脑的硬盘里，入口也配在本机的用户目录里，**不绑定任何 AI 账号**。只要还是在这台电脑上（或把私有仓库克隆到新电脑上），换多少个账号都能接着用。

### 3. 学生的姓名、分数、未公开申报书能放进去吗？

**绝对不能。** 共享记忆里只放「群体特征、方法论、写作规范和脱敏后的结论」；带姓名学号成绩、个人隐私、经费明细和涉密材料的表格与文档，请单独放在库外的隔离文件夹（例如 `D:\AI-Memory-Private`），并在 `.gitignore` 中屏蔽。

### 4. 能用 Obsidian 管理这个记忆库吗？

**天生就可以。** `D:\AI-Memory` 全部都是标准 `.md` 文件，你在 Obsidian 里选择「打开本地仓库」直接选中它就行，不影响任何 AI 工具同时读写。

### 5. 如果我还想用 Obsidian 搭“Karpathy 式自增长知识库”（存海量文献卡片），要和共享记忆放一起吗？

**建议分开成两个文件夹！**

- 共享记忆要**小而精、稳**：只放几十个个人画像、规则和总纲文件，AI 改正式文件前必须经你同意；
- 个人知识库会**大而活、常改**：动辄几百上千篇论文笔记和概念卡片，适合让 AI 频繁自动整理和互链。

分开后，只需在共享记忆 `AGENTS.md` 里加一行路标（“查文献/资料库时去读 `D:\Knowledge-Wiki`”），就能既互相打通又不把工作台账弄乱。

### 6. 平时用的豆包、DeepSeek 桌面端或 ima 怎么配合？

日常随手查资料用它们没问题；如果某次需要用豆包/DeepSeek 写长文且想让它遵守你的规范，直接把 `D:\AI-Memory` 里对应的那 1 个 `.md` 文件拖进它的对话附件里即可；如果你用腾讯 ima，也可以把比较稳定的几篇个人偏好与课程总纲手动导入它的知识库备用。

## **八、延伸对比：本方案 vs memU，该怎么选？**

很多老师和同学在了解“跨 AI 共享记忆”时，也会看到热门开源项目 **[memU](https://github.com/NevaMind-AI/memU)**（同样主打跨会话、跨 Agent、跨设备共享可读 Markdown 记忆）。两者解决的是同一个痛点，但设计路线截然不同：**本方案走「极简本地文件 + 人工把关路线」，memU 走「后台自动采集 + 技能自进化路线」**。

### **1. 核心特点对比**

| **对比维度** | **本方案（本地 Markdown + 路标 + Inbox）** | **memU（Skill 驱动的跨 Agent 记忆框架）** |
| --- | --- | --- |
| **核心架构** | 纯文本文件夹 + 各工具全局配置里的几行路标；**零后台程序、零数据库、零额外服务** | 为每个宿主 AI 安装专用 CLI 适配器（Sidecar）+ 后台定时任务 + 数据库（SQLite / Postgres）与向量索引 |
| **记忆写入方式** | **显式触发 + Inbox 审核制**：需要记住时顺口叮嘱，AI 先写入 `inbox.md`，人工点头后才进正式库 | **后台定时自动抓取**：定时扫描各 AI 工具的本地会话日志（`.jsonl` / SQLite），由 Agent 自主判断并提炼记忆或可复用 Skill |
| **精准度与可控性** | **高可控、低噪声**：每条正式记忆都经本人确认，核心原则与写作规矩不会跑偏 | **省心但易有偏差**：无需手动维护，但自动提炼可能抓偏重点、混入临时思路或误判重要程度 |
| **隐私与脱敏安全** | **纯本地、易管控**：人工把关 + 库外隔离目录（如 `D:\AI-Memory-Private`），严防学生信息/涉密材料误入；备份用自己的 GitHub 私有仓库 | **取决于部署模式**：官方云端版（`memu.so`）会同步至第三方云端，不适合存放敏感科研/教学内容；本地自托管版虽留在本机，但需自行维护存储和 Embedding API |
| **检索方式与体量** | 目录索引（`AGENTS.md`）+ 按需直读文件；无 Embedding 费用，适合小而精的长期原则与档案 | 可读 Markdown Wiki + 向量语义检索（Embedding）+ 来源溯源（source-linked recall），适合海量历史会话自动召回 |
| **AI 工具覆盖面** | **通吃所有能读本地文件的本机 AI**（原生支持 Antigravity、Codex、WorkBuddy、Claude Code、Cursor 等），新工具加几行路标即可接入 | 依赖官方 Host Adapter 适配（目前覆盖 Codex、Claude Code、Cursor、OpenClaw、Hermes、WorkBuddy、pi），**暂未原生支持 Antigravity 等未适配宿主** |
| **安装与维护门槛** | **零基础 3 分钟**：不装命令行工具、不配后台服务，换电脑克隆仓库即可继续用 | **偏开发者向**：需通过 `uv` / `npx` 安装 CLI 并注册系统定时任务；本地自托管还需单配 Embedding Key，且跨版本升级/卸载需清理定时任务 |
| **最大长板** | 轻、稳、透明、零依赖；天生兼容 Obsidian / Typora，极适合教学、科研与长期写作规范 | 擅长**自动技能沉淀（Automatic Skill Extraction）**：能把反复执行的编程/排错流程自动总结成跨工具复用的 Skill |

<!--editor-kit-table-meta=%7B%22version%22%3A1%2C%22cells%22%3A%5B%7B%22row%22%3A2%2C%22col%22%3A1%2C%22ops%22%3A%5B%7B%22insert%22%3A%22%E6%98%BE%E5%BC%8F%E8%A7%A6%E5%8F%91%20%2B%20Inbox%20%E5%AE%A1%E6%A0%B8%E5%88%B6%22%2C%22attributes%22%3A%7B%22bold%22%3A%22true%22%7D%7D%2C%7B%22insert%22%3A%22%EF%BC%9A%E9%9C%80%E8%A6%81%E8%AE%B0%E4%BD%8F%E6%97%B6%E9%A1%BA%E5%8F%A3%E5%8F%AE%E5%98%B1%EF%BC%8CAI%20%E5%85%88%E5%86%99%E5%85%A5%20%22%7D%2C%7B%22insert%22%3A%22inbox.md%22%2C%22attributes%22%3A%7B%22inlineCode%22%3A%22true%22%7D%7D%2C%7B%22insert%22%3A%22%EF%BC%8C%E4%BA%BA%E5%B7%A5%E7%82%B9%E5%A4%B4%E5%90%8E%E6%89%8D%E8%BF%9B%E6%AD%A3%E5%BC%8F%E5%BA%93%5Cn%22%7D%5D%7D%2C%7B%22row%22%3A2%2C%22col%22%3A2%2C%22ops%22%3A%5B%7B%22insert%22%3A%22%E5%90%8E%E5%8F%B0%E5%AE%9A%E6%97%B6%E8%87%AA%E5%8A%A8%E6%8A%93%E5%8F%96%22%2C%22attributes%22%3A%7B%22bold%22%3A%22true%22%7D%7D%2C%7B%22insert%22%3A%22%EF%BC%9A%E5%AE%9A%E6%97%B6%E6%89%AB%E6%8F%8F%E5%90%84%20AI%20%E5%B7%A5%E5%85%B7%E7%9A%84%E6%9C%AC%E5%9C%B0%E4%BC%9A%E8%AF%9D%E6%97%A5%E5%BF%97%EF%BC%88%22%7D%2C%7B%22insert%22%3A%22.jsonl%22%2C%22attributes%22%3A%7B%22inlineCode%22%3A%22true%22%7D%7D%2C%7B%22insert%22%3A%22%20%2F%20SQLite%EF%BC%89%EF%BC%8C%E7%94%B1%20Agent%20%E8%87%AA%E4%B8%BB%E5%88%A4%E6%96%AD%E5%B9%B6%E6%8F%90%E7%82%BC%E8%AE%B0%E5%BF%86%E6%88%96%E5%8F%AF%E5%A4%8D%E7%94%A8%20Skill%5Cn%22%7D%5D%7D%2C%7B%22row%22%3A4%2C%22col%22%3A1%2C%22ops%22%3A%5B%7B%22insert%22%3A%22%E7%BA%AF%E6%9C%AC%E5%9C%B0%E3%80%81%E6%98%93%E7%AE%A1%E6%8E%A7%22%2C%22attributes%22%3A%7B%22bold%22%3A%22true%22%7D%7D%2C%7B%22insert%22%3A%22%EF%BC%9A%E4%BA%BA%E5%B7%A5%E6%8A%8A%E5%85%B3%20%2B%20%E5%BA%93%E5%A4%96%E9%9A%94%E7%A6%BB%E7%9B%AE%E5%BD%95%EF%BC%88%E5%A6%82%20%22%7D%2C%7B%22insert%22%3A%22D%3A%5C%5CAI-Memory-Private%22%2C%22attributes%22%3A%7B%22inlineCode%22%3A%22true%22%7D%7D%2C%7B%22insert%22%3A%22%EF%BC%89%EF%BC%8C%E4%B8%A5%E9%98%B2%E5%AD%A6%E7%94%9F%E4%BF%A1%E6%81%AF%2F%E6%B6%89%E5%AF%86%E6%9D%90%E6%96%99%E8%AF%AF%E5%85%A5%EF%BC%9B%E5%A4%87%E4%BB%BD%E7%94%A8%E8%87%AA%E5%B7%B1%E7%9A%84%20GitHub%20%E7%A7%81%E6%9C%89%E4%BB%93%E5%BA%93%5Cn%22%7D%5D%7D%2C%7B%22row%22%3A7%2C%22col%22%3A2%2C%22ops%22%3A%5B%7B%22insert%22%3A%22%E5%81%8F%E5%BC%80%E5%8F%91%E8%80%85%E5%90%91%22%2C%22attributes%22%3A%7B%22bold%22%3A%22true%22%7D%7D%2C%7B%22insert%22%3A%22%EF%BC%9A%E9%9C%80%E9%80%9A%E8%BF%87%20%22%7D%2C%7B%22insert%22%3A%22uv%22%2C%22attributes%22%3A%7B%22inlineCode%22%3A%22true%22%7D%7D%2C%7B%22insert%22%3A%22%20%2F%20%22%7D%2C%7B%22insert%22%3A%22npx%22%2C%22attributes%22%3A%7B%22inlineCode%22%3A%22true%22%7D%7D%2C%7B%22insert%22%3A%22%20%E5%AE%89%E8%A3%85%20CLI%20%E5%B9%B6%E6%B3%A8%E5%86%8C%E7%B3%BB%E7%BB%9F%E5%AE%9A%E6%97%B6%E4%BB%BB%E5%8A%A1%EF%BC%9B%E6%9C%AC%E5%9C%B0%E8%87%AA%E6%89%98%E7%AE%A1%E8%BF%98%E9%9C%80%E5%8D%95%E9%85%8D%20Embedding%20Key%EF%BC%8C%E4%B8%94%E8%B7%A8%E7%89%88%E6%9C%AC%E5%8D%87%E7%BA%A7%2F%E5%8D%B8%E8%BD%BD%E9%9C%80%E6%B8%85%E7%90%86%E5%AE%9A%E6%97%B6%E4%BB%BB%E5%8A%A1%5Cn%22%7D%5D%7D%5D%7D-->

### **2. 一句话选型与搭配建议**

- **优先选本方案**：面向**高校教师、研究生及科研/教学/写作人群**，尤其是同时使用 **Antigravity** 等多款本机工具、重视**数据脱敏与记忆零噪声**、不想折腾命令行和后台服务的用户。
- **适合试试 memU**：面向**高频写代码、跑工程项目的开发者**，主要在 Codex / Claude Code / Cursor 中工作，希望后台自动翻看聊天记录并沉淀可复用编程 Skill，且能接受 CLI 部署或云端托管的用户。
- **进阶玩法（两者分工互补）**：把「个人身份、学术规范、教学/科研红线、写作偏好」放在**本方案的 `AI-Memory`** 里人工稳稳把关；如果在编码工具里同时启用了 memU，则让它只负责**工程习惯与代码排错技能的自动沉淀**——核心记忆求**稳准安全**，工程技能求**自动进化**。

---

## 九、进阶玩法：跨 AI 共享 Skill（技能）与统一 MCP（外部工具）

当你已经用熟了“共享记忆”，可以把**常用的 Skill（技能手册）**和**MCP（外部工具连接，如 Zotero、知网等）**也并入同一套体系，实现**“一处维护、多工具自动拥有、换电脑一键恢复”**。

> **建议分层使用**：零基础先只搭好前八章的「共享记忆」即可；等你开始在多个 AI 里装了不少技能和 MCP、觉得来回复制配置很麻烦时，再按本章升级。

### 1. Skill 与 MCP 共享的核心思路

| 项目 | 能不能跨工具共享 | 会不会后台乱启动占内存 | 推荐做法 |
|---|---|---|---|
| **Skill（技能）** | ✅ 可以，几乎零门槛 | ✅ 不会（本质是操作手册，平时只读标题和简介，用到才翻开） | 正本放进 `AI-Memory\skills\`，各 AI 工具的 `skills` 目录用**目录映射（Junction）**指向它 |
| **MCP（外部工具）** | ✅ 可以，需做格式转换 | WorkBuddy / Codex ✅ 支持“装好但默认关闭”；Antigravity ⚠️ 建议只写入“常开”项 | 维护一份**脱敏总清单** + 一份**本机私密密钥** + 一个**一键同步脚本** |

### 2. 三步打通（以 Windows 为例）

1. **Skill 统一存放与停用区**
   - 把所有通用技能收拢到 `D:\AI-Memory\skills\`（可顺手建一个 `D:\AI-Skills` 映射到它，方便日常打开）。
   - 暂时不用或容易抢触发的技能，挪到 `D:\AI-Memory\skills-disabled\`，所有工具立即不再加载，想恢复时拖回即可。
   - 用目录映射把 `.agents\skills`、`.gemini\config\skills`、`.workbuddy\skills`、`.claude\skills`、`.codebuddy\skills` 全部指向同一个技能库（Codex 内置 `.system` 保留不动）。
   - 记得在 `.gitignore` 里排除 `.venv/`、`venv/`、`node_modules/`、`__pycache__/`、`.env` 等运行环境和缓存，只同步技能本身。

2. **MCP 脱敏总清单 + 私密密钥分离（安全红线）**
   - **进 GitHub 仓库的**：`D:\AI-Memory\mcp\mcp-registry.json`（只写工具名称、命令/地址、开关状态，密钥位置全部写成 `${ZOTERO_AGENT_TOKEN}` 这类占位符）。
   - **绝不进仓库的**：`D:\AI-Memory-Private\mcp-secrets.json`（只存在本机，填入真实 Token / API Key）。
   - **一键同步脚本**：`D:\AI-Memory\mcp\sync-mcp.ps1`，每次运行会自动备份旧配置，并按各工具格式分别生成配置（支持 `-Status` 查看状态、`-Enable <名>` / `-Disable <名>` 随时切换备用 MCP）。

3. **换新电脑一键恢复**
   - 把 `AI-Memory` 克隆到新电脑，把私密密钥放到 `D:\AI-Memory-Private\mcp-secrets.json`，运行仓库根目录的 `setup-machine.ps1`，即可自动建好目录映射并同步全部 MCP。

### 3. 【让 AI 帮你升级】一键进阶提示词

如果你不想手动折腾脚本，可以直接把下面这段话发给你的 AI（如 Antigravity 或 Codex）：

```text
请帮我把当前电脑上的跨 AI 共享体系升级到“共享 Skill + 统一 MCP”：
1. 把我常用的通用 Skill 合并去重到 D:\AI-Memory\skills（停用的放 D:\AI-Memory\skills-disabled），并建立 D:\AI-Skills 映射过去，同时把各 AI 工具的 skills 目录用 Junction 映射过去（先备份原目录）。
2. 在 D:\AI-Memory\.gitignore 中排除 venv、node_modules、__pycache__、.env 等缓存与运行环境。
3. 在 D:\AI-Memory\mcp\ 下建立脱敏的 mcp-registry.json（密钥用占位符）和一键同步脚本 sync-mcp.ps1，真实密钥单独存放在 D:\AI-Memory-Private\mcp-secrets.json（绝不进 Git 仓库）。
4. 在 D:\AI-Memory\ 根目录生成 setup-machine.ps1，方便以后换电脑一键恢复。
5. 全部在本地测试、脱敏检查通过后，先给我看改动摘要，我确认后再提交推送 GitHub。
```

---

## 十、作者署名与开源引用

- **项目名称**：同忆（Shared AI Memory）
- **作者**：李平（Ping Li，GitHub: `@hopejkl`）
- **开源模板与进阶脚本仓库**：https://github.com/hopejkl/shared-ai-memory
- **使用与转载说明**：本教程与配套模板基于 MIT / CC BY 4.0 协议开源，欢迎免费使用、改编与分享；转载或二次分发请保留原作者署名与 GitHub 仓库出处。

---

## 十一、附录：跨 AI 记忆、Skill 与 MCP 开源工具导航（按需直达）

如果你的使用场景超出“轻量纯文本共享底座”（例如需要全自动后台会话录制、重型图谱记忆引擎或开发者专用 GUI 面板），可以按需求点击下方软件名称直达对应开源主页：

### 1. 跨 AI 记忆与个人知识引擎（Memory Layer）
- [claude-mem](https://github.com/thedotmack/claude-mem)：通过生命周期 Hooks 自动记录每次编程会话，后台用 AI 压缩存入 SQLite + Chroma，并跨会话注入上下文（支持 Claude Code、Codex、Gemini CLI 等）。
- [mem0](https://github.com/mem0ai/mem0)：面向 AI 应用与智能体的通用动态记忆基础设施（向量 + 图谱，配套有本地 OpenMemory MCP）。
- [memU](https://github.com/NevaMind-AI/memU)：面向常驻智能体的三层文件树记忆系统，支持定时从会话历史中自动提炼可复用的 Markdown 技能。
- [basic-memory](https://github.com/basicmachines-co/basic-memory)：坚持以本地纯 Markdown 文件为唯一正本，通过 MCP 服务供 AI 读写与本地索引检索。
- [LongMemory](https://github.com/CaviraOSS/LongMemory)：基于本地 SQLite 的认知记忆引擎，强调内容不可变、来源溯源、时序真实性与项目/技能治理。
- [Letta (MemGPT)](https://github.com/letta-ai/letta)：源于 MemGPT 论文的有状态智能体运行时平台，采用类操作系统的分层上下文分页管理。
- [Graphiti (Zep)](https://github.com/getzep/graphiti)：为 AI Agent 构建实时时序知识图谱，适合追踪复杂实体与事实随时间演变的关联。
- [Khoj](https://github.com/khoj-ai/khoj)：可自托管的个人 AI 第二大脑，支持连接本地文档与网页问答、自动化任务与自定义智能体。
- [qmd](https://github.com/tobi/qmd)：纯本地运行的文档、知识库与会议记录轻量命令行搜索引擎。
- [Trail-Code](https://github.com/trailhq/Trail-Code)：面向软件研发团队的共享记忆工具，让团队内多款编程 Agent 共享代码地图与历史工程决策。
- [holaOS](https://github.com/holaboss-ai/holaOS)：本地优先的企业级智能体工作区，连接百余种常用集成、MCP、本地文件与共享记忆。
- [shared-agent-memory](https://github.com/dan-calin/shared-agent-memory)：通过单一本地 MCP 服务让多款编程助手共用同一个项目记忆文件夹的轻量工具。

### 2. 跨工具 Skill 与规则同步（Skills & Rules Sync）
- [Vercel Skills CLI (`npx skills`)](https://github.com/vercel-labs/skills)：开放 Agent Skills 生态的命令行包管理器与技能发现工具，支持向 75+ 款编程工具安装与同步技能。
- [Anthropic Official Skills](https://github.com/anthropics/skills)：Anthropic 官方开源的 Agent Skills 公共技能仓库。
- [awesome-agent-skills](https://github.com/VoltAgent/awesome-agent-skills)：社区维护的 1000+ 跨工具 Agent 技能精选合集（兼容 Claude Code、Codex、Gemini CLI、Cursor 等）。
- [Ruler](https://github.com/intellectronica/ruler)：集中编写一份指令规则，自动编译分发成各款编程助手原生规则格式。
- [Rulesync](https://github.com/dyoshikawa/rulesync)：支持多款 AI 开发工具的规则、命令、忽略文件、子智能体、Skill 与 MCP 统一导入和生成工具。
- [dotagents (iannuttall)](https://github.com/iannuttall/dotagents)：以单一 `.agents` 目录为正本，通过符号链接自动挂载到 Claude、Codex、Cursor、Gemini 等客户端。
- [dotagents (Sentry)](https://github.com/getsentry/dotagents)：用一份 `agents.toml` 声明团队级 Skills、MCP、Hooks 与插件并自动同步到各主流编程工具。

### 3. 统一 MCP 管理、同步与网关（MCP Manager & Gateway）
- [CC Switch](https://github.com/farion1231/cc-switch)（及命令行版 [cc-switch-cli](https://github.com/SaladDay/cc-switch-cli)）：跨平台桌面一体化图形管理器，免手改 JSON/TOML，集中切换 API 渠道并管理 MCP、Skills 与系统提示词。
- [MCPHub](https://github.com/samanhappy/mcphub)：自托管 MCP 网关与控制面板，集中连接、控制与编排多个 MCP 服务。
- [MCPM (`mcpm.sh`)](https://github.com/pathintegral-institute/mcpm.sh)：跨平台、跨客户端的 CLI MCP 包管理器，支持服务搜索、Profile 分组与路由。
- [mcp-proxy](https://github.com/tbxark/mcp-proxy) / [1MCP Agent](https://github.com/1mcp-app/agent)：把多个 MCP 服务聚合成单一 HTTP/统一入口的轻量代理网关。
- [dsh-armory（军械库）](https://github.com/2026heshao/dsh-armory)：面向 DeepSeek Harness 的 MCP、技能与专家市场一体化管理面板。
- [mcp-sync](https://github.com/ztripez/mcp-sync)：面向多客户端开发者的轻量 MCP 配置同步命令行工具。
- [Official MCP Servers](https://github.com/modelcontextprotocol/servers) / [awesome-mcp-servers](https://github.com/punkpeye/awesome-mcp-servers)：MCP 官方参考服务实现与社区 MCP 服务大全。

### 4. 开放标准与学术文献追踪（Standards & Surveys）
- [AGENTS.md 开放规范](https://github.com/agentsmd/agents.md) / [Agent Skills (`SKILL.md`) 开放规范](https://github.com/agentskills/agentskills)：由 Linux 基金会 Agentic AI Foundation (AAIF) 托管的跨智能体工作区规则与技能标准。
- [Agent-Memory-Paper-List](https://github.com/Shichun-Liu/Agent-Memory-Paper-List)：综述论文 *Memory in the Age of AI Agents: A Survey* 配套的智能体记忆领域论文持续更新清单。
