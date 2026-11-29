# ZCode 部署

`target_cli` 含 `zcode` 时，由 [SKILL.md](../SKILL.md)「按宿主部署」完整读取并依次执行本文件。`canonical_root`、递归复制安全预检、canonical 中文主包 Skill 清单、共享 hook core、通用 Agent 名册、合并策略与部署标记都按 SKILL.md 的同名定义执行。

项目里部署 Skills、Commands、`AGENTS.md` 和 ZCode 支持事件内的 Hooks。专业角色由 oh-story 插件注册：仓库根 `.zcode-plugin/plugin.json` 的 `agents` 字段注册 `references/zcode/agents/` 下通用 Agent 名册的 8 个同名角色（工具白名单与禁用工具同 Claude 模板，模型继承当前会话，不带 Claude 的 inline hooks）。所以项目里不创建 `.zcode/agents/` 或 `.zcode/rules/`，也不改用户 home。

## 部署清单（机械可检查）

| Source path | Target path | Owner class | Merge mode | Validation check |
|-------------|-------------|-------------|------------|------------------|
| `skills/story-setup/references/zcode/AGENTS.md.tmpl` | `AGENTS.md` | user+managed | marker/section merge | contains ZCode `$story-*` routing and solo fallback |
| `canonical_root` 的 `skills/{browser-cdp,story*}/` | `.zcode/skills/{browser-cdp,story*}/` | story-setup managed for 21 known skill names | replace known skill dirs only | `SKILL.md` 名字集与 canonical 中文主包 Skill 清单一致并满足 ZCode frontmatter 限制 |
| `skills/story-setup/references/zcode/commands/` | `.zcode/commands/` | story-setup managed for 21 known command names | replace known command files only | commands have valid names/frontmatter and cover the canonical skill list |
| `skills/story-setup/references/zcode/hooks/story_zcode_hook.js` | `.zcode/hooks/story_zcode_hook.js` | story-setup managed | replace | Node syntax valid; hook contract tests pass |
| `skills/story-setup/references/zcode/hooks/story_hook_core.js` | `.zcode/hooks/story_hook_core.js` | story-setup managed | replace | Node syntax valid; hook contract tests pass |
| `skills/story-setup/references/zcode/config.json.patch` | merge into `.zcode/config.json` | user+managed | merge by event+matcher+process args | JSON valid；oh-story hooks 注册数符合「ZCode 部署算法」第 4 步的 hooks 互斥分支 |

## ZCode 部署算法

1. **Skills**：按「canonical 中文主包 Skill 清单」复制到 `.zcode/skills/{skill-name}/`；只替换这 21 个已知目录，用户其他 Skills 保留。
2. **Commands**：把 `references/zcode/commands/*.md` 复制到 `.zcode/commands/`；只替换与 canonical skill 同名的管理命令，用户其他 Commands 保留。主包某个 skill 缺预生成模板时按包不完整停止 ZCode 部署。
3. **Hook 脚本**：把 `references/zcode/hooks/story_zcode_hook.js` 和共享 hook core `references/zcode/hooks/story_hook_core.js` 复制到 `.zcode/hooks/`。
4. **Config 与 hooks 互斥**：读取 `references/zcode/config.json.patch` 和现有 `.zcode/config.json`（项目只有根 `zcode.json` 时也创建 `.zcode/config.json` 承载 oh-story 项目 Hooks，根文件保持原样）。用户的未知字段、MCP、plugins、skills/commands disable overrides 全部保留。SessionStart / PreToolUse / PostToolUse 这批 oh-story hooks 只能有一个注册源，两处都注册会让 PreToolUse 拦两次、PostToolUse 注入两次，所以按本项目是否经 oh-story 插件运行分两支：
   - **已装插件**（marketplace 安装，`.zcode-plugin/plugin.json` 已用 `references/zcode/hooks/hooks.json` 全局注册这批 hooks）：插件 manifest 是唯一注册源，`.zcode/config.json` 里这批 oh-story hooks 的注册数为 0。patch 的 `hooks` 块不合并，已有的这批注册移除，用户自己的 hooks 保留。
   - **未装插件**（直接克隆 / 手动导入 references）：合并 patch 的 `hooks` 块。`hooks.enabled: true`；用户已有更大的 `timeoutMs` 时保留，否则取模板值；`hooks.events` 的 SessionStart、PreToolUse、PostToolUse 按 `event + matcher + process command + args` 去重追加；不复制 ZCode 不支持的 PreCompact、PostCompact、SessionEnd、SubagentStop、Notification。
   - 拿不准属于哪一支时，以「ZCode 是否已通过本插件注册这套 hooks」为准。Skills、Commands、hook 文件、`AGENTS.md` 与 config 的非 hook 字段两支都照常部署。
5. **AGENTS.md**：把 `references/zcode/AGENTS.md.tmpl` 先按 SKILL.md「模板占位符」替换，再按 SKILL.md「CLAUDE.md / AGENTS.md 合并策略」写入根 `AGENTS.md`。
6. **部署标记**：`references_dir` 写 `.zcode/skills/story-setup/references/agent-references`（多端时与其他宿主逗号拼接）。

Plugin 安装不经过本算法：`.zcode-plugin/plugin.json` 直接暴露同一组 Skills/Commands/Hooks。Plugin Skills 优先级低于 workspace `.zcode/skills`，两者同时存在时项目快照优先；升级项目快照要重新运行 `$story-setup`。

## 验证

- 根 `AGENTS.md` 含 ZCode `$story-*` 路由、大纲守卫和 solo/direct fallback
- `.zcode/skills/` 与 `.zcode/commands/` 的名字集精确等于 canonical 21，frontmatter 和命名一致
- `.zcode/hooks/story_zcode_hook.js`、`.zcode/hooks/story_hook_core.js` 存在且 `node --check` 通过
- `.zcode/config.json` JSON 有效，且符合「ZCode 部署算法」第 4 步所属的那一支：已装插件时这批 oh-story hooks 注册数为 0；未装插件时 `hooks.enabled=true`、只注册 ZCode 支持的事件、所有 `process` args 指向项目 Hook
- `.zcode/skills/story-setup/references/agent-references/` 完整且所有 reference 路径可解析
- 用 fixture 调用 SessionStart、PreToolUse deny/allow、PostToolUse：无发现时 stdout 为空，有输出时符合 ZCode 严格 JSON

## 安装报告必须提示

- 如实说明角色注册情况：oh-story 插件已启用时，full/lean 按所需的同名插件角色派发（角色模型继承主会话，不移植 Claude 的单角色 inline hooks），缺角色或工具才降级 solo/direct；没启用插件或缺角色时，提示启用/更新插件后新开会话，重复部署 workspace 补不出这些角色。
- Hook 依赖 PATH 中的 `node`。
- 部署后新开 ZCode session 刷新 Skills/Commands/`AGENTS.md`。
