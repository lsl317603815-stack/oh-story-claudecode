# Claude Code 部署

`target_cli` 含 `claude-code` 时，由 [SKILL.md](../SKILL.md)「按宿主部署」完整读取并依次执行本文件。`canonical_root`、`$PYBIN`、递归复制安全预检、共享 hook core、通用 Agent 名册、合并策略与部署标记都按 SKILL.md 的同名定义执行。

## 部署清单（机械可检查）

| Source path | Target path | Owner class | Merge mode | Validation check |
|-------------|-------------|-------------|------------|------------------|
| `skills/story-setup/references/templates/CLAUDE.md.tmpl` | `CLAUDE.md` | user+managed | marker/section merge | contains story skill routing sections |
| `skills/story-setup/references/templates/hooks/` | `.claude/hooks/` | story-setup managed | recursive replace | `session-*.sh`, `detect-story-gaps.sh`, `validate-story-commit.sh`, `guard-outline-before-prose.sh`, `check-prose-after-write.sh`, `story_hook_core.js`, `story_hook_cli.js`, `lib/common.sh`, `lib/sentinel.sh` exist；共享 hook core 与其他宿主副本字节一致 |
| `skills/story-setup/references/templates/rules/*.md` | `.claude/rules/*.md` | story-setup managed | replace | every rule contains `paths` frontmatter |
| `skills/story-setup/references/templates/agents/*.md` | `.claude/agents/*.md` | story-setup managed | replace | 通用 Agent 名册的 8 张都在 |
| `skills/story-setup/references/agent-references/` | `.claude/skills/story-setup/references/agent-references/` | story-setup managed | recursive replace | every `story-setup/references/agent-references/*.md` reference resolves |
| `skills/story-setup/references/templates/settings-hooks.json` | `.claude/settings.local.json` | user+managed | replace managed registrations by stable hook identity | hook JSON valid；当前模板命令各一份，用户 hook 保留 |
| `skills/story-setup/scripts/merge-claude-settings.py` | 部署时执行，不复制到项目 | story-setup helper | execute | 已知 story hook 注册换成当前模板，用户 hooks 与顶层字段保留，重复执行幂等 |

## Claude Code 部署算法

1. **CLAUDE.md**：读取 `references/templates/CLAUDE.md.tmpl`，按 SKILL.md「模板占位符」替换，写入项目根 `CLAUDE.md`；文件已存在时按 SKILL.md「CLAUDE.md / AGENTS.md 合并策略」合并。
2. **Hooks**：**递归复制完整目录树**，把 `references/templates/hooks/` 整棵复制到 `.claude/hooks/`，子目录 `lib/` 一并带上：`lib/common.sh` 提供 `project_root`、`discover_active_book`、`discover_all_books`，`lib/sentinel.sh` 提供 `.story-deployed` 字段读取。对 `.claude/hooks/*.sh` 设置执行权限（`chmod +x`）；`lib/*.sh` 由 hook `source`，不需要可执行位。
3. **Rules**：把 `references/templates/rules/` 下所有 `.md` 复制到 `.claude/rules/`。
4. **Agents**：把 `references/templates/agents/` 下所有 `.md` 复制到 `.claude/agents/`。这 8 张是 story-setup 管理文件，整份覆盖；目录里用户自己的 agent 保留。
5. **Agent References**：把 `references/agent-references/` 整个目录（含子目录）复制到 `.claude/skills/story-setup/references/agent-references/`。凡 agent 或 reference 里出现的 `story-setup/references/agent-references/<file>.md`，源包与目标包都存在 `<file>.md`。
6. **合并 Hooks 注册**：`.claude/settings.local.json` 存在则在其基础上合并，不存在则由 helper 新建。运行 `"$PYBIN" "{story-setup skill目录}/scripts/merge-claude-settings.py" --existing "{项目}/.claude/settings.local.json" --template "{story-setup skill目录}/references/templates/settings-hooks.json" --output "{项目}/.claude/settings.local.json"`。helper 先移除所有已知 story-setup hook 的注册，再追加当前模板，所以 matcher、timeout、if 随版本更新，混在同一 block 里的用户 hook 与未知顶层字段原样保留。写后解析 JSON，确认模板命令各一份、用户配置仍在；再跑一次 helper，前后文件字节相同。
7. **部署标记**：`references_dir` 写 `.claude/skills/story-setup/references/agent-references`（多端时与其他宿主逗号拼接）。同时创建空文件 `.claude/.agents-pending-restart`：`session-start.sh` 在下一个会话启动时据此确认 agents 已随新会话注册，并自动删除它。

## 验证

- `.claude/settings.local.json` 的 hooks 字段含当前模板的每条命令各一份
- `.claude/hooks/` 下的脚本都在且有执行权限；`.claude/hooks/lib/common.sh` 与 `.claude/hooks/lib/sentinel.sh` 存在
- `.claude/rules/` 下的规则文件都在且包含 `paths` frontmatter
- `.claude/agents/` 下通用 Agent 名册的 8 个 agent 定义文件都在
- `.claude/skills/story-setup/references/agent-references/` 与源目录文件一致；所有 `story-setup/references/agent-references/<file>.md` 都能解析到这份 deployed bundle

## 安装报告必须提示

- **⚠️ 重启提示（必须醒目输出）**：本次部署写入了 `.claude/agents/`，但这些 custom agent 只在「会话启动」时才会被 Claude Code 注册成 `subagent_type`。**请新开一个 Claude Code 会话再开始写作**，否则当前会话里 story-review / story-long-write 等想 spawn `story-architect`、`narrative-writer` 等时会拿到「subagent_type 不可用」并降级 solo（单视角，失去多 agent 协作）。判断是否生效：新会话里跑 `/story-review`，报告末行「技术备注」里若是 `Effective Mode: full/lean` 即注册成功；若是 `Fallback: ... -> solo` 说明还在旧会话或未注册。
- 重启后即可使用 `/story-long-write` 或 `/story-short-write`。
