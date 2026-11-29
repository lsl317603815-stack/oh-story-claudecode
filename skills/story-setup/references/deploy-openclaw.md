# OpenClaw 部署

`target_cli` 含 `openclaw` 时，由 [SKILL.md](../SKILL.md)「按宿主部署」完整读取并依次执行本文件。`canonical_root`、递归复制安全预检、canonical 中文主包 Skill 清单、合并策略与部署标记都按 SKILL.md 的同名定义执行。

OpenClaw skills-only：只部署 skills 与 `AGENTS.md`，没有 OpenClaw agents / hooks / plugin。需要 agent 协作的 skill 在 OpenClaw 里按各自的 fallback 规则降级 solo/direct。

## 部署清单（机械可检查）

| Source path | Target path | Owner class | Merge mode | Validation check |
|-------------|-------------|-------------|------------|------------------|
| `skills/story-setup/references/openclaw/AGENTS.md.tmpl` | `AGENTS.md` | user+managed | marker/section merge | contains OpenClaw story skill routing sections |
| `canonical_root` 的 `skills/{browser-cdp,story*}/` | 项目 `skills/{browser-cdp,story*}/` | story-setup managed for 21 known skill names | replace known skill dirs only | `SKILL.md` 名字集与 canonical 中文主包 Skill 清单一致，且满足 OpenClaw frontmatter 约束 |
| 随 `story-setup` Skill 整份复制带入 | 项目 `skills/story-setup/references/agent-references/` | story-setup managed | replace via full skill copy | every reference resolves |

## OpenClaw 部署算法

1. **Skills**：按「canonical 中文主包 Skill 清单」把固定 21 个 Skill 目录写入项目 `skills/{skill-name}/`，逐项过递归复制安全预检；只替换这 21 个 story-setup 管理目录，用户在 `skills/` 下的其他目录保留，也不算进中文主包。
2. **frontmatter 约束**：每个 `SKILL.md` 的 `name` / `description` 是单行键值，`metadata` 是单行 JSON 对象且含 `metadata.openclaw`。
3. **AGENTS.md**：把 `references/openclaw/AGENTS.md.tmpl` 先按 SKILL.md「模板占位符」替换，再按 SKILL.md「CLAUDE.md / AGENTS.md 合并策略」写入项目 `AGENTS.md`。
4. **部署标记**：`references_dir` 写 `skills/story-setup/references/agent-references`（多端时与其他宿主逗号拼接）。

## 验证

- `AGENTS.md` 含 OpenClaw story skill routing sections
- 项目 `skills/` 下固定 21 个目标 Skill 都在，每个 `SKILL.md` 含单行 `name`、单行 `description`、单行 JSON `metadata.openclaw`
- `skills/story-setup/references/agent-references/` 下 reference 文件完整且数量与源目录一致

## 安装报告必须提示

- OpenClaw 是 skills-only：没有部署 OpenClaw agents/hooks，运行时硬拦截不可用，写正文前大纲守卫、commit 提醒、session/compact 自动注入只作为 skill 内软约束。
- OpenClaw 在 session 启动时 snapshot eligible skills；部署后命令或 skills 没出现时，新开 OpenClaw session 或等待 skills watcher 刷新。
