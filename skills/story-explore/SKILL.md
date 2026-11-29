---
name: story-explore
version: 1.0.0
description: "只读查询单个小说作品的当前进度、角色状态、设定、伏笔、时间线、对标材料和写作上下文，并返回可追溯的作品产物引用。当用户问“写到哪了”“某人物现在什么状态”“某伏笔是否回收”“查设定/时间线/对标材料”或写作流程需要按需召回作品事实时使用。"
metadata: {"openclaw":{"source":"https://github.com/lsl317603815-stack/oh-story-claudecode"}}
---

# Story Explore

> Spawn 版本提示（不阻断 spawn）：先读取项目根 `.story-deployed` 的 `agents_version`。与本版 `agents_version: 51` 不一致时（标记缺失、字段缺失/非整数、小于或大于 51）**照常按文件存在性检查并 spawn**，同时报告 `Notice: agents bundle 版本不匹配（项目 {N}，本版 51）` 并提示重新运行 `/story-setup` 后新开会话；大于 51 时额外提示先更新 oh-story-claudecode，不要用本地旧版 setup 降级覆盖。只有 agent 文件缺失、或运行时不暴露 custom agent 时才降级 solo/direct，报告 `Fallback: ... -> solo`。不得因版本号不一致跳过实际可用性检查。

只读查询一本书已经写下来的事实：进度、角色状态、伏笔、设定、时间线、关系和对标材料。不创作，不改任何文件。

收到的是编排器生成的结构化输入（带 `snapshot_id` / `allowed_artifact_version_ids`）时，完整读取 [references/hosted-explore-contract.md](references/hosted-explore-contract.md) 并按它执行，不走下面的本地流程。

## 查询输入

- `项目目录`：书目录的绝对路径。项目根有 `.active-book` 时用它指向的目录；否则用含 `追踪/`、`正文/` 或 `正文.md` 的目录；找到多本就问作者是哪本。
- `查询类型`：按下表选。
- `查询参数`：作者问到的角色名、伏笔、设定关键词或章节范围。

| 作者在问 | 查询类型 |
|---|---|
| 写到哪了 | `progress` |
| 某角色现在什么状态 | `character_status` |
| 某角色在哪几章出场 | `character_appearances` |
| 某条伏笔的情况 | `foreshadow_status` |
| 还有哪些伏笔没收 | `foreshadow_list` |
| 某个设定怎么定的 | `setting_detail` |
| 某个设定在哪些章出现过 | `setting_appearances` |
| 第 X 到 Y 章发生了什么 | `timeline`（默认 `perspective: reader`；作者明确问幕后真相时用 `author`） |
| 两个角色现在什么关系 | `relationship` |
| 某条长期硬事实（血缘、身世等） | `canon_fact` |
| 某人、机构或物件的长期事实包 | `entity_dossier` |
| 准备写第 N 章，要上下文 | `context_load` |
| 准备写第 N 章，要对标文风和可参考片段 | `benchmark_style_load` |

一句话里有多类问题时分次查。问的是创作建议而不是已有内容时，由主会话直接回答，不走查询。

## 执行

1. 能派发 `story-explorer` 只读 Agent 时交给它，任务正文为 `项目目录：{dir}\n查询类型：{type}\n查询参数：{作者的问题}`。TRAE Code 先验证 `.trae/agents/story-explorer.md`，再用内置 `Agent` 智能体选择同名 subagent 并传入这段任务正文；Claude/OpenCode 使用等价 `subagent_type`，Codex 使用 `.codex/agents/story-explorer.toml` 对应的 `agent_type`。WorkBuddy（CodeBuddy Code）项目模式先验证 `.codebuddy/agents/story-explorer.md`，再用 `Agent(subagent_type: "story-explorer", ...)`；plugin-only 模式仅当当前 Agent registry 真实返回 `oh-story:story-explorer` 时使用该精确值，不由 plugin manifest 或磁盘文件推测已注册。
2. 派发不了（当前运行时没有子代理能力、找不到当前运行时的定义，或调用失败）时，主会话自己用读文件和检索工具查同样的内容，并在回复最后一行写 `Fallback: agent unavailable -> direct lookup`。从这些文件查：进度和当前状态看 `追踪/上下文.md`；角色看 `追踪/角色状态/` 和 `设定/角色/`；伏笔看 `追踪/伏笔.md`；时间线看 `追踪/时间线/`；关系看 `设定/关系.md`；其余设定看 `设定/`；没有追踪文件的短篇看 `设定.md`、`小节大纲.md` 和 `正文.md`。项目还没部署时提示先运行 `/story-setup`。
3. 把结论分三类写清：文件里明示的事实、根据多份文件推断的、当前没查到的。作品事实只来自读到的文件。

## 回复

用白话回答作者的问题。每条关键结论带出处（文件路径加小节名），推断的标「推断」，没读到的写「当前文件里未找到」。子代理返回的 JSON 由主会话转成白话；Notice、Fallback 这类机器行只放在最后一行「技术备注：」。
