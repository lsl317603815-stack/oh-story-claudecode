# TRAE Code 部署

`target_cli` 含 `trae` 时，由 [SKILL.md](../SKILL.md)「按宿主部署」完整读取并依次执行本文件。`canonical_root`、`$PYBIN`、递归复制安全预检、canonical 中文主包 Skill 清单、共享 hook core、通用 Agent 名册、合并策略与部署标记都按 SKILL.md 的同名定义执行。

TRAE 部署原生 Skills / Subagents / Commands / Rules / Hooks，与 generic 的 skills-only 模式是两条路。

## 部署清单（机械可检查）

| Source path | Target path | Owner class | Merge mode | Validation check |
|-------------|-------------|-------------|------------|------------------|
| `skills/story-setup/references/trae/AGENTS.md.tmpl` | `AGENTS.md` | user+managed | marker/section merge | contains TRAE Code story routing and fallback contract |
| `canonical_root` 的 `skills/{browser-cdp,story*}/` | `.trae/skills/{skill-name}/` | story-setup managed for the fixed 21 source names | backup + replace managed dirs only | 目标 `SKILL.md` 数量/名字与 canonical 中文主包 Skill 清单一致；源目标同一则 no-op |
| `skills/story-setup/references/trae/commands/` | `.trae/commands/{skill-name}.md` | story-setup managed by `oh-story-managed` marker | backup + replace 21 managed files only | 每个 canonical skill 恰有一个同名 command，frontmatter 含 `name` / `description` |
| `skills/story-setup/references/trae/agents/` | `.trae/agents/` | story-setup managed by `oh-story-managed` marker | backup + replace 通用 Agent 名册的 8 张 | 名字集精确等于通用 Agent 名册；TRAE frontmatter 可解析 |
| `canonical_root` 的 `skills/story-data-analyze/agents/trae/` | `.trae/agents/` | story-setup managed by `oh-story-managed` marker | backup + replace TRAE 数据名册的 5 张 | 名字集精确等于 TRAE 数据名册；与通用角色无重名 |
| `skills/story-setup/references/trae/rules/` | `.trae/rules/` | story-setup managed by `oh-story-managed` marker | backup + replace managed files only | rules frontmatter 含 `alwaysApply` / `globs` |
| `skills/story-setup/references/trae/hooks/{story_trae_hook.js,story_hook_core.js}` | `.trae/hooks/` 同名文件 | runner by adapter header; core by fixed name + packaged hash | backup + replace managed files only | Node syntax valid；共享 hook core 与其他宿主副本字节一致 |
| `skills/story-setup/references/trae/hooks/hooks.json` | `.trae/hooks.json` | user+managed | replace managed registrations by stable hook command identity | `version: 1`；仅含 TRAE 支持事件；用户 hook/顶层字段保留 |
| `skills/story-setup/scripts/merge-trae-hooks.py` | 部署时执行，不复制到项目 | story-setup helper | execute | 管理注册换成当前模板、用户配置保留，重复执行字节幂等 |
| `skills/story-setup/scripts/trae-core-ownership.py` + `references/trae/legacy-managed-sha256.json` | 部署时执行，不复制到项目 | story-setup ownership helper/registry | classify before replace | marker / legacy SHA 判 managed；unknown/error 保留并报告 |

## TRAE Agent 名册

TRAE 数据名册精确为 5 张：`story-data-fetcher`, `story-data-method-validator`, `story-data-metrics-analyst`, `story-data-supervisor`, `story-data-text-improvement-planner`。TRAE 物理名册精确等于 SKILL.md「通用 Agent 名册」的 8 张与这 5 张的并集，共 13 张。

## TRAE 归属与备份门

改动任何已存在的 `.trae/` 文件前，先把本次会改动的原文件按相对路径备份到 `.trae/.oh-story-backups/<UTC时间戳>/`；目录备份本身也过递归复制安全预检。

已存在的同名资产，有下表的归属证据才备份后替换；没有证据的是用户文件，保留并报告冲突，该资产本次不写。项目有部署标记不算证据，每个资产单独认。新建的产物都写入对应管理标记，下次升级才能认出它。

| 资产 | 归属证据 |
|------|----------|
| Skill 目录 | `SKILL.md` 的 `metadata.openclaw.source` 指向本仓库，或含精确标记 `<!-- oh-story-managed: skill/{skill-name} -->` |
| Command / Agent / Rule 文件 | 含 `<!-- oh-story-managed: command/... -->`、`<!-- oh-story-managed: agent/<agent-name> -->`、`<!-- oh-story-managed: rule/... -->` 标记 |
| 根 `AGENTS.md` | `<!-- BEGIN oh-story-managed: trae -->` 与 `<!-- END oh-story-managed: trae -->` 之间的块；块外是用户内容 |
| `.trae/hooks/story_trae_hook.js` | 头注释明确为 oh-story TRAE adapter |
| `.trae/hooks/story_hook_core.js` | 三者任一：含通用标记 `oh-story-managed: shared-hook-core`；`"$PYBIN" "{story-setup skill目录}/scripts/trae-core-ownership.py" --candidate <文件> --registry "{story-setup skill目录}/references/trae/legacy-managed-sha256.json"` 判为 managed（退出 3 是 unmanaged，退出 2 是 registry error，两者都保留原文件并报告）；与同项目已验证的其他宿主共享 hook core 字节一致 |
| `.trae/hooks.json` | 只有 command 含 `.trae/hooks/story_trae_hook.js` 的注册属于 oh-story；文件整体属于用户，只经 helper 合并 |

## TRAE Code 部署算法

1. **核对名册**：按「canonical 中文主包 Skill 清单」确认固定 21 个 Skill；`references/trae/agents/` 的名字集精确等于通用 Agent 名册，`canonical_root` 的 `skills/story-data-analyze/agents/trae/` 的名字集精确等于 TRAE 数据名册，两组无重名；`references/trae/commands/` 对 21 个 canonical 名字各有一个 `{name}.md`。任一目录缺失、为空、名字集不等、重名、模板缺失或 frontmatter 不可解析时，按部署包不完整停止 TRAE 分支，一个文件都不写。
2. **备份**：按「TRAE 归属与备份门」为本次将改动的已存管理资产建立带 UTC 时间戳的备份。
3. **Skills**：把 21 个 canonical Skill 复制到 `.trae/skills/{skill-name}/`，逐项过递归复制安全预检（`copy-path-safety.py`）：`status=same` 的 Skill 记为 no-op，只验证；目标缺失则创建；目标已存在时按归属门处理。
4. **Commands**：对 21 个 canonical 名字逐一部署 `references/trae/commands/{name}.md` 到 `.trae/commands/{name}.md`。项目里额外的 Skill 没有对应 command。
5. **Agents**：把通用 Agent 名册的 8 张（`references/trae/agents/`）与 TRAE 数据名册的 5 张部署到 `.trae/agents/`，共 13 张；用户其他 agents 保留。TRAE frontmatter 只用原生字段：`name`、`description`、逗号字符串形式的 `tools` / `disallowedTools`，以及可选的 TRAE 内置 `model`（Claude 模型别名不属于 TRAE 内置模型）。
6. **Rules 与 AGENTS.md**：把 `references/trae/rules/*.md` 写入 `.trae/rules/`；TRAE rule frontmatter 用 `alwaysApply: false` 和 `globs`（Claude 的 `paths` frontmatter 不适用）。把 `references/trae/AGENTS.md.tmpl` 先按 SKILL.md「模板占位符」替换，再按 SKILL.md「CLAUDE.md / AGENTS.md 合并策略」写入根 `AGENTS.md`，只替换 TRAE 管理块，用户其他段落保留。
7. **Hook 脚本**：把 `references/trae/hooks/story_trae_hook.js` 与共享 hook core `story_hook_core.js` 写入 `.trae/hooks/`，替换后执行 `node --check`，并确认共享 hook core 与其他宿主副本字节一致。
8. **合并 `.trae/hooks.json`**：
   1. 以 `references/trae/hooks/hooks.json` 为唯一当前模板，项目 `.trae/hooks.json` 不存在时视为空对象。TRAE 合法 schema 是顶层 `{ "version": 1, "hooks": {...} }`，事件值为 matcher group 数组，group 内是 `matcher` + `hooks`，每个 hook 只用 `{ "type": "command", "command": "<单一 shell command 字符串>", "timeout": <秒> }`。
   2. 运行 `"$PYBIN" "{story-setup skill目录}/scripts/merge-trae-hooks.py" --existing "{项目}/.trae/hooks.json" --template "{story-setup skill目录}/references/trae/hooks/hooks.json" --output "{项目}/.trae/hooks.json"`。helper 先从所有 event/matcher 块移除 oh-story 管理注册，再追加当前模板；同一 matcher 块里的用户 hook、其他事件、未知顶层字段全部保留。
   3. 写后校验：`version == 1`；事件名都来自 TRAE 支持集 `SessionStart`、`UserPromptSubmit`、`PreToolUse`、`PostToolUse`、`Stop`、`Notification`；hook 的字段只有 `type`、`command`、`timeout`；正文工具 matcher 覆盖 TRAE 原生 `RunCommand|Write|Edit`，commit advisory 覆盖 `RunCommand`。
   4. 模板里每个 oh-story command 身份在结果中恰好一份，用户 hook 与顶层字段仍在；再跑一次 helper，输出与上次字节一致。
9. **名字集收敛**：Skill / Command 以 canonical 21 为唯一名册，Agent 以 TRAE 物理名册的 13 张为唯一名册。有归属证据、但已不在对应名册里的 Skill / Command / Agent / Rule 是 stale managed assets：先备份，再删除这些项；删后目录确实为空才移除空目录。没有归属证据的同名项始终保留。
10. **部署标记**：`references_dir` 写 `.trae/skills/story-setup/references/agent-references`（多端时与其他宿主逗号拼接）。

**TRAE 与 Claude Hook 去重**：TRAE 会兼容读取项目 `.claude/settings*.json`。Claude settings 里的 oh-story 命令是跨平台可执行的直接 `bash ...` 形式，所有 Claude shell 入口在 `source lib/common.sh` 后由共用库检测 `TRAE_PROJECT_DIR` 并成功、静默退出：在 Claude 中照常执行，在 TRAE 进程中由 `.trae/hooks.json` 独占执行。合格状态是同一事件的 oh-story 输出恰好一份。

## 验证

- 根 `AGENTS.md` 只有一个完整的 `oh-story-managed: trae` 管理块，用户其他段落仍在
- `.trae/skills/` 与 `.trae/commands/` 的受管名字集都精确等于 canonical 21；每个 skill 有 `SKILL.md`，每个 command 有 `name` / `description` 与 `oh-story-managed` 标记
- `.trae/agents/` 的受管名字集精确等于 TRAE 物理名册的 13 张，frontmatter 可解析、`name` 唯一、只有 TRAE 原生字段，管理标记齐全
- `.trae/rules/` 的管理文件包含 `alwaysApply` / `globs`，没有 Claude `paths` frontmatter
- `.trae/hooks/story_trae_hook.js`、`story_hook_core.js` 存在且 `node --check` 通过；`.trae/hooks.json` 是 `version: 1`，只用 TRAE 支持事件和 `{type,command,timeout}` hook schema，matcher 覆盖 `RunCommand|Write|Edit`
- 用 fixture 调用 SessionStart、PreToolUse deny/allow、PostToolUse：无发现时 stdout 为空，有输出时符合 TRAE `hookSpecificOutput`；复跑 `merge-trae-hooks.py`，用户 hook/未知字段保留且字节幂等
- `.claude/settings*.json`（如有）的 oh-story 命令都是直接 `bash ...`，所有 Claude 入口都 source 含 `TRAE_PROJECT_DIR` 静默退出逻辑的 `lib/common.sh`；同一个 PreToolUse fixture 下，Claude 导入的 Hook 在 TRAE 进程里无输出，TRAE 原生 Hook 恰好执行一次
- 用户其他 `.trae` 资产仍在

## 安装报告必须提示

- 列出 `.trae/.oh-story-backups/` 本次备份位置、所有冲突与 no-op，以及 21 Skill / 21 Command / 13 Agent 的验证结果。
- 请用户在 TRAE Settings 的 Hooks 页面 review/enable 本项目 Hooks，确认项目 `AGENTS.md` / Rules 导入已启用，然后新开 TRAE 会话刷新原生 Skills / Commands / Rules / Subagents / Hooks。逐项激活与验证步骤在 `references/trae/runtime-activation.md`：部署后完整执行它，其中任一项没有实际验证过，报告就写「静态兼容，运行时未验证」。
- 只有 TRAE 内置 Agent 智能体能调用子 Agent。Subagents Beta 不可用或当前会话不支持原生 Agent 时，各 skill 按自己的契约降级 `solo/direct`，报告 `Fallback: TRAE subagent unavailable -> solo/direct`；full/lean 多 Agent 只在实际调用成功后才报告生效。
- PowerShell 边界：Windows 的原生 `RunCommand` 由 PowerShell 提供，PreToolUse 硬拦的是已测试的静态 `Set-Content`、`Add-Content`、`Out-File`、`Copy-Item`、`Move-Item`、`New-Item` 写盘形式；动态表达式、splatting、`.NET` API 和未识别外部程序由 Skill 自检与写后门兜底。
