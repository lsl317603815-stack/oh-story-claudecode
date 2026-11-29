# WorkBuddy / CodeBuddy Code 部署

`target_cli` 含 `workbuddy` 时，由 [SKILL.md](../SKILL.md)「按宿主部署」完整读取并依次执行本文件。`canonical_root`、`$PYBIN`、递归复制安全预检、canonical 中文主包 Skill 清单、共享 hook core、通用 Agent 名册与部署标记都按 SKILL.md 的同名定义执行。

WorkBuddy Desktop 内嵌 CodeBuddy Code CLI，原生发现 `.codebuddy/skills/`、`.codebuddy/commands/`、`.codebuddy/agents/`、`.codebuddy/rules/` 与 `.codebuddy/settings.json`，所以这里部署原生资产，与 generic 的 skills-only 模式是两条路。

## 模式与 plugin 判定

- **项目模式**：story-setup 部署之后的状态。组件来自 `.codebuddy/`，命令是裸 `/story`、`/story-long-write` 等，Agent 用裸名 `Agent(subagent_type: "<name>")`。项目定义的优先级高于 plugin/user 定义，所以部署完成后一律用裸名。
- **plugin-only 模式**：没跑过 story-setup，组件只由已启用的 oh-story CodeBuddy plugin 暴露。Skill 是 `/oh-story:story`、`/oh-story:story-long-write` 等命名空间化名字，Agent 的 UI 名是 `oh-story:<name>`；只有当前 registry 确实返回这个名字时才用它，调用失败立即按 Skill 合同降级。
- **plugin 已启用**：本次会话有运行时证据表明 oh-story plugin 在用，三者任一：当前执行的 Skill 路径位于 CodeBuddy plugin 安装根；运行时 registry 明确返回 `oh-story`；`codebuddy plugin list` 明确显示该插件 enabled。仓库里有 `.codebuddy-plugin/plugin.json`、磁盘上有未启用副本、插件曾经装过、用户口头说「装过」，都是磁盘或历史事实，不是运行时证据。

仓库根 `.codebuddy-plugin/plugin.json` 是唯一规范 manifest，路径都以 `./` 开头，只暴露 Skills、Agents、Hooks（Hooks 用 `references/workbuddy/hooks/hooks.json`）。它不暴露 Commands：同名 Commands 会与 `/oh-story:story-*` Skill 争组件名。Plugin 安装不经过本文件的项目复制算法。

## 部署清单（机械可检查）

| Source path | Target path | Owner class | Merge mode | Validation check |
|-------------|-------------|-------------|------------|------------------|
| `skills/story-setup/references/workbuddy/CODEBUDDY.md.tmpl` | 既有 `CODEBUDDY.md` / `.codebuddy/CODEBUDDY.md`，或无两者时的 `AGENTS.md` / `.codebuddy/CODEBUDDY.md` | user+managed | 按「WorkBuddy memory 合并策略」只合并 marker block | 既有 `AGENTS.md` 仍进入上下文；条件导入占位已解析；管理块唯一 |
| `canonical_root` 的 `skills/{browser-cdp,story*}/` | `.codebuddy/skills/{skill-name}/` | story-setup managed for the fixed 21 source names | replace managed dirs only | `SKILL.md` 名字集与 canonical 中文主包 Skill 清单一致；源目标同一则 no-op |
| `skills/story-setup/references/workbuddy/commands/` | `.codebuddy/commands/{skill-name}.md` | story-setup managed by `oh-story-managed` marker | replace 21 managed files only | commands 与 canonical skill 一一对应，frontmatter 仅用 CodeBuddy 支持字段 |
| `skills/story-setup/references/workbuddy/agents/` | `.codebuddy/agents/` | story-setup managed by marker | replace 通用 Agent 名册的 8 张 | 名字集精确等于通用 Agent 名册；WorkBuddy frontmatter 合法，项目 Agent 名不带 plugin namespace |
| `canonical_root` 的 `skills/story-data-analyze/agents/workbuddy/` | `.codebuddy/agents/` | story-setup managed by marker | replace WorkBuddy 数据物理名册的 2 张 | 名字集精确等于 WorkBuddy 数据物理名册；4 张逻辑角色卡留在数据分析 Skill 内 |
| `skills/story-setup/references/workbuddy/rules/` | `.codebuddy/rules/` | story-setup managed by marker | replace managed files only | `alwaysApply` 可解析；用户 rules 保留 |
| `skills/story-setup/references/workbuddy/hooks/{story_workbuddy_hook.js,story_hook_core.js}` | `.codebuddy/hooks/` 同名文件 | story-setup managed | replace managed files only（仅 plugin 未启用时） | Node syntax valid；共享 hook core 与其他宿主副本字节一致 |
| `skills/story-setup/references/workbuddy/hooks/project-hooks.json` 或 `disabled-hooks.json` | merge into `.codebuddy/settings.json` | user+managed | 按「Hook 注册源」选模板，由 helper 合并 | plugin 未启用时 4 个注册各一次；plugin 已启用时为零；用户设置与 hooks 保留 |
| `skills/story-setup/scripts/merge-workbuddy-settings.py` | 部署时执行，不复制到项目 | story-setup helper | execute | 按稳定 runner 身份去旧，合并/移除幂等 |

## WorkBuddy Agent 名册

WorkBuddy 数据物理名册精确为 2 张：`story-data-fetcher`, `story-data-readonly-runner`。WorkBuddy 物理名册精确等于 SKILL.md「通用 Agent 名册」的 8 张与这 2 张的并集，共 10 张。

**pooled runner** 指 `story-data-readonly-runner`：一张物理 Agent，按 prompt 指定的逻辑角色卡轮流承载数据分析的四个只读逻辑角色（`story-data-metrics-analyst`、`story-data-method-validator`、`story-data-text-improvement-planner`、`story-data-supervisor`）。四张逻辑角色卡随数据分析 Skill 自身部署，由它的运行时映射定位，不注册成物理 Agent、不进 `.codebuddy/agents/`。调用时按该映射选 pooled runner，prompt 里传 `logical_role`、角色卡绝对路径、项目根、输入隔离合同和任务正文。

CodeBuddy 的 `agentic` registry 查询会把**内置 + 项目** Subagent 总数硬截为 20，所以项目物理卡总数要不超过 19。这 10 张低于上限；名册只有这 10 张，项目扩展卡不进名册。

## 归属

已存在的同名资产，有归属证据才替换；没有证据的是用户文件，保留并报告冲突。

- Skill 目录：`SKILL.md` 的 `metadata.openclaw.source` 指向本仓库，或含精确标记 `<!-- oh-story-managed: skill/{name} -->`。
- Command / Agent / Rule 文件：含对应的 `oh-story-managed` 标记（Agent 是 `<!-- oh-story-managed: agent/<name> -->`）。
- memory 文件：`BEGIN/END oh-story-managed: workbuddy` 之间的块。
- Hook 脚本：带适配器头注释的 `story_workbuddy_hook.js`，带通用 `oh-story-managed: shared-hook-core` 标记的 `story_hook_core.js`。
- `.codebuddy/settings.json`：只有命令里含 `story_workbuddy_hook.js` 的注册属于 oh-story；文件整体属于用户，只经 `merge-workbuddy-settings.py` 合并。

## Hook 注册源

同一事件的 oh-story Hook 只有一个注册源：plugin 已启用时是 plugin 自带的 hooks（自动加载），未启用时是项目 `.codebuddy/settings.json`。模板随之二选一：plugin 已启用时选 `references/workbuddy/hooks/disabled-hooks.json`，未启用时选 `references/workbuddy/hooks/project-hooks.json`，两套注册互斥。plugin 已启用时即使本次也部署了项目 Skills/Commands/Agents/Rules，注册源仍是 plugin，项目里原有的 oh-story 注册由 `disabled-hooks.json` 清掉。

## WorkBuddy memory 合并策略

CodeBuddy 把根 `CODEBUDDY.md` 与 `.codebuddy/CODEBUDDY.md` 作为项目 memory，只在没有 CODEBUDDY memory 时才回退读取 `AGENTS.md`。新建一份很短的 CODEBUDDY 文件会遮住已有的 `AGENTS.md` 约定，所以写哪个文件按现状决定：

1. 同时检查根 `CODEBUDDY.md`、`.codebuddy/CODEBUDDY.md` 和根 `AGENTS.md`。若两份 CODEBUDDY 都存在，停止 memory 写入并报告冲突，请用户选择唯一规范位置；两份都原样保留，加载优先级由用户定。其他 WorkBuddy 资产可继续验证，但安装报告标为 memory 未闭环。
2. 只有一份 CODEBUDDY 已存在时，在原位 marker-merge WorkBuddy 管理块；若同时存在 `AGENTS.md`，把模板占位 `{{OH_STORY_AGENTS_IMPORT}}` 按目标位置替换为根文件的 `@AGENTS.md` 或 `.codebuddy` 文件的 `@../AGENTS.md`，确保原通用约定仍进入上下文。无 AGENTS 时替换为空行。
3. 两份 CODEBUDDY 都不存在但 `AGENTS.md` 已存在时，直接把 WorkBuddy 管理块合并进现有 `AGENTS.md`，并把导入占位替换为空；不新建 CODEBUDDY 文件，继续使用 CodeBuddy 的 AGENTS fallback。
4. 三者都不存在时，创建 `.codebuddy/CODEBUDDY.md`，导入占位替换为空。所有分支都只替换 `BEGIN/END oh-story-managed: workbuddy` 内的文本，用户独有内容保留。
5. 写后验证：管理块恰好一份；`{{OH_STORY_AGENTS_IMPORT}}` 不得残留；有既存 AGENTS 且最终使用 CODEBUDDY 时有正确的相对导入；再次合并字节幂等。

## WorkBuddy 部署算法

1. **核对名册**：按「canonical 中文主包 Skill 清单」确认固定 21 个 Skill；`references/workbuddy/agents/` 的名字集精确等于通用 Agent 名册，`canonical_root` 的 `skills/story-data-analyze/agents/workbuddy/` 的物理名字集精确等于 WorkBuddy 数据物理名册，全部物理名无重复，四张只读逻辑角色卡完整留在数据分析 Skill 的 WorkBuddy role-card references 里；`references/workbuddy/commands/` 对 21 个 canonical 名字各有一个 `{name}.md`。每个 Agent Markdown 有合法 YAML frontmatter，`name` 与文件名一致，`description` 非空，`tools` / `disallowedTools` 是逗号字符串且只用当前 CodeBuddy 工具名，不含 `hooks`、`mcpServers`、`permissionMode`。任一项不成立时按部署包不完整停止 WorkBuddy 分支。
2. **Skills**：把 21 个 canonical Skill 复制到 `.codebuddy/skills/{skill-name}/`，逐项过递归复制安全预检；源目标相同时记 no-op。用户其他 Skills 保留。
3. **Commands**：对 21 个 canonical Skill 逐一复制 `references/workbuddy/commands/{name}.md` 到 `.codebuddy/commands/{name}.md`。这里是项目裸命令 `/story-*`；plugin manifest 不加载这批 Commands。项目里额外的 Skill 没有对应 command。
4. **Agents**：把 WorkBuddy 物理名册的 10 张部署到 `.codebuddy/agents/<name>.md`，文件名即裸 agent 名。
5. **Rules**：把 `references/workbuddy/rules/*.md` 合并到 `.codebuddy/rules/`，只替换带同一管理标记的文件。
6. **memory**：按「WorkBuddy memory 合并策略」处理当前唯一生效的 memory 文件。
7. **Hooks**：
   1. 按「模式与 plugin 判定」判定 plugin 是否已启用，按「Hook 注册源」选模板。
   2. 运行 `"$PYBIN" "{story-setup skill目录}/scripts/merge-workbuddy-settings.py" --existing "{项目}/.codebuddy/settings.json" --template <所选模板> --output "{项目}/.codebuddy/settings.json"`。helper 先从所有事件/matcher 中移除 oh-story 管理注册，再按所选模板追加；用户 hook、权限、模型、MCP 和未知顶层字段全部保留。
   3. plugin 未启用时，把 `story_workbuddy_hook.js` 与共享 hook core `story_hook_core.js` 写入 `.codebuddy/hooks/`，四个当前注册各恰好一次。plugin 已启用时，`.codebuddy/settings.json` 里 oh-story runner 的注册数为 0。合格状态是同一事件的 oh-story 输出恰好一份。
   4. 再跑一次 helper，前后文件字节相同。运行 Node 语法检查、共享 hook core 字节一致性、中文正文写前/写后门与合并幂等 fixture。
   5. Hook 输出只用 CodeBuddy 支持的字段：JSON 输出分支都有顶层 `continue: true`；PreToolUse 拒绝用 `hookSpecificOutput.permissionDecision=deny`；commit 提醒用顶层 `systemMessage`；健康 no-op 的 stdout 为空。matcher 只声明 runner 已有目标解析 fixture 覆盖的工具。
8. **名字集收敛**：Skill / Command 以 canonical 21 为唯一名册，Agent 以 WorkBuddy 物理名册的 10 张为唯一名册。有归属证据、但已不在对应名册里的 Skill / Command / Agent / Rule 是 stale managed assets：先备份到 `.codebuddy/.oh-story-backups/<UTC时间戳>/`，再删除这些项；删后目录确实为空才移除空目录。没有归属证据的同名项始终保留。
9. **部署标记**：`references_dir` 写 `.codebuddy/skills/story-setup/references/agent-references`（多端时与其他宿主逗号拼接）。
10. **运行时激活**：完整执行 `references/workbuddy/runtime-activation.md`，新开 WorkBuddy / CodeBuddy 会话刷新发现结果。

## 验证

- `.codebuddy/skills/` 与 `.codebuddy/commands/` 的受管名字集都精确等于 canonical 21；每个 command 有合法 frontmatter 与管理标记
- `.codebuddy/agents/` 的受管名字集精确等于 WorkBuddy 物理名册的 10 张，项目物理卡总数不超过 19，名称唯一，frontmatter 只用 CodeBuddy 支持字段
- pooled runner 的四个逻辑角色映射齐全、唯一，且都指向数据分析 Skill 内真实存在的角色卡
- 新会话里用 `/agents` 或当前 registry 确认 10 张物理卡全部可见，再分别实调一个通用 Agent、`story-data-fetcher` 和 pooled runner 的一个逻辑角色；三者都成功后才允许报告多 Agent 模式生效。设置页显示「全部开启」不是 Task registry 证据。子 Agent 不递归 spawn
- `.codebuddy/rules/` 和唯一生效的 memory 文件里管理块各恰好一份；项目原有 `AGENTS.md` 内容仍被直接读取或通过 `@AGENTS.md` / `@../AGENTS.md` 导入；模板条件占位残留数为 0；根与 `.codebuddy/` 两份 CODEBUDDY 同时存在时报告冲突，由用户定优先级
- `.codebuddy/settings.json` 保留用户字段，注册数符合「Hook 注册源」：plugin 未启用时当前 4 个 oh-story Hook 注册各恰好一次，事件只有 `SessionStart` / `PreToolUse` / `PostToolUse`；plugin 已启用时项目注册为零。helper 跑两次字节幂等
- 用 fixture 调用 SessionStart（含低于、等于、高于当前 agents_version 三种）、PreToolUse deny/allow/commit、PostToolUse：healthy no-op 的 stdout 为空，所有输出都有 `continue: true`，拒绝与提醒字段符合 CodeBuddy schema，路径逃逸绕不过项目根
- plugin manifest 没有与 Skills 同名的 `commands` 字段，所有自定义路径以 `./` 开头；本机能找到 WorkBuddy 内嵌或独立的 `codebuddy` 时，在 manifest 所在的包根运行真实的 `codebuddy plugin validate .`，命令不可用时这一项记为未执行
- 用户其他 `.codebuddy` 资产仍在

## 安装报告必须提示

- 分开列出：项目模式命令 `/story-*`；plugin-only Skill `/oh-story:story-*`；Hook 当前唯一注册源；Agent registry 结果；PowerShell 硬门边界。裸命令属于项目模式，`/oh-story:` 前缀属于 plugin-only 模式，两套名字各写各的。
- PowerShell 硬门边界：只有专项 fixture 已覆盖的静态写入命令属于硬门；动态表达式、splatting、.NET API 或未识别的外部写盘程序依赖 Skill 自检与写后兜底。
- memory 冲突（两份 CODEBUDDY 并存）时标为 memory 未闭环。
- 新开 WorkBuddy / CodeBuddy 会话。没有进 `/skills`、`/agents`、`/hooks` 实际确认过的，只报告「静态与合成运行时通过，当前会话尚未激活验证」。
