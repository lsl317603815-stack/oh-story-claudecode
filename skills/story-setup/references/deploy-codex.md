# Codex 部署

`target_cli` 含 `codex` 时，由 [SKILL.md](../SKILL.md)「按宿主部署」完整读取并依次执行本文件。`canonical_root`、`$PYBIN`、递归复制安全预检、通用 Agent 名册、合并策略与部署标记都按 SKILL.md 的同名定义执行。

## 部署清单（机械可检查）

| Source path | Target path | Owner class | Merge mode | Validation check |
|-------------|-------------|-------------|------------|------------------|
| `skills/story-setup/references/codex/AGENTS.md.tmpl` | `AGENTS.md` | user+managed | marker/section merge | contains Codex story skill routing sections |
| `skills/story-setup/references/codex/agents/` | `.codex/agents/` | story-setup managed | replace | 8 TOML agent files parse and contain `name`/`description`/`developer_instructions` |
| `skills/story-setup/references/codex/hooks/hooks.json` | `.codex/hooks.json` | user+managed | replace managed registrations by stable hook identity | hook JSON valid；直调 `story_codex_hook.py` 的注册数为 0，当前模板 6 个注册各恰好一次 |
| `skills/story-setup/references/codex/hooks/{story_codex_hook.py,run-story-hook.sh,run-story-hook.cmd}` | `.codex/hooks/` 同名文件 | story-setup managed | replace | Python/shell/cmd launcher 文件齐全 |
| `skills/story-setup/scripts/merge-codex-hooks.py` | 部署时执行，不复制到项目 | story-setup helper | execute | 已知管理注册换成当前模板，用户 hooks 与未知顶层字段保留，结果幂等 |
| `skills/story-setup/references/agent-references/` | `.codex/skills/story-setup/references/agent-references/` | story-setup managed | replace | every reference resolves |

## Codex 部署算法

1. **Agents**：把 `references/codex/agents/` 下所有 `.toml` 复制到 `.codex/agents/`（包里的 TOML 是已生成好的产物，部署只做复制）。每个 TOML 都能解析，且含 Codex 必需字段 `name`、`description`、`developer_instructions`；通用 Agent 名册里的 4 张只读 agent 带 `sandbox_mode = "read-only"`。
2. **Agent References**：把 `references/agent-references/` 复制到 `.codex/skills/story-setup/references/agent-references/`，这是 Codex agent 在项目内读参考资料的路径。
3. **Hook 脚本**：把 `references/codex/hooks/` 下的 `story_codex_hook.py`、`run-story-hook.sh`、`run-story-hook.cmd` 复制到 `.codex/hooks/`。`hooks.json` 只负责定位项目根与传递 event，解释器探测由 launcher 处理；Windows 走 `commandWindows`，launcher 从当前目录向上定位项目 `.codex/hooks/`，与 POSIX 路径的嵌套目录行为一致。
4. **合并 `.codex/hooks.json`**：以 `references/codex/hooks/hooks.json` 为唯一当前模板，项目 `.codex/hooks.json` 不存在时视为空对象，运行 `"$PYBIN" "{story-setup skill目录}/scripts/merge-codex-hooks.py" --existing "{项目}/.codex/hooks.json" --template "{story-setup skill目录}/references/codex/hooks/hooks.json" --output "{项目}/.codex/hooks.json"`。helper 按管理身份识别三类注册（直调 `story_codex_hook.py`、`run-story-hook.sh`、`run-story-hook.cmd`），先全部移除，再追加当前模板；用户的非 story-setup hooks、matcher 块与未知顶层字段原样保留。注册的增删只经这个 helper。
5. **写后校验**：解析 JSON，直调 `story_codex_hook.py` 的命令数为 0，当前模板 6 个注册各存在且仅存在一次，用户 hook 与未知顶层字段仍在；再跑一次 helper，前后文件字节相同。
6. **AGENTS.md**：把 `references/codex/AGENTS.md.tmpl` 先按 SKILL.md「模板占位符」替换，再按 SKILL.md「CLAUDE.md / AGENTS.md 合并策略」写入根 `AGENTS.md`。
7. **部署标记**：`references_dir` 写 `.codex/skills/story-setup/references/agent-references`（多端时与其他宿主逗号拼接）。

## 验证

- `AGENTS.md` 含 Codex story skill routing sections
- `.codex/agents/` 下通用 Agent 名册的 8 个 `.toml` agent 定义文件都在并可解析
- `.codex/hooks.json` 存在且 JSON 有效：Unix `command` 都通过 `run-story-hook.sh` 启动，Windows `commandWindows` 都通过 `run-story-hook.cmd` 启动，直调 `story_codex_hook.py` 的注册数为 0
- `.codex/hooks/story_codex_hook.py`、`run-story-hook.sh`、`run-story-hook.cmd` 存在，Python 语法有效，POSIX/Windows launcher 能从嵌套 cwd 定位项目根
- `.codex/skills/story-setup/references/agent-references/` 下 reference 文件完整且数量与源目录一致

## 安装报告必须提示

- Codex 需要 trust 项目 `.codex/` 配置层，非 managed command hooks 还要在 `/hooks` 里 review/trust 后才会运行。
- 部署后新开 Codex 会话，custom agents 才生效；运行时仍返回 `unknown agent_type` 时，各 skill 按自己的 fallback 规则降级 solo/direct 并报告。
