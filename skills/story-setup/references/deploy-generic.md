# 通用 Web AI / 其他 Agent 部署

`target_cli` 含 `generic` 时，由 [SKILL.md](../SKILL.md)「按宿主部署」完整读取并依次执行本文件。`canonical_root`、递归复制安全预检、canonical 中文主包 Skill 清单、合并策略与部署标记都按 SKILL.md 的同名定义执行。

通用路径面向 NarraFork、Web AI、自定义 Agent 等能读取项目文件的环境：只部署通用 `AGENTS.md` 与项目本地 `skills/`，没有平台原生 hooks / agents。

## 部署清单（机械可检查）

| Source path | Target path | Owner class | Merge mode | Validation check |
|-------------|-------------|-------------|------------|------------------|
| `skills/story-setup/references/generic/AGENTS.md.tmpl` | `AGENTS.md` | user+managed | marker/section merge | contains generic story skill routing sections |
| `canonical_root` 的 `skills/{browser-cdp,story*}/` | 项目 `skills/{browser-cdp,story*}/` | story-setup managed for 21 known skill names | replace known skill dirs only | `SKILL.md` 名字集与 canonical 中文主包 Skill 清单一致 |
| 随 `story-setup` Skill 整份复制带入 | 项目 `skills/story-setup/references/agent-references/` | story-setup managed | replace via full skill copy | every reference resolves |

## 通用 Web AI / 其他 Agent 部署算法

1. **Skills**：按「canonical 中文主包 Skill 清单」把固定 21 个 Skill 复制到项目 `skills/{skill-name}/`，逐项过递归复制安全预检；只替换这些 story-setup 管理的已知目录，用户其他目录保留。当前执行源就是项目内同一路径时预检返回 `same`，该项记 no-op。
2. **AGENTS.md**：把 `references/generic/AGENTS.md.tmpl` 先按 SKILL.md「模板占位符」替换，再按 SKILL.md「CLAUDE.md / AGENTS.md 合并策略」写入项目 `AGENTS.md`。
3. **部署标记**：`references_dir` 写 `skills/story-setup/references/agent-references`（多端时与其他宿主逗号拼接）。

## 验证

- `AGENTS.md` 含通用 story skill routing sections
- 项目 `skills/` 下固定 21 个目标 Skill 都在，每个 `SKILL.md` 可读
- `skills/story-setup/references/agent-references/` 下 reference 文件完整且数量与源目录一致

## 安装报告必须提示

- generic 没有平台专属 hooks/custom agents：大纲守卫、commit 提醒、session/compact 注入等硬拦截与多 agent 协作，都按 skill 内软约束或 solo/direct fallback 执行。
