# 可选模型分工

`target_cli` 含 `claude-code` 或 `antigravity` 时，由 [SKILL.md](../SKILL.md)「按宿主部署」在各宿主 deploy 文件执行完之后读取本文件。含 `claude-code` 时 `.claude/agents/` 此刻已经部署好，本文件会覆盖或恢复其中的 `narrative-writer.md`。`$PYBIN` 按 SKILL.md 的同名定义。

模型分工按项目开关，默认关闭；全部关闭时写作流程与标准部署一致，项目里只多出 `.story/models/`（受管脚本和各角色都为关闭的 `config.json`）。受管配置与运行器统一落在宿主中立的 `.story/models/`。三个角色可以分别开关：

| 角色 | 作用 | 依赖 |
|---|---|---|
| `writer` | （仅 Claude Code）`narrative-writer` 改成转发器，正文写作交给 agy（Antigravity CLI）上的模型（默认 `gemini-4-argon-medium`）；Antigravity 宿主下正文由 Gemini 直接写，不走转发器 | 已登录的 `agy` |
| `deslop` | 接纳前去AI味审查（改工作副本）与 `/story-review` 的文字审查（只审不改）交给方舟上的模型（默认豆包 `doubao-seed-2-1-pro-260915`），与写手分开模型族；候选章可通过 `chapter_candidate.py run-deslop` 原生调用，Claude Code 另同步 `.claude/agents/deslop-reviewer.md` | 方舟 Agent Plan（或 Coding Plan）key 存在钥匙串 `ARK_AGENT_PLAN_API_KEY`（或 `ARK_API_KEY`）或同名环境变量 |
| `reader` | 逐章读者审读：单车道默认 Opus 5.5；多读者时作者选车道（opus、gpt、doubao、kimi、glm、deepseek），总控分配读者身份并汇总十分制平均分与综合意见；只作建议，不卡定稿 | `claude` 命令行；gpt 车道需要 `codex`，其余车道需要方舟 key |

## 部署清单（机械可检查）

| Source path | Target path | Owner class | Merge mode | Validation check |
|-------------|-------------|-------------|------------|------------------|
| `skills/story-setup/references/templates/models/`（除 `agents/` 与 `config.default.json`） | `.story/models/` | story-setup managed | replace managed files（`config.json`、`runs/` 不动） | 由 `scripts/deploy-model-routing.py` 写入（全部关闭时也写） |
| `skills/story-setup/references/templates/models/config.default.json` | `.story/models/config.json` | user state | create only if absent（此时若有 `.claude/models/config.json` 则继承它）；之后只改各角色 `enabled` | JSON 可解析，含 `writer` / `deslop` / `reader` |
| `skills/story-setup/references/templates/models/agents/narrative-writer-forwarder.md` | `.claude/agents/narrative-writer.md`（仅 `target_cli` 含 claude-code） | story-setup managed | 启用 `writer` 时覆盖标准版，关闭时写回标准版 | 转发器与 `.story/models/narrative-writer-prompt.md` 同时存在 |
| `skills/story-setup/references/templates/models/agents/deslop-reviewer.md` | `.claude/agents/deslop-reviewer.md`（仅 `target_cli` 含 claude-code） | story-setup managed by `oh-story-managed` marker | 启用 `deslop` 时写入，关闭时移除 | 文件含 `name: deslop-reviewer` |
| `skills/story-setup/scripts/deploy-model-routing.py` | 部署时执行，不复制到项目 | story-setup helper | execute | `check` 只读；`deploy` 幂等 |

## 模型分工部署算法

1. 运行 `"$PYBIN" "{story-setup skill目录}/scripts/deploy-model-routing.py" check`，只读检查各角色的依赖（只查钥匙串条目是否存在，不读取 key）。
2. 取默认勾选：读项目 `.story/models/config.json` 里各角色的 `enabled`；该文件不存在而 `.claude/models/config.json` 存在时读后者；两份都不存在时默认全不勾。用 AskUserQuestion 多选询问要开启哪些角色，每个选项写明作用与依赖，`check` 里依赖未就绪的角色标明“本机缺少依赖，开启后该角色会失败”。`target_cli` 只有 antigravity 时不勾 `writer`（它只对 Claude Code 生效）。用户一个都不选即全部关闭。
3. 运行 `"$PYBIN" "{story-setup skill目录}/scripts/deploy-model-routing.py" deploy --project "{项目}" --roles "{逗号分隔的角色，全部关闭时为空字符串}"`。它把受管脚本、精简去味规范与提示词写入 `.story/models/`；`config.json` 只在不存在时创建，之后只改 `enabled`，作者改过的模型与车道保留。`.claude/agents/` 存在时，按 `writer` 覆盖或恢复 `narrative-writer.md`（转发器所用写作规范由标准模板生成），按 `deslop` 部署或移除带 `oh-story-managed` 标记的 `.claude/agents/deslop-reviewer.md`。重复执行结果一致。

## 验证

- `.story/models/config.json` 各角色的 `enabled` 与用户勾选一致
- `target_cli` 含 `claude-code` 时：`writer` 开启则 `.claude/agents/narrative-writer.md` 是转发器且 `.story/models/narrative-writer-prompt.md` 存在；`deslop` 开启则 `.claude/agents/deslop-reviewer.md` 存在

## 安装报告必须提示

- 列出开启的角色、各自的模型与 `.story/models/config.json` 路径。
- 改模型或车道直接编辑该文件；开关角色重新运行 `/story-setup` 即可。
