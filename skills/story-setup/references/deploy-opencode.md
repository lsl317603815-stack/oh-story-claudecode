# OpenCode 部署

`target_cli` 含 `opencode` 时，由 [SKILL.md](../SKILL.md)「按宿主部署」完整读取并依次执行本文件。`canonical_root`、`$PYBIN`、递归复制安全预检、共享 hook core、通用 Agent 名册、合并策略与部署标记都按 SKILL.md 的同名定义执行。

只适配 OpenCode 2.x：插件按 2.x 插件 API（default export `{ id, setup }`）编写。1.x 的插件 loader 读不了 `story-hooks.ts`，只记一行日志后照常运行，写正文守卫整场缺席；1.x 也不认 agents 的 `permissions:` 规则，通用 Agent 名册里的 4 张只读 agent 会拿到写文件与 shell 权限。

## 部署清单（机械可检查）

| Source path | Target path | Owner class | Merge mode | Validation check |
|-------------|-------------|-------------|------------|------------------|
| `skills/story-setup/references/opencode/AGENTS.md.tmpl` | `AGENTS.md` | user+managed | marker/section merge | contains story skill routing sections |
| `skills/story-setup/references/opencode/agents/` | `.opencode/agents/` | story-setup managed | replace | 通用 Agent 名册的 8 张都在；用户已配的 `model:` 经模型缓存保留 |
| `skills/story-setup/references/opencode/plugin.ts` | `.opencode/plugins/story-hooks.ts` | story-setup managed | replace | TypeScript plugin file exists |
| `skills/story-setup/references/opencode/story_hook_core.js` | `.opencode/plugins/lib/story_hook_core.js` | story-setup managed | replace | Node syntax valid；共享 hook core 与其他宿主副本字节一致；被 story-hooks.ts import |
| `skills/story-setup/references/opencode/commands/` | `.opencode/commands/` | story-setup managed | replace | command 数量与当前 OpenCode 模板清单一致 |
| `skills/story-setup/references/agent-references/` | `skills/story-setup/references/agent-references/` | story-setup managed | replace | every reference resolves |
| `skills/story-setup/references/opencode/pre-commit.sh` | `.git/hooks/pre-commit` | user+managed | append or create | file exists and is executable；含 marker 块则替换块内容，不含则检测 exit 0 位置智能插入 |

## OpenCode 部署算法

1. **版本门（fail-closed）**：运行 `opencode --version`，取第一个 `主.次.修` 版本号。
   - 主版本 ≥ 2 → 继续。
   - 主版本 < 2 → 停止 OpenCode 部署，告诉用户先升级到 2.x（先 `npm rm -g opencode-ai`，再 `npm i -g @opencode/cli` 或 `curl -fsSL https://opencode.ai/v2/install | bash`），装好后重跑 story-setup。
   - 命令不可用或解析不出版本 → 同样停止，请用户在自己的终端运行 `opencode --version`：用户在对话里确认显示 2.x 后才继续；是 1.x 按上一条处理。
   - 停止时不写任何 OpenCode 文件，OpenCode 记为本次未成功部署：其他宿主照常，部署标记按 SKILL.md「创建部署标记」处理（`target_cli` 不含 opencode；只有 opencode 一个目标时旧标记原样保留、`agents_version` 不变）。
2. **模型缓存**：扫描现有 `.opencode/agents/*.md`，记下每个 agent 的顶层 `model:`（agent 名 → 模型 ID），下称「模型缓存」。下一步的 replace 会抹掉这些值，缓存是它们唯一的留存；目录不存在或都没有 `model:` 时缓存为空，按全新部署处理。
3. **Agents**：把 `references/opencode/agents/` 复制到 `.opencode/agents/`。
4. **插件、共享 hook core 与 Commands**：`plugin.ts` 复制为 `.opencode/plugins/story-hooks.ts`，共享 hook core 复制到 `.opencode/plugins/lib/story_hook_core.js`，`commands/` 复制到 `.opencode/commands/`。插件由 OpenCode 自动发现 `.opencode/plugins/*.ts` 加载，注册不经过 `opencode.json`：项目根有 `opencode.json` / `opencode.jsonc` 时，其 `plugin`、`plugins` 数组里指向 `.opencode/plugins/story-hooks.ts` 的项要删掉（2.x 丢弃单文件路径并告警），数组删空就删掉该键，其余内容（`permission`、`model`、`provider` 等）原样保留。
5. **pre-commit**：把 `references/opencode/pre-commit.sh` 合并进 `.git/hooks/pre-commit`：文件里已有 story-hooks marker 块就替换块内容；没有就把块插进去（文件末尾有 `exit 0` 时插在它之前，否则追加到末尾）；文件不存在时整份复制过去。最后确认它有可执行位。
6. **Agent References**：把 `references/agent-references/` 复制到项目 `skills/story-setup/references/agent-references/`。
7. **AGENTS.md**：把 `references/opencode/AGENTS.md.tmpl` 先按 SKILL.md「模板占位符」替换，再按 SKILL.md「CLAUDE.md / AGENTS.md 合并策略」写入根 `AGENTS.md`。
8. **Agent 模型**：完整读取 [opencode/agent-models.md](opencode/agent-models.md)，按其中顺序检测模型、分级、逐级让用户选择并写入各 agent 的 `model:`。
9. **部署标记**：`references_dir` 写 `skills/story-setup/references/agent-references`（多端时与其他宿主逗号拼接）。

## 验证

- `.opencode/agents/` 下通用 Agent 名册的 8 个 agent 定义文件都在，frontmatter 包含 `mode: subagent` 和权限声明（2.x 原生 `permissions:` 规则列表，或由 2.x legacy 迁移读取的 `permission:` 映射）
- `.opencode/agents/` 下 agent 文件的 frontmatter 能被 YAML 解析，`model:`（如有配置）是合法的顶层标量（只 grep 到 `model:` 子串不算）
- `.opencode/plugins/story-hooks.ts` 存在
- `.opencode/plugins/lib/story_hook_core.js` 存在且 `node --check` 通过。它放在 `lib/` 子目录是为了避开 OpenCode 对 `.opencode/plugins/*.js` 的插件自动发现；`lib/` 里只有这一个文件，没有 `index.*` / `server.*` / `tui.*` / `rpc.*`
- `.opencode/commands/` 下的 command 名字集与当前 OpenCode 模板清单一致
- `skills/story-setup/references/agent-references/` 下 reference 文件完整且数量与源目录一致
- `opencode.json` / `opencode.jsonc`（如有）的 `plugin`、`plugins` 数组里指向 story-hooks.ts 的项数为 0
- `opencode` 可用时在项目根执行 `opencode api plugin.list -H "x-opencode-directory:<项目根绝对路径>"`，`id` 为 `oh-story.story-hooks` 的条目 `state.status` 为 `active`（首次请求可能返回空列表，隔几秒重试）
- `.git/hooks/pre-commit` 存在且有执行权限（Windows 上跳过执行权限检查）

## 安装报告必须提示

- 版本门拦下时：用白话说明 OpenCode 这次没装上及原因（如版本太旧），升级后重新部署时把它加回来。
- 执行了 Agent 模型配置时：按 [opencode/agent-models.md](opencode/agent-models.md)「报告输出」写模型配置摘要；自动检测失败时改写其中的手动配置指南。
