# Reasonix 部署

`target_cli` 含 `reasonix` 时，由 [SKILL.md](../SKILL.md)「按宿主部署」完整读取并依次执行本文件。`canonical_root`、递归复制安全预检、canonical 中文主包 Skill 清单、合并策略与部署标记都按 SKILL.md 的同名定义执行。

Reasonix skills-only：Reasonix（DeepSeek-Reasonix CLI）只部署 skills 与 `AGENTS.md`。它的 hook I/O 契约与子代理行为没有可校验的真实 CLI，所以没有 Reasonix hooks / custom agents。

## 部署清单（机械可检查）

| Source path | Target path | Owner class | Merge mode | Validation check |
|-------------|-------------|-------------|------------|------------------|
| `skills/story-setup/references/reasonix/AGENTS.md.tmpl` | `AGENTS.md` | user+managed | marker/section merge | contains Reasonix story skill routing sections and solo/direct fallback |
| `canonical_root` 的 `skills/{browser-cdp,story*}/` | 项目 `skills/{browser-cdp,story*}/` | story-setup managed for 21 known skill names | replace known skill dirs only | `SKILL.md` 名字集与 canonical 中文主包 Skill 清单一致 |
| 随 `story-setup` Skill 整份复制带入 | 项目 `skills/story-setup/references/agent-references/` | story-setup managed | replace via full skill copy | every reference resolves |

## Reasonix 部署算法

1. **Skills**：按「canonical 中文主包 Skill 清单」把固定 21 个 Skill 复制到项目 `skills/{skill-name}/`，逐项过递归复制安全预检；只替换这些 story-setup 管理的已知目录，用户其他目录保留。当前执行源就是项目内同一路径时预检返回 `same`，该项记 no-op。
2. **发现入口**：在项目根创建 `.agents/skills → ../skills` 相对 symlink（与 Codex 共用的 skill root），Reasonix 原生扫描 `.agents/skills` 时就能发现这些 skill。已是指向 `skills/` 的 symlink 则保留；被占用为普通目录时保持原样，并在安装报告提示。Windows 未启用 symlink 时跳过本步，改走根 `reasonix-plugin.json` 的 `reasonix plugin install`。
3. **AGENTS.md**：把 `references/reasonix/AGENTS.md.tmpl` 先按 SKILL.md「模板占位符」替换，再按 SKILL.md「CLAUDE.md / AGENTS.md 合并策略」写入项目 `AGENTS.md`。
4. **部署标记**：`references_dir` 写 `skills/story-setup/references/agent-references`（多端时与其他宿主逗号拼接）。

## 验证

- `AGENTS.md` 含 Reasonix story skill routing sections 与 solo/direct fallback 说明
- 项目 `skills/` 下固定 21 个目标 Skill 都在，每个 `SKILL.md` 可读
- 项目 `.agents/skills` 是指向 `skills/` 的 symlink（POSIX）；Windows 未建 symlink 时改为确认根 `reasonix-plugin.json` 可用于 `reasonix plugin install`
- `skills/story-setup/references/agent-references/` 下 reference 文件完整且数量与源目录一致

## 安装报告必须提示

- Reasonix 是 skills-only：没有部署 Reasonix hooks/custom agents，写正文前大纲守卫、commit 提醒、session/compact 自动注入只作为 skill 内软约束，涉及专业 Agent 的 Skill 走 solo/direct fallback。
- 可用 `reasonix doctor capabilities` 校验 skill 发现；部署后没显示新 skills 时，新开 Reasonix session 或走根 `reasonix-plugin.json` 原生 plugin 安装。
- `.agents/skills` 被普通目录占用、没建成 symlink 时说明这一点。
