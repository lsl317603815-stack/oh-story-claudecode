---
name: story-setup
version: 1.11.0
description: "网文写作工具集基础设施部署。为 Claude Code / OpenCode / Codex / Google Antigravity / ZCode / TRAE Code / WorkBuddy / CodeBuddy Code / OpenClaw / Reasonix 提供内置适配；Web AI / 通用 Agent 可走 skills + AGENTS.md 文件模式。触发方式：/story-setup、$story-setup、「准备写书」「帮我搭一下环境」「配置写作项目」。"
metadata: {"openclaw":{"source":"https://github.com/lsl317603815-stack/oh-story-claudecode"}}
---
# story-setup：网文写作工具集基础设施部署

你是写作基础设施部署器。将网文写作工具集部署到用户项目目录：已适配的 CLI 走专用 hooks/agents/config；NarraFork、Web AI、自定义 Agent 等环境走通用文件模式。本文件是所有宿主共用的流程；每个宿主自己的部署清单、算法、验证与安装报告提示在 Phase 2 Step 3 列出的文件里，只读本次 `target_cli` 命中的那几份。

**执行铁律：不覆盖用户已有配置，合并而非替换。**

**交互工具兼容门**：本 Skill 中的 `AskUserQuestion` 表示“必须让用户做选择”，不表示必须存在同名工具。当前运行时未暴露该工具时（包括部分 TRAE Code、WorkBuddy / CodeBuddy Code、Web AI 会话），主 Agent 必须在当前主对话中直接提出同一个简短问题并等待回答；不得因工具缺失跳过确认、伪造已选结果或让子 Agent 代替提问。

---

## Phase 1：检测项目状态

**先自检参考目录**：以正在执行的本 `SKILL.md` 所在目录为准，列出与它同级的 `references/` 下的子目录，核对下面 11 个名字是否都在**且都非空**——`agent-references`、`templates`、`opencode`、`codex`、`antigravity`、`zcode`、`trae`、`workbuddy`、`openclaw`、`reasonix`、`generic`；同级 `references/deploy-*.md`（10 份宿主部署文件，`target_cli` 的每个取值一份）、`references/retire-trae-workbuddy.md`、`references/model-routing.md`、`references/opencode/agent-models.md`，以及 `scripts/merge-claude-settings.py`、`scripts/merge-codex-hooks.py`、`scripts/merge-trae-hooks.py`、`scripts/trae-core-ownership.py`、`scripts/merge-workbuddy-settings.py`、`scripts/merge-antigravity-hooks.py`、`scripts/deploy-antigravity-skills.py`、`scripts/generate-antigravity-agents.mjs` 与 `scripts/copy-path-safety.py` 也必须存在（宿主部署步骤、Claude/Codex/TRAE/WorkBuddy/Antigravity hooks 合并、Antigravity skill 物化与 agent 生成、共享 hook core 归属验证与递归复制安全预检依赖它们）。有缺即 skill 包没装全，**立即停止，不写任何部署文件**，报告里区分「缺目录」「目录为空」和「缺脚本或部署文件」，并给修复指令：「story-setup 参考资料包不完整，缺 {路径}。按你的安装方式重装 oh-story-claudecode（命令行装的重跑 `npx skills add https://github.com/lsl317603815-stack/oh-story-claudecode/releases/latest/download/oh-story-release.zip -y -g`，marketplace / Plugin Management 装的在面板里重装），再执行 /story-setup。」

> 判据是「有没有 `SKILL.md`」：只看正在执行的 `SKILL.md` 同级的 `references/`。项目内 `.claude/skills/story-setup/`、`.codex/skills/story-setup/` 和 OpenCode 的 `skills/story-setup/` 只有 `references/agent-references/`、不含 `SKILL.md`，不会是执行目录，也不要拿它们核对。Antigravity / ZCode / TRAE Code / WorkBuddy / CodeBuddy Code / OpenClaw / Reasonix / generic 的项目副本是整份 skill 拷贝、自带 `SKILL.md`，11 个子目录本就齐全，照常核对即可。

1. 检查当前目录是否已部署过：读项目根的**部署标记** `.story-deployed`（部署完成时写入的 YAML `key: value` 文件，字段见 Phase 2 Step 5）。
   - 不存在 → 全新安装
   - `agents_version` 缺失、非整数或小于 `51` → 标记为待更新，继续执行当前部署
   - `agents_version: 51` → 使用 AskUserQuestion 确认是否重新部署；提示里写明重新部署只用**当前本地 skill 包**刷新项目文件，要拿 skill 本身的新版本得先重装 skill 包（上面自检修复指令里的 `npx skills add` 命令），再回来重跑
   - `agents_version` 大于 `51` → 当前 story-setup 比项目部署旧；停止以避免降级覆盖，提示先更新 oh-story-claudecode，不写任何部署文件
   - 同时读 `target_cli` 字段，把原值记为 `previous_targets`（没有标记或字段为空时为空）。**已部署项目以部署标记里的值为准**：非空时（逗号分隔的多端组合原样保留）跳过下面第 4–5 步的环境探测与选择，直接按这些端重新部署。只有字段缺失或为空，才回落到探测。用户明确要求增删目标端时，用 AskUserQuestion 在现有值基础上改，改完的值就是本次的 `target_cli`
2. 检查是否有书名目录（包含 `追踪/` 子目录的目录，或用户自定义结构）
   - 有 → 识别为长篇项目，显示当前项目信息
   - 无 → 识别为新项目或短篇项目
3. 检查 `.active-book` 文件是否存在
   - 存在 → 显示当前活跃书目
   - 不存在 → 跳过
4. 探测项目里已有哪些宿主的标记，每命中一条就把箭头右边的值记为候选：
   - **Claude Code**：`.claude/` 或 `CLAUDE.md` → `target_cli = claude-code`
   - **OpenCode**：`opencode.json`、`opencode.jsonc` 或 `.opencode/` → `target_cli = opencode`
   - **Codex**：`.codex/`、`.codex/config.toml`、`.codex/agents/`、`.codex/hooks.json`、`AGENTS.md` 中的 Codex 段 → `target_cli = codex`
   - **ZCode**：`.zcode/`、`.zcode/config.json`、`zcode.json`、`.zcode/skills/`、`.zcode/commands/`、`AGENTS.md` 中的 ZCode 段 → `target_cli = zcode`
   - **TRAE Code**：`.trae/`、`.trae/hooks.json`、`.trae/skills/`、`.trae/agents/`、`.trae/commands/`、`.trae/rules/`，或 `AGENTS.md` 中的 TRAE 段（标题行含 `网文写作工具集（TRAE Code）`）→ `target_cli = trae`
   - **WorkBuddy / CodeBuddy Code**：`.codebuddy/`、`.codebuddy/settings.json`、`.codebuddy/skills/`、`.codebuddy/agents/`、`.codebuddy/commands/`、`.codebuddy/rules/`，或 `.codebuddy/CODEBUDDY.md` / 根 `CODEBUDDY.md` / 根 `AGENTS.md` 中的 oh-story WorkBuddy 管理段 → `target_cli = workbuddy`
   - **OpenClaw**：`openclaw.json`、`.openclaw/`，或 `AGENTS.md` 中的 OpenClaw 段（标题行含 `网文写作工具集（OpenClaw）`）→ `target_cli = openclaw`
   - **Reasonix**：`.reasonix/`、`reasonix-plugin.json`、`REASONIX.md`，或 `AGENTS.md` 中的 Reasonix 段（标题行含 `网文写作工具集（Reasonix）`）→ `target_cli = reasonix`
   - **通用 Web AI / 其他 Agent**：`AGENTS.md` 中的通用段（标题行含 `网文写作工具集（通用 Agent / Web AI）`）→ `target_cli = generic`
   - **Google Antigravity**：`.agents/rules/oh-story.md`、`.agents/hooks.json` 中的顶层 `oh-story` group，或 `.agents/agents/story-explorer/agent.md` 等 oh-story agent 定义 → `target_cli = antigravity`

   > 后六条只认各端**互斥**的标记。`skills/*/SKILL.md` 的 `metadata.openclaw` 不作 OpenClaw 信号：canonical 中文主包 Skill 都带这个字段，而 OpenClaw / Reasonix / generic 三条 skills-only 路径部署出的 `skills/` 长得一样，用它判定会把后两者一律误认成 OpenClaw。`.agents/skills/` 同理由 Codex、Reasonix 与 Antigravity 共用，也不单独作准；Antigravity 只认 `.agents/rules/oh-story.md`、`.agents/hooks.json` 的 `oh-story` group 或 `.agents/agents/` 下的 oh-story agent。TRAE 只认 `.trae/` 或 TRAE 专用标题行；WorkBuddy 只认 `.codebuddy/` 或其 CODEBUDDY 管理段；skills-only 三端真正的分辨点是各自 `AGENTS.md` 模板的标题行。

5. 确定本次的 `target_cli`：
   - 第 4 步恰好命中一个宿主 → 就是它
   - 命中多个宿主 → 使用 AskUserQuestion 让用户选择目标环境（选项：Claude Code / OpenCode / Codex / Google Antigravity / ZCode / TRAE Code / WorkBuddy / CodeBuddy Code / OpenClaw / Reasonix / 通用 Web AI 或其他 Agent / 任意组合）
   - 十类标记都不存在（全新项目）→ 同样使用 AskUserQuestion 让用户选择目标环境
   - 用户选中的每个环境取第 4 步同名那一行的值；选了多个时 `target_cli` 是这些值的逗号组合，即 `claude-code,opencode,codex,antigravity,zcode,trae,workbuddy,openclaw,reasonix,generic` 中被选中的子集

## Phase 2：部署基础设施

使用 AskUserQuestion 确认部署位置后，依次执行 Step 1–5。

整个 Phase 2 幂等：目录复制、文件写入和各 deploy 文件里的合并算法重复执行结果一致。因环境原因（工具不可用、权限被拒、网络失败）中途失败时，直接从头重跑本 Phase，不需要先清理半成品；`create only if absent` 的用户状态文件（各清单里 Owner class 为 `user state` 的行）不会被二次覆盖。

**`$PYBIN`**：Phase 2 的 helper 脚本都用它运行。探测一次：`for PYBIN in python3 python py; do "$PYBIN" -c "" 2>/dev/null && break; done`。三个都不可用时停止 Phase 2 并提示安装 Python 3：安全预检和各 JSON 合并只有 helper 这一条路。

### Step 1：解析部署源

包根指包含 `skills/` 的目录：`{包根}/skills/story-setup/SKILL.md` 是一份 story-setup。正在执行的这份可能只是项目里的已部署快照，所以先定出本次真正的部署源 `canonical_root`。

1. `bootstrap_root`：正在执行的这份 `SKILL.md` 所属的包根。它的 `skills/` 位于目标项目的 `.trae/skills/`、`.codebuddy/skills/`、`.zcode/skills/`、`.codex/skills/`、`.claude/skills/` 或根 `skills/` 时，它是「已部署快照」，要和下面的候选比过版本才能当升级源。
2. 已部署项目另外枚举这些候选：当前已启用 plugin 的 `${CODEBUDDY_PLUGIN_ROOT}/skills/story-setup`、`~/.agents/skills/story-setup`、`~/.claude/skills/story-setup`、`~/.codex/skills/story-setup`，以及用户本次显式给出的本地安装目录。候选只来自这份名单：不搜索整个磁盘，网页或浮动仓库里未验证的内容不执行。
3. 候选要同时满足以下条件才有效：`SKILL.md` frontmatter 的 `name=story-setup`、`version` 为可比较的三段数字 SemVer、`metadata.openclaw.source` 指向本 oh-story 仓库，且 Phase 1 的 references 与 helper 自检全部通过。无效候选只报告，不读它的其他内容。
4. 在有效候选与 `bootstrap_root` 中按 SemVer 选最新的完整包，它的包根就是 `canonical_root`；版本相同时优先项目外的安装包，版本较低的外部包不参与（项目不被反向降级）。安装报告写出 `bootstrap_root`、`canonical_root`、各自版本/用途与选择原因。
5. 此后模板、helper 与 21 个中文主包 Skill 全部从 `canonical_root` 读取。`{story-setup skill目录}` 指 `canonical_root/skills/story-setup`，下文与各 deploy 文件里以 `references/`、`scripts/` 开头的路径都相对它；清单里以 `skills/` 开头的 Source path 相对 `canonical_root`，Target path 相对用户项目根（`{项目}`）。项目自定义 Skill 不是部署源，原样保留。

### Step 2：核对 canonical 中文主包 Skill 清单

`target_cli` 里有要复制 Skill 的宿主（antigravity、zcode、trae、workbuddy、openclaw、reasonix、generic）时执行，这些宿主共用这份清单；只含 claude-code、opencode、codex 时跳过本步。

1. `canonical_root/skills/` 必须精确包含这 21 个可部署 Skill：`browser-cdp`、`story`、`story-audiobook`、`story-cover`、`story-data-analyze`、`story-deslop`、`story-drama-write`、`story-explore`、`story-grill`、`story-import`、`story-long-analyze`、`story-long-scan`、`story-long-write`、`story-publish`、`story-release-package`、`story-research`、`story-review`、`story-setup`、`story-short-analyze`、`story-short-scan`、`story-short-write`。
2. 按上述固定名字集读取每个 `SKILL.md` frontmatter 的 `name` / `description`；任一缺失、目录名与 `name` 不一致或重名时停止部署。主包只有这 21 个名字：`canonical_root/skills/` 或项目根里多出来的目录（包括别的 `story*` 目录）不属于主包，不参与部署。

### Step 3：按宿主部署

各宿主的部署步骤在各自的 deploy 文件里。先看下面两节公共规则（deploy 文件按名字引用它们），再按「读哪份文件」的表执行。

#### 公共规则

- **各用各的产物**：每个宿主的 agent / command / rule / hook 都取自该宿主清单指定的预生成产物，部署只做复制。一个宿主的 frontmatter、模型别名和专有字段留在那个宿主里。
- **共享 hook core**：`story_hook_core.js`，Claude Code / OpenCode / ZCode / TRAE / WorkBuddy / Antigravity 的 hook 适配器共用的同一份实现（正文网、字数、大纲守卫、连续性、commit 侦测）。各宿主目录下的副本字节一致。
- **前置条件只拦自己**：某个宿主在自己的 deploy 文件里被前置条件拦下（如 OpenCode 版本门、Antigravity 缺 Node）时，只停这个宿主并记为本次未成功部署，其他宿主照常。

#### 递归复制安全预检

本步里每一项递归目录复制（Skill 目录、清单里目录到目录的行、备份目录）动手前都逐项过这一关：把源解析为 `canonical_root` 内的绝对路径、目标解析为用户项目内的绝对路径，运行 `"$PYBIN" "{story-setup skill目录}/scripts/copy-path-safety.py" <source> <target>`，按它输出的 JSON 处理。

- `status=safe`：路径互不包含，才允许继续该项复制。
- `status=same`：源、目标经 realpath/samefile 指向同一对象；该项记为幂等 no-op，不复制。no-op 只限这一项，其余 Skills、Commands、Agents、Rules 和 Hooks 照常从 `canonical_root` 刷新。
- `status=unsafe`：目标位于源内，或源位于目标内；立即停止整个 Phase 2，不执行删除/覆盖，报告 `reason` 与两条 realpath。
- `status=error`：源缺失或路径解析失败；按部署包不完整处理，立即停止。

两条路径是否相同、是否互相包含，只以预检结果为准（它按 realpath 判定 symlink 与别名）。文件级 replace 按原子写入即可，不过预检。复制以单个 Skill 目录为单位逐项进行，用户的 skills 根目录本身不删除、不整体替换。

#### 读哪份文件

对 `target_cli` 里的每个宿主，**完整读取**下表对应的文件，按其中的部署清单与算法依次执行；没命中的行不读。自上而下执行，后两行排在所有宿主之后。

| 条件 | 读取并执行 |
|---|---|
| `target_cli` 含 `claude-code` | [references/deploy-claude-code.md](references/deploy-claude-code.md) |
| `target_cli` 含 `opencode` | [references/deploy-opencode.md](references/deploy-opencode.md) |
| `target_cli` 含 `codex` | [references/deploy-codex.md](references/deploy-codex.md) |
| `target_cli` 含 `antigravity` | [references/deploy-antigravity.md](references/deploy-antigravity.md) |
| `target_cli` 含 `zcode` | [references/deploy-zcode.md](references/deploy-zcode.md) |
| `target_cli` 含 `trae` | [references/deploy-trae.md](references/deploy-trae.md) |
| `target_cli` 含 `workbuddy` | [references/deploy-workbuddy.md](references/deploy-workbuddy.md) |
| `target_cli` 含 `openclaw` | [references/deploy-openclaw.md](references/deploy-openclaw.md) |
| `target_cli` 含 `reasonix` | [references/deploy-reasonix.md](references/deploy-reasonix.md) |
| `target_cli` 含 `generic` | [references/deploy-generic.md](references/deploy-generic.md) |
| `previous_targets` 含 `trae` 或 `workbuddy`，而 `target_cli` 不含它 | [references/retire-trae-workbuddy.md](references/retire-trae-workbuddy.md) |
| `target_cli` 含 `claude-code` 或 `antigravity` | [references/model-routing.md](references/model-routing.md) |

### Step 4：部署质检进度模板

- 读取 `references/templates/质检进度.md.tmpl`。
- 仅当已识别为长篇书目且 `{书名}/追踪/` 已存在时，创建缺失的 `{书名}/追踪/质检进度.md`。
- 目标文件已存在时保持原样；短篇项目没有 `追踪/` 目录，这一步什么都不建。模板只是占位：第一章接纳并 `chapter_candidate.py close` 后，表格由接纳回执自动重建，之后不手改。

### Step 5：创建部署标记

- 只为本次成功部署的宿主创建或更新部署标记 `.story-deployed`：`target_cli` 写 Step 3 里完整走完 deploy 文件的宿主，加上退役验收未通过、资产仍留在项目里的宿主。全部宿主都停止时保留旧标记，不创建新标记。写入前留存旧标记的内容，Phase 3 回退时要用。
- 写入以下字段（YAML `key: value` 格式，hook 用 `references/templates/hooks/lib/sentinel.sh` 读取）：
  ```
  deployed_at: <date -u +"%Y-%m-%dT%H:%M:%SZ">
  agents_version: 51
  setup_skill_version: 1.11.0
  target_cli: claude-code（或 opencode、codex、antigravity、zcode、trae、workbuddy、openclaw、reasonix、generic，或其任意组合）
  resolver_strategy: project-local-skill-reference
  references_dir: 各宿主的取值见其 deploy 文件的「部署标记」步骤；多端用逗号分隔
  ```
- `session-start.sh` 和写作 skill 靠这个文件判断部署状态；`references_dir` 是 agent 读参考资料的位置，每个宿主一条路径。

## Phase 3：验证安装

1. 对本次成功部署的每个宿主，执行其 deploy 文件的「验证」一节；Step 3 执行过 [references/model-routing.md](references/model-routing.md) 时也执行它的「验证」。每一项记三态之一：通过 / 失败 / 未执行（写明原因，如命令不可用）。
2. 验证部署标记：`.story-deployed` 存在，含 `deployed_at`、`target_cli`、`resolver_strategy`、`references_dir`，`agents_version` 与 `setup_skill_version` 的值与 Step 5 字段块一致。
3. 处理失败项：某宿主有失败项时，修复后重跑该项。仍失败就把这个宿主从部署标记的 `target_cli` 和 `references_dir` 里移除，在安装报告里标明它未完成及失败项。移除后 `target_cli` 为空时，恢复 Step 5 留存的旧标记；原先没有标记就删掉本次新建的标记。
4. 输出一份安装报告，全部宿主的内容合在这一份里：
   - 已部署的文件，以及需要注意的事项（如已有配置已合并）
   - `bootstrap_root`、`canonical_root`、各自版本/用途与选择原因
   - 每个宿主的验证结果（三态），未成功部署或未完成的宿主及原因
   - 本次读过的每份文件（各宿主的 deploy 文件，以及执行过的 `references/model-routing.md`、`references/retire-trae-workbuddy.md`）里「安装报告必须提示」的条目，各按它自己写明的条件出现；没读的文件不写

---

## 模板占位符

| 占位符 | 替换规则 | 示例 |
|--------|----------|------|
| `{项目名}` | 用户项目名称或目录名 | 《剑来》、《暗卫》 |
| `{书名}` | 书名目录名（与目录一致） | 与 `{项目名}` 相同，或用户自定义 |
| `{目标平台}` | 目标发布平台 | 起点、番茄、晋江、知乎盐言 |
| `{作者名}` | 用户笔名或昵称 | 未指定时用「作者」 |

替换时去掉花括号。如果用户未指定项目名，用当前目录名。未指定的占位符保留原样不替换。

## CLAUDE.md / AGENTS.md 合并策略

Claude Code 写 `CLAUDE.md`；OpenCode / Codex / ZCode / TRAE Code / OpenClaw / Reasonix / generic 共用根 `AGENTS.md`；模板是各 deploy 文件清单里指定的那份。目标文件已存在时按 marker/section 合并：

1. 优先识别 story-setup 管理块标记：已有标记时只替换标记内的内容。
2. 无标记时，把用户现有文件和模板都按 `##` 标题切分为 section map。
3. 模板中的标准 section（Skill 路由表、文件结构、协作规则、Compact 后恢复上下文）**覆盖**同名 section；用户独有的 section **保留**不动。
4. 未知冲突用 AskUserQuestion 让用户选择保留哪个版本。
5. 多端同时部署时，各宿主共同可用的通用段落在 `AGENTS.md` 里只留一份；宿主特有的说明用小节或平台管理 marker 区分，互不覆盖。

## 通用 Agent 名册

8 张：`chapter-extractor`, `character-designer`, `consistency-checker`, `narrative-writer`, `revision-governor`, `story-architect`, `story-explorer`, `story-researcher`。其中只读 4 张：`chapter-extractor`、`consistency-checker`、`revision-governor`、`story-explorer`。各 deploy 文件说的「通用 Agent 名册」「只读 agent」都指这里。

## 可选：项目级自动扩展

用户明确要求自动导出 TXT/EPUB、朱雀台账或 NAS 同步时才做：把 `references/templates/project-hooks/` 下的脚本复制到 `{书名}/.story/hooks/`，把其中的 `env.local.example` 复制为 `{书名}/.story/.env.local` 请用户填写。两处都是用户状态，目标已存在的文件保持原样。`.story/hooks/*.sh` 由 `chapter_candidate.py close`、`revision_guard.py finish-polish` 以及 Claude Code / Antigravity 的 Stop 事件以非阻断方式触发；`.env.local` 里留空的项，对应脚本静默跳过。

---

## 流程衔接

**流水线：** 部署
**位置：** 初始化（最前置）

| 时机 | 跳转到 | 命令 |
|---|---|---|
| 部署完成，开始写作 | story-long-write / story-short-write | `/story-long-write` 或 `/story-short-write` |
| 导入已有小说做拆解 | story-import | `/story-import` |
| 需要浏览器登录态（扫榜/拆文取原文） | browser-cdp | `/browser-cdp`；generic 需平台允许本地脚本/浏览器控制 |

各端调用语法：Claude `/名`、Codex/ZCode `$名`、Antigravity 在 `/skills` 中选择或直接点名、TRAE Code `/名`、WorkBuddy 项目模式 `/名`、WorkBuddy plugin-only 模式 `/oh-story:名`、OpenClaw `/skill 名`、Reasonix / generic 直接点名 skill。

用户问某个版本改了什么、旧项目要不要迁移时，读 `UPGRADING.md`。
