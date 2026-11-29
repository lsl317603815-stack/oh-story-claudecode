# Changelog

All notable changes to this project will be documented in this file.

## v0.18.0（Dev 候选 · 2026-11-30）

同步原仓库 zenstory-ai/oh-story-claudecode v0.12.0–v0.13.0 与其后的 #576，以本线为底、只收修复。部署契约不变（`agents_version` 52、`setup_skill_version` 1.12.0），升级 skill 包即可，不用重跑 `/story-setup`。

### 新增

- **工作台**：刷新后回到当前文稿和上次读到的位置（手机返回目录前也会记下）；按章号跳到下一份正文或细纲，读到末章后不缓存目录，期间新写的章节不刷新也能看到；目录与正文之间的分隔线可以拖动，比例会记住。（上游 #576）
- **story-review**：新增女频长篇 rubric `rubrics/female.md`（CP 张力与去油、男主不夺女主决定权、女主主体性与反雌竞、甜虐底线、中后期托底、关键物件断章）。晋江长篇在通用 rubric 上叠加它，`设定/题材定位.md` 标明女频的番茄/七猫长篇在平台 rubric 上叠加它。（上游 #570）

### 修复

- **长篇扫榜**：七猫热度值后面跟着图标字体字符时也能识别，出版与非网文书籍自动剔除并注明剔除数量；晋江只从 `novelid` 链接取榜单行，顶部筛选栏文字不再混入；刺猬猫遇到未知 `--type` 报错，空榜或失败的榜单会计数报告，不再静默跳过。（上游 #568、#572、#574）
- **短篇扫榜**：点众缺作者时用「佚名」占位，聚合不再把题材错认成作者，简介去掉多余空白，新增 `--help` 并拒绝未知 `--channel`；黑岩改用简体接口语言并统一标签格式。（上游 #572、#574）

### 没有收的上游改动

- 长短篇写作改为 4 份 `flow-*.md` 流程手册，22 + 14 份五段式题材包替换现有题材卡，7 个 agent 模板重写，以及它们依赖的 Node.js 运行时（`storyctl.js`、`build_writer_prompt.js`、`tracking_commit.js` 等）。
- `check-ai-patterns.js` 新增的 6 条规则（感叹号密度、戏剧套词、无功能摆设、言情套词、短篇塑料反应、碎段）。在本线 152 章已接纳正文上试跑：全部只出 advisory、不会拦下任何一章，其中 37 处命中集中在感叹号密度（24）、戏剧套词（8）和无功能摆设（5）；本线检测器结构已分叉，暂不移植。
- `normalize-punctuation.js` 的数字区间修复：本线 `--pause-mode normalize` 已把引号内外的 `10--20` 改成「到」。Hook 把 `设定/全书梗概.md` 列入非角色卡白名单：本线不生成这个文件。`sync-opencode.py` 改写 OpenCode agent 里的 `Agent(subagent_type: …)` 说明：只影响每个 agent 的一行描述，等下次部署契约升级时一起做。区间细纲 `细纲_第A-B章` 与 `check-outline-copy.js --json`：本线流程不产出区间细纲。

## v0.17.0（Dev 候选 · 2026-11-30）

skill 文档按宿主和阶段拆分，并修掉一批互相矛盾或过期的指令。一次运行只读用得到的部分：只装一个宿主时 story-setup 的读入量降到原来的 22%–34%，story-long-write 主文件从 83KB 降到 25KB，常驻上下文的 skill 描述从 3822 字降到 2407 字。部署契约 `agents_version` 51 → 52、`setup_skill_version` 1.11.0 → 1.12.0，升级后在写作项目根重跑 `/story-setup` 并新开会话；书稿、设定和追踪不用迁移。使用项目内 `skills/` 副本的宿主（ZCode、TRAE、WorkBuddy 项目模式、OpenClaw、Reasonix、generic）必须重新部署才能拿到这些修改。

### 结构调整

- **story-setup 按宿主拆分**：主文件 736 → 197 行，新增 `references/deploy-<宿主>.md` 十份（路径与原仓库 zenstory-ai 对齐，`antigravity/deploy.md` 挪为 `deploy-antigravity.md`），每份都是「部署清单、部署算法、验证、安装报告必须提示」四节。OpenCode 模型配置、TRAE / WorkBuddy 减端、可选模型分工各自独立成文件。
- **宿主派发说明共享**：十一个会派发子代理的 skill 不再各抄一份宿主对照和版本提示，统一指向各自 `references/agent-hosts.md`（由 `shared-assets.json` 同步）。SKILL.md 里的宿主文字占比从 9.0% 降到 2.2%。
- **story-long-write**：单章流程与质量检查下沉到 `references/workflow-chapter.md`，项目目录、产物映射与缺失文件处理下沉到 `references/project-files.md`，主文件 590 → 196 行。接纳流水线只写一遍（循环 `chapter_candidate.py next`），已由门禁覆盖的手工步骤删除，场景表增加「停靠点」一列。
- **story-short-write / story-review / story-deslop**：文末追加的门禁和协议并回各自阶段；短篇去味统一走候选稿并写全命令；审查的追踪维护排到输出报告之前。
- **skill 描述**：十八个 skill 的 description 改成「一个分支一个触发词」，全部使用「触发方式」格式，收窄了过宽的触发词（「数据分析」、`browser automation`）。

### 修复

- **story-import**：删掉自带的那份拆文管道概要（已与拆文 skill 相反，例如「>500 章按 50–200 章一块读」），只保留调用契约并补上 Phase 2 出口条件；超过 200 章的作品也跑完整条拆解管道，不再「首期只深拆前 50 章」。
- **story-deslop**：不再要求给对话加「嗯、哦」等口语填充；`init` 按三轴取值传参；候选稿改完后先 `diff`、过保真与残留味两道审计、`check` 通过再 `apply`；整句删除只在改写范围允许时做；对白漂移门进入检测与收尾的命令块。
- **story-review**：文字审查不再按「同一身体部位超 5 次」报问题，有功能的破折号和省略号不报；题材契约发现用可选字段 `finding_type` 并统一 S1–S4；严重度以脚本实际输出为准；子代理 prompt 自包含。
- **story-short-write**：精修清单、去味清单和格式规范里与正文规则相反的标点、对白标签、身体细节、比喻上限条目已对齐。
- **story-explore / story-research / story-release-package**：本地 CLI 流程成为主路径（无子代理时主会话直接查并标注 Fallback；发布材料以章节提交记录为定稿依据），托管运行时契约移到 `references/hosted-*-contract.md`。此前这三个 skill 在本地会直接返回 `REVIEW_REQUIRED`。
- **story-setup**：Claude Code 的步骤有了与其他宿主同构的条件；部署标记只为本次成功部署的宿主写入，验证仍失败的宿主会从标记里移除；Phase 3 只出一份安装报告；Claude Code 的 `agent-references/` 改为整目录递归复制。
- **story-long-analyze / story-long-scan**：description 不再声称灵感库走同一条拆解管道；起点分析维度去掉榜单上看不到的追读率。
- **browser-cdp**：`setup-cdp-chrome.js` 支持 `--help`；未知的 `--` 参数现在报错退出，不再继续进入启动流程。

### 维护

- 检查脚本随文档拆分改读对应文件，断言没有删除或放宽；`check-story-setup-deployment.sh`、`check-codex-adapter.sh`、`check-zcode-adapter.sh`、`check-trae-runtime-routing.sh`、`check-current-skill-contracts.py` 会同时读 SKILL.md 与它指向的 `agent-hosts.md`。
- `check-release-contract-bumps.py` 把 `deploy-*.md` 等部署文档计入 `setup_skill_version` 轴。
- `check-claude-adapter.sh` 的真实 CLI 检查只比对本市场的插件：新版 Claude Code 会在 `plugin list` 里列出自带的 `cc-plugin-*@builtin`，原来的精确比对因此失败；其他市场的插件仍然报错。
- `RELEASING.md` 的推送与回读命令改用 `origin`（远端早已从 `fork` 改名）。
- `generate-antigravity-agents.mjs` 必须带 `--dest`。原来不带时会写进 skill 包自己的 `references/antigravity/agents/`，让从该检出打的包变脏；部署文档里的命令一直带着 `--dest`，不受影响。

## v0.16.0（Dev 候选 · 2026-11-23）

吸收原仓库 zenstory-ai/oh-story-claudecode v0.9.2–v0.11.0 的修复（以本线为底）：情绪落地改为四条并列通道、默认视角改为第三人称贴身限知，去味检测补章尾全知预告与旁白省略号提示并减少误报，角色快照上限放到 64 KiB；新增 Google Antigravity 宿主；模型分工统一落到 `.story/models/`；纯润色快速通道与门禁缓存；可选项目级钩子与番茄竖屏直出排版。部署契约 `agents_version` 48 → 51、`setup_skill_version` 1.8.0 → 1.11.0，升级后在写作项目根重跑 `/story-setup` 并新开会话；书稿、设定和追踪不用迁移。

### 吸收原仓库 zenstory-ai v0.10.2–v0.11.0（以本线为底）

- 以真正的 merge 合入原仓库 `4212617d..e5a8b986`（#525–#565，含其 0.10.2–0.10.5 与 0.11.0），下次同步只需看 `e5a8b986` 之后的提交。
- 未采用：核心运行时迁到零依赖 Node.js 与五端统一 Hook 引擎（#559）、「确定性硬底线 + 有摩擦软门禁」重构与 `review_required` / `--ack` / `--allow-gap`（#563）、灵感库退役（#561）、`aggregate-rank.js`、ClawHub 清单、demo、`docs/` 指南文章与 `.agents/notes`、各技能纯润色段落。本线仍用 Python 追踪与候选章脚本、现有门禁和跨书灵感库。
- 写作参考与写手（#540、#543、#544、#546）：情绪落地改为四条并列通道并新增反动作代偿判据；默认视角第三人称贴身限知；开篇赌注按题材量级立；对话问号、感叹号按语气使用。
- 去味与退化检测：章尾「她不知道的是」全知预告并入 trailer-ending；新增 advisory `ellipsis-density-tic`（登记为未验证读感提示）；解释链与引号强调去误报；对白内破折号、「剧情节点」、文中节标题、「全文完」不再误报。
- 追踪（#549）：角色快照目标 16 KiB、硬上限 64 KiB、单项 600 字节，超限报错给出需要精简的字数。
- Hooks 与适配器：书目发现跳过 `拆文库/`、`对标/`（#562）；Windows 盘符与 8.3 短路径规范化；Antigravity 每轮只注入一次会话上下文、子代理调用补 `Role`/`Prompt` 与异步回报协议（#527）；OpenCode 2.x 会话上下文注入、shell 重定向写后检测与 `git commit` 暂存区提醒，Reasonix Manifest v2 与真机 CI（#528）。
- 短篇：自检命令改为 `{skill 根}/scripts/…` 加 `{短篇目录}/正文.md`，不依赖当前目录；点众扫榜过滤超过 5 万字的长篇连载。
- 工作台：Markdown 表格预览、隐藏目录访问边界修复（#538、#562）。

### 吸收原仓库 zenstory-ai v0.9.2–v0.10.1

- 以 merge 合入原仓库 #499–#524（194e6417）：作者记忆 schema 与冲突校验加固；元叙事退化正则扩充；细纲「复沓锚句」豁免识别；`session-start.sh` 在 `/compact`、`/clear` 时保留重启提示；`story-architect` 参考资料包补齐 `cross-book-recall.md`；长篇脚本可直接传含 `.active-book` 的工作区根目录；起点扫榜标注整榜缺失；发布准备新增番茄平台约束、内容标签与男女频阅读参考。

### 新增 Google Antigravity 宿主（含 agy 2.0）

- story-setup 新增目标端 `antigravity`（Google Antigravity IDE 与交互式 `agy`），移植自原仓库 zenstory-ai #377 / #396 并按本线改造：21 个 Skill 物化到 `.agents/skills/`，8 个专业 agent（含 `revision-governor`）由 Claude agent 卡生成到 `.agents/agents/<名>/agent.md`，Always-On Rule `.agents/rules/oh-story.md`，hooks `.agents/hooks.json` 与 `.agents/hooks/`。部署说明在 `story-setup/references/antigravity/deploy.md`。
- Hook 写前先查修订门禁再查正文前置门（与 Claude / ZCode 同一判据），写后检测经会话 artifact 在下一轮注入；共享 hook 核登记到 `shared-assets.json`，与其他端字节一致。
- 在 Antigravity 里正文由 Gemini 直接写：生成原生 `narrative-writer`，Rule 禁止在 Antigravity 里再调用 `agy` 写手转发器；启用模型分工去味审查的项目由主会话直接运行 `.claude/models/run-deslop-review.py`。
- 部署契约升至 `setup_skill_version: 1.9.0` / `agents_version: 49`；新增 `check-antigravity-adapter.sh`（含 hook 契约、hooks 合并、skill 物化三组测试），接入质量门禁与 CI。
- agy 2.0：hooks 识别 `write_file` / `edit_file`（读 `args.Path`）；Stop 在 `NO_TOOL_CALL` 时也会续跑一次处理写后发现；子代理调用显式传 `Model`（写手、架构、设定、一致性、修订、研究用 `pro`，探查与拆章用 `flash`），长篇正文一律派 `narrative-writer` 执笔。

### 共享资产托管与规则消歧（agents 50）

- `scripts/shared-assets.json` + `scripts/sync-shared-assets.py` 全量托管跨 Skill 同名脚本与 references（主源 + 同步副本 + 显式分叉豁免），CI 检查漂移。
- 多端共存时原生宿主规则优先于通用回退段；`story-format` 的空行与对白标签规则明确服从本书文风。
- ZCode hook 在 stdin 损坏时对写前守卫改为 fail-closed（拒绝写入）。

### 模型分工

- 受管配置与运行器统一落到宿主中立的 `.story/models/`（自动继承旧 `.claude/models/config.json`）；Claude Code 与 Antigravity 都可部署。
- 去 AI 味审查可交给方舟模型：候选章接纳前由 `chapter_candidate.py next` 给出 `run-deslop` 命令并自动登记回执，配专用精简审查规范 `deslop-reviewer-rubric.md`；`/story-review` 的文字审查只审不改。
- 写手、读者审读转发脚本与写手 prompt 精简。

### 写作流程与性能

- 纯润色走快速通道（`revision_guard.py finish-polish`），不重跑整套候选章门禁。
- JS 门禁批量运行（`run_js_gates_batch.js`）并按正文哈希缓存结果；追踪提交支持增量补丁。
- 可选项目级钩子（部署到 `<书目录>/.story/hooks/`，配合 `.story/.env.local`）：标准库 TXT/EPUB3 导出 `export_book.py`、参数化朱雀台账 `zhuque_ledger.py`、正文与有声书 NAS 增量同步；由章节接纳、润色完成及 Stop 事件触发。
- 番茄竖屏直出排版：`设定/门禁配置.json` 设 `"preset": "aigc-safe-g5-fanqie"`（或 `"layout": "fanqie"`）后，`chapter_candidate.py fix` 归档 G5 底稿并用 `fanqie_typeset.py` 无损拆行，直出 `# 第N章 标题`、零空行、全角缩进、独立对白与手机短段的各章 `.md`；导出加 `export-for-platform.js --fanqie` / `export_book.py --txt-layout fanqie`。

### 部署契约与 CI

- `agents_version` 48 → 51、`setup_skill_version` 1.8.0 → 1.11.0（原仓库最高 45 / 1.3.13）。v50 及更早的项目会在会话启动时收到重跑提示。
- 统一质量门禁 `scripts/run-quality-gate.sh` 覆盖全部适配器、hook、追踪与 Dashboard（含 e2e）检查；Reasonix 新增真机 CI 任务。

## v0.15.0（Dev 候选 · 2026-10-27）

吸收原仓库 zenstory-ai/oh-story-claudecode 自 v0.7.0 以来（至其 v0.9.0 及 #498）的修复，以本线为底：写法规则不再默认把情绪转成身体反应、短篇去掉每节固定配额；新增可选的跨书灵感库与跨会话作者记忆；ZCode 改由 oh-story 插件注册专业角色；OpenCode 只支持 2.x。部署契约升至 `setup_skill_version: 1.8.0` / `agents_version: 48`，升级后需在每个项目重跑 `/story-setup` 并新开会话。

### 与原仓库合流（以本线为底）

- 两条线只在 v0.7.0（964d6bf）有共同历史；原仓库其后 133 个提交（其 v0.7.1–v0.9.0）以真正的 merge 合入（b923cfb），下次同步只需看 0ebef65 之后的提交。
- 保留本线全部设计：追踪 schema 5、候选章与 15 道接纳前门禁、revision-governor、题材契约、A/B 写作方法、声音画像、模型分工（写手走 agy）、额外的 8 个 Skill、TRAE / WorkBuddy 适配、资料结构、版本号与仓库地址。
- 未采用：原仓库 v0.9.0 的资料按时刻重组、schema 4 追踪、写手 prompt 组装流水线与 storyctl、Antigravity 主控适配、demo 目录、ClawHub 发布、`.agents/notes` 与品牌文档。

### 写法规则

- 情绪不再默认转成身体反应或微动作：可以直写，优先落在选择、台词、物件和后果上，身体细节要有后果才留（原仓库 #376、#406）。anti-ai-writing、quality-checklist、writing-craft、short-craft、style-craft、各端 narrative-writer 与 Gate C 同步为「情绪落地」。
- 短篇去掉每节字数、对话占比、「每节一动一静」「每节留钩」等固定配额，改为每节一个主问题、结尾推动故事（#384、#450、#472）；短篇写前用 `check-delivery-contract.js` 锁定交付参数并按非空白字数验收（#402）。
- 本书 `设定/文风.md` 声明的叙述姿态优先于写手默认的深度限知（#412）；只做规划的请求不进入正文写作、不扩大范围（#420）；给作者的汇报改成白话，机器行只放末行「技术备注」（#445）；去味按作者选定的 Gate 范围执行（#403）。
- 情绪下限门禁只改提示文字与 `emotion-landing.md`，拦截线不变：它仍只数身体、冲动、感官三类落点，直写与后果成立但不计数。

### 新功能

- **跨书灵感库**（#444，可选）：story-long-analyze 在作者说「灵感库 / 提炼灵感 / 跨书灵感聚合」时，把已拆书的情绪模块机制卡登记进工作区 `灵感库/`，归纳为去专名的跨书聚合卡；story-long-write 只在定设定、卷纲、细纲三处按标签召回，逐章正文不读。
- **跨会话作者记忆**（#368、#437、#459、#490）：作者明确说「记住 / 确认 / 换成 / 忘掉」的长期习惯记进工作区或书目录的 `.story/作者记忆/`；写正文前主会话查一次，作为「作者习惯」交给写手（含 agy 写手），优先级低于本书文风、细纲与当前要求。长篇候选章接纳前的审查任务包不带作者习惯。
- **ZCode 插件角色**（#498）：`.zcode-plugin/plugin.json` 注册 8 个从 Claude 模板生成的专业角色；各技能按插件注册情况派发，缺角色才降级 solo。
- **扫榜**：起点、七猫、番茄可抓书库新书（#461），报告带数据质量说明。
- **工作台**：新设计与深色模式（#452）、记住浏览位置与行号（#391）、JSON 响应加固（#369）；保留本线的长篇项目状态面板。
- **封面**：Codex 先用内置 ImageGen，再走 API（#358）；题材按词匹配。

### hook、追踪与检测器

- Windows 下查 Git 不再弹控制台窗口（#464）；细纲为空（去掉 BOM、标题与空白后不足 30 字）时拦下首次建章（#449）；`cd 书 && cat > 正文/…`、`&>`、`>|` 等写法可识别（#448）；引号外的模型拒绝语与 AI 自称在对白行也会查出，`don't` 这类撇号不再当引号（fc609889）。
- 续写状态卡活跃角色上限 6 → 20（#496）；带 BOM 的 JSON 输入可读；超长字段一次报全；修订不再清空「本章退役登记」（#448–#450）。
- `check-ai-patterns.js` 不再扫描 HTML 注释；细纲照搬检测排除「实际完成情况」并容忍 BOM（#404）。

### OpenCode 只支持 2.x（#443）

- 插件改为 2.x `{ id, setup }` 形态，`.opencode/plugins/` 自动发现，不再写 `opencode.json` 补丁；重新部署会删掉旧版留在 `opencode.json(c)` 里的 `story-hooks.ts` 项。agents 改用 2.x `permissions:` 规则；21 个命令统一带 `用户参数：$ARGUMENTS`（#411）。
- 版本门 fail-closed：`opencode --version` 低于 2 或读不出版本时停止 OpenCode 部署（其它端照常）。**OpenCode 1.x 用户需先升级**（`npm rm -g opencode-ai` 后 `npm i -g @opencode/cli`）。

### 部署契约与 CI

- `agents_version` 47 → 48、`setup_skill_version` 1.7.0 → 1.8.0（原仓库最高 36 / 1.3.4）。v47 及更早的项目会在会话启动时收到重跑提示。启用模型分工的项目重新部署后，`.claude/models/narrative-writer-prompt.md` 会按新写法重新生成。
- CI：actions 固定到 SHA；OpenCode CLI 任务改用 `@opencode/cli`；三平台新增灵感库、作者记忆与短篇交付检查回归。

## v0.14.0（Dev 候选 · 2026-10-21）

细纲模板整份改成作者能读的四段人话，lint 加「不是人话」提醒；新增第 21 个 Skill `story-audiobook`（有声书）；细纲字数门、按书对白口径、文风带三道门禁收进仓库，接纳前门禁从 14 道扩为 15 道。部署契约升至 `setup_skill_version: 1.7.0` / `agents_version: 47`，升级后需在每个项目重跑 `/story-setup` 并新开会话。

### 细纲整份改成人话（`agents_version` 47）

- 细纲模板重写为「只讲一遍、全部句子、机器字段集中在底部」：章卡 7 个字段 → 这章怎么演（情节点序列，展开程度写在句末括号里）→ 人物与信息差 → 结尾 → `---` 后的写手单。取消五段式、多线、人物关系和出场顺序、情节细化、结尾设定和钩子五段，逻辑线、辅线、任务卡点并入因果句或情节点。章卡每项 ≤70 字、合计 ≤400 字；写手单以外不写箭头串、代号、名词堆和标记语。模板附第 7 章完整示例，格式照作者定稿的第 7 章（人物与信息差、结尾逐条一句）。
- `check-outline-retention.js`：长度口径 0.5 / 0.7 → 0.6 / 0.8（目标与提醒线 0.6，硬上限 0.8；按新写法重写的细纲实测 59%–70%），hook 提醒同步；章卡范围改为 `### 第 N 章` 到第一个 `####`，上限 350 → 400，单项超 70 字提醒，新增「不是人话」提醒（扫描写手单之前全部内容）；回归测试 7 → 12 条，其中一条锁定模板示例零提醒。
- 消费方同步：日更、修订、SKILL.md、artifact-protocols、writing-craft、细纲规则模板、story-import 反推模板、story-grill、各端 agent 卡、`current-contract.json`、hook 提示文案；工程词泄漏表新增「这章怎么演」「人物与信息差」「写手单」。旧细纲回退按原字段读取，不阻塞。
- 按新写法重写后，细纲全文约为章目标字数的 55%–70%，作者只需读 `---` 之前的部分。

### 有声书 Skill `story-audiobook`（第 21 个 Skill，`setup_skill_version` 1.7.0）

- 把已定稿章节做成多角色有声书：按角色卡选角、试音并锁定音色，把正文逐字切成有声稿并标注说话人和表演指示，经火山方舟 Agent Plan 的豆包语音合成 2.0 逐句合成，拼成 mp3 和字幕。依赖 `python3`、`ffmpeg` 与方舟 Agent Plan key（环境变量或 macOS 钥匙串里的 `ARK_AGENT_PLAN_API_KEY`），不派生 Agent。只接受已提交追踪事务的章节；回执机制之前提交的章节也能接纳。
- canonical 中文主包由 20 个扩为 21 个 Skill：ZCode / TRAE / WorkBuddy / OpenClaw / Reasonix / generic 的 Skill 复制名单，OpenCode / ZCode / TRAE / WorkBuddy 的 `story-audiobook` 命令，以及 CLAUDE.md、各端 AGENTS.md、WorkBuddy CODEBUDDY.md 与 `story` 路由的有声书路由行同步。
- `setup_skill_version` 1.6.0 → 1.7.0（部署名单与各端命令变了）。
### 接纳前门禁：细纲字数门、对白按书上限、文风带

三道门禁原先只在一本书的项目本地 skill 副本里（按该书第 1–4 章标定），每次 `/story-setup` 都会被覆盖，这次收进仓库。

- **细纲字数门 `word_target`**（新增 `word_target_gate.py`）：候选稿汉字数须落在细纲 `字数目标` 的 90%–110%，否则拦截，不能豁免或降级；区间目标低端算下限、高端算上限，缺字段按 3000 兜底并提示补纲。SKILL.md 步骤 8 早有这条，流水线以前没执行，那本书前四章因此涨到目标的两倍以上。接纳前门禁从 14 道变 15 道，`word_target` 的结果进 `check` 的证据输出。它和细纲长度检查读同一个 `字数目标`：一个管正文、一个管细纲，各管一端，两者都保留。
- **对白漂移门**：`设定/门禁配置.json` 新增 `dialogue.max_consecutive_tagged_turns`（缺省 3，与原行为一致）和 `max_consecutive_bare_tagged_turns`（缺省 2），由 `chapter_candidate.py` 校验后传给脚本。新增报幕式标签识别（主语加至多 4 字修饰直接接说话动词、无动作分句）：连续 3 行报幕即拦截 `consecutive-bare-tagged-turns`，占全部标记过半且 ≥5 处时出 advisory `bare-tag-ratio`。全书走“主语 + 动作 + 说道：”的书可调高前一个上限，由后一条兜底。四个 skill 的副本同步更新。
- **文风带**：`prose_metrics.py` 多报对白形状（裸引语、前置冒号引导、≤12 字短段）和叙述质地（口语虚词、语气助词、句尾语气词、你我咱、！/？收尾、程度副词、句长离散度）。`门禁配置.json` 写了 `prose_bands` 时逐项给出带内/带外，只作 advisory。没有内置带：那本书的 G5 带只适用于它自己。
- 11 个 skill 的 spawn 版本提示把「本版 43」改为当前的 45；`check-current-skill-contracts.py` 改为连同版本号一起核对这句提示。

### 部署契约与 CI

- `agents_version` 45 → 47（有声书分支原标 44，与 v45 合流取 46，人话模板与 15 道门禁再升 47），`setup_skill_version` 1.6.0 → 1.7.0。v46 及更早的项目会在会话启动时收到重跑提示。
- CI：Cross-platform 的 macOS 任务固定用 `macos-15`（发 0.13.0 时 `macos-latest` 连续三次分不到机器）。

## v0.13.0（Dev 候选 · 2026-10-20）

去 AI 味规则按语料重新验证：被语料否定的规则退役，写手模板相应松绑；新增可选的按项目模型分工（写手、去 AI 味审查、读者审读可各走别的模型）和 `/story-review reader` 读者审读入口；细纲长度按「细纲:正文 = 1:2.5～1:3」受控；吸收番茄新手写作课的几条技法。部署契约升至 `setup_skill_version: 1.6.0` / `agents_version: 45`，升级后需在每个项目重跑 `/story-setup` 并新开会话。

### 去 AI 味规则表 v1（story-deslop 1.4.0）

- 依据 2026-10-06 的三模型语料验证（无约束 AI 稿约 10 万字，对六本外部热门网文约 412 万字）：`pattern-contracts.json` v2 共 83 条表层规则，各带 R 值与状态（1 条 conditional、49 条 retired、32 条 pending、候选「猛地」、10 条预注册的反向指标）。
- 新增题材池阈值 `deslop-thresholds.default.json`（5 个题材池），`check-ai-patterns.js` 与 `deslop_guard.py` 读取项目 `.deslop-thresholds.json` 覆盖。`deslop_guard scan` 只报警和给候选位置，不改稿。
- 语料检测器、测量与回归从语料工作区搬进 `story-deslop/corpus_rules/`；`revalidate.py` / `p2_stats.py` 重跑测量和 R 统计、与规则表比对，只出报告不自动改表。
- 长篇章节接纳后自动追加进去 AI 味语料池（路径可配，池不存在就跳过，不阻断接纳）。

### 写手模板松绑与 hook 退役清单（`agents_version` 42）

- narrative-writer：问号、感叹号、口语连接词、对话标签不再压制，也不刻意多加；去掉「禁感叹收尾」「排比＝AI 指纹」「通篇同长度＝AI 腔」；Gate A 从硬禁降为候选词复核，「猛地」单列；「不是A而是B」成口癖才改；破折号按本书声线，超题材池 P90 才改。
- `banned-words` / `anti-ai-writing` 按类标注 retired / pending（不删条目）；hook 兜底网（JS 与 Python 两份核）改读退役清单，由 `check-hook-regex-sync` 与 `pattern-contracts.json` 对齐。
- `setup_skill_version` 1.5.1 → 1.5.2。

### 可选模型分工（story-setup Step 8，`agents_version` 43）

- 仅 Claude Code、默认关闭，按项目勾选三个角色：写手转发到 agy 上的模型（默认 gemini-4-argon-medium，提示词由标准写手模板生成）；去 AI 味审查与 `/story-review` 文字审查交给方舟上的模型（新增 `deslop-reviewer`，默认 doubao-seed-2-1-pro）；逐章读者审读（只给建议，读者只看到商品页、人设、已接纳前文和本章，看不到大纲、设定、追踪；单车道默认 Opus 5.5，多读者团由总控分配身份并汇总十分制平均分）。
- 方舟客户端默认走 Agent Plan，回复里实际服务的模型与请求不符时拒收；CLI 车道在项目外的临时目录运行，项目 CLAUDE.md、AGENTS.md 和 hooks 不会泄给读者。
- `deploy-model-routing.py` 提供 check / deploy，deploy 幂等、保留作者对 `config.json` 的修改，关掉角色时恢复标准写手、移除托管审查 agent。不勾选任何角色时行为不变。
- `setup_skill_version` 1.5.2 → 1.6.0（部署流程新增可选步骤，原「创建部署标记」顺延为 Step 9）。

### 读者审读入口（story-review 1.2.0）

- `/story-review reader`（别名 `/读者审读`、`/审查 读者`；触发词 读者审读、读者视角、多读者、读者团）走模型分工的读者审读，不跑 Phase 0-4 审查。未开启读者角色时指向 story-setup Step 8，不自己扮读者；章节按「点名 > 未闭环候选 > 最近接纳」选；转述分数和要点，不加自己的意见。

### 写作技法补充（番茄新手写作课）

- plot-core-methods：反常人选择法、期待压弹簧；hooks-chapter：悬念处切视角的条件（另一条线在推进、与悬念咬合、下一章内切回兑现；前三章不用，悬疑推理慎用）；character-basics 主角卡加「惧怕」「不为人知的事（牵扯哪个配角）」与目标中途翻转；workflow-setup Phase 1「没有故事点子时」的开头池与随机重组；opening-design「开写前六问」。共享副本已同步。

### 细纲长度控制

真实项目里细纲比正文还长：模板建出的细纲与章目标字数约 1:1，修订几轮回灌正文细节后涨到正文的 110%-140%，同一个数字在一份细纲里重复 5-14 次，「核心事件」模板写一句话、实际 120-516 字。仓库 `plot-core-methods.md` 早就写了「细纲与正文比例控制在 1:2.5～1:3」「细纲只关注目的和效果，不展开情节」，但模板、agent 和检查脚本都没执行它。这次把它接到生成、批末检查和 hook 三处。

- **模板**（story-long-write `workflow-setup.md` Phase 3）：新增「细纲长度与分工」。顶部字段区定义为作者要读的**章卡**，字段值合计 ≤350 字，核心事件 ≤80 字（只说一件事，不装数字和台词）、本章结构公式和爽点 ≤60、本章兑现/状态变化/章尾余势 ≤40、本章禁止提前释放 ≤100；章卡后一行 `---` 加「以下为写手单，作者可不读」。五段式、多线每行 ≤40 字，只写功能与转折，可写「见情节点 3-5」；情节点序列是唯一写具体数字、价格、台词、物件细节的地方，每点 ≤45 字。全文 ≤ 字数目标×0.5，硬上限 ×0.7。字段名和字段都没变。
- **同步口径**：SKILL.md「细纲语义去重」、`artifact-protocols.md` 细纲定义、`workflow-daily.md`「细纲缺失补建流程」、`workflow-revision.md`（新增：回灌细纲只改情节点序列对应那一条和章卡受影响字段）、story-grill 落盘说明。story-architect 四端 agent 卡删掉自带的「最小结构」模板（事实上的第二份模板，字段不全），改为以 Phase 3 模板为准、只列章卡上限。
- **`check-outline-retention.js`**：在留存三字段之外新增长度（汉字 > 字数目标×0.5 advisory，> ×0.7 blocking；缺字数目标按 3000 代入并提示补纲）、章卡（字段值 > 350 或核心事件 > 80 advisory）、重复细节（同一引号台词或同一「数字+量词」出现 ≥3 次 advisory，列前 5 个）。只有 advisory 时退出 0，`--fail-on=all` 时返回 1；`--json` 新增 `ratio`、`card_chars`、`dups` 和逐章 `metrics`。输出后改设 `process.exitCode`。新增回归 `scripts/test-outline-retention.js`，已接入统一质量门。
- **Hooks**：写第 N 章正文前，细纲超字数目标×0.5 时 Claude Code 在留存字段提醒旁加「细纲超长」提醒；写 `大纲/细纲_第N章*.md` 后，Claude Code、OpenCode、ZCode、TRAE、WorkBuddy 经共享核给出长度与重复细节提醒（PostToolUse additionalContext），专门挡修订回灌把细纲越改越长。Codex 没有 PostToolUse，改在回合末 Stop 复扫改动过的细纲，写正文前另有 PreToolUse 提醒。全部不拦写。py↔js 文案由 `test-prose-net-parity.sh` 逐字锁定，并核对 lint 与 hook 核的比例和重复细节同口径。
- 部署契约 `agents_version` 43 → 45（44 留给尚未合入 main 的 story-audiobook 分支），`setup_skill_version` 仍是 1.6.0；TRAE 共享核登记表补上新核哈希。已部署项目更新本机 skill 包后重跑 `/story-setup` 并新开会话；旧细纲会被标成超长，属预期。各端差异见 `skills/story-setup/UPGRADING.md`。

## v0.12.0（Dev 候选 · 2026-09-26）

长篇写作的质量检查全部挪到作者接纳**之前**，由脚本按顺序强制执行，并用回执证明做过；续写状态卡补上到期伏笔、在场角色的知情与关系、角色最近出场和章回顾；新增追踪完整性审计和 Dashboard 项目状态面板。部署契约升至 `setup_skill_version: 1.5.1` / `agents_version: 41`，升级后需重跑 `/story-setup` 并新开会话。

### 接纳前流水线（`chapter_candidate.py`）

- **检查全部在接纳前完成**：此前大部分质量检查和两道「硬性必须」审查排在 approve → promote → 追踪提交之后，对 `正文/` 执行；发现问题只能走修订流程，作者接纳的也不是审过的那一版。现在顺序固定为：写候选稿 → `check` → 去味审查 → `check` → 一致性审查 → 作者接纳 → 写入正文 → 追踪事务 → 收尾。
- **候选门从 8 道扩到 14 道**：新增标点格式、文风卫生、对白漂移（带 `--chapter` 与 `--project`，候选稿终于有跨章基线）、情绪落地下限（压力档自动取细纲「章节定位」）、钩子强度（黄金三章拦截）、错别字（只记录）。语言门不过立即停下；其余门禁全部跑完后一起报告，结果连同候选稿和每个检查脚本的 SHA-256 写入 `gate-report.json`。
- **新命令**：`next` 只打印下一步；`fix` 在候选稿上做标点收尾并登记；`review-packet` / `attest` 发出与登记审查回执；`waive` 豁免启发式门禁的误报；`pressure` 覆盖压力档并留痕；`progress` 重建质检进度表。
- **审查回执**：审查包带一次性校验码，报告里的每条引文必须能在原文里逐字找到。去味审查只改工作副本，由 `attest` 写回候选稿。一致性回执绑定它审过的那一版，之后除 `fix` 外的任何改动都会让它失效；去味回执允许小修，累计改动超过约 25% 才失效。
- **接纳拦截**：`approve` 在门禁未过、回执缺失或失效、审查结论为 REJECT、一致性审查仍有 S1/S2 时拒绝执行。
- **豁免与按书配置**：对白漂移、情绪下限、钩子强度三道启发式门禁可在 review 模式经作者确认后逐章豁免；auto 模式不允许豁免，也只能调高压力档。作者可在 `设定/门禁配置.json` 把这三道门对整本书降为提示，并设置标点清理方式；确定性硬门不能降级。
- **auto 模式精简审查**：`init --review-policy lean` 时，去味只审门禁标记的段落与开头结尾，批次末章（`--batch-last`）仍全文；一致性审查始终全文。
- **回执入库与质检表**：`promote` 把门禁报告、两份审查回执与原始报告、豁免记录复制到 `追踪/质检回执/第NNN章/`，提交凭证标 `protocol: gated-v2`。`追踪/质检进度.md` 改由 `close` 按回执生成，不再手工打勾；已有的手工表第一次重建时原样改名存档。`story_doctor.py` 核对回执摘要，旧协议章节只合并提示一次。
- **兼容**：旧版（v1）draft 候选原地升级并补走新流程；旧版已 approve 的候选按原 8 道门写入，标 `legacy-v1`。
- SKILL.md 第 4、5 阶段改为「反复运行 `next`」，删掉重复段落，约 84KB 减到约 80KB；日更流程第 3 步改为跨章批次复核。

### 续写状态卡与追踪（`tracking_commit.py`）

- **`render` 命令**：从 `_tracking-state.json` 整份重建全部派生视图，有变化才把修订号加一，不写逐章记录。它拒绝在未闭环候选章、中断的半截事务上运行；只有事务文件已丢失时才用 `--discard-interrupted`。`check` 报视图不一致时直接指向它。
- **状态卡补强**：逾期和 3 章内到期的伏笔排在最前并标【逾期k章】/【临近】，到期的次要伏笔能挤掉远期的重要伏笔；每个活跃角色下多一行「知情 / 关系」（各取前两项）；最近 2 章带约 300 字回顾。这些补充在 8KB 目标内按固定顺序填充，放不下的计数写在卡尾，12KB 硬上限不变。
- **近章速记**：栏目由「近三章速记」改名为「近章速记」，保留 5 章。
- **出场记录**：`delta.appeared_characters` 在 append 事务里必填（没有具名角色出场才写 `[]`）；状态新增 `appearances`，记录每个核心角色最近 8 次出场章和快照更新章。15 章以上未出场的活跃角色在状态卡上标【久别】，角色快照头部写明「快照更新」和「最近出场」。导入的书可在 init 时植入出场章，老书可用 `render --appearances` 补。
- **提醒**：`commit` / `check` / `render` 输出新增 `advisories`（伏笔逾期、角色久别、有未了线程的角色久未出场、状态卡超预算），`story_doctor.py` 列为 warning。
- `delta.result` 上限统一为 360 字节：此前允许 480，361–480 字节的正常提交会在合并后报一个模型从没提交过的字段。逐章记录上限由 3072 放宽到 4096 字节，容纳出场名单与章回顾。
- 数据格式仍是 schema 5，新字段全部向后兼容，**不需要迁移命令**；老书只需在两章之间运行一次 `tracking_commit.py render`。

### 追踪完整性审计（`tracking_audit.py`）

- 追踪事务由写这一章的同一个模型整理，写作时漏掉的，整理时也容易漏。新脚本把事务与 chapter-extractor（严格 JSON 模式）对刚接纳正文的独立抽取做对比，并在正文里核对名字，提示可能漏登的出场角色、核心角色状态变化、伏笔、信息揭示，以及登记了却在正文里找不到的名字。只提示，不拦截；日更流程里是可选步骤，auto 模式推荐。

### Agent 与 Hooks（`agents_version` 41）

- consistency-checker 新增「候选审查模式」，并从 haiku 升到 sonnet：它是流水线里唯一核对事实冲突的环节，每章只调用一次。
- narrative-writer 新增「候选去味审查模式」：只改工作副本，按固定格式出报告。
- story-explorer 的 `context_load` 按细纲限量读取本书自己的 `设定/世界观/`（最多 3 节、每节不超过 80 行），并把状态卡里的【逾期】【临近】【久别】标记和知情 / 关系、章回顾带进写作包。
- chapter-extractor 说明新增追踪完整性审计这一调用方。
- Claude Code 上，写后兜底、提交提醒和写前守卫的非阻断提示改为输出 `hookSpecificOutput.additionalContext` JSON（超过 10,000 字符截断）。此前这些提示是纯文本加 exit 0，按官方文档只进调试日志，模型根本看不到；拦截路径（stderr + exit 2）不变。新增 `story_hook_cli.js hook-context` 负责转义与截断。
- `上下文.md` 修订号与权威状态不一致时按方向提示：上下文更新说明上次 commit 中断，重跑同一份事务；否则运行 `tracking_commit.py render`。状态卡超 12KB 的提示也改为指向 `render`。
- `_tracking-state.json` 的 schema 高于 hook 认识的版本时，提示更新 oh-story 并重跑 `/story-setup`，不再误导去重新导入。
- 会话开始时提示已逾期和 3 章内到期的伏笔（五端行为一致，含 Codex 的 Python 移植）。
- 质检进度模板改为「由回执生成」的占位表；项目说明模板（CLAUDE.md / AGENTS.md）写明接纳前流水线。

### 检查脚本

- `dialogue_drift_gate.js` 新增 `--chapter` / `--project`，跳过跨章基线时会明确提示，不再静默。
- `check-hook-strength.js` 修复标题用中文数字（「第二章」）时直接崩溃的问题（`CN_DIGITS` 在暂时性死区里被读取）；候选稿文件名不带章号，正好走这条路。
- `check-typos.js` 删掉会误报合法「既……也」句式的「既使」词条。
- 各 Node 检查脚本（`check-ai-patterns`、`check-degeneration`、`check-typos`、`check-emotion-floor`、`check-hook-strength`、`check-outline-copy`、`dialogue_drift_gate`、`normalize-punctuation`）输出后改为设置 `process.exitCode`，不再立即 `process.exit()`：macOS 上 stdout 写管道是异步的，finding 多时 `--json` 输出会被截断，候选门读到的是半截 JSON。
- 新增错别字、情绪下限、钩子强度三个检查脚本的回归测试，以及防工具回显的静态检查 `check-tool-output-leaks.py`（连续行号前缀、工具回显短语），均已接入统一质量门与 CI。

### Dashboard

- 新增只读接口 `GET /api/project-status?path=<长篇项目目录>`：最近提交章与修订号、已写字数与大纲「目标字数」的对比、逾期与临近到期的伏笔、久别角色和搁置线程、未闭环候选章及其所在步骤、gated-v2 / 旧协议章节数。项目数据损坏时只把对应区块置空并在 `errors` 里说明，不返回 500；路径规则与目录树接口一致。
- 有追踪状态的长篇项目在目录树里显示状态卡片：展开项目、保存项目内文件和刷新工作区时更新，读取失败时可原地重试。`/api/workspace` 的项目节点新增 `projectKind` 与 `hasTrackingState`。
- 测试夹具改用当前追踪结构（`_tracking-state.json`、`角色状态/` 目录、章节提交凭证、候选章），新增 13 个接口测试。

### 文档修正

- 日更流程「追踪文件为空就正常继续」与「缺追踪就停」矛盾，改为按有无正文分别处理。
- story-review 把破折号列为 blocking，脚本里其实是 advisory，已改正。

### 升级

1. 更新 oh-story 后重新运行 `/story-setup` 并新开会话（`agents_version` 41）。
2. 每本在写的长篇，在两章之间运行一次 `tracking_commit.py render --project {书}`：状态卡栏目改名、角色快照头部改版，不 render 的话 `check` 会报视图不一致。有未闭环的候选章时先 close 或 abandon。
3. 之后的 append 追踪事务必须带 `delta.appeared_characters`；建议同时写 `delta.recap`。
4. 旧的手工 `追踪/质检进度.md` 会在下一章 close 时改名存档为 `追踪/质检进度_旧版手工记录.md`。

## v0.11.1（Dev 候选 · 2026-09-23）

修复：已建追踪的书里用 `story-grill` 重定既有设定 / 大纲，落盘会被修改影响 Hook 拦下，采访流程断在最后一步（v0.11.0「已知后续」那一条）。

### story-grill 落盘接入修改影响门

- **先分路**：书目没有 `追踪/_tracking-state.json` 的照旧直接落盘。已建追踪的，先取 `last_committed_chapter` / `state_revision`、查有没有未闭环的修订事务、把下游扫描提前到落盘前让作者排好，再把落盘清单分成「旧内容」（已存在的设定、总纲 / 卷纲、已写章的细纲）和「规划与新建」（新文件、未写章的细纲）。分类口径与 Hook 的机械判定一致。
- **修改影响门**：有旧内容时照 story-long-write 的修订协议走：`revision-governor` 出计划 → 先写新建文件 → `revision_guard.py plan` → 只写计划内文件 → 追踪事务 → `revision-governor` 复核 → `tracking_commit.py check` 与带审批戳的 `revision_guard.py check`。agent 不可用时主线程按角色卡 solo 做同样的影响分析。
- **尚未开篇的书**：开书后、写第 1 章前，追踪里没有可修订的章，`tracking_commit.py` 也不会重新 init，语义改动推进不了修订号，标成语义修改的事务永远关不上。此时计划写 `semantic_change: false` 并写明理由，新口径由第 1 章 append 事务整份提交。旧文案「无正文时重新 init」已失效，一并删掉。
- **碰到已写正文**：计划要连带改 `正文/` 时，story-grill 仍不碰正文，单独一题让作者选：改决定去贴合已写正文 / 转 story-long-write 的修订流程连同正文一起改 / 先不落盘。细纲模式重定已写章时，依据文件加读该章正文。
- 采访记录新增「落盘中」状态：事务没闭环时写明 `change_id` 和卡在哪一关，新会话从那一关续上。
- 已建追踪的书里，作废旧稿不再在 `设定/`、`大纲/` 里加横幅保留，改为移进 `{书名}/备份/`，免得被当成现行口径扫描。
- `story-grill` 列入会 spawn Agent 的 skill，顶部补上与其他 skill 相同的 Spawn 版本提示，契约检查随 `agents_version` 一起校验它。
- `story-grill` 自身版本升至 1.1.0，采访纪律不变。`story-drama-write` 只写 `剧本/`，不受这道 Hook 影响，未改。

### 番茄榜单采集

- `fanqie-rank-scraper.js` 默认 `--mode auto`：先用普通 HTTPS 读榜单页 SSR 状态并分页调用榜单接口，不再依赖 agent-browser 和会关掉日常 Chrome 的 CDP 调试实例；直取失败或解析不到一半书名时回退 CDP，取结果更全的一次。
- `--top` 支持 1-100，名次取自接口；标签解析跳过促销、公告类【…】括号，两种模式输出同一套字段。报告头追加抓取方式、榜单版本与说明，列表降级或失败时退出码为 2。
- 新增 `tests/fanqie-rank-scraper.test.mjs`（32 项），已接入统一质量门、`npm test` 与 CI。

### 发版检查

- `check-release-contract-bumps.py` 不再把 `.codebuddy-plugin/plugin.json` 只变了产品版本号当成部署载荷变化。此前每次升产品版本都会被要求升 `agents_version`，与「三条版本轴互相独立」相悖，补丁版也会平白要求所有项目重新部署；清单其余字段有变仍照旧要求升级。新增两条回归测试。

### 版本与部署

- 产品版本升至 `0.11.1`；`setup_skill_version`（1.5.0）与 `agents_version`（40）不变，已部署项目不必为此重跑 `/story-setup`。ZCode / OpenClaw / Reasonix / generic 这类把 skills 复制进项目的部署，重跑 `/story-setup` 后才拿到新版 story-grill。

## v0.11.0（Dev 候选 · 2026-09-23）

本版把上游 v0.8.0 / v0.9.0（`qin1473692580-ux/oh-story-claudecode`）整体合入本线：写作治理、发布分权与 TRAE / WorkBuddy 适配全部并入，本线的 `story-grill`、`story-drama-write` 与安装修复原样保留。canonical 中文主包由 18 个扩为 **20 个 Skill**。

### 合入的上游能力（原文见下方「上游 v0.9.0」「上游 v0.8.0」两节）

- **候选章接纳门**：长篇「续写 / 日更」默认先写候选章到 `追踪/候选章/`，作者接纳后才进 `正文/`；事先明确授权自动定稿的除外。
- **修改影响治理**：已建追踪的书，修改既有正文、细纲 / 卷纲 / 总纲或设定前，先由只读 `revision-governor` 出影响计划；写入 Hook 拒绝没有计划或计划外的修改。
- **声线与文风**：作品声线基线、文风卫生门（`check-style-hygiene.js`）、去 AI 味改为证据分层 + 最小改动。
- **写作方法**：长篇新增 `A-standard` / `B-distilled` 双分支，旧项目默认 A。
- **四个新 Skill**：`story-explore`（只读作品查询）、`story-research`（带来源的资料查证）、`story-release-package`（发布材料整理）、`story-publish`（经项目登记的适配器发布到平台）。
- **数据分析**：后台数据分析重组为 Phase 0–7。
- **新运行时**：TRAE Code（`target_cli=trae`）与 WorkBuddy / CodeBuddy Code（`target_cli=workbuddy`，另有 plugin-only 模式）原生适配。

### 合流处理

- **20-Skill 固定名字集**：上游在构建、验包、TRAE / WorkBuddy 部署和各端检查里锁定精确 18 个 Skill，名单外的 Skill 会让打包直接失败。本版把 `story-grill`、`story-drama-write` 并入这份名字集，补齐两者的 TRAE / WorkBuddy Commands 与各端路由表行，各端计数 18 → 20。
- **版本轴**：产品版本 `0.11.0`，`setup_skill_version` `1.5.0`，`agents_version` `40`。两条线各自用过 `agents_version` 30 / 31（同号不同物），合流版取高于两条线全部旧值的 `40`：任一条线部署过的项目都会被提示重新部署，而不是被当成「项目比本地新」拦下。
- **发行入口**：上游新文件里的安装、更新地址与 `metadata.openclaw.source` 统一改指本仓库。上游的 Codex 0.151+ Skill root 别名修复与本线同类修复重叠，采用上游实现。
- **变更日志**：上游 v0.8.0 与本线 v0.8.0 同号不同物，上游两节改标「上游 v0.9.0」「上游 v0.8.0」并保留原文。

### 已知后续

- `story-grill` 重定既有设定 / 大纲时，若该书已建追踪（存在 `追踪/_tracking-state.json`），落盘会被修改影响 Hook 拦下，需按提示先走 revision-governor；把这一步写进 story-grill 自身流程留作后续。新书和 `story-drama-write`（写在 `剧本/` 下）不受影响。

### 版本与部署

- 已部署项目无论来自本线 v0.10.x 还是上游 v0.9.0，都需重新运行 `/story-setup`（Codex 用 `$story-setup`）并新开会话。

## v0.10.1（Dev 候选 · 2026-09-02）

修复：从 v0.7.6 到 v0.10.0，**没有任何用户能用文档里的命令装上这个包**。

### 根因

`npx skills add <release 资产 URL>` 一直报 `Archive links are not supported`。这句话说的不是「不支持压缩包链接」——读 skills CLI 源码可见 `releases/latest/download/` 是它明确支持的形态；报错来自 zip 条目校验：**压缩包内含符号链接就整包拒绝**。

我们的包里恰好有一个：`.agents/skills -> ../skills`。它是给 Codex / Reasonix 在**本仓库开发时**发现 skill 用的 dev-only 路径，从来不该进分发包，却被原样打进了每一个 release 资产。对照实验可证：换一个不含符号链接的 archive URL，同一条命令装得好好的。

### 修法

- 打包时排除 `.agents/`（`build-package.py`）。符号链接留在仓库里，Codex 开发期发现不受影响；分发包不再含任何符号链接。这同时消除了一个可移植性隐患——带符号链接的 zip 在 Windows 解压和安全扫描下本就麻烦。
- 安装命令因此**保持不变**，仍是原来那一行；README 另附一段「想自己核对字节」的下载校验版本。

### 新增门禁

- `scripts/check-install-command.sh`：断言构建出的压缩包**零符号链接条目**（这正是当初该拦住的不变量），并从 README 的 `<!-- canonical-install -->` 块里抽出命令实际跑一遍——而不是另抄一份，否则文档改了门禁不跟着变。已接入统一 gate。
- `--live` 模式照 README 原文对已发布 Release 装一次，挂在 cli-compat 的每周定时与手动触发上（push 时对应 Release 还不存在）。它验的是上一个已发布版本，针对的正是「外部 CLI 在我们不再执行的命令底下变了」这类漂移。
- 缺口成因：此前所有安装检查喂给 `skills add` 的都是本地目录路径，没有一条走过压缩包，所以包里的符号链接从未被暴露。

## v0.10.0（Dev 候选 · 2026-09-02）

本版新增第 16 个 skill：`story-drama-write` 短剧剧本写作——**不写小说，直接写剧本**，横屏 16:9 与竖屏 9:16 都支持。

> 版本号从 0.8.0 直接跳到 0.10.0：0.9.0 已被另一条产品线占用，跳号避免同号不同物。本仓库自 v0.10.0 起为独立发行线，安装与更新入口一律指向本仓库。

### story-drama-write：短剧剧本写作

- **五层流程**：立项（世界观＋项目大纲）→ 角色卡 → 分集纲 → 单集构思案 → 单集全稿。每层配岗位说明书 `references/layers/L1–L5`，说明写什么、落哪、输出什么字段。
- **采访拍板**：立项与分集纲**只能**经采访逐项拍板，不确认不落盘；协议 `references/protocols.md` 分立项 / 角色 / 分集纲 / 单集构思案四模式，各给依据文件、根候选、采访项表与密点追问。纪律与 story-grill 同源（先问根、一次一题带 2–4 候选、整段输入拆解入账、冲突当场亮、提案先行、粒度不越层）。
- **构思门**：单集构思案经作者锁版前，全稿一个字都不写。
- **画幅是立项必答项**：`9:16` 或 `16:9`，不许默认也不许委托；拍板后写进项目世界观，并约束每集剧本 frontmatter 的 `aspect_ratio`。它是写法开关不是标注——竖屏走特写/快剪/单主体，横屏才容得下中景与群像调度。
- **craft 方法论库 11 篇**（题材无关）：结构 6 篇（题材/反派/节奏/爽点/钩子/开场）＋台词 3 篇（说什么 / 怎么说像真人的七宗罪 linter / 落对白执行总纲）＋出稿后诊断 1 篇＋改编回采 1 篇。实证语料库（124 张爆款拉片卡/结构卡）不随包分发，文中引用已逐处标注在源库。
- **格式规范**：一行式场头、`△` 动作行、`角色名：台词`，#镜号/机位/景别不进剧本。本包不带机审包，新增第五节「落稿自查」六条人工替代（场序连续、出场人物与发声主体入索引、画幅一致、frontmatter 齐全、无镜号），明令不许声称跑过机审。
- **边界**：`story-grill` 只管小说，剧本采访走本 skill；本 skill 不碰小说正文。

### 路由与部署接线

- CLAUDE.md 模板与六端 AGENTS.md 模板（OpenCode / Codex / ZCode / OpenClaw / Reasonix / generic）路由表新增 `story-drama-write` 行；CLAUDE.md 与 OpenCode 模板文件结构新增 `剧本/{项目名}/` 说明。
- OpenCode / ZCode 新增 `story-drama-write` command；`story` 路由器新增「写剧本」意图行。
- README / README_EN Skills 表新增条目，各端计数 15 → 16。

### 版本与部署

- 产品版本升至 `0.10.0`，`setup_skill_version` 升至 `1.4.0`，`agents_version` 升至 `31`；`TRACKING_REQUIRED_AGENTS_VERSION=28` 与历史兼容语义保持不变。
- 本版改动路由模板、commands 与 reference bundle；已部署项目需重新运行 `/story-setup`（Codex 用 `$story-setup`）并新开会话以获得 story-drama-write 路由。

## 上游 v0.9.0（2026-09-01 · qin1473692580-ux 线，经 v0.11.0 合入）

v0.9.0 聚焦中文主包的写作方法治理与 TRAE Code、WorkBuddy / CodeBuddy Code 原生兼容：长篇写作新增 `A-standard` / `B-distilled` 双分支；TRAE 实际注册 13 个中文主包 Agent，WorkBuddy 实际注册 10 个 Agent，其中只读池化 Runner 可按任务承担四种数据分析职责。构建、验包与部署统一锁定中文主包的 18 个 canonical Skill，独立海外工具不随本版本打包或适配。

### 长篇写作方法 A / B 分支

- 新增受治理的 `A-standard` 与 `B-distilled` 写作方法。旧项目继续默认使用 A；B 只接收经过跨作品可蒸馏性判定、训练/校准/留出拆分、抽象规则编译、独立前向盲测与哈希验证的蒸馏包，并必须显式绑定到项目。B 的资料、规则包或绑定失效时硬停，不得静默回退 A。
- 候选章与 `story_doctor.py` 都会校验写作方法快照、绑定新鲜度和编译包完整性；B 运行时只向写作者传递当章命中的抽象规则，不泄露来源作品、证据定位或原文语料。

### TRAE Code 与 WorkBuddy / CodeBuddy Code 原生适配

- `story-setup` 新增 `target_cli=trae`。中文主包在 TRAE 实际注册 13 个 Agent（8 个通用角色 + 5 个数据分析精确角色）；WorkBuddy 实际注册 10 个 Agent（8 个通用角色 + `story-data-fetcher` + `story-data-readonly-runner`）。其中 `story-data-readonly-runner` 按任务加载对应角色规则，可承担其余四种只读数据分析职责；这四种逻辑职责不分别注册 Agent，因此不额外占用 registry 名额。CodeBuddy agentic registry 的总槽位为 20，所以 oh-story 项目最多注册 19 个 Agent；这只是平台容量边界，中文主包实际注册 10 个。
- 中文主包的构建、验包与 TRAE / WorkBuddy 项目部署统一锁定精确 18 个 canonical Skill；传错工作区根、出现外来 Skill 或名称替换时在写出产物前 fail closed，独立工具不进中文包也不进本轮平台适配。
- TRAE Hook 只使用原生事件/工具名，按稳定身份合并用户 hooks，并由 `TRAE_PROJECT_DIR` 避免与 `.claude/settings*.json` 双触发。从 `target_cli` 移除 TRAE 时使用 `disabled-hooks.json` 合并移除且仅移除 oh-story 注册；TRAE / WorkBuddy runner 发现 sentinel 已不含当前端时立即静默返回，防止减端中途失败后旧 runner 继续执行。
- 共享书目发现核心明确排除路径分段含“备份”“归档”或 `archive` / `archives` 的历史副本；`.active-book` 误指历史树时回退到真实在写书目，不再产生伪连续性欠账。
- WorkBuddy / CodeBuddy Code 同时支持项目裸 `/story-*` 与 plugin `/oh-story:story-*` 模式；plugin/project Hooks 严格互斥，memory 合并保留既有 `AGENTS.md`。项目 Hook 入口将 CodeBuddy CLI 在 Windows 导出的 `/c/...` 归一化为盘符路径，Bash / PowerShell 受测静态写入面和真实 CLI manifest 继续进入回归。部署后需新开会话并实际调用 Agent；设置页显示角色已启用不等于 Task registry 可调度。
- WorkBuddy 数据分析适配单独注册 `story-data-fetcher`，并注册 `story-data-readonly-runner` 作为只读池化 Runner；其余四种只读职责由该 Runner 按 `logical_role` 加载 Skill 内角色规则和完整任务合同后执行。TRAE 保留五个分别注册的数据分析精确角色。
- 发行回归兼容 Codex CLI 0.151+ 的 Skill root 短别名、Windows CRLF 检出、WorkBuddy UTF-8 Hook 输出与 Windows 主机编码的解码/控制台输出边界，以及未预装 `rg` 的 GitHub runner，避免把已发现的 Skill 误报为缺失或把有效 JSON 误报为空输出。
- 新增 canonical 18 固定部署、WorkBuddy 数据只读池化、19 个 Agent 平台容量守卫、中文包边界验证、历史目录过滤、减端、TRAE disabled-hook 合并与 WorkBuddy `/c/...` 路径回归。正式部署契约为 `setup_skill_version: 1.2.22` / `agents_version: 39`；产品版本升至 v0.9.0，存量项目需重跑 `story-setup` 并新开会话。

## 上游 v0.8.0（2026-08-29 · qin1473692580-ux 线，经 v0.11.0 合入）

本版把“长篇写得下去”升级为“可选择、可接纳、可回修、可追溯、可安全发布”的完整闭环：AI 默认先给候选章，用户接纳后才进入正文；旧正文、大纲和设定修改先做影响计划；发布材料与平台写入分权，番茄发布器通过项目适配器安全接入。

### 候选章、分支推演与接纳门

- 长篇“续写/继续写/日更”默认只生成精确下一章候选稿，写入 `追踪/候选章/`；除非用户事先明确授权自动定稿，否则不直接进入 `正文/`。
- 候选章绑定细纲、上一章、上下文和 `state_revision`；任一依赖变化后旧候选立即失效，不能拿旧稿直接晋升。
- 新增题材/剧情分支推演与路线比较，正式大纲只接收用户明确选中的分支，不由 AI 一键替用户决定未来走向。
- `story_doctor.py`、候选接纳回执、正文哈希和追踪事务形成原子门；未通过语言、文风、去AI味、连续性与结构检查的稿件不得接纳。

### 跨工件修改与长期事实治理

- 新增只读 `revision-governor` Agent 与 `revision_guard.py`。修改已提交正文、既有细纲/卷纲/总纲或设定前，必须先生成影响计划；只允许改计划内文件，闭环复核和摘要审批戳通过后才恢复续写。
- `_tracking-state.json` 扩展长期事实、关系清单和实体事实档案：身世、血缘、婚姻、传承、别名、唯一所有权、规则边界、权限与不可逆状态由单一结构化权威维护，Markdown 只作派生视图。
- 增加卷末顺序冷读、近章结构指纹、作者/读者双时间线和跨章期待债检查；仍有 S1/S2 冲突时不得开启下一卷。
- 递归部署复制增加 realpath/samefile 安全预检，避免 skills-only 项目把技能目录复制进自身造成无限嵌套。

### 声线保护与去 AI 味升级

- 至少五章可信接纳样本后可建立作品声线基线；作者可另行精选黄金声线样本。画像只做双向 advisory，不用统计均值自动磨平文风，样本过期时阻断继续使用旧画像。
- 新增确定性正文指标、近章结构漂移、正文—细纲连续照搬检查和盲测包；数值接近不直接判 AI，也不自动授权改文。
- 去 AI 味改为“证据分层 + 最小改动”，保护剧情事实、伏笔、人物声线和作者手迹；停顿标点按作品文风与场景功能判断，不再一刀切删除省略号或破折号。

### 中文正文文风卫生门

- 新增独立 `check-style-hygiene.js`，在语言门之后检查表情符号、颜文字、火星文、标点堆砌和不可见字符；不把 `？！`、`……` 等有功能的小说标点一刀切，也不借检测器改剧情。
- 默认使用“出版级纯中文”。作者可在每本书的 `设定/文风.md` 选择“对白弹性”“宽松复核”或逐类策略；逐字例外单独登记 `.style-hygiene-whitelist`，不与外语白名单混用。
- 长篇、短篇、去 AI 味、审查和 narrative-writer 统一按“语言门 → 文风卫生门 → AI 句式/退化/语义审查”执行；Claude、OpenCode、Codex、ZCode、OpenClaw、Reasonix 与 generic 模板同步。
- 新增跨平台回归测试，覆盖默认阻断、对白内允许、叙述区仍阻断、精确白名单和正常小说标点不误伤。

### 查询、研究与发布分权

- **story-explore**：只读查询一个授权作品的进度、角色、伏笔、时间线、设定和对标材料；输出产物版本引用，不写作、不访网。
- **story-research**：只查证公开来源，区分事实、证据等级与写作推断；不使用浏览器 Cookie/CDP、不绕过付费墙、不外发未发布全文。
- **story-release-package**：只把已通过发布级审查的 Artifact 整理成书名、简介、标签和章节清单；不生成封面、不导出、不登录或自动发布。
- **story-publish**：把已批准章节交给项目登记的本地适配器。番茄接入支持 preview、preflight、登录、存草稿、原位修改、立即发布和排期；保留线上全状态防重、草稿独立确认、`--confirm-live`、显式 AI 申报和失败后禁止自动重放。
- 发布关联 `.story-publish.json` 只保存适配器、解释器和工作目录，不保存 Book ID、Cookie、密码或 token；本书事实和机器路径不会打入通用技能。
- 四个 Skill 均增加安全/敌对输入回归用例，并为 Claude、OpenCode、Codex、ZCode、OpenClaw、Reasonix 与 generic 同步命令和路由。

### 数据分析与质量门

- 后台数据分析重组为 Phase 0–7：数据可用性、版本/窗口映射、完整漏斗、异常优先级、指标到文本下钻、因果假设和上线后验证；不再脱离指标树解释单点数字。
- 数据分析默认只提交可验证的改文实验，不直接修改正文或远端作品；结果未验证的改动不进入成功案例知识层。
- 完整质量门覆盖18个 Skill、多端适配、发布桥接、写作检测器、追踪/修改事务、Dashboard 与安装包 smoke。

### 版本与部署

- 产品版本升至 `0.8.0`；`story-deslop` 为 `1.3.1`、`story-long-write` 为 `1.4.1`、`story-short-write` 为 `1.0.1`、`story-review` 为 `1.1.2`、`story-publish` 为 `1.0.0`，`setup_skill_version` 升至 `1.2.19`，`agents_version` 升至 `36`。
- 仓库能力面从 v0.7.10 的14个扩展为18个 Skill；已部署项目必须重跑 `/story-setup`（Codex 用 `$story-setup`）并新开会话。
## v0.8.0（Dev 候选 · 2026-08-24）

本版新增第 15 个 skill：`story-grill` 采访式创作定稿，把世界观 / 角色 / 卷纲 / 细纲从「一次性生成」改成「逐项拍板」。

### story-grill：采访式创作定稿

- **25 条采访纪律**（多场实战复盘沉淀）：不确认不落盘、一次一题、候选带推荐+反方向+后果、先问根再列清单、整段输入逐条拆解入账、冲突当场亮出、一个候选只捆一个决定、模式与粒度不越层（卷纲每章一行功能、卷纲/章纲不写台词）、提案先行（先摆单元整卡/章骨架再问）、分段滚动+薄前置（验证关口决定前置骨架厚薄+种子清单防正文返工）、候选先过体量核算、候选不偏科单一爽感轴、作者层术语不硬凑世界内称谓、同一问题被重复=回答层级不对等。
- **断点续采**：每个目标一份采访记录（已拍板 / 待定 / 冲突登记），`{书名}/采访/_队列.md` 排程；新会话从「待定」第一项继续，已拍板项不重问。
- **四模式协议**（`references/protocols.md`）：世界观 / 角色 / 卷纲 / 细纲各自的依据文件、根候选、采访项表与密点追问清单；对标资产从 `设定/题材定位.md` 主对标书字段解析，缺失不阻塞、候选来源降级并如实告知。
- **落盘与下游**：终审含委托项清点与硬门（细纲情节点预算、卷纲结构坐标），落盘按 story-long-write 模板渲染；下游 grep 扫描后按「队列逐个采；机械性的直接改」处理引用。
- 纯对话流程，无 agent 依赖；无结构化提问组件的运行时（Codex / generic 等）用编号候选纯文本提问，纪律不降级。

### 路由与部署接线

- CLAUDE.md 模板与六端 AGENTS.md 模板（OpenCode / Codex / ZCode / OpenClaw / Reasonix / generic）路由表新增 `story-grill` 行；CLAUDE.md 模板文件结构新增 `{书名}/采访/` 说明。
- OpenCode / ZCode 新增 `story-grill` command；ZCode / OpenClaw / Reasonix / generic 的 skills 复制集经 `story*` 通配并入 story-grill；`story` 路由器新增「采访式定稿」意图行。
- README / README_EN Skills 表新增条目，各端计数 14 → 15。

### 版本与部署

- 产品版本升至 `0.8.0`，`setup_skill_version` 升至 `1.3.0`，`agents_version` 升至 `30`；追踪初始化门的 `TRACKING_REQUIRED_AGENTS_VERSION=28` 与历史兼容语义保持不变。
- 本版改动路由模板、commands 与 reference bundle；已部署项目需重新运行 `/story-setup`（Codex 用 `$story-setup`）并新开会话以获得 story-grill 路由。

## v0.7.10（Dev 候选 · 2026-08-12）

本版修复中文小说写到中途突然切成英文句段、且旧规则因“所在行中文占比不足 50%”而放过的问题。修复不依赖单句提示，而是收成生成、交付、续写三层语言门。

### 中文正文英文泄漏三层门

- **生成前语言锁**：普通长篇、短篇中文流程显式使用 `zh`，narrative-writer 与 solo/direct 回退路径都不得自行切换到英文；用户明确要求英文小说、海外发行时才走 `en` / globalize 契约。
- **交付前确定性深扫**：`check-degeneration.js` 增加 `auto|zh|en` 语言模式；`zh` 同时阻断纯英文句/段、连续英文片段和中文叙事里的裸小写英文词。扫描会先保护 URL、邮箱、Markdown 链接、行内/围栏代码、文件路径、扩展名、型号和大写缩写；外文人名、术语或确需保留的对白复用 `.deslop-whitelist` 精确豁免，不用子串泛化放行。
- **写后与跨章旧债门**：多端写后 Hook 对已落盘中文正文做语言检查，长篇写下一章前再扫上一章英文旧债；命中 blocking 必须先返修、复扫通过，不得带病交付或继续向后写。对话引号按实际命中位置判断，不再因同行别处有引号而整行降级。
- **Windows stdin 兼容**：确定性检测器增加跨平台 `-` 标准输入入口，直接读取 fd 0；POSIX 仍兼容 `/dev/stdin`，Windows Git Bash 统一使用 `-`，避免 MSYS 在 Node 启动前将 `/dev/stdin` 改写为盘符路径。CRLF 行号与 blocking 退出码保持一致。
- **Windows Hook 路径兼容**：Claude 写后正文网在 Git Bash/MSYS 下先确认正文仍属于项目，再进入项目根；原生 Node 以当前目录作安全边界，只从 stdin 读项目内相对路径，不再让 root/file 经过 MSYS argv 转换；修复书目级/项目级 `.deslop-whitelist` 被误判越界而漏读，同时保留“不读项目外白名单”的安全边界。

### 版本与部署

- 产品版本升至 `0.7.10`，`setup_skill_version` 升至 `1.2.12`，`agents_version` 升至 `29`；追踪初始化门的 `TRACKING_REQUIRED_AGENTS_VERSION=28` 与 v28 历史兼容语义保持不变。
- 本版改动 narrative-writer、检测器、多端 hooks 和 reference bundle；已部署项目必须重新运行 `/story-setup`（Codex 用 `$story-setup`）并新开会话。

## v0.7.9（Dev 候选 · 2026-08-12）

本版不再等待原上游补齐已知问题，在保留本仓库旧项目兼容和多端增强的前提下，把高确定性缺口做成可执行、可回归的本地领先能力。

### 追踪门与拆文格式稳定链路

- Claude 正文守卫采用双轨策略：新部署（`agents_version >= 28`）的普通长篇写作缺少 `追踪/_tracking-state.json` 时 fail-closed，先完成追踪初始化；旧版或无 sentinel 项目仍兼容放行。为保留本仓库的逆向导入能力，已有 `拆文库/{书名}` 的受控 `story-import` 迁移窗口继续按共享核放行；已有 state 的 schema、派生视图修订与跨章顺序仍复用共享核。
- chapter-extractor 的新任务优先走 `OUTPUT_MODE: json`，由确定性 renderer 校验 schema、枚举、单主题、连续情节点编号、引用上限和概要 Unicode 长度，再以同目录临时文件 + 原子替换渲染 Markdown；旧摘要不追溯重写。

### 去 AI 味与扫榜时间口径

- 正文检测增加“感官对象误作感知主体” advisory，捕捉“霉味先醒过来”一类高置信主谓失配；对话、直接引用、合法物理路径和有意拟人仍按语境复核，不升级成机械 blocking。
- 长短篇 7 个采集脚本统一捕获单一 run clock：文件头同时写 UTC 抓取时刻与和文件名一致的本地报告日期，避免两处跨午夜分别取时。

### 版本与部署

- 产品版本升至 `0.7.9`，`setup_skill_version` 升至 `1.2.11`，`agents_version` 升至 `28`。
- 本版改变 hooks、chapter-extractor / narrative-writer 模板与 reference bundle；已部署项目必须重新运行 `/story-setup`（Codex 用 `$story-setup`）并新开会话。

## v0.7.8（Dev 候选 · 2026-08-12）

本版逐项吸收原上游 [`3174916`](https://github.com/worldwonderer/oh-story-claudecode/commit/317491644d7666a535424174897ed6809b71c8f4) 与 [`fcec86e`](https://github.com/worldwonderer/oh-story-claudecode/commit/fcec86e4714b1c870f6c1305712651edf3c9201a) 的新增能力。合并按行为和契约移植，不整树覆盖：保留本仓库独立标识、版本轴、长篇热路径拆分、自研正文检测器、追踪事务、情绪/留存/连续性闸口及跨端适配增强。

### Bash 正文守卫与目录发现收敛

- Claude `PreToolUse` 的细纲前置守卫扩到 `Bash|Write|Edit|MultiEdit`，复用共享核识别重定向、`tee`、`touch`、`cp`、`mv`、`install`、嵌套 shell 与命令替换产生的正文写入目标；该能力是静态 best-effort 守卫，不冒充 shell 沙箱，共享核异常时明确告警并 fail-open。
- 新增 `merge-claude-settings.py`，按稳定 hook 身份迁移旧 matcher，同时保留用户 hooks、未知顶层字段与重复执行幂等性。
- Bash、共享 JS 与 Codex Python 的书目录发现统一限制为项目下 4 层，剪枝隐藏目录和 `node_modules`；`.active-book` 只在确证 symlink 逃逸时拒绝，并保留 Windows 中文区域下的可用性。

### 长篇扫榜采集补全

- 七猫大热榜新增 `--period day|month|all`，周期进入文件头和文件名；按 URL 直达并校验实际 active 周期，过滤分页器与页脚伪书目。
- 起点采集补齐字数、总推荐、签约与收费模式，取不到时明确输出 `[待补]`；起点与七猫简介统一截断为 100 字。
- 番茄、晋江、起点、七猫采集器统一对非法榜单/频道/周期参数快速失败，避免带错参数后静默采错榜。

### 拆文、审查与去 AI 味契约补强

- Stage 6 只读 `_progress.md` 的章节边界表，不再重新 grep 或自行推断切片；边界缺失/断裂时回到 Stage 0 重建。
- chapter-extractor 明确 `{}` 只是模板占位符，主题标签只填一个值、空字段写「无」、标签紧跟所属情节点，并在 spawn prompt 内联同一份格式约束和交付前自检，旧部署也能即时生效。
- 500 章以上长篇拆开「语义分块」与「处理批次」：前者组织叙事弧，后者按 10-20 章分派子 Agent；子 Agent 只回传不超过 8K tokens 的降维结果，主线程分层合并并按批记录 `_progress.md`，不再尝试把 50-200 章一次塞入上下文。
- `story-review` 新增 `.story-review/state.md` 跨批审查状态，继承未解决 findings，同时继续禁止直接修改正文、设定、大纲和追踪派生视图。
- 去 AI 味参考与 narrative-writer Gate B 增加「普通名词、常见动作和临时概念不用引号强调」，保留角色对话、逐字引用、书名/代号、场内消息/公告/系统播报及有语境支撑的讽刺强调；与本仓库既有 `quote-emphasis-tic` advisory 检测器闭环。

### 版本与部署

- 产品版本升至 `0.7.8`，`story-review` 升至 `1.1.1`，`setup_skill_version` 升至 `1.2.10`，`agents_version` 升至 `27`。
- 本版改变 hooks、agent 模板与 reference bundle；已部署项目必须重新运行 `/story-setup`（Codex 用 `$story-setup`）并新开会话。

## v0.7.7（Dev 候选 · 2026-08-10）

本版选择性吸收原上游 v0.7.5 的写作指令精炼，保留本仓库自研的情绪下限、错别字、规划记号泄漏、留存与连续性守卫，不做整树覆盖。

### 去 AI 味校准与提示词减负

- `story-deslop` 的自然文本基准不再规定「1-3 句为主」或固定无标签比例，改为按 beat 调节段落疏密：爽点/转折压短，推理/氛围/情绪链放长；补回逗号长句的句内节奏，并明确普通「说」低频使用可以保留。
- 五份 `anti-ai-writing.md` 将重复的 detector advisory 清单收敛为一条统一处置规则；命中仍须逐条结合上下文复核，不做同义词轮换或机械注水。
- `narrative-writer` 删除与 7 Gate、禁止事项、脚本复扫重复的审查/格式叮嘱，保留本仓库新增的留存、连续性、规划标记与题材边界，降低每章常驻提示词的注意力开销。
- 写作阶段移除「这五个字」一类具体字数表达校验，继续由审查侧负责；普通对话标签与冗余 AI 红线的源码修复纳入本次部署包。

### 长篇热路径拆分

- `story-long-write` 将只在开书时使用的 Phase 1-3（选题、设定、大纲）完整移入按需参考 `references/workflow-setup.md`；日更/单章写作只常驻路径约定、Phase 4-5 与参考索引。
- 搬移保留本 fork 的题材包、对标排除、细纲留存字段、追踪事务和连续性规则，并同步修正相关锚点与契约检查，不改变缺追踪 state 时的兼容策略。

### 版本与部署

- 产品版本升至 `0.7.7`；部署 payload 行为变化，`agents_version` 升至 `26`。已部署项目需重新运行 `/story-setup` 并新开会话。
- 本条目当前对应 Dev 包候选；正式 Release 仍须按 `RELEASING.md` 完成干净提交、跨平台 CI 与不可变资产复核。

## v0.7.6（独立仓迁移准备 · 2026-08-09）

本版把开发包与正式包分成两条受控渠道，并完成从 fork 仓蓝绿切换到同名独立仓之前的代码与发行准备。**本版只声明迁移门禁与发行契约，不表示远端仓库已完成改名或切换。**

### Dev / Release 分流

- 本地日常开发只生成带 commit SHA 和 UTC 时间的 Dev 包；可包含未提交改动，manifest 会明确标记 dirty，不得对外当正式版发布。
- Release 只能手动触发，必须是干净工作树、当前 `main` 的确切 SHA、同 SHA 的 Dev 和跨平台 CI 全绿，且版本面、CHANGELOG 与 annotated tag 完全一致。
- 正式包输出 ZIP / tar.gz、manifest 与 SHA-256 校验；稳定安装入口固定为 Release 资产 `oh-story-release.zip`，浮动仓库源仅作 Dev 渠道。
- Release 先创建 Draft，禁止覆盖已有 tag、Release 或资产；完成人工复核后才可对外发布。ClawHub 发布保持可选且默认关闭。

### 独立仓蓝绿迁移准备

- 安装、更新检查与发行链路收敛到 `qin1473692580-ux/oh-story-claudecode` 的固定 Release 资产，为旧 fork 改名、新独立仓接管原名后保持同一公开地址做准备。
- 迁移时以 mirror 保留全部 commits、branches 和 tags；远端改名、新仓创建、Release 复制与最终切换由独立的 cutover 流程执行，不在普通版本脚本中暗自修改远程状态。
- Stars、Watchers 和 fork network 属于 GitHub 仓库元数据，不写入 Git 历史或安装包；蓝绿切换时它们保留在旧 fork，新独立仓单独计数。

### 版本与部署契约

- 公开 bundle 版本升级到 `0.7.6`，五个安装器 / marketplace 版本面由统一脚本校验，禁止单点改号。
- `setup_skill_version` 升级到 `1.2.8`，`.story-deployed` 的 `agents_version` 升级到 `25`。本版包含部署模板、rules 和会话启动检查变更，已部署项目必须重跑 `/story-setup` 并新开会话。

## v0.7.5（fork · 2026-08-08）

三类确定性闸口落地：跨章连续性守卫、规划记号泄漏拦截、情绪与钩子下限。同时把追踪状态改成单一权威事务模型。**已部署项目必须重跑 `/story-setup` 并新开会话**——`agents_version` 由 23 升到 24，本轮改了 24 个部署产物（含四端 hook 核与 agent 模板），不重跑则新的硬拦截一条都不生效。

### 追踪状态改单一权威事务模型（破坏性变更）

`追踪/` 从「多个各自维护的 Markdown」改为「一个结构化权威状态 + 多个确定性派生视图」。

- `_tracking-state.json` 是唯一权威；`上下文.md`、`角色状态/{名}.md`、`伏笔.md`、`时间线/作者真相.md`、`时间线/读者已知.md` 全部由它渲染，**禁止手改**。
- 模型只提交一份语义 JSON，由 `tracking_commit.py` 校验、合并、渲染、原子落盘，不再分别 `Write/Edit` 多个追踪文件。
- 旧结构由 `init` 原样移入 `追踪/_旧追踪存档/`，不解析、不做兼容层。`story-setup` 不再部署 `上下文.md.tmpl`。
- 配套修掉六条会让用户卡死的主流程断链，其中最要紧的一条是**回炉备份被守卫打死**：`workflow-revision` 规定的 `正文/第X章_..._原稿_{日期}.md` 备份必然命中章号顺序校验，而回炉章号恒小于已提交章号，无解。另有两个只读 agent 被要求跑 Bash、旧项目迁移路径在日更与 story-import 之间来回弹。

### 跨章连续性守卫（本轮最要紧）

起因是实际反馈的最严重问题：上一章主角住学校宿舍，下一章骑车从家去学校；上一章主角的娘摆针线摊，下一章地痞掀的摊子变成卖菜的。用最小用例复现——两处矛盾 `commit` 成功、`check` 全绿，工具一声没吭。

根因是三层都漏：热上下文的角色行只有「身份｜状态｜目标」，看不到人在哪、手里有什么；全量快照有位置字段，但日更规则是「核心复用角色**若不在**热上下文才去读小文件」，主角必然在热上下文里，那条分支永不触发；提交时新快照整份覆盖旧值，不做比对。

- **位置与持有物进热上下文**：`render_context` 的角色行新增「位置：」「持有：」，按 60 字节截断（原样铺开 6 个角色最坏多 6KB，会顶穿 12288 硬顶）。
- **改动必须报旧值**：新增 `delta.continuity_changes`，`location` / `abilities_resources` 与库内不同时必须申报 `{name, field, from, to, reason}`，且 **`from` 要与旧值逐字相同**——这是这条守卫的关键，模型得先去读快照文件才写得出来，写对了说明它知道自己在改什么，此时是有意为之而不是漂移。申报了并未发生的变更同样拒绝。变更写进逐章记录的「跨章连续性变更」一节。
- **判定顺序无关**：持有物列表纯重排不算改动，否则闸口会为没发生的变化报错。
- **闭上 Claude Code 端的开环**：`guard-outline-before-prose.sh` 此前只有纯 bash 细纲检查，不调 `proseBlockReason`，「首建第 N+1 章前必须先提交第 N 章事务」这条顺序校验在本端从不触发——而它正是逼模型提交事务的那一环。实测跳章写第 3 章（追踪只到第 1 章）原本 exit=0 放行。
- `consistency-checker`（三端）新增「跨章位置/营生/道具漂移」检查项，定为 S1。原有的「角色位置是否合理」只查同一时间不能在两地。

### 规划记号泄漏拦截

规划层的临时标记被正文层照抄，是同一个根因下的一族问题。本轮收了实测零误报的全部类别：

- **章号引用**：`ch13` / `Ch.13` / `CH 13` / `chapter 13` / `chap13`。中文工程词表只收「第X章/本章/前文」，跑「她在 ch13 便学乖了」零告警，整段可漏进正文。
- **裸英文词**：`watcher` / `shadow` 这类。判据两层缺一就误报——整行以中文为主（CJK ≥50%）、词是独立全小写 ≥4 位且不接字母数字。先在真实语料量了误报风险：101 个正文文件里与中文相邻的拉丁串共 24 种 94 次，全是 PDF/USB/IT 大写缩写、DB-40/HZ-03/R66-7 编号道具、.pptx 扩展名、LABADMIN 账号名，没有一个是小写英文常用词。
- **剧情单元 ID / 结构字段名 / 压力级 / 规划文件路径 / F·E 式 ID**：逐类量了「规划文件出现次数」与「正文误报数」，只收零误报的。字母+数字旧伏笔 ID（B8/C5）规划里出现 1378 次但正文误报 7 处（撞 R66-7 这类材料牌号），**不收**。
- **进的是自动 hook 网，不是工作流步骤**：`story_hook_core.js` 的 `HARD_PATTERNS`（三份副本 + Codex 的 py 端同步），弱模型跳过工作流也拦得住。
- **生成侧同时补规则**：检测只解决「写出来能发现」，不解决「为什么会写出来」。查下来 story-architect（起名）、narrative-writer（写正文）、追踪模型三层对语言零约束，`watcher`、`placeholder_A` 都能注册成角色名。`character-basics.md` 新增「专名必须是中文，不留英文代号」；narrative-writer（三端）新增「规划层标记不得进正文」，与章号并列同一条红线。

### 新增 story-data-analyze（后台数据归因分析）

第 14 个 skill。用「分发 → 回访 → 章内」三层框架定位读者流失的真实位置：先看曝光到点击这一层，再看点进来之后的停留与完读，最后落到具体章节文本。按平台指标的官方定义计算，避免把「阅读比例」当成「用户留存」这类误读；断点确认后再映射回文本位置决定改哪里。

触发：`/story-data-analyze`、`/数据分析`、`/后台数据`，或直接说「为什么没人看」「读者为什么流失」「读完率掉了」。

配套把各端的 skill 计数从 13 更新到 14：marketplace 清单、六端 `AGENTS.md` 路由表、OpenCode / ZCode 两端的命令文件、以及五个适配检查脚本里写死的期望值。

### 情绪与钩子下限（新增两个闸口）

原有 4 个脚本 84 条规则**全是禁止型**，`grep floor|下限|至少` 零命中。禁止情绪标签却不设下限，最省力的通关解就变成干脆不写情绪——零情绪标签可以通过所有检查。实测已完本长篇：第 39–62 章情绪落点均值 0.97/千字，其余章 4.42，其中 8 章为 0。

- **`check-emotion-floor.js`**：somatic / impulse / sense 三通道 + 密度下限 + 零体温段 + 通道广度 + 精致反应复读检测 + 高压章失控点。词表只收贴身二字以上搭配——裸单字（压/空/干/沉）会把「压住付款」算成情绪落点，实测虚高一倍；计数用最长匹配不重叠，避免「攥紧」被「攥」和「攥紧」各计一次。阈值按 84 章实测分布标定。
- **`emotion-landing.md`**：情绪 × 强度 → 身体/动作/感官转译表。规则此前只说了不许写什么。
- **`check-hook-strength.js`**：把「第 1 章必须强 / 2-3 章强」和悬念三档下限从纯文档变成可机器校验。九类词表信号 + 章尾台词 / 否定式悬置两条结构判定。分级依据来自实测：只用最初五类词表时 84 章有 51 章判无钩子，抽查发现钩型是「手停在半空」「她还没看懂」「九点以前要到核验台」——词表漏了不是正文漏了；补齐后误报 51 → 31 → 18 章（21%）。因此正文章的 `ending-no-hook` 定为 advisory 待查清单，只有黄金三章是 blocking——硬门误报多了作者会学会忽略它，比没有闸口更糟。

### 撤销早先的规则软化

系统扫描全部规则行，检出 4 类「硬要求被改成软建议」，其中 2 类是同一失效模式：

- `hooks-chapter.md`：「第 1 章必须强」被改成「通常强，服从题材契约」。恢复硬下限，并明确题材契约决定钩子的**类型**不决定**强度**；「刺激通胀」「低压章可无硬悬念」从第 4 章起才生效。
- `hooks-suspense.md`：「过渡章至少 1 级 / 正文章至少 2 级 / 关键章至少 3 级」被改成「只在本章承担悬念功能时判断」「正文章通常 1-2 级」。加了自判豁免口且把正文章下限降了一档——中段文书 / 谈判章会自判为「不承担悬念功能」整体跳过。恢复三档硬下限。
- 另两类确认为真精炼、不回退：`reader-profiling.md` 保留了 3000 字节奏要求只澄清不必同类爆点；`story-review` 用「收一个 / 变一个 / 开一个」替代粗糙的 S2 规则。

### 其他修复

- **多端部署每次会话误报「参考资料包缺失」**：`target_cli` 含多端时 `references_dir` 是逗号拼接的多条路径，hook 把整串当单一路径做 `-d` 判断必然为假。改为逐条判、只报真正缺的；原有测试只覆盖单路径，所以这个 bug 从没被测到，补两个多端用例。
- **部署端探测自触发**：`skills/*/SKILL.md` 的 `metadata.openclaw` 被当成 OpenClaw 信号，但 13 个 skill 全带这个字段，导致 reasonix / generic 项目一律被误判成 OpenClaw；Reasonix 已部署项目探测不到；generic 无探测步骤。三端改按各自 `AGENTS.md` 模板的标题行区分，重部署以 sentinel 的 `target_cli` 为准。
- **导入作品与对标视图分离**：日更主对标解析补当前作品排除，反应式对标加载分支不再把 `对标/{当前书}/` 当权威对标读进来。
- **补回细纲未标字数时的默认兜底**（3000 字/章）：此前连同要消除的冲突项一起被删掉，删完之后正文没有任何无条件字数下限。
- `check-typos.js` 补「否定词 + 张声」7 条搭配（「没张声」应为「没声张」）。裸串「张声」不能收，会在「紧张声音」「夸张声调」「主张声明」上误报。
- `hook-type-repeat` 只在章号真相邻时判定。此前按「上一个非空文件」比较，中间夹一个零信号章就拿 N-2 冒充上一章。
- `--pressure` / `--position` 写明是整次调用生效、不是逐章判定，混合批次必须分组调用。
- 伏笔状态词表按协议归位：当前表只接受 `已埋 / 已回收 / 已过期 / 放弃`，未实际埋设的规划留在大纲。

### 验证

仓库 14 项：static-check、shared-files、skill-contracts（sh+py）、hook-regex-sync、hook-locale-safety、sync-assets、test-degeneration、test-ai-patterns、tracking-commit 31 项、tracking-workflow 14 项、dashboard 27 项、python-invocation、prose-net-parity（js↔py 逐字一致）、story-setup 部署检查 15 项——全过。

新闸口在已完本长篇 84 章 + 短故事 17 篇共 101 个正文文件上回归：章号引用、裸英文词、规划记号三类**零误报**。

## v0.7.3（fork · 2026-08-04）

同步上游 v0.7.2 之后的三个提交，并修掉本仓库自身积累的几处不一致。**已部署项目必须重跑 `/story-setup` 并新开会话**——`agents_version` 由 21 升到 22，不重跑的话拆文仍走旧模板。

- **跨端拆文降级路径修复（上游 #281，本次最要紧）**：Stage 2 串行降级原本要求主线程"按 chapter-extractor 方法论"处理，而 ZCode / OpenClaw / Reasonix / generic 四端本就不部署 project agents、必然走这条降级路径，却被指向一份它们读不到的文件——是个循环依赖。改为指向 `output-templates.md`（skill 自带 reference，四端都读得到）。同时：章节概要从"因为…所以…"因果链改叙事化、原文引用改精选（每章至多 8 条）、新增 P 行白描机械硬检查。
- **Dashboard 目录树按需加载（上游 #273）**：首屏只返回写作项目与拆文库根节点，展开时按需分页读取；深目录不再被首屏扫描深度剪掉。同时修复单文件结构的标准短篇工程（`正文.md` + `小节大纲.md`/`设定.md`）此前不被识别、进不了项目列表。
- **写作项目与拆文库节点预算隔离（上游 #268）**：此前两类共用一份 5000 节点预算且项目先扫，超大项目耗尽预算后拆文库即使存在也返回空数组，界面把"预算被另一类耗尽"呈现成"拆文库为空"。
- **更新检查链路修复**：`session-start.sh` 与 `/story` 查的是旧仓库名，GitHub API 返回 301，而 `curl -fsS` 不跟重定向，永远 grep 不到 `tag_name`——更新提醒从未生效过。改用实名并补 `-L`，全仓 22 处旧名归一。
- **版本号归位**：此前仍写 0.7.2，与上游同号但内容已不同，用户无从分辨手里是哪一版。
- **第三方作品名清理**：合并从上游带回的「盘龙」「江晨」，以及 `output-templates.md` 中出自《盘龙》的「林雷」（本仓库另外三份 chapter-extractor 早已改名，此处属内部不一致），统一换为中性夹具名。
- `check-current-skill-contracts.py` 不再把已删除的 `demo/` 列为扫描根。

自研内容一处未动：`check-typos.js` 前置错别字门、`export-for-platform.js` 发布导出、现实共鸣型/悬疑脑洞型题材包、Phase 5 质检硬性化、逐章质检进度表、留存节奏工程化。上游 10 个题材包全部保留。

验证：静态检查 13/13、契约检查全过、Dashboard 单测 27/27、e2e 16/16，另将上游 CI 独有的 12 项检查在本地逐条实跑通过。

## 留存节奏工程化（fork · 2026-08-01）

对标上游"语料驱动 + 主观规则确定性化 + 多端同步脚本化"的运营方式，把本 fork 的章节留存节奏（"收一个、变一个、开一个"）从纯文档升级为工程化约束：

- **参考文档纳入自动同步（点3）**：`hooks-chapter.md`、`plot-core-methods.md`、`hooks-suspense.md` 三份跨 skill 一致的方法论文档登记进 `scripts/shared-assets.json`（7 组/16 副本 → 10 组/24 副本）。以后改 `story-long-write` 源、跑 `sync-shared-assets.py sync` 即原子扇出全部镜像，不再手改多副本靠 CI 兜底。
- **大纲层硬门（点2·批末硬拦）**：新增 `skills/story-long-write/scripts/check-outline-retention.js`，校验细纲三留存字段「本章兑现（收一个）/状态变化（变一个）/章尾余势（开一个）」是否填齐；缺失或留占位即非零退出。接进 `story-long-write` SKILL 批末检查点，作为交付前硬门。只判字段填没填，语义质量仍归 `story-review`。
- **写正文前 hook 告警（点2·非阻塞）**：`guard-outline-before-prose.sh` 在写某章正文前，若该章细纲缺留存字段则打印提醒但放行（`exit 0`）。纯 bash、字节匹配，**不进 `proseBlockReason`、不动跨端阻断契约、不误伤旧格式细纲**；跨端 parity 测试与 7 项 CI 检查全过。
- 跨章语义问题（假钩子＝下一章撤回、刺激通胀＝跨章强度曲线）故意不做正则，仍留 `story-review` 审查 agent，避免误杀。
- 未 bump `agents_version`（保持 `21`）：均为 fork 本地增量，避免与上游版本号冲突。

## v0.7.2 选择性安全升级（fork）

- 合入 v0.7.1–v0.7.2 的自然句法与“电报体”治理、细纲防机械复刻、具体章尾落点、`trailer-summary` 检测、开篇同质化审查、扫榜部分成功语义，以及 hooks / adapters / browser-cdp 的可靠性修复。
- 保留本 fork 的章节留存节奏：“收一个、变一个、开一个”；强反转、硬悬念和爆点按结构节点分配，低压章允许无硬钩子，禁止假钩子与下一章撤回。
- 新增本地 Story Dashboard；自动化测试使用运行时生成的中性夹具，不依赖公开小说 demo。
- 未合入第三方 README、截图、演示小说或宣传入口；清理继承案例名与外部仓库链接，版本检查、安装命令和发布条件继续指向本 fork。
- `agents_version` 升至 `21`，`story-setup` 版本保持 `1.2.7`；已部署项目需要重新执行 `story-setup` 并新开会话。

## 仓库净化（fork）

- 移除从上游继承、并非本 fork 产出的公开样例文件及 README 展示入口。
- 清理对已移除样例的契约校验与历史展示性描述，避免将第三方内容误认作本 fork 产出。
- 安装后的版本检查与更新命令统一指向本 fork。

## v0.7.0 合并说明（fork）

2026-07-18 将上游 v0.7.0 合并进本 fork：上游新增的 ZCode/Reasonix 适配、剧情单元统一、去AI味闸口机器化、6个新题材包（世情打脸/民俗怪谈/悬疑/甜宠/双男主/沙雕脑洞）、submission-craft 投稿层、check-ai-patterns 6个新检测器全部并入；fork 侧的 check-typos.js 错别字校验、现实共鸣型/悬疑脑洞型两个题材包（题材包升至12个）、对话密度统计、反转规则消歧全部保留。此前 fork 自编的 v0.6.22~v0.6.24 版本号与上游撞号，已重标为 v0.6.22-fork~v0.6.24-fork（见下），此后 fork 版本一律带 -fork 后缀避免混淆。

## v0.7.0

> 多端适配再扩两家（ZCode / Reasonix）· hook 核统一到共享 node 核 + 六端 parity 锁 · 长篇「剧情单元」概念统一并接入拆书产物 · 去 AI 味闸口机器化（毒句式确定性检测 + 欠账门）· 契约体检与脚本加固

### 新增

- **ZCode 3.3.4 原生适配（#234）**：新增 `.zcode-plugin/plugin.json` 与根 `marketplace.json`，把仓库作为 `oh-story` plugin 暴露 13 个 Skills、13 个 Commands 和严格 JSON Hooks；`story-setup` 新增 `target_cli=zcode`，部署 `.zcode/skills` / `.zcode/commands` / `.zcode/hooks`，安全合并 `.zcode/config.json` 与根 `AGENTS.md`。无第三方依赖的 Node hook runner 覆盖 SessionStart 上下文/连续性恢复、PreToolUse 大纲守卫与 commit advisory、PostToolUse 正文轻量确定性网；非空 stdout 只输出 ZCode 接受的严格 JSON，异常写 stderr 并 fail-open。ZCode 3.3.4 不执行项目/plugin custom agents、无 `.zcode/rules`/PreCompact/SessionEnd，涉及专业 Agent 的 Skill 与 story-review 明确降级 solo/direct，不伪造平台能力。
- **Reasonix 原生支持 Phase 1（#238）**：新增根 `reasonix-plugin.json` plugin manifest（version 钉住 `skills/story/VERSION`）与 README 安装说明；Reasonix 扫描 `.agents/skills`（与 Codex 共用的 `skills/` symlink）发现 13 个 skill，`check-reasonix-adapter.sh` 守卫 manifest。项目级 `story-setup` 部署与 hooks 留待后续阶段，当前涉及专业 Agent 的流程走 solo/direct。
- **短篇题材风格包按平台语料重建（#231）**：`story-short-write` 题材风格包从 4 个扩到 10 个（新增世情打脸、民俗怪谈、悬疑、甜宠、双男主、沙雕脑洞），按七猫/知乎/黑岩/点众四平台真实语料重建开头模式、爽点密度、对话风格、情绪模式与结尾模式，并修正世情题材误路由。

### 改进

- **长篇「剧情单元」概念统一并接入拆书产物（#246）**：把「剧情条 / 循环卡 / 正式情节循环 / 剧情段」五个混用叫法统一为**剧情单元**（卷纲里记为**剧情单元卡**），字段 循环ID/循环节拍/… → 单元ID/单元节拍/…（「循环」只保留节奏义如爽点循环）。拆书剧情单元接入卷纲/细纲：卷纲剧情单元卡新增「对标剧情参照」，对标节奏迁移改以剧情单元为选段单位，细纲分批边界改为「一批 = 一个剧情单元」，拆文侧 `剧情/README.md` 新增「剧情单元清单」索引（存量书可机械补建）。旧版卷纲/细纲/拆文库无这些字段一律不阻塞、按字段结构回退读取，仅在补纲/改纲时升级。story-long-write 场景表新增「补纲/扩纲」入口与卷纲锁定定义。
- **读者契约 + 终局储备推进模型（#237）**：用「读者契约 + 终局储备」双层推进模型替代原「成长预算」，放开单章爽感，治长篇推进过快导致后期无可写；Σ 字数预算契约（密/疏预算、Σ∈[章目标, ×1.1]）不变。
- **去 AI 味闸口机器化（无状态，#246）**：写后正文网新增确定性毒句式检测（「不是 A 而是 B」全家族、声线反差、否定排比、预告收尾），落盘即自动扫描并推回命中；写下一章前新增「毒句式欠账门」（判据现算自文件本身，不落任何状态文件，node 缺失或解析失败一律放行）。该版发布时曾提供正文内 HTML 跳过标记；现行版本已删除这项绕过，交付正文中的 HTML 一律阻断，风格取舍也不得跳过语言门。`check-ai-patterns.js` 同步新增 voice-contrast / negation-parade / reverse-not-is / trailer-ending（blocking，经真人语料零误报校准）与 quote-emphasis-tic（advisory）。四端（Claude/OpenCode/Codex/ZCode）共享同一份判定，js↔py 逐字 parity 锁 + 引号占位对齐 check-ai-patterns.js。

### 重构

- **hook 核统一到共享 node 核 + parity 锁（#239 / #243）**：OpenCode 与 ZCode 收敛到同一份 `story_hook_core.js`（ZCode hook 564→198 行），Claude 的 4 个 bash hook 也把内嵌 python 收敛到该共享核（经 `story_hook_cli.js`），消灭此前唯一无守卫且已漂移的手抄实现；Codex 保留 python 实现，由 py↔js 逐字 parity 锁（`test-prose-net-parity.sh` A–E 层）钉住。补 node 缺失/损坏时的 fail-open 回归；大纲拦截保留纯 bash 兜底。
- **技能契约体检 + fail-fast（#242）**：新增 `check-current-skill-contracts.py` + `current-contract.json`，把版本锚点、Phase、schema、主产物路径与细纲必填项固化成 CI 契约，`agents_version` 成为运行时过期判定的唯一权威；对标主产物（`剧情/情绪模块.md` / `剧情/节奏.md`）缺失改 fail-fast，不再用旧产物静默降级。
- **仓库脚本加固（#233）**：共享文件/OpenCode 同步检查改只读 + 写安全，适配器生成器原子发布 + 异常回滚，新增四端真实 CLI 安装的兼容 workflow。

### 修复

- **Codex hook 空白 `.active-book` 首行当仓库根（#235）**：`.active-book` 首行为空时不再误把仓库根当活跃书目，对齐 bash oracle。

### 其他

- **去掉部署检查的文档措辞门禁（#240）**：删除「UPGRADING/README 必须写某句话」类脆弱措辞门禁，保留 `agents_version` 阈值等行为锚点。

### 发布准备

- 版本号升级到 `0.7.0`（`.claude-plugin/marketplace.json` + 根 `marketplace.json` + `.zcode-plugin/plugin.json` + `reasonix-plugin.json` + `skills/story/VERSION`）。`.story-deployed` 的 `agents_version` 本周期从 `17` 连续升到 `19`（#242 → 18，#246 → 19），`setup_skill_version` 为 `1.2.7`；本版含 hooks / agent 模板 / 项目规则模板的行为变更，已部署项目需重新运行 `/story-setup`（Codex 用 `$story-setup`）并**新开会话**获取，从 v0.6.22 升级重跑一次即到位。`UPGRADING.md` 新增 v18 / v19 条目，`README` / `README_EN` 版本说明收敛为最近 3 版（更早见 CHANGELOG）。

## v0.6.22

> 长篇题材正文提示卡 + 短篇投稿层 + 全套件文档瘦身（#226 / #227 / #228）

### 新增

- **题材正文提示卡（#226，合并 #222/#223/#224）**：`story-long-write` 新增 `genre-prose-cards/` 32 张番茄题材腔调卡 + 索引召回规范；写作时按 `设定/题材定位.md` 匹配召回单卡进写手，anti-leak 硬约束保证卡名/题材标签/置信度/条目/合规自评一律不进正文；narrative-writer 三端模板同步接入召回与按题材细化的文风指纹/Gate G 规则，chapter-extractor 模板新增 `chapter_formula` 逐章写法公式产物。
- **短篇投稿层（#227）**：`story-short-write` 新增 `submission-craft.md`——知乎盐选/小程序/番茄三路平台基调矩阵（视角、矛盾演进、章末钩子、结局质感）、导语门面单独打磨（四维骨架+黄金三角，150-220 字）、付费点卡脖子断点与反推法排细纲；`story-short-analyze` 拆解时顺带记录投稿层进拆文报告。合并前盲评 A/B 四维全胜（register +0.55、structure +0.58）。
- **deslop 任务卡点与比喻密度（#218）**：任务卡点只在改变信息/情绪/关系/代价/选择压力/伏笔/钩子承接时使用；新增 `metaphor-density-tic` advisory（像/仿佛/如同高密度堆叠检测）；朱雀定位为辅助信号，去 AI 味不越剧情边界。
- **generic Web AI 部署（#216）**：story-setup 新增 `target_cli=generic` 文件模式（复制 `skills/` + 通用 `AGENTS.md`，不声明平台原生 hooks/custom agents）；`story-long-write` 补通用环境 solo/direct fallback。

### 改进

- **长篇工作流防失控（#225）**：裸调用 `story-long-write` 不再自动进入正文/日更模式；开书流程默认停在大纲；日更批量有界；narrative-writer 只扩写细纲计划内情节点，不足时返回 `outline_underfilled` 欠账报告交主会话补纲；理顺 setup → import → long-write 的续写工程顺序。
- **全套件文档瘦身（#228）**：13 个 skill 系统审计后删除可证行为不变的冗余——逐字/同义重复、过期目录、失效行号锚、维护性注释、跨体裁死段、悬空指针，53 文件净 −32.9KB；同名副本组全部字节同步；Σ 字数预算契约、anti-leak、hook 锚点零触碰。
- **deslop 防检测器博弈（#220 / #221）**：吸收社区反 AI 思路但不做讨好检测器的硬规则；新增 `action-list-tic` advisory（监控镜头式动作链）；外部检测器明确为自检参考、不替代人工通读；恢复朱雀 AIGC 检测 CLI 致谢。

### 发布准备

- 版本号升级到 `0.6.22`（`.claude-plugin/marketplace.json` + `skills/story/VERSION`）。`.story-deployed` 的 `agents_version` 升级到 `17`、`setup_skill_version` 升级到 `1.2.6`；本版含 narrative-writer / chapter-extractor 部署模板更新（题材卡召回 + anti-leak + 大纲边界与 chapter_formula），已部署项目需重新运行 `/story-setup` 并新开会话获取。`UPGRADING.md` 新增 v17 条目，`README` / `README_EN` 版本说明收敛为最近 3 版（更早见 CHANGELOG）。
## v0.6.24-fork

> 基于 TikHub 知乎接口的二轮方法论实证：修正反转规则歧义 + 补规则怪谈生成方法

### 改进

- **`story-short-write` 执行规则2表述修正**："一个反转撑一篇"易被误读为"全篇只准翻转一次"，与三个独立爆款语料来源的"高频小反转"（约每800-1500字一次）表述冲突。经语料分析判定为尺度混淆而非方法论错误：核心反转（身份/动机级）一篇一个，小反转是每节的节奏燃料。规则改写为"一个核心反转撑骨架，高频小反转做肌肉"。
- **`genre-styles/悬疑脑洞型.md` 补"创作五步法"**：原包只描述规则怪谈的表面特征，缺生成方法。据实践者方法论文章（TikHub知乎接口抓取全文）补入五步生成法（先编暗线凶杀故事→加害者不可名状化→植入常识规则+暗示怪话→顺序颠倒主角入场→完善暗线逻辑）与"真规则原则"（规则必须真实、冲突来自不同身份适用不同规则、反对可篡改假规则）。
- 验证语料：TikHub知乎接口6组关键词搜索→29篇去重→11篇完整正文（含对真实盐选作品的逐篇拆解系列）。语料可信度已分级（其中一篇17000字"数百篇爆款分析报告"疑似AI生成——量纲混乱+无出处伪精确数字，仅作方向性佐证，具体数值不采信）。

### 发布准备

- 版本号升级到 `0.6.24`（`.claude-plugin/marketplace.json` + `skills/story/VERSION`）。无 agents/hooks 结构变更。

## v0.6.23-fork

> `story-short-write` 新增两个题材风格包（现实共鸣型 / 悬疑脑洞型），核心题材从 4 个扩到 6 个，补齐当前番茄短故事市场两大热门方向的空缺

### 新增

- **`genre-styles/现实共鸣型.md`**：原生家庭剥削 / 职场PUA反杀 / 彩礼陷阱题材包。用户实测发现内置写作方法论跟真实爆款短故事分析文章逐条比对后，题材覆盖有缺口——已部署的 4 个题材包（追妻火葬场/复仇打脸/总裁豪门/宅斗宫斗）没有覆盖"至亲/权力方系统性剥削+现实手段反制"这一大类真实热门方向。新包明确区分于追妻火葬场型：加害者是至亲/权力方而非爱人，情绪基调是道德愤怒+清醒抽离而非虐恋心死，反击手段是报警/起诉/曝光等现实工具而非净身出户式言情收尾。**证据强度已在文件开头显式标注**：技法总结部分有跨来源交叉印证，但引用来源中一处具体案例作者本人未能独立核实是否为真实已发表作品，已标注"未独立核实，仅供技法参考"，不作为真实原文证据使用。
- **`genre-styles/悬疑脑洞型.md`**：死亡游戏 / 规则怪谈题材包。基于番茄公开题材趋势接口验证"悬疑脑洞"为当前净上升的活跃大类目（120本书，上升29/下跌16），并核实到真实作品（《短故事系列之规则怪谈》，番茄小说，11.2万字17章已完结）验证其"关卡制合集"结构——每章独立场景+独立规则、共享世界观母题，是短故事规模化产出的一种真实存在的结构形态，此前 skill 未记录这种结构。同时明确本题材情绪基调（细思极恐的克制冷峻）与追妻火葬场型（直给宣泄）的实质差异，避免误用通用底座的情绪写法。
- **路由表同步**：`SKILL.md` 的 `genre_detected` → `genre-styles/` 映射表新增两行；「核心 4 题材」全文改为「核心 6 题材」（`SKILL.md` 内 4 处引用同步）。

### 发布准备

- 版本号升级到 `0.6.23`（`.claude-plugin/marketplace.json` + `skills/story/VERSION`，`story-short-write` 插件子版本 `1.0.0`→`1.1.0`）。本版无 agents/hooks 结构变更，未 bump `agents_version`；已部署项目下次写短篇时直接可选用新题材包。

## v0.6.22-fork

> 新增错别字校验脚本，插入 Phase 5 质检流程最前置的位置（先于风格/一致性检查）

### 新增

- **`check-typos.js`（长篇写作 Phase 5 新增第一步）**：新增独立的中文错别字/形近字/音近字校验脚本，收录高置信度的固定搭配误写词典（如"迫不急待"→"迫不及待"、"世外桃园"→"世外桃源"），不含依赖词性判断的虚词（的/地/得等），避免高误报率。所有命中均为 advisory，脚本从不自动改写，只报告疑似错字和常见正确写法，交由人工/agent 确认是否为项目里有意为之的风格化用词后再决定要不要改。定位为本批正文写完落盘后的第一个检查步骤，先于 `check-ai-patterns.js` / `check-degeneration.js` / `normalize-punctuation.js` 运行——错字不管文风如何都是错的，不需要等风格讨论完才发现。`story-long-write` SKILL.md Phase 5 与 `workflow-daily.md` Step 3 同步接入；`质检进度.md.tmpl` 新增对应表格列。

### 发布准备

- 版本号升级到 `0.6.22`（`.claude-plugin/marketplace.json` + `skills/story/VERSION`）。本版无 agents/hooks 结构变更，未 bump `agents_version`；已部署项目下次写作时直接使用新脚本即可，`质检进度.md` 现有行不受影响，新增章节起沿用新表格列。

## v0.6.21

> 短篇写作参考栈瘦身：删掉长篇继承残留，建立短篇专属 format/craft/deslop/题材包体系（#206）

### 改进

- **短篇写作 references 清理（#206）**：`story-short-write` 删除 13 个长篇继承残留参考（角色、长篇结构、通用题材读者、开篇、状态追踪等），避免短篇写作继续被长篇规则误导。新增短篇专属基础层：`short-format.md`（硬格式/段落/标点/正文契约）、`short-craft.md`（短篇叙事姿态、情绪直给+体感焊接、三维度揉进、密度控制）、`short-deslop.md`（短篇去 AI 味，只杀真 AI 腔，不杀情绪烈度）。
- **题材包接管短篇风格（#206）**：新增 `genre-styles/追妻火葬场.md`、`复仇打脸.md`、`总裁豪门.md`、`宅斗宫斗.md` 四个短篇题材包，把开头模式、爽点密度、对话风格、情绪模式、结尾模式收束到题材本地；冷门题材仍可降级读取 `genre-writing-formulas.md`。
- **短篇/拆文 AI 规则边界显式化（#206）**：共享 `output-contract.md` 明确拆文报告质量门仍走 `story-short-analyze/references/anti-ai-writing.md`，短篇成稿去 AI 味走 `story-short-write/references/short-deslop.md`，避免两套规则继续靠“本地 AI 腔规则文件”这种隐式短语耦合。
- **部署模板同步短篇例外（#206）**：`story-setup` 的 narrative-writer Claude/OpenCode/Codex 模板同步短篇题材包例外：短篇需要“情绪词 + 体感/动作焊住”时不强制改成纯动作外化，只清理空泛无体感的 AI 情绪总结。

### 发布准备

- 版本号升级到 `0.6.21`（`.claude-plugin/marketplace.json` + `skills/story/VERSION`）。`.story-deployed` 的 `agents_version` 升级到 `16`、`setup_skill_version` 升级到 `1.2.5`；本版含 deployed narrative-writer 模板与 reference bundle 更新，已部署项目需重新运行 `/story-setup` 并新开会话获取。`UPGRADING.md` 新增 v16 条目，`README` / `README_EN` 更新 v0.6.21 版本说明。

## v0.6.20

> 长篇大纲补强：对标节奏迁移（激活死链接）+ 章节定位与张弛（破"每章像短篇"）（#198）

### 新增

- **对标节奏迁移（#198）**：对标书拆出的 `剧情/节奏.md` 过去只喂 Phase4 逐章文风、从不回流卷级结构；新增「一级结构=对标书剧情单元 + 关键点法 + 对标节奏迁移 M1-M5」（`outline-structure-theory.md`），卷纲模板加「对标结构坐标」表，Phase3 卷纲定稿前读对标节奏回流（按归一化关键点 1/4·中点·3/4 换素材排进本卷，保留情绪链+功能位、禁照搬桥段，并比对「不建议模仿」就地修正对标硬伤）。缺 `节奏.md`/`情绪模块.md` 时走 `章节摘要 + 拆文报告` 降级路径（已用长篇结构化样本完成端到端验证）。
- **章节定位与张弛，破「每章像短篇」（#198）**：顶层「每章一视同仁——钩子+爽点+悬念」逼模型把关系/铺垫/过场章都写成强钩子短篇；改为按章在一级结构里的位置分六型定位（高压/推进/修炼试错/关系回收/低压生活/信息整理），低压/关系/过场章允许无显性爽点、弱钩子，但每章保留往下看的理由（番茄追读红线），并加「禁情绪母题扎堆」底线（连续多章同母题才是真正疲劳源）。定位可留空=退化为推进章，非硬配额、非新教条；压力级=爆发烈度，与情绪强度分两轴；占比按题材分档（番茄短平快高压可到 30%+）。SKILL.md 大纲四检升五检、顶层质量要求/爽点密度/step9/三处 QA 按定位放宽，story-architect spawn 注入「章节定位契约」，并修复 `agent-references/quality-checklist.md` 漏同步（deployed agent 审查时实读）。盲评（同一新章按旧/新规则各写一版正文）：旧版判「工业爽文/每章必须钩子的流水线产物」，新版「关系章作者型写法」，编辑判定新版明显更适合高潮后呼吸位；字数预算 Σ∈[章目标,×1.1] 契约不动，关系回收章加「≥1情感密点」更严下限。

### 发布准备

- 版本号升级到 `0.6.20`（`.claude-plugin/marketplace.json` + `skills/story/VERSION`）。本版同步更新 `agent-references/quality-checklist.md` 与 `outline-methods.md` 的章节定位豁免，并在 `story-architect` spawn prompt 注入「章节定位契约」——部署 agent 无需重部署即按新定位排/审大纲；未 bump `agents_version`（本版无 hooks/agents/agent 模板结构变更，agent-references 内容在新项目部署或下次重部署自然生效）。`README` / `README_EN` 更新 v0.6.20 版本说明。

## v0.6.19

> Codex CLI 适配 + OpenClaw 兼容（#186）· 自定义文风 `设定/文风.md` 优先于对标（#194）· 模型退化/工程词泄漏检测（#173）· 碎句号/长段落检测 + 破折号按功能改写（#188）· 正文兜底 + 跨批连续性确定性网（#195）· OpenCode 子代理模型自动配置降本（#191）· 细纲按字数预算根治欠字反复回炉（#187）

### 新增

- **Codex CLI 适配 + OpenClaw 兼容（#186, #189）**：`$story-setup` 部署 `.codex/agents/*.toml`（由 Claude agent 模板经 `generate-codex-agents.py` 生成）与 `.codex/hooks.json`；Codex 就地用 repo 时扫 `.agents/skills`（symlink 到 `skills/`，#189 加 symlink 守卫并记 Windows `core.symlinks` 坑）。补齐 OpenClaw skills-only 兼容（单行 frontmatter + `metadata.openclaw` + `story-setup target_cli=openclaw`），并加固 OpenCode/Codex 适配漂移守卫（`check-opencode-adapter.sh` / `check-codex-adapter.sh`）。
- **自定义文风优先于对标文风（#194）**：每章写作前先读 `设定/文风.md`，含实质内容即进入「自定义文风模式」——它作权威风格基（句长 / 软标点 / 对话潜台词 / 情绪交替），对标 / 拆文 `文风.md` 降为参考（原文锚点 + 句长兜底）；`narrative-writer` 文风指纹新增「来源」字段，用户新增/改 `设定/文风.md` 后用新来源刷新句长带快照、不再被旧对标永久压住（三端模板 + `上下文.md.tmpl`）。
- **模型退化 + 工程词泄漏检测器（#173）**：新增 `check-degeneration.js`（4 份字节同步），确定性检测弱模型退化——逐字复读/打转、末尾截断、占位/拒绝语（`作为AI`/`我无法续写`/`（此处省略）`/乱码 �）、工程词漏进正文（`细纲`/`情节点`/`本章`/`下一章` 等）；每条 finding 带 `severity: blocking|advisory`（blocking 即重写、tier2 章节/歧义词只提示，对话行里的 tier1 工程词降级 advisory）。接入 `story-long-write`/`story-deslop`/`story-review`/`story-short-write` 收尾复扫，`story-review` 子 Agent prompt 补「继承的开放项」做跨批连续性。
- **碎句号/长段落检测 + 破折号按功能改写（#188）**：`check-ai-patterns.js`（4 份字节同步）新增碎句号（连续短叙述句无呼吸）、长段落（>200 字按镜头断段）检测，与破折号按功能改写建议（打断→动作 beat/短句、拖长音→省略或动作、插入说明→逗号/冒号，不一律改句号）；每条 finding 带 `severity`，混合行（叙述 + 引号内物件）不再被一个引号整行豁免，`story-review` 指定 em-dash 归口 `check-ai-patterns.js` 并与 normalize 去重。
- **正文兜底 + 跨批连续性确定性网（#195）**：新增 deployed hook `check-prose-after-write.sh`（PostToolUse Write/Edit 落盘后跑硬信号兜底——截断、拒绝语/AI 自指、工程词泄漏、逐行复读、字数欠账），即使主会话漏跑确定性收尾也能兜住；三端（Claude/OpenCode/Codex）轻量网 parity 守卫，Codex 用 Stop 回合末 git 改动集扫描；跨批连续性在会话起点提醒续写断线 / 章节撞名。
- **OpenCode 子代理模型自动配置（#191）**：`$story-setup` 含 `target_cli=opencode` 时检测 `opencode models` 并按等级为各写作 agent 写入 `model:` 字段，避免低成本 agent 继承主模型造成高额消耗；逐级 AskUserQuestion 选择，支持自定义输入/保留现有/跳过，优先按 `opencode models --verbose` 的成本分级、关键词作回退。

### 改进

- **细纲按字数预算编排，根治正文欠字反复回炉（#187）**：细纲情节点序列改为按字数预算编排——每点标密/疏给预算（密 ≥250、慢镜头爽点 400-600、疏 ≈40、铺垫 120-150），各点求和 Σ 落在 [章目标, 章目标×1.1]；写后字数验证对照预算定位欠账密点、一次性重写到位，不逐点挤牙膏反复回炉，并补 > 章目标×1.1 的超预算收敛分支；调 `story-architect` 时 spawn prompt 注入预算契约并在接收细纲后校验 Σ。

### 修复

- **大纲守卫识别 Windows 盘符绝对路径（#184）**：写正文前的大纲守卫 hook 正确识别 `C:\\...` 形式的 Windows 盘符绝对路径，避免在 Windows 上误判正文文件路径。

### 发布准备

- 版本号升级到 `0.6.19`（`.claude-plugin/marketplace.json` + `skills/story/VERSION`），`.story-deployed` 的 `agents_version` 升级到 `15`、`setup_skill_version` 升级到 `1.2.4`——本版含 deployed hook / agent 模板 / Codex 适配变更，已部署项目需重新运行 `/story-setup` 并新开会话获取。`UPGRADING.md` 新增 v15 条目，`README` / `README_EN` 更新 v0.6.19 题词。

## v0.6.18

> OpenCode CLI 完整支持（#151）· 内置版本更新提醒（#173）· 对话机械化/论文腔修复（#171）· 续写文风漂移每章自检（#168）· 新名词锚点（#175）· AI 句式硬门槛与 detector 复扫（#166）· 封面平台尺寸裁剪兜底（#176）· Windows 中文系统 hook 字节稳定（#164）

### 新增

- **OpenCode CLI 完整支持（#151）**：新增 `skills/story-setup/references/opencode/` 适配层（`plugin.ts` 写正文前大纲守卫、13 个 command 包装、`AGENTS.md.tmpl`、`pre-commit.sh`、`opencode.json.patch`），`scripts/sync-opencode.py` 由 Claude agent 模板自动生成 opencode 副本并经 `.github/workflows/sync-opencode.yml`（check-sync）守卫；6 个写作 skill + story-setup 的 agent 检测同时兼容 `.claude/agents/` 与 `.opencode/agents/`，agent 参考路径解析增加 `.opencode/skills/` 步骤。
- **内置版本更新检查（#173）**：不新增 skill，把更新检查折进 `/story` 路由——主动「检查/更新版本」读 `skills/story/VERSION` 比对 GitHub latest release，提示 当前→最新 + Releases/CHANGELOG，由 AskUserQuestion 决定是否更新（只通知、不自动安装）；session-start 增加被动提醒（每 24h 至多一次、curl 5s 超时、全程静默兜底、`STORY_NO_UPDATE_CHECK=1` 可关，仅落后才提示）。被动提醒走 deployed hook，仅 Claude Code；主动检查两端通用。

### 改进

- **对话机械化/论文腔/不分场合修复（#171）**：`narrative-writer` 参考表接入 `dialogue-mastery`（按需读取），审查清单新增对话质量逐项（机械对话/角色科普嘴/说话不分场合）、新增「写完后对话自检」收尾步使对话检查每章必跑；写前意图确认（`story-long-write` 3.3 / `workflow-daily` 2.4）新增「③对话声线基线」按本章基调收敛（高压 beat→搞笑声线让位、信息型配角不当科普嘴、逐句承接对方情绪）；`story-review` Agent2（character-designer）新增对话三症状独立审查。`dialogue-mastery.md`（4 份同步）补「每句回应上一句情绪」「Gate G 同样管台词」「场合例外声线让位」。
- **续写文风漂移（逗号结巴体）每章自检（#168）**：`narrative-writer` 新增「写完后文风自检」收尾步，取目标句长带粗测本章句段长/碎句比，漂移即按目标带把碎句合并回中长句重写（以 `文风.md`/原文锚点为准，不模仿可能已漂移的上一章）；目标句长带快照钉进抗 compaction 的 `追踪/上下文.md` 新增「## 文风指纹」区（首次写作从 `文风.md` 快照填入、之后不变），自检优先据上下文指纹判漂，闭合长会话 compaction 后丢失文风路径的盲区。
- **新名词/设定首次出现给读者锚点（#175）**：`anti-ai-writing.md`（6 份同步）Gate G/模式8 自检后补反向制衡「删解释腔 ≠ 把读者读懵」——新名词/设定首次出现仍要靠角色动作反应/对话半句/场景物理后果一笔带出当下作用，不整段讲来历、也不甩零信息生词，并给「蓝晶」示例区分「锚 vs 解释」。
- **AI 句式硬门槛 + detector 复扫（#166）**：`narrative-writer`、写作 skill、review/deslop 流程把「先否定再肯定」翻转句式列为硬禁令（文风召回/对标模仿/Gate B 软规则都不能覆盖）；`story-deslop`/`story-long-write`/`story-short-write`/`story-review` 携带本地 `check-ai-patterns.js`，文件模式在预检/交付前 `node scripts/check-ai-patterns.js --check <正文文件…>` 复扫到 0；narrative-writer 无 Bash 工具时只报告已自检、不谎称已运行脚本。detector 收敛误报：`是`-类连词（只是/可是/于是…）、either-or「不是A就是B / 也是B」与句尾反问「…，是吗 / 是吧 / 是嘛」不再被当成翻转句式（4 份同步副本 + 回归用例）。
- **封面：强制收集笔名 + 平台尺寸由裁剪兜底（#176）**：`story-cover` Step 1 缺书名/笔名先 AskUserQuestion 补全、不留空；`GPT_IMAGE_SIZE` 降级为「目标比例提示」（实测多数中转/聚合代理忽略 size，对任意请求都返回约 2:3 竖图）；新增 Step 3.5 居中裁剪+缩放（crop-to-fill），不论出图比例都确定性裁成平台精确像素（番茄 600×800），不变形、不依赖代理是否认 size；提示词书名/笔名留中心安全区（inner ~85%）。

### 修复

- **Windows 中文系统 hook 字节稳定（#164）**：根治 GBK 区域编码两层坑——python stdout 恒 cp936（改 `sys.stdout.buffer.write`）；导出 GBK 下 gawk/sed/grep/bash 通配 mis-decode UTF-8（7 个 deployed hook 统一 `export LC_ALL=C`（python-safe 放置）、`common.sh` book-name sed 包裹、全角冒号改 `(：|:)` 交替、全角空格 U+3000 处理）。新增真 GBK 区域端到端 CI（ubuntu/windows/macos）+ 静态 locale-safety 守卫 + python `print()` 禁用。
- **字数统计错误（#170）**：修复字数统计；`narrative-writer` Gate E 增「具体字数表达校验」（禁止正文中未经脚本核验的「这五个字」式字数断言，改非数字表述）。

### 文档

- **精简 README OpenCode 注意事项（#179）**：README / README_EN 把 #151 引入的「OpenCode 已知差异」5 条 bullet 压成一行（安装发现 + 重启 + 首次自然语言触发 + 「部分 hook 行为有差异，详见 CONTRIBUTING」），实现细节统一回填 `CONTRIBUTING.md`（detect-gaps/session-end/validate-commit/browser-cdp ESC），指针名副其实不丢信息。

### 发布准备

- `CHANGELOG.md` 新增 v0.6.18 条目；`.claude-plugin/marketplace.json` metadata.version 0.6.17 → 0.6.18；`skills/story/VERSION` 0.6.17 → 0.6.18（更新检查锚点，须与 release tag 一致）。
- story-setup `setup_skill_version` 1.2.3 / `agents_version` 14（v0.6.17 之后已 bump，本次不变）。由于 templates/hooks/rules/references 更新（含 OpenCode 适配层、对话/文风自检、detector 复扫、被动更新提醒），已部署项目需重新运行 `/story-setup`，并在部署后新开 Claude Code 会话。
- canonical source 位于 `skills/**`、`scripts/**`、`CHANGELOG.md` 和 `.claude-plugin/marketplace.json`；根目录 `.claude/` 仍视为 ignored 本地部署镜像。

## v0.6.17

> 用户反馈专项：长篇细纲升级为章节蓝图（#162）· 语气标点谱系（#161）· story-setup v13 部署刷新 · 汇入 v0.6.16 之后的深度限知、正文元信息、拆文模块链、review 一致性、段落/主语节奏等修复

### 新增 / 改进

- **长篇细纲升级为章节蓝图（#162）**：`story-long-write` 的 `大纲/细纲_第XXX章.md` 保留旧字段（核心事件、目标情绪、章首/章尾钩子、爽点、字数目标），新增内容概括（起因/发展/转折/高潮/结尾）、情节安排（主线/辅线/事件线/感情线/逻辑线）、人物关系和出场顺序、情节细化、结尾设定和钩子。
- **日更与导入消费新版蓝图**：日更准备层会显式读取内容概括、多线安排、人物出场、代价/收益与章尾承接；旧版细纲缺新版字段不阻塞，补建/回填未知项统一写 `[待补充]`；`story-import` 只从证据反推新版字段，不编造副线或关系。
- **细纲蓝图上下游贯通（#162 下游细化）**：把已有 craft reference 接进日更写作/核对闭环，复用现有字段、零新概念——`内容概括` 发展/转折按 `plot-emotion-system` 倒推法做爽点铺垫（不铺=空洞）；`视角/信息差` 经 `出场顺序` 的在场配角放大成差异化反应（`plot-core-methods` 集体震惊）；`情节点功能标签` 即 `commercial-core-methods` 目的词，驱动展开/带过详略。落在 `story-long-write` 写前准备（3.3/2.4）+ 对照细纲核对（每条带修复动作），`story-architect` 模板同步叫法对齐；不新增字段/文件，旧细纲仍非阻塞。
- **短篇小节大纲轻量增强**：`小节大纲.md` 增加结构段/五段功能、人物/关系变化、因果/逻辑链、结尾承接/钩子等字段，但不套长篇完整章节蓝图，避免短篇流程变重。
- **术语白话化（去自造黑话，语义不变）**：把作者面向的晦涩自造/借用复合词换成白话——蓝图兑现→对照细纲核对、三维度织入→三维度揉进、镜头断段→画面分段、最简记忆包→本节速记、质量门控→质量检查、准备层→写前准备、角色位抽象→看成功能位、五重驱动→五项驱动、孤立情节兜底→散落情节兜底、结构物件→贯穿道具、三现编排→三次出现、few-shot→范例片段、目标函数→目标、字数探针→字数检查 等；保留 功能位/信息团/目的词/戏剧单元/疏密分配 等行业真实术语；跨 skill 字节同构副本同步，本地守卫全绿。
- **语气标点谱系（#161）**：writer references、`narrative-writer`、`story-review`、`story-deslop` 增加“标点服务语气/人物声线”的规则：质问用问号，爆发峰值少量感叹；犹豫/未尽/打断/拖长改用动作停顿、短句或换行处理，正文产物不再使用 `……` / `——`；同时明确禁止通篇句号化和随机标点堆砌。
- **story-setup v13**：`setup_skill_version` 升级到 `1.2.2`、`.story-deployed` 的 `agents_version` 升级到 `13`；`story-architect` 产出新版章节蓝图，`consistency-checker` 消费逻辑线/人物关系变化/出场顺序/代价兑现，session-start 对 v12 及以下提示重新部署。
- **v0.6.16 后已合入改进汇总**：包含写正文前细纲守卫与 subagent solo 降级修复（#148）、深度限知视角/去解释腔/情绪烈度（#147/#152）、正文中禁止章节元信息（#155）、副对标书数量放宽（#157）、story-review 推理型一致性检查（#158）、拆文→可复用写作模块链（#149/#156）、清理过期市场指导（#160）、段落/主语节奏自然化（#159）。

### 修复

- **skill 指令一致性（左右互搏收敛）**：统一 `story-long-write` 日更读取列表与 `workflow-daily.md` 中 `剧情/情绪模块.md` / `剧情/节奏.md` 的缺失措辞——明确 v12 新契约缺失停下修复、仅 legacy 回退，消除与权威「缺失文件回退」规则的冲突；`story` 路由的「查故事资料 / 查资料」改为先做轻量 agent 可用性检查，不可用时降级直接 Read/Grep 并标注 `Fallback: agent unavailable -> direct lookup`，不再无条件直接 spawn。
- **标点规范化器边界修复**：`normalize-punctuation.js` 对紧跟开引号 / 开括号（`「『（(“‘`）的 `……` / `——` 删空处理，修复 `「……你回来了。」` 被误改成 `「，你回来了。」`、`「……」` 被改成 `「。」` 的问题；句末拖长、数字区间、冒号落点等既有行为不变（4 份副本保持字节一致）。

### 发布准备

- `CHANGELOG.md` 新增 v0.6.17 条目；`.claude-plugin/marketplace.json` metadata.version 0.6.16 → 0.6.17。
- 由于 story-setup templates/rules/references 更新，已部署项目需重新运行 `/story-setup`，并在部署后新开 Claude Code 会话。
- 根目录 `.claude/` 仍视为 ignored 本地部署镜像，不作为发布源；canonical source 位于 `skills/**`、`scripts/**`、`CHANGELOG.md` 和 `.claude-plugin/marketplace.json`。

## v0.6.16

> 扫榜全平台健壮性实测修复：番茄书名全回退 `bookId:xxx` 修复 + 题材/标签扩采 · 点众/七猫/刺猬猫书名与作品页链接修复 · 黑岩错误态细分 · 晋江补详情页核心指标采集 · 全平台连通性自检/质量信号 · 拆解管道合法性语境 · 写作流程破折号过滤 · prompt-cache 优化

### Bug 修复（扫榜）

- **番茄扫榜书名全回退 `bookId:xxx` 修复**：根因是详情解码把整页约 20 本一次性同步 XHR 塞进一个 eval，撞 `cdp-utils.ab()` 的 20s 硬超时 → 静默返回空 → 每本回退 bookId。改为分批解码（每 5 本）+ 多策略解析（内嵌 JSON `bookName` / `<title>` / og:meta），并加连通性自检与「标题解析率 / 数据质量」文件头标注（#144）。
- **点众扫榜书名是 UI 文字/简介串 → 重写**：改为按 `bookId` 聚合 anchor 解析（书名取「书名+评分」anchor 去尾部 `X.X分`、简介取最长 anchor、作者/状态/字数从卡片文本），实测书名 10/10、作品页链接 10/10（#144）。
- **七猫 / 刺猬猫作品页链接几乎全失修复**：`extractBookUrls` 旧版按 bookId 取到的是排名数字 / 空封面 anchor 当书名导致回填失败；改为取最像书名的 anchor + 书名归一回填，实测链接 20/21、10/10；七猫频道 tab 点击失败自动重试一次（#144）。
- **黑岩扫榜错误态误报修复**：把「接口超时 / CDP 断」「401 未授权」「服务端错误码」分开报错，不再一律误报「认证失败」+ 套用 DOM 选择器话术；加书名命中率质量门，字段改名时拦截而非静默写 undefined（#144）。
- **拆解管道补材料合法性语境**：消除对用户自有作品的过度拒绝（#143）。
- **长篇写作流程破折号过滤**：自动过滤破折号 + 修正规范化器误伤合法破折号（#139 / #141）。

### 改进（扫榜）

- **晋江补详情页采集**：列表取书名 / 作者 / `novelid` 后进 `onebook.php` 详情页，用 `fetch + TextDecoder('gb18030')` 解出 `itemprop` 微数据（收藏 / 营养液 / 积分 / 字数 / 状态，公开指标无需登录）；受 `--top` / `--detail-limit` 控量，`--list-only` 可跳过（#144）。
- **番茄题材 / 标签扩采**：题材取详情页 `categoryV2` 首个 `Name`、标签取简介开头 `【…】`（番茄 SSR 无评分字段，已移除评分声明）（#144）。
- **全平台扫榜健壮性统一**：浏览器型脚本统一连通性自检（CDP 未起 / 被重定向 → 可操作报错，替代误导性「结构已变」）、复杂 eval 走 base64（消除 shell 转义隐患）、输出文件头加质量信号（链接 / 书名 / 标题解析率、详情命中率）（#144）。

### 性能

- **削减 prompt-cache miss**：`story-deslop` / `narrative-writer` / `story-long-analyze` 拆解管道的提示词缓存未命中优化（#142）。

### 说明

- 扫榜修复均经真站实测（隔离 headless Chrome 逐平台跑通）+ sandbox 测试（番茄 31 / 晋江 10 断言）验证；`cdp-utils.js` 未改动，跨 skill 双副本仍字节一致。
- 本地守卫（shared-files / static-check 等）全绿。
- marketplace metadata.version 0.6.15 → 0.6.16。

## v0.6.15

> story-import 框架修正（交付物＝写作工程，移除 `[导入反推]`）· 拆文契约/门控补强 · story-deslop/story-review 标点规范化（盐言「」保持有效）

### 改进

- **story-import（交付物＝写作工程）**：开篇与原则 1 明确「交付物是可续写的写作工程」——`拆文库/` 是工程的一部分（喂给 `对标/`）、非用完即弃的中间产物；Phase 1 新增「1.0 确认意图」，用户意图不明时主动询问「建写作工程 vs 只要拆文库分析」并分流（只要分析直接走 `/story-long-analyze`）。
- **移除 `[导入反推]` 约定**：删除 story-import 原「原则 3：标注导入来源」及所有 `[导入反推]` 标记/校验项，不确定字段统一改 `[待补充]`（`SKILL.md` + `structure-mapping-long/short` + `character-state-reverse` 同步）。
- **story-long-analyze 拆文契约补强 + 基调/主题标签枚举扩展**（#136）。
- **story-short-analyze 门控/计数口径补强**：情节节点计数口径明确（复合合并共用一个 N 编号、密度校验按最终 N 编号总数计）；Phase 7.1 AI 腔自检补源文豁免规则（跳过 `>` 引用行与表格原文直引列，只扫分析师本人措辞）（#136）。
- **banned-words 最毒句式补变体**：「不是A，（而）是B」标注「而」可省、省掉也算命中（6 份同步副本一并更新）（#136）。

### Bug 修复

- **标点引导纠偏（Issue #133）**：`story-deslop` / `story-review` 各自内置确定性 破折号/分隔线 规范化器 `normalize-punctuation.js`（skill 内复制一份、不跨 skill 引用）；盐言短篇「」引号保持有效、不被全局判错；写作 references 的 prompt 示例去掉「把 em-dash 节奏当首选散文模式」的教学。

### 工程

- **check-shared-files 守卫同名 script 副本**：跨 skill 同名脚本（如 `normalize-punctuation.js`）强制字节一致，防止复制副本漂移。

### 说明

- 同名共享文件改动均按 `check-shared-files.sh` 字节同步到全部副本；本地五道守卫（shared-files / python-invocation / story-setup-deployment / hook-regex-sync / static-check）全绿。
- marketplace metadata.version 0.6.14 → 0.6.15。

## v0.6.14

> 细纲后自动补全新设定/角色（防设定漂移）· Windows `python3` 跨平台修复（Store 占位程序 exit 49）· SessionStart hook 中文化 · 文档纠偏（README_EN / CONTRIBUTING）· 工程守卫加固（python 调用 / 语法 / 共享文件精度）

### 改进

- **story-long-write（细纲后自动建档）**：Phase 3 细纲段新增「细纲后设定补全」——每批细纲建完后扫描会复用的新具名角色/势力/关键设定，自动建 `设定/角色|势力|世界观` 档案 + `追踪/角色状态` 初始条目。按卷纲/细纲判断是否复用，一次性路人不建档；已存在按细纲增量补充、不覆盖；只填细纲已确定信息、留占位符、不杜撰。产物映射表补 `设定/角色|势力` 行；单章流程 step 11 增补「正文里首次引入的会复用角色」按同规则建档。（Closes #123）
- **SessionStart hook 中文化**：`detect-story-gaps.sh` 与 `session-start.sh` 面向作者展示的输出改为中文（保留 `[WARN]`/`[INFO]` 级别标记与 `/story-setup` 等命令名），降低非技术中文作者每次会话开始的理解成本。
- **dialogue-mastery 语言差异化表补全为 7 维**：原表只有 5 行，与同文件自查清单及 character-designer agent 写的「7 维差异化」矛盾；补上「身份影响措辞 / 进度影响态度」两维，4 个字节同步副本（long-write / short-write / agent-references / story-review）一并更新。
- **文档纠偏**：`README_EN` 安装命令补 `-g` 全局参数 + 全局/局部说明，短篇结构块纠正为真实文件名（`正文.md` / `小节大纲.md` / `拆文库/`，删不存在的 `References/`），对齐 `README.md`；`CONTRIBUTING` 把 CI 描述纠正为实际的 4 个守卫脚本 + `node --check`。
- **story 路由（多书切换）**：新增「切换/列出书目」意图与多书切换流程（扫描含 `追踪/`、`设定/` 的书目录，写回 `.active-book`）。

### Bug 修复

- **Windows 下 `python3` 触发 Store 占位程序 exit 49（修复 #121）**：真因是 Windows 上 `python3` 解析到 Microsoft Store 的 App Execution Alias 占位程序，在非交互子进程（Claude Code 的 Git Bash）里静默 `exit 49`，与中文路径无关。所有文档化的「跨平台字数统计」`python3` 调用改为解释器探测（`python3`→`python`→`py` 选可用者）；`validate-story-commit.sh` 的 `command -v python3` 守卫换成实跑探测（占位程序会让 `command -v` 误判存在）。（取代 #122）
- **agent 模板枚举漂移修复**：`story-architect` 情绪弧线对齐 emotional-arc-design（V形/倒V形/W形/递进/延迟满足/急转）、章首钩子改「按开篇策略选类型」、删残留玄学公式；`character-designer` 对话权力模式改 压制/反转/心死（对齐 dialogue-mastery）。

### 工程

- **跨平台 python 守卫**：新增 `scripts/check-python-invocation.sh`（禁止 `skills/` 里裸调 `python3`，覆盖 `-c`/`-m`/`<<`/脚本路径，放行探测列表与说明文字）与 `scripts/test-charcount-portable.sh`（构造中文路径 + 已知字数断言，`--stub` 模式塞入 exit-49 假 `python3` 复现 Windows 故障并断言回退到可用解释器）；`cross-platform.yml` 三平台接入，Windows 用 Git Bash 跑 stub 测试。
- **CI 语法守卫**：`cross-platform.yml` static-check 新增 `node --check`，覆盖全部 `*-scraper.js` + `cdp-utils.js` + `setup-cdp-chrome.js`（此前 0 覆盖，语法回归可直接进主干）。
- **采集脚本健壮性（7 个 scraper）**：`writeFileSync` 前补 `fs.mkdirSync(OUTDIR,{recursive})`（`--outdir` 指向不存在目录不再 ENOENT 丢数据）；裸 `main()` 统一包 try/catch + `process.exit(1)`；fanqie 额外补 per-category / per-channel try/catch（单品类/单频道失败不中断整轮）。
- **check-shared-files 精度提升**：`character-basics` / `character-design-methods` / `character-relations` 此前被整体豁免、漂移不报警；改为只排除 story-short-analyze 那份（带分析师视角 header 的有意分叉），其余副本仍强制字节一致，恢复对 writer↔writer 漂移的守卫。

### 说明

- 同名共享文件改动均按 `check-shared-files.sh` 字节同步到全部副本；三平台 CI 守卫全绿。
- `story-deslop` rubric 收紧仍在分支开发中，留待后续版本。

## v0.6.13

> write skill references 一致性修复 + 抽象概念可落地化（补真实网文例子 / 删黑话比喻）+ 同 skill 去重（指针化）+ agent 模板枚举漂移修复

### 改进

- **抽象概念可落地化**：两个 write skill 的理论 reference 把「只有定义没法照着写」的元概念补上具体网文例子或删掉空话——plot-emotion-system 提炼层级补「追妻文逐级抽象 + 换壳」贯穿例；plot-frameworks 故事构型补「萧炎打脸」例 + 小说四维自检改通俗四项 + 螺旋并线补可操作定义；style-commercial-theory（已改名）艺术化/极端化/代偿/观念错位/套路五写各补例；plot-core-methods 信息团 / 谜语人vs伏笔 / 升级三维度 / 金手指升华 补判据与例；emotional-arc-design 删「故事 = 情绪 × 世界」玄学公式、改三层情绪例；outline-structure-theory 选幕依据从悲剧体裁术语改按题材、删根/干/枝比喻列与八条线 placeholder；style-craft 删写意/神韵审美黑话；short genre-* 补基调自查/恋爱磨合/跨题材融合例并删修仙三境界等口号。
- **一致性修复**：短篇反转信息差阈值统一为 writing-workflow 三档（villain-and-reveal 改指针）；对话占比统一 45-65%（genre-writing-techniques 两处）；workflow-revision Step3 编号修复；SKILL 横切表 anti-ai-writing 括注改真实小节名 + 补「对话」行；long SKILL 两处锚点名对齐正文。
- **同 skill 去重（指针化）**：权力博弈对话（writing-craft→dialogue-mastery）、角色状态模板（artifact-protocols→state-tracking）、五幕式（plot-frameworks→outline-structure-theory）、阵营手牌法（plot-frameworks→plot-special-topics）各定单一真相源 + 同 skill 内指针，删重复块（净减约 130 行），不跨 skill 引用。
- **命名去误导**：`style-commercial-theory.md` → `commercial-core-methods.md`（全文讲卖点/商业策略不讲文风）；`format-and-structure.md` 标题「短篇格式规范」→「正文格式与小节结构」（承载全体裁通用排版硬规则，4 副本同步）。
- **F1 地图分层**：plot-core-methods 点明「新手村四势力（全量框架）vs 换地图三势力（精简版）」是分层而非矛盾，并提示换地图别丢变现/资源闭环渠道（3 副本同步）。
- **opening-design 短篇适配**：short SKILL 路由处注明「前3章」读作开篇首节~前1/3、七步法按目标字数等比缩放（不改字节锁定的 opening-design 本体）。

### Bug 修复

- **agent 模板枚举漂移**：story-architect 误导技巧「情感引导」→「情绪引导」、反转类型 5→7 补「认知/无反转」（与 reversal-toolkit 及拆文 `_meta.json.reversal_type` 契约对齐）；character-designer 关系命名「结盟型/权力型」→「联盟型/权威型」（与 character-relations 对齐）。

### 说明

- 同名共享文件改动均按 `check-shared-files.sh` 字节同步到全部副本；三道守卫（check-shared-files / static-check / check-story-setup-deployment）全绿。
- 暂缓项（需后续单独定方向）：`check-shared-files.sh` IGNORE 逻辑细化（character-* 在 write 侧已字节相同却被整体豁免，应改「按 skill 对」豁免，分类清单已备）、agent 模板少数 canonical-conflict 枚举（章首钩子7式 / 情绪弧线6种 / 语言风格5vs7维 / 对话权力模式）、agent 模板薄索引去重。

## v0.6.12

> 选题决策（开方）：扫榜→可行性判断→爆款原因假设→拆文回填 · references 按主题索引 + 检索可验证 · 女频长篇 playbook · 术语白话化（去自造比喻）· 工程守卫（CI 增检查 + 采集脚本健壮性）

### 改进

- **story-long-scan（选题决策）**：Phase 4 从「在对话里匹配」升级为产出持久的 `选题决策.md`——按「选题四步」给 2-3 个推荐选题（能爆的原因[待拆文验证] / 市场验证 / 差异化定位 / 可行性高·中·低 + 失败风险 + 验证动作 / 篇幅平台）。可行性按现有 `[数据稀疏]`/<15 样本门控封顶（样本不足不给「高」），内置知识模式一律「中」。方法见新增 `references/topic-decision.md`。
- **story-long-analyze（爆款原因回填）**：Stage 5 汇总报告产出后，若项目根有 `选题决策.md`，按题材关键词匹配回填对应选题的「能爆的原因」（引用本书 写法技巧/可借鉴套路/核心机制，标注为单本假设级支撑）；多匹配问用户、无匹配静默跳过、已填不覆盖。锚定 Stage 5 终态，不受 Stage 6（文风，失败容忍）影响。
- **story-long-write（消费选题）**：Phase 1 先查项目根 `选题决策.md`——存在则以可行性最高的选题为开书起点 + 看扫榜日期提示数据新鲜度；缺失则提示路径后回退原有选题提问。
- **story-long-write / story-short-write（按主题索引）**：两个 write SKILL.md 新增「按主题快速定位」横切主题索引（爽点/情绪/节奏/高潮/金手指/感情线/反转/人物/去AI味），每主题给一个权威文件 + 配套文件；爽点按「设计/翻盘/打脸/题材公式」意图分流。检索提升经 A/B 实测（带索引 vs 不带）。
- **story-long-write（女频长篇）**：新增 `references/female-audience-writing.md`——女频核心原则、文案结构、长线题材骨架、卷级感情节奏、多平台（番茄女生/起点女生/晋江/七猫）写法定位。
- **流程衔接补全**：story-setup、story-review 补「流程衔接」段（封面/浏览器工具等边缘 skill 不强加）；story `选题决策` 路由 → story-long-scan。
- **story-short-write**：`output-contract.md` 接入 Phase 2「对标上下文加载」+ 参考资料表（原为孤儿文件）。
- **术语白话化（去自造比喻）**：可行性灯→可行性高/中/低、开方/处方→选题建议、爆款基因→能爆的原因、粗/细格栅级→直述追踪粒度、逻辑闭环→前后能圆回来、状态语义→状态含义、新范式→新玩法、解构/原子事件→拆解/最小情节点、地图颗粒度→地图详略、好感度×关系阶段矩阵→对照表；`source of truth`→数据源、`Artifact`→产物；story-import `管线`→`管道` 统一。
- **README**：结构整理——list 化核心思路、前置项目文件结构、收拢知识体系段。

### 工程

- **CI**：`cross-platform.yml` static-check job 增加 `check-shared-files.sh`（跨 skill 同名副本一致性）+ `check-story-setup-deployment.sh`（部署完整性）守卫——此前仅本地运行，副本漂移可直接进主干无人拦。
- **采集脚本健壮性**：5 个排行榜采集脚本（刺猬猫/晋江/七猫/点众/黑岩）补错误处理——逐项 try/catch（单条失败不中断整轮）、页面结构变化时给明确「采集失败：页面结构可能已变」提示、中途失败已采部分仍落盘。纯 Node（fs/path/console），三端通用。

## v0.6.11

> story-short-analyze 输出契约 + Phase 7 门控验收 · 多对标书跨书召回（cross-book-recall）· write skill references 内容整理：反转类型对齐拆文枚举 + 跨书字段映射 + 去重瘦身

### 改进

- **story-short-analyze（短篇拆文）**：新增 `references/output-contract.md` 定义 analyze→write 输出契约——Stage→文件映射、`_meta.json` schema（含 `structure_counts`：beats/hooks/setup_clues/character_archetypes/reusable_structures/reversal_type）、下游消费规范。双副本与 story-short-write byte-equal，`scripts/check-shared-files.sh` 守护。拆文产物维持旧 3 文件名（拆文报告.md / 情节节点.md / 写作手法.md），不触及 story-short-write 既有读取。
- **story-short-analyze**：Phase 1 加字数探针（`<15000` 短篇 / `15000-20000` 灰区询问 / `>20000` 建议改长篇）+ lightweight resume（读 `_meta.json.last_stage_in_progress` + `stages_completed` 续跑）；题材识别扫不到时显式填 `genre_detected="通用"`。
- **story-short-analyze**：新增 Phase 7 门控验收——(7.1) 拆文报告 AI 腔自检；(7.2) `structure_counts` 数值/枚举校验（beats≥4 结构段、hooks≥3、reversal_type 在 7 枚举内）；(7.3) `output-templates.md` BLOCK 项扫描。`beats` 明确为结构段数（开端/发展/高潮/结局），情节节点 15-60 密度校验仍归 `情节节点.md`。`reversal_type` 枚举含「无反转」，甜宠/喜剧/报应型不被误伤（setup_clues 跳过阈值）。
- **story-short-analyze**：8 份 genre/character reference 注入「## 用作拆文标尺时」分析师视角 header（仅 analyze 侧分叉，`IGNORE_NAMES` 标注 intentional，不 cascade 进 writer）。
- **story-long-write / story-short-write（跨书召回）**：新增 `references/cross-book-recall.md`——项目根 `拆文库/` ≥2 本时启用多对标书跨书召回。三道防线：①副对标 `文风.md` 不读 ②角色/剧情/设定 模块只主对标 + 1 本同题材副对标 ③narrative-writer 输入只主对标。跨题材相关度由 agent 读「题材类型」字段自决（同题材/弱相关/不相关），不维护索引、不引入题材标号。长篇 4 个 + 短篇 2 个 HTML anchor 触发点，sync-source byte-equal 双副本。
- **story-long-write / story-short-write（references 内容整理）**：`reversal-toolkit.md` 反转类型 5→7，补「认知反转」（追妻/世情主力——全程恨结尾翻成爱）「无反转」（甜宠/喜剧/报应型，走甜度递进或报应兑现），与 analyze `_meta.json.reversal_type` 七值枚举字面对齐。`cross-book-recall.md` 加「拆文字段→写作参考」映射表（structure_counts 各字段回查对应 reference）。
- **story-long-write**：`narrative-units.md` 并入 `plot-emotion-system.md`（提炼层级零-四级 + 常见误区迁入，情绪模块/戏剧单元/卡片去重），减一份文件。

### Bug 修复

- 修复 story-short-analyze `beats≥4` 门控形同虚设——原注释标「情节节点数」但情节节点真实下限 15-60，门控永远通过；改为「结构段数」语义，阈值与定义对齐。
- 修复 story-short-analyze `reversal_type` 硬阻断会误伤无反转题材（甜宠/喜剧/报应型）——枚举补「无反转」并豁免 setup_clues 阈值。
- 修复 story-short-analyze 字数探针边界 `15000` 重叠（`≤15000` 与 `15000-20000` 都含 15000）——改非重叠 `<15000 / 15000-20000 / >20000`。
- 修复 cross-book-recall 触发条件与 `workflow-daily.md` 优雅降级口径冲突——主对标书字段缺失统一为「字典序第一本并提示」，不 fail-fast。
- 修复 story-long-write SKILL.md「五种反转类型」section-anchor 在 reversal-toolkit 改 7 类后静默失效——锚点同步为「反转类型」。
- 清理 story-short-write `style-craft.md` 孤儿（SKILL.md 0 引用、无 agent load；long-write 副本保留仍用）。

### 验证

- `scripts/check-shared-files.sh` 全过：output-contract.md / cross-book-recall.md / reversal-toolkit.md 各副本 byte-equal，0 mismatch。
- `scripts/static-check.sh` 13 skills 0 fail；`scripts/check-story-setup-deployment.sh` 通过（reversal-toolkit 3 副本含 agent-references 同步）；macos / windows / static-check 三套 CI 全绿。
- reversal_type 七枚举（视角/身份/动机/时间线/信息/认知/无反转）在 reversal-toolkit / output-contract.md / output-templates.md 三处字面一致。
- cross-book-recall 映射表字段名与 output-contract `structure_counts` 逐字匹配；narrative-writer agent prompt schema 零改动（`git diff` 确认）。
- 能力锚点回归：reversal-toolkit 原 5 类设置/揭示步骤未动；narrative-units 的「提炼层级」「戏剧性会磨损情绪不会磨损」「重构/微调」「常见误区」已进 plot-emotion-system；删 style-craft 前确认 short-write 0 live 引用。

## v0.6.10

> story-long-analyze 拆解管道修正 + 拆文产物按主题拆分 + 下游 story-import / story-long-write 同步对齐 · story-deslop rubric 收紧 + 禁用句式批量导入 · 对标书产物术语作者化

### 改进

- **story-long-analyze（长篇拆文）**：情节点下限统一到 10（原 SKILL.md 路由层与 chapter-extractor 校验层不一致：路由说 3-40，校验说 10-40——短章会被静默拆得过细或过粗）。5 处漂移位点全部对齐到 10-40。
- **story-long-analyze**：Stage 6 文风提取的句长/标点统计从「眼测」改为 `python3` 切句脚本（按 `[。！？]` 切句、桶化短/中/长句、统计标点密度）。Stage 6 由主线程跑，Bash 工具可用；句长 confidence 从 low 升到 high。
- **story-long-analyze**：Stage 4 拆为 4a / 4b / 4c——设定（世界观/金手指/势力）与 Stage 3 并行（数据源是 Stage 2 章节摘要 + 情节点，不依赖 Stage 3）；角色完整档案、角色关系串行依赖 Stage 3 合并后的角色实体。修正原并行图把「角色构建」放在 Stage 3 旁边的错误。
- **story-long-analyze**：概要.md 拆分两版——Stage 0 写 ~200 字 thin first-pass（基于章节标题 + 抽样开头/结尾），Stage 5 用完整剧情信息写 500-1000 字全书概要，覆盖 Stage 0 的首版。避免 Stage 0 在没读完全书的情况下硬凑高密度概要。
- **story-long-analyze**：新增 Stage 0.5 章节边界表，写入 `_progress.md`（`schema_version: 2`）。Stage 1/2/6 全部从该表取章节切片，不再各自跑 regex。旧 `_progress.md` 续跑时走 lazy migration——现场跑一次正则重建并写回，不破 `paused_after_stage1` 契约。章节正则补 `千` / `两`，支持 1000+ 章长篇。
- **story-long-analyze**：chapter-extractor 默认 haiku，质量校验失败（情节点 < 10、原文引用缺失、类型/基调超出枚举、角色名为昵称等 9 条自检）→ 主线程用 sonnet 重 spawn 一次。两份 chapter-extractor 模板（`.claude/agents/` + `skills/story-setup/.../templates/agents/`）内容对齐到自包含版本（不再引用 `output-templates.md`）。
- **story-long-analyze**：Stage 4 设定按主题拆分多文件输出——`设定/世界观/{背景设定,力量体系,地理,金手指}.md` + `设定/势力/{势力名}.md`，与下游 story-import / story-long-write 项目结构对齐，下游不再做 re-split。
- **story-import（已有小说导入）**：3.5 拆分步骤识别两种拆文库形态——`设定/世界观/` 子目录存在则 pass-through；只有单文件 `设定/世界观.md` 则走原 re-split 逻辑（早期拆文库或手动写的兜底）。
- **story-long-write（长篇写作）**：单章准备层读取路径从 `设定/金手指.md 或 世界观.md` 改为 glob `设定/世界观/*.md`，回退到单文件 `设定/世界观.md`、再回退 `设定/金手指.md`，全缺失则跳过不阻塞。项目结构文档同步更新到按主题拆分布局。
- **story-deslop（去 AI 味）**：rubric 全面收紧 + 从两份高信号来源 prompt（prompt_11257 / prompt_78650）批量导入禁用句式。Gate B 新增「不是 A，而是 B」「声音不大，却带着……」并把「如同」并入 仿佛 / 犹如 / 宛若 家族；新增「修饰词清扫」子块（形容词 / 定语 / 副词 / 指示代词 / 量词）；Gate C / D 把「重复语义」拆成 4 桶（形容词 / 近义词 / 含义 / 上下文主语）+ 加「多余场景 / 人物 / 物品描写」子块；Phase 4 报告加「字数协议」（原文 / 修订后 / 净变化 / 上限）+ 3 轮 stop rule + 「再检一次」尾检；Phase 4 明确文件路径模式——直接走 Edit / Write，对话里只 emit ≤200 字样本（避免长章节重发）；narrative-writer spawn 加 anti-recursion guard；明确「嵌入式提醒」模式仅 Phase 1+2。
- **story-deslop**：banned-words.md 新增「最毒禁用句式」表（毒级 ★★-★★★★★，仅来自两份 source prompt）；一级禁用补充 `如同` / `不容置喙` / `冰冷`；新增「书面腔→口语化」mini-table；新增「比喻分类」表（5 类，来自 prompt_78650）。anti-ai-writing.md 把「段落是否超过 3 句」改为网文段落规则（一句一段，≤4 分句，per prompt_78650）。6 份共享 reference 副本全部同步（涵盖 story-deslop / long-write / short-write / short-analyze / review / story-setup）。
- **story-setup / 日更文档（术语）**：Stage 6 产物在日更文档和 setup agent 模板里的称呼统一从「文风画像」改成 `文风.md`；把实现层的 metadata 语言换成作者向的「生成记录」契约。既有 agent JSON 字段保持兼容。
- **output-templates.md（小修）**：清掉 Stage 6 模板末尾的尾部空白，恢复 `git diff --check` 干净（writer-friendly 术语合并的遗留）。

### Bug 修复

- 修复 story-long-analyze 情节点下限漂移导致短章被过细切（路由层 3，校验层 10）。
- 修复 chapter-extractor 两份模板内容已经悄悄不一致（一份说「输出对齐 output-templates.md」，另一份说「不依赖外部模板」）。
- 修复章节正则 `第[一二三四五六七八九十百零0-9]+章` 对 1000+ 章长篇匹配失败的截断问题。
- 修复 story-long-write 日更循环读 `设定/金手指.md 或 世界观.md` 的扁平路径——拆文产物已经按主题拆到子目录后，这条扁平读取会 ENOENT 静默失败。
- 修复 story-deslop 英文触发词 `deslop` 与 `/oh-my-claudecode:ai-slop-cleaner` 冲突——删除该触发词避免误路由。
- 修复 story-deslop 综合判定规则 off-by-one：「五项 → 六项」（评估表实际包含 6 个指标）。
- 修复 story-deslop 「15% 上限」陈述与「分级删除上限 15/25/35%」不一致——统一改为「对应等级上限」。
- 修复 story-deslop Phase 1 报告的 排比 sample 归类错误（节奏 → 句式，对应 Gate B 而非 Gate D）。
- 修复 story-deslop 三遍法 ↔ Gate 的 1:1 映射叙述错误——实际是 overlap，重写为诚实的 overlap 表述。

### 验证

- F-codes（F1a/F1b/F2/.../F7）和 plan 上下文（`#F3-defer`）等开发期符号不外泄到 skill 文件——`grep -rn` 在 `skills/` 和 `.claude/agents/` 下 0 命中。
- 情节点下限：`3-40` 在 `skills/story-long-analyze/` 和两份 chapter-extractor 副本下 0 命中；`10-40` 在期望的 6 处全部命中。
- `python3` 切句脚本本地用真实中文小样本跑通：`sentences=6; short_lt15=66%; mid_15to30=33%; long_gt30=0%; avg_len=12; punct_density=15%`。
- 章节正则补全 character class 含 `千` + `两`：`grep -F` 在 `style-profile-generator.md` 行 55 唯一命中。
- 两份 chapter-extractor 副本 `diff -q` 空输出，byte-identical。
- 跨 skill 读取路径审计：story-long-write 已无扁平 `设定/世界观.md` / `设定/金手指.md` 单点读，全部走 glob + 回退链；story-import 既能 pass-through 新版子目录形态，也能 re-split 单文件版本。
- `_progress.md` 4 个状态值（`pending` / `paused_after_stage1` / `completed` / `completed_with_errors`）在 `pipeline-ops.md` 全部保留，无回归。
- `scripts/check-shared-files.sh` 全过（story-deslop 改动涉及 6 份共享 reference 副本，banned-words.md / anti-ai-writing.md 跨 skill 同步）。
- `scripts/check-story-setup-deployment.sh` / `scripts/static-check.sh` 通过；macos / windows / static-check 三套 CI 全绿。
- 「文风画像 → 文风.md」术语统一：日更文档与 setup agent 模板审计通过，既有 agent JSON 字段兼容性保留。

## v0.6.9

> story-cover 协议修复 + browser-cdp 同意握手 + story-review / story-setup 可靠性强化

### 改进

- **story-cover（封面生成）**：`images/edits` 流程改回正确的 `multipart/form-data` 形式（原 JSON-with-URL 仅在 yunwu 代理下歪打正着，对 OpenAI 直连必失败），文本字段用 `--form-string` 避免 `@` 前缀被误判为文件引用；自动版本号 `封面_v1/v2.png` 不再相互覆盖；落地 `.prompt.txt` 与 `.ref.txt` 旁注便于迭代；强制 `BOOK_DIR` / `PROMPT` 入口校验；`jq -n --arg` 拼 JSON 体规避中文/引号/换行的 shell 转义陷阱；`jq -er '.data[0].b64_json // empty'` 配合 `-s` 检查杜绝把 `"null"` 解码成 3 字节假 PNG；`jq`、`base64` 加入 `openclaw.requires.bins`。
- **story-cover**：删除已与 `references/cover-styles.md` 漂移的平台风格副本表，统一以参考文件为单一来源；新增 Step 1.5「题材判定」明确关键词命中 + 多匹配优先级 + 零命中默认都市的确定性规则；`API 配置` 段重写为环境变量速查表。
- **browser-cdp（浏览器操控）**：`setup-cdp-chrome.js` 在杀掉用户 Chrome 前先做明确的同意握手——TTY 走 readline 询问，skill 模式以 exit 3 + `NEEDS_CONSENT` 行回到 Claude Code 由 `AskUserQuestion` 询问，再以 `--yes` 显式确认。重排 `main()` 确保 Profile 复制在 Chrome 进程退出之后，避免 SQLite 写锁中复制导致 cookie 静默撕裂。
- **browser-cdp**：cookie 路径全覆盖（旧 `Default/Cookies` + 新 `Default/Network/Cookies` + `Login Data For Account`）；启动加固——端口校验、`--remote-allow-origins`、`--no-first-run`、`SingletonLock` 清理、超时后孤儿进程回收；新增 `--detect-only` / `--reset` / `--profile` 选项。
- **story-review（多视角审查）**：模式预检 + Agent 缺失/异常/过旧/启动失败的安全 solo 回退；reference 文件不可读时使用内置 rubric fallback；spawn 失败不再让 full/lean 半成品审稿继续；报告附带可机器校验的元数据。
- **story-setup（环境部署）**：sentinel v9 元数据 + 项目内 reference 路径双重校验；hook 包自包含化；新增 `scripts/check-story-setup-deployment.sh` 与 `scripts/check-hook-regex-sync.sh` 兜底回归。

### Bug 修复

- 修复 story-cover 在 `images/generations` 请求体中带 `response_format: b64_json` 的兼容性问题——`gpt-image-2` 始终返回 base64，该参数已被 gpt-image 系列拒收。
- 修复 story-cover 在 `BOOK_DIR` 未设置时静默落地到 CWD、`PROMPT` 未设置时报 `unbound variable` 等不友好行为，改为带说明的 `:?` 报错。
- 修复 browser-cdp 在不询问用户的情况下直接杀掉 Chrome 的破坏性默认。
- 修复 story-review 在用户项目尚未运行 story-setup 时直接失败而非降级 solo 模式。
- 修复 story-setup 短篇/长篇项目根目录解析在某些路径下不稳定的问题。

### 验证

- story-cover：双 bash block `bash -n` 全过；`jq -n --arg` 拼接含中文/引号/换行的 prompt 校验通过；`curl --trace` 证实 `--form-string` 不把 `@` 前缀当文件引用；端到端打 `yunwu.ai/v1`，文生图 2.9 MB / 图生图 3.1 MB 两个 1024×1536 PNG + 旁注文件齐全。
- browser-cdp：本地 fixture + Claude Code skill 模式 `NEEDS_CONSENT` 回环验证。
- story-review：tmux + Claude Code `/story-review` 单飞回退与 deployed-agent 满编 smoke 全过；3 个独立 read-only sub-agent 审查 + 1 轮 re-review 通过。
- story-setup：`scripts/check-story-setup-deployment.sh` / `check-hook-regex-sync.sh` / `check-shared-files.sh` / `static-check.sh` 全过；hook 模板 `bash -n` 全部通过。
- `claude plugin validate` 通过；GitHub CI：macOS / Windows / static-check 全绿。

## v0.6.8

> story-import 重构 + skill 自包含化 + 起点扫榜与 story-review 子 Agent 修复

### 改进

- **story-import（导入已有小说）**：按篇幅自动分流。长篇走 story-long-analyze 6 阶段管线 + 长篇结构迁移；短篇走 story-short-analyze + 短篇结构迁移（单文件 `正文.md`，不产 `追踪/`、`大纲/` 等长篇专属目录）。判定优先级：用户声明 > 章节结构 > 字数兜底 30000。
- **story-import**：长篇新增「角色状态反推」7 步算法，从拆书产物反推 `追踪/角色状态.md`，不重读原文。补齐 story-long-write 日更准备层依赖的角色状态文件，避免导入书永久走兜底分支。
- **story-import**：调用 story-long-analyze 时自动越过 Stage 1 停靠点，以「完整拆解、一次跑完、不要停下询问」模式驱动，确保 Stage 2-5 全套产物落地；停靠询问不透传给用户。
- **story-import**：skill 自包含化。原先跨 skill 引用 story-long-write / story-short-write 的 references（22+ 处 `../` 路径）全部清除——迁移所需模板（关系/题材定位/卷纲/角色状态）内联到 story-import 自己的 reference 文件，叶子引用文件（state-tracking.md、format-and-structure.md）以本地副本管理。

### Bug 修复

- 修复 story-review 子 Agent 读取 `quality-checklist.md` 等参考文件时按当前目录解析导致找不到的问题：story-review prompt 与 story-setup Agent 模板统一使用本 skill 内复制的 references 规范路径，并将 `agents_version` 升级到 v8 以提示既有项目重新部署。
- 修复起点中文网扫榜在 PC 站触发风控页时无法采集的问题：`qidian-rank-scraper.js` 默认改为移动端 SSR pageContext 抓取，并保留 CAPTCHA/CDP 回退。

### 验证

- story-import 篇幅分流、角色状态反推、跨 skill 引用清零均经独立验证；`scripts/static-check.sh` 13/13 PASS，`scripts/check-shared-files.sh` 0 mismatches。
- story-review / story-setup Agent 模板路径审计通过。
- 起点畅销榜实时采集成功并生成 Markdown。
- `node --check skills/story-long-scan/scripts/qidian-rank-scraper.js`
- GitHub CI：macOS / Windows / static-check 全绿。

## v0.6.7

> 拆书 skill 重构：长篇双模式合并 + 短篇去模式化

### 改进

- **story-long-analyze（长篇拆书）**：「快速 / 深度」双模式合并为单一拆解管道。「快速」不再是独立模式，而是管道跑完黄金三章（Stage 1）后的可停靠交付点——产出 `快速预览.md` 并询问是否继续全量拆解。确认后从 Stage 2 续跑，不重跑已完成阶段；`快速预览.md` 与终态 `拆文报告.md` 字段向上兼容。
- **story-long-analyze**：文档单一事实源。质量阈值、分块策略统一归 `material-decomposition.md`；运维内容（`_progress.md` 模板、错误处理、恢复机制）拆出为独立的 `pipeline-ops.md`。
- **story-short-analyze（短篇拆书）**：砍掉「标准 / 精细」双档，统一为单一全量拆解。双档在实操中无人遵守，连示范产出都没按标准模式生成。
- **story-short-analyze**：质量阈值收敛到唯一权威文件；管道阶段术语 `Phase 2-6` 对齐为 `Stage 2-6`，与长篇 Stage 体系一致；新增原文备份前置步骤。
- 黄金三章深度拆解产物由单文件拆为三个单章文件 `第N章_深度拆解.md`。
- 同步更新下游 skill：story-long-write、story-import、chapter-extractor agent 模板的拆书术语与文件名引用。

### Bug 修复

- 修复 `story-short-write` 指向「自检模式 / 拆文模式」的悬空引用——这两个入口在 story-short-analyze 中并不存在。
- 修复短篇拆书情节节点密度在三处文件给出不一致数值的问题，统一到唯一权威的字数分档表。

### 验证

- 长篇、短篇拆书各经独立验收，发现的问题已修复。
- 长篇新管道用长篇结构化样本的开篇 23 章端到端实跑，Stage 1 停靠点、断点续跑、字段向上兼容均跑通。
- 全仓旧模式术语（快速模式 / 深度模式 / 标准模式 / 精细模式 / 自检模式）零残留。
- GitHub CI：macOS / Windows / static-check 全绿。

## v0.6.6

> 日更续写稳定性 + 伏笔 hook 降噪

### Bug 修复

- 修复长篇 `/story-long-write 日更` 在多次会话后，同一批次内用户回复“继续”可能跳出 `workflow-daily.md`、直接进入正文续写的问题。
- 修复日更流程偶发绕过真实项目文件、依赖聊天记忆写作的问题：每章开始前必须确认读取本轮 workflow 内的细纲、上一章正文、上下文、伏笔、时间线和角色状态/设定。
- 修复 SessionStart hook 把正常开放伏笔（`未埋` / `已埋`）当成问题提示，进而诱发全量伏笔审计和 token 膨胀的问题。
- 修复 `workflow-daily.md` 中裸 `SKILL.md` section 描述被本地 static-check 误判为断裂 section 引用的问题。

### 改进

- **story-long-write**：日更批量写作中，“继续 / 续写 / 日更”统一解释为继续当前 daily workflow，不重新进入场景选择，也不跳过状态筛选和意图确认。
- **workflow-daily**：正常批量执行时不再逐章询问“是否继续”；仅在细纲缺失、章节号冲突、请求范围超过已有细纲、用户要求改大纲/追踪等真实阻塞时暂停确认。
- **伏笔处理**：日更流程只处理本轮新增、推进、回收的增量伏笔；全量伏笔审计只由 `/story-review` 或用户明确要求触发。
- **story-setup**：`agents_version` 升级到 v7，既有项目重新运行 `/story-setup` 后可获得新版 hook/agent/rule。
- **CI/脚本**：`check-hook-regex-sync.sh` 从静态正则覆盖检查升级为行为级 fixture 校验，验证正常开放状态不报警、`已过期` 和异常状态报警。

### 验证

- `git diff --check`
- `bash scripts/check-hook-regex-sync.sh`
- `bash scripts/check-shared-files.sh`
- `bash scripts/static-check.sh`
- GitHub CI：macOS / Windows / static-check 全绿
- tmux + Claude Code 场景实测：构造 42 章长篇项目，执行 `/story-long-write 日更` 写第43章，再回复“继续”写第44章；两轮均保持在 daily workflow，读取必需上下文/伏笔/时间线/角色状态，未触发全量伏笔审计。

## v0.6.5

> 写作去 AI 味密度修复 + 对标路径说明统一

### Bug 修复

- 修复 Claude/Opus 4.7 下旧“三层展开”提示容易诱导的叠加式描写：同一动作/情绪不再按发生、感知、反应拆成多段重复描写
- 修复三维度织入后一段到底的问题：新增镜头断段、手机阅读密度和输出前密度重排规则
- 修复 Windows + DeepSeek/Claude Code 组合中字数统计偏差：优先使用 Python 字符统计，`wc -m` 仅作 macOS/Linux 备选，禁止模型估算和 `wc -c` 字节数

### 改进

- **story-short-write / story-long-write**：正文写作改为“三维度织入”，并明确按新动作/新物件/新信息/新对话断段
- **story-deslop**：将“重复描写去重”纳入 Gate C/D，不再用专项门禁堆叠规则
- **story-long-write / chapter-extractor / story-long-analyze**：长篇情节点密度统一为 150-200 字/个情节点，每章下限 10 个、上限 40 个
- **story-setup**：agents_version 升级到 v5，narrative-writer 模板同步新版场景写法、段落密度和跨平台字数统计规则
- **story-short-write**：统一短篇 `对标/` 与 `拆文库/` 路径说明：项目根 `拆文库/` 为原始产出，短篇目录 `对标/` 为当前作品引用视图

### 验证

- `git diff --check`
- `bash scripts/static-check.sh`
- `bash scripts/check-hook-regex-sync.sh`
- tmux + Claude Code 场景实测：对比旧三层、三维度织入、镜头断段和密度重排后的段落/句长指标

## v0.6.4

> 产线思路统一 — 核心思路集成 + 文件系统 + 准备层

### 新功能

- 新增 **state-tracking.md** 状态追踪协议文件（双 skill 共享）：最简记忆包提取逻辑（当前状态/历史因果/世界约束）+ 角色状态快照格式

### 改进

- **story-long-write SKILL.md**：
  - 新增"核心方法"section（4 条原则：先定情绪、验证过的模式、模块组装、只加载必需信息）+ 情绪-题材对照表
  - Phase 1 首问从"写什么类型"改为"让读者什么感觉"
  - Phase 2 开头加入"从目标情绪出发"和"角色位抽象"引导
  - Phase 3 大纲三检升级为四检（首条为情绪交付），细纲新增"目标情绪"字段
  - Phase 4 准备层前加入方法引导，写作技巧表新增"情绪验证"行
  - Phase 5 从单一检查改为双维度（情绪交付 + 技术质量）
  - 文件结构图升级：`对标/` 新增角色/剧情/设定结构化子目录；`追踪/` 新增 `角色状态.md`
  - Artifact 映射表新增 4 行（角色状态、对标角色/剧情/设定）
  - 单章写作 step 2 上下文读取从 7 扩展到 11 个文件源（含 `拆文库/` 回退路径）
  - 准备层 3.1（状态筛选）+ 3.2（模块召回）+ 3.3（指令确认）
  - 步骤重编号 1-10 连续无跳跃
  - narrative-writer prompt 注入准备层输出
  - Step 9（更新追踪）新增 `角色状态.md` 更新
- **story-short-write SKILL.md**：
  - 新增精简版"核心方法"section（3 条原则，不与执行规则重复）
  - Phase 2 引用改为"从目标情绪反推剧情"
  - 创作三检替换为 2 步准备层（记忆+召回 / 指令确认）
  - Phase 3 前新增简化文件结构说明

### 文档

- README.md 项目文件结构全面更新（长篇对标/追踪、短篇结构、拆文库说明），README_EN.md 长篇结构同步

## v0.6.3

> 引用完整性修复 + CI static-check 增强

### Bug 修复

- **story-long-write**: `genre-writing-formulas.md` 引用了不存在的 `genre-writing-techniques.md`，改为正确的 `style-craft.md`
- **story-long-write**: `format-and-structure.md` section 引用 `设计任务第 4 步` 在 long-write SKILL.md 中不存在，改为 `Phase 3 细纲`
- **story-short-analyze**: 补充缺失的 `anti-ai-writing.md` 和 `banned-words.md`（从 story-deslop 复制）

### CI 增强 (static-check.sh)

- **Check 6 收紧**: `references/` 下的反引号引用限制在 skill 内解析，防止跨 skill 断裂引用静默通过
- **Check 7 新增**: 裸 .md 文件名检测（非反引号、非链接、非代码块），不存在的文件报 FAIL，存在的报 WARN
- **Check 8 新增**: SKILL.md section 引用验证（三级匹配：子串 → 空格前缀剥离 → 字符级 fallback），断裂的 section 引用报 FAIL
- 脚本注释更新，准确描述全部 8 个检查项

## v0.6.2

> story-short-analyze skill v2.1.0

### 新功能

- 新增 **material-decomposition.md** 短篇拆解方法论：情节节点提取、爆点分析、写作手法（POV/对话/时间/信息/意象）、节奏分析、人物功能评估、共鸣分析（9层）
- story-short-analyze 升级为三件套架构（SKILL.md + material-decomposition.md + output-templates.md），对齐长篇拆文体系深度
- 新增**故事核**提取（一句话概括核心梗）
- 新增**爆点性/话题性**分析
- 新增**共鸣分析**（9层共鸣：情感/价值观/经历/社会现象/文化/普世价值/哲学思考/情感深度/人物深度）
- 新增**人物分类**（主人公/主动人物/被动人物/功能人物）

### 改进

- 短篇拆文管道从模糊 Phase 描述升级为 5 阶段管道表（Phase 2-6，含输入/输出/完成标志）
- 情节节点提取：密度公式（200-300字/个，15-60个全文）、6种节点类型、情绪标记（-9~+9）
- 爆点分析：6维度（铺垫/积累/延迟/爆发点/余波/印象）+ 期待感分析
- 写作手法：POV策略（含切换检测）、对话手法（占比/潜台词率/模式识别）、信息控制矩阵、意象追踪
- 人物功能标签（7种）、内在矛盾提取、弧线记录、人物分类（主动/被动人物）、关系演变追踪
- 可选模块：同类对比、平台适配评估（知乎/番茄/七猫）、详细节奏分析
- 质量门控：情节节点覆盖≥90%、情感曲线100%、写作手法≥5项、人物100%、共鸣≥3层
- 精细/标准双模式路由
- 术语全面对齐行业标准（故事核/爆点/共鸣/主动人物被动人物等）
- 新增**拆解思路**章节：核心原则（故事核驱动/读者视角/可借鉴性/爆点为中心/共鸣决定传播）+ 分析顺序 + 每阶段核心问题 + 拆解心态
- 新增分析维度：套娃反转质量检验、伏笔式反转、称呼变化追踪、主题意象群、重读发现、弹幕/评论互动、反差萌、倒计时框架、双视角叙事、双主人公结构
- 新增报应设计细分（主角设局 vs 反派自毁）、甜宠/喜剧类五维替代维度（反差萌浓度+甜度曲线）
- 新增灵活分节说明、反转密度异常检测、BE结尾评估标准（意难平≥8）、期待感分析
- **术语去抽象化**：清理 9 个自造词（心酸双峰/甜度阶梯/弹幕元叙事/反差萌循环/隐性反转/被动报应自循环/意象系统/二次阅读设计/称呼操控式），回归已有概念和日常描述

## v0.6.1

### 新功能

- 新增 **chapter-extractor** 章节 Agent（Haiku）：客观白描铁律、动态密度公式（3-40范围）、100+项泛称黑名单（8类），支持并行章节提取
- story-long-analyze 管线重构：故事框架识别、两步法剧情聚合、3层置信度孤立情节兜底
- 管线鲁棒性：Stage 3-4 并行执行图、计数验证、completed_with_errors 部分失败容忍

### 改进

- 方法论深化：两阶段角色模型、别名4类分类、一人一实体原则、13种剧情类型、金手指8类分类
- 情节点密度从 8-15 扩展为 3-40 动态范围（150-200字/个）
- 新增智能分块（>500章）、关系提取改为从情节点提取、框架识别自检模板
- story-setup agents_version 升级到 v4（7 个 Agent）
- story-import 管道表同步更新

### 修复

- material-decomposition.md 目录名统一为中文（chapters→章节 等）
- output-templates.md 情节点密度修复（8-15→3-40动态范围）、孤立阈值同步
- SKILL.md 链接引用修正、质量门控指向权威来源（material-decomposition.md）
- 孤立情节兜底 output-templates.md 同步为3层置信度
- 全书概要长度对标 zenstory（300-600→500-1000字），补全长篇体系感描述要求
- SKILL.md 管道表 Stage 3 孤立兜底步数修正（4→6）

## v0.6.0

### 新功能

- 新增 **story-explorer** 只读查询 Agent（Haiku）：10 种查询类型（角色状态、伏笔、设定、时间线、进度、上下文加载等），被 story-long-write、story-review、story 路由集成调用
- 新增 **story-import** 逆向导入 Skill：4 阶段流水线（确认来源 → 深度分析 → 结构迁移 → 项目激活），将已有小说反向解析为标准项目目录结构
- story 路由表新增「查故事资料」和「导入小说」入口

### 改进

- story-setup agents_version 升级到 v3（6 个 Agent）
- UPGRADING.md 新增 v3 版本记录
- story-long-write、story-review、workflow-daily 统一 story-explorer 集成模式（部署检测 + 结构化 prompt + 回退机制）
- structure-mapping.md 新增势力/散落情节/悬念映射规则

### 修复

- structure-mapping.md 细纲反推表格格式修复（2 列 → 3 列 Markdown 表格）
- story-explorer context_load 增加备用逻辑（追踪文件缺失时扫描正文推断章节号）
- 统一所有调用点的参数命名为中文（项目目录/查询类型/查询参数）

## v0.5.0

### 参考文件操作手册格式重构（核心变更）

- 全 skill references 从「知识百科」统一转为「操作手册」格式：决策路由表 + 指令语气 + 质量检查清单
- 大文件拆分：character-design → basics + methods + relations；genre-frameworks → catalog + mechanics + readers + formulas；hook-techniques → chapter + suspense + paragraph；outline-arrangement → methods + conflict + structure-theory + rhythm；style-modules → craft + genre-modules + combat-face + commercial-theory；advanced-plot-techniques → core-methods + frameworks + special-topics + emotion-system
- 新增 writing-craft.md（306行）、format-and-structure.md（137行）、emotional-methods.md（179行）
- 13 个共享文件跨 skill (long-write/short-write/short-analyze/deslop) byte-for-byte 同步
- Agent 模板和 SKILL.md 索引全部更新为新文件名

### 新功能

- 新增 story-researcher 资料研究 agent（CDP 搜索+正文提取+多源交叉验证）
- 长篇写作新增场景路由（开书/日更续写/大修）+ 日更工作流 + 大修工作流
- story skill 路由表新增「查资料」入口
- story-review 审查流程新增可选事实核查路径
- static-check.sh 新增 Check 6：检测反引号行内悬空文件引用
- static-check.sh Check 5 增强：支持 `(subagent_type: xxx)` 格式匹配

### 改进

- 精简 story-short-write SKILL.md 22.8KB→13.7KB，新建 writing-workflow.md
- 长篇写作增加创作公式引用、分层摘要协议与扫榜新元素提取
- reference 文件拆分压缩 + 术语直白化

### 修复

- opening-design.md 恢复 6 个丢失知识点（鬼灭之刃范例/信息团排版/改进方向/创意正确展开/期待感三路径/卖点设计与验证）
- 全文件箭头风格统一（`-->` → `->`，21 处）
- character-relations.md `x` → `×` 符号修正
- story-outline.md 裸路径 → 全路径修复
- SKILL.md Phase 3 索引补全 genre-writing-formulas.md
- 9 项 bug 修复与改进（B-1~B-5/D-1~D-3/D-4）
- 悬空文件引用修复（artifact-protocols/agent 模板/publishing-guide）

## v0.4.1

- 新增 story-review 多视角对抗式审查 skill
- 跨 skill 去 symlink 化 + CI 一致性校验
- AI 模式适配 + deslop 量化 + 拆文格式指引
- 指令冲突修复（细纲策略、节长标准、反转百分比）
- 起点扫榜失效链接修复（新书榜拆分 + 三江 URL 迁移）
- grep 全角冒号匹配修复
- 补齐 banned-words.md + CI 增加 references 内部交叉引用检查
- 消除跨 skill 引用残留 + 同步共享文件差异

## v0.4.0

- 新增 story-setup 基础设施部署 skill
- 添加 skill 结构静态检查脚本 + CI 集成
- browser-cdp 跨平台支持（Windows/macOS/Linux）
- 长篇拆文 skill 多项改进
- 短篇拆文/短篇写作 skill 迭代验证改进
- 拆文输出统一到拆文库/{书名}/

## v0.3.0

- 新增 story-cover 封面生成 skill
- 添加 ClawHub marketplace metadata
- 扫榜脚本体系升级（5 平台采集 + 共享模块 + 安全加固）
- 采集脚本数据正确性修复
- 7 个 skill 流程衔接表中文化
- 交叉引用一致性 + 术语通俗化 + 4 个新参考文件

## v0.2.0

- 知识库整合打磨（文件合并/去重/去教程化/SKILL.md 修复）
- 长篇小说目录结构升级（编排/追踪目录 + artifact 模板）
- 扫榜能力增强 + 新增七猫采集
- 新增 CONTRIBUTING.md

## v0.1.0

- 初始版本：长篇/短篇写作、拆文、扫榜、去 AI 味、浏览器操控
- 用 52000+ 本真实数据增强知识库
