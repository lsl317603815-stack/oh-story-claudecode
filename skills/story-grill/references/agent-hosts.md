# agent-hosts.md：按当前宿主派发专业 agent

> 什么时候读：要派发任何专业子代理之前。只按你现在所在宿主的那一行做。

## 版本提示（不阻断派发）

Spawn 版本提示（不阻断 spawn）：先读取项目根 `.story-deployed` 的 `agents_version`。与本版 `agents_version: 52` 不一致时（标记缺失、字段缺失/非整数、小于或大于 52）**照常按文件存在性检查并 spawn**，同时报告 `Notice: agents bundle 版本不匹配（项目 {N}，本版 52）` 并提示重新运行 `/story-setup` 后新开会话；大于 52 时额外提示先更新 oh-story-claudecode，不要用本地旧版 setup 降级覆盖。只有 agent 文件缺失、或运行时不暴露 custom agent 时才降级 solo/direct，报告 `Fallback: ... -> solo`。

所在 skill 规定了「技术备注：」行的，Notice 和 Fallback 原文只写进那一行，另用一句白话告诉作者「助手是旧版（或比本工具包新），运行 `/story-setup` 后新开会话」；其余 skill 在回复末尾报告一次。定义不合格、调用失败同样算「运行时不暴露」，判定以下面「派发不了时」为准。

## 宿主对照

先识别当前运行时，只查它那一行；识别不出时才按表中顺序探测。磁盘上并存其他宿主的目录（包括 `.zcode/`），既不说明那个 agent 可用，也不是降级的理由。

| 宿主 | `{agent}` 的定义 | 怎么派发 |
|---|---|---|
| Claude Code | `.claude/agents/{agent}.md` | `subagent_type: "{agent}"` |
| Google Antigravity | `.agents/agents/agent-name/agent.md`（`agent-name` 为角色名） | `invoke_subagent` 加同名 `TypeName` |
| OpenCode | `.opencode/agents/{agent}.md` | 按当前版本实际暴露的工具传参：2.x 为 `subagent` 工具的 `agent` 参数，旧版为 `subagent_type` |
| TRAE Code | `.trae/agents/{agent}.md` | 由内置 `Agent` 智能体按名称选择同名 Subagent，把任务正文原样交给它；不得把 `subagent_type` 或 `model` 当成 TRAE 参数 |
| WorkBuddy（CodeBuddy Code）项目模式 | `.codebuddy/agents/{agent}.md` | 内置 `Agent`，传原始 `subagent_type: "{agent}"` |
| WorkBuddy plugin-only 模式 | 当前 Agent registry 真实返回的 `oh-story:{agent}` | 内置 `Agent`，传该精确命名空间值；registry 没返回就算不可用，不从 plugin manifest 或磁盘文件推测 |
| Codex | `.codex/agents/{agent}.toml` | 同名 `agent_type` |
| ZCode | 已启用的 oh-story 插件注册的同名角色（项目里没有 `.zcode/agents/` 是正常的） | `Agent` 工具，按当前 schema |
| OpenClaw / Reasonix / 通用 Agent | 不部署专业 agent | 直接按「派发不了时」处理 |

## 定义文件怎么算合格

定义存在但不合格，同样按不可用处理。

- **Claude Code agent（`.claude/agents/`）**：frontmatter 可解析，`name:` 与要派发的名字完全一致。
- **Antigravity agent（`.agents/agents/agent-name/agent.md`）**：frontmatter 可解析且含 `subagent: true`。
- **OpenCode agent（`.opencode/agents/`）**：文件名即 agent 名；frontmatter 可解析，含 `mode: subagent` 和权限字段（2.x 为复数 `permissions:` 规则列表，旧版为单数 `permission:` 映射，两种都认）。
- **TRAE Code agent（`.trae/agents/`）**：YAML frontmatter 含 `name`、`description`，`name` 与文件名完全一致；`tools` / `disallowedTools` 如存在必须是逗号分隔字符串，不能沿用 Claude/OpenCode 的 YAML 数组或不受支持的模型名。
- **WorkBuddy 项目 agent（`.codebuddy/agents/`）**：YAML frontmatter 含 `name`、`description`，`name` 与文件名完全一致；`tools` / `disallowedTools` 如存在必须为逗号分隔字符串。
- **Codex agent（`.codex/agents/`）**：`{agent}.toml` 可解析，含 `name`、`description`、`developer_instructions`，`name` 与目标 agent 完全一致。

## 派发不了时

以下任一成立，就由主会话自己完成同一件事（solo/direct），并报告 `Fallback: {原因} -> solo`（所在 skill 写明了自己的 Fallback 原文时用它的）：

- 当前运行时没有子代理能力，或已经在子代理内部（嵌套派发会被静默降级）；
- 找不到当前运行时的定义、定义不合格，或 registry 没有返回；
- 调用失败，或返回 unknown agent / `unknown agent_type`。

ZCode 下角色缺失时提示启用或更新 oh-story 插件后新开会话；其他宿主提示运行 `/story-setup`（WorkBuddy plugin 模式为 `/oh-story:story-setup`）。
