# workflow-chapter.md：单章正文工作流（Phase 4-5）

本文件为"写一章正文"的完整指引，从 SKILL.md 的 Phase 4、Phase 5 抽出：Phase 4 把一章写成隔离候选稿，Phase 5 在作者接纳之前把候选稿检查完，接纳后写入 `正文/` 并闭环追踪。「写指定章」直接按本文件执行；「日更续写」的批次与授权由 [workflow-daily.md](workflow-daily.md) 控制，每一章的写前准备与接纳前检查以本文件为准。

> 这些定义在 SKILL.md，本文件直接使用：「路径与术语约定」（对标书路径查找）、「裸调用与停靠点」（接纳边界、`review` / `auto`）、「面向作者的汇报」、「作者记忆」、「中文正稿契约」，以及顶部「运行环境兼容性」（子代理怎么派发）。产物放哪、何时读、文件缺失怎么办见 [project-files.md](project-files.md)。

**顺序由脚本排，不靠记步骤**：一章从建候选到追踪闭环，顺序由 `scripts/chapter_candidate.py` 强制。主会话反复运行 `scripts/chapter_candidate.py next --project {项目目录}`，只执行它打印的那一步（输出含 `step`、要运行的 `commands` 和原因 `why`），做完再运行 `next`。Step 标题后括号里的是 `next` 输出的 `step` 值（没标的 Step 接在上一步之后做），正文只写这一步里脚本替不了模型的事。命令被拒绝，或要用豁免、压力档、按书门禁配置、放弃候选、旧版候选时，读 [chapter-acceptance-and-doctor.md](chapter-acceptance-and-doctor.md)。

---

## Phase 4：正文写作辅助

### Step 1：检查细纲与章名

读取 `大纲/细纲_第{N}章.md`，并从对应 `大纲/卷纲_第X卷.md` 读取当前剧情单元（单元ID/位置、卷契约、本卷主推线/战果、终局底牌边界、风险等级）。细纲不存在，或缺少当前章节蓝图的必需字段时，**必须先补建细纲再写正文**，不允许跳过细纲直接写作。补建时参考卷纲中本章对应的事件规划和上下文，按 [workflow-setup.md](workflow-setup.md)「Phase 3：大纲搭建」的细纲模板补齐章卡 7 个字段、这章怎么演（情节点序列）、人物与信息差、结尾和写手单；无法从已有证据判断的字段写 `[待补充]`，不杜撰副线或关系。

章名从细纲读取。与既有章节同名或明显重复时，先按本章核心事件改名，并同步细纲标题与正文文件名。章名会绑定进候选的正文目标文件名，所以在建候选之前定好。

### Step 2：建候选工作区（`init`）

按 `next` 打印的 `init` 命令建精确一章候选工作区，把本章细纲、卷纲和其他决定本章有效性的文件（题材契约、相关设定）用 `--base` 绑定为基础指纹。narrative-writer 和主线程都只写该工作区里的候选正文文件，不直接写 `正文/`。

默认 `approval_mode=review`，去味审查总是全文。只有用户在本次任务明确授权自动定稿才用 `auto`，并把这句授权的含义写进 `--authorization-note`；`auto` 下可加 `--review-policy lean`（去味只审门禁标记的段落与开头结尾），批次最后一章加 `--batch-last`（去味必须全文）。

**上一章旧债门**：动笔前确认第 N-1 章没有未清的 blocking 毒句式、语言泄漏、HTML 标记或文风卫生污染。写前 hook 会自动拦；当前宿主没有写前 hook 时，按 SKILL.md「中文正稿契约」的检测顺序手动跑：先 `node scripts/language_gate.js 正文/第{N-1}章_*.md`，返回零后依次 `node scripts/check-style-hygiene.js --check --fail-on=blocking 正文/第{N-1}章_*.md`、`node scripts/check-ai-patterns.js --check --fail-on=blocking 正文/第{N-1}章_*.md` 与 `node scripts/check-degeneration.js --check --language=zh --fail-on=blocking 正文/第{N-1}章_*.md`。有欠账先清零，再进入本章生成。

### Step 3：读取上下文（`write`）

按本章需要读取下列材料。缺失时按各项说明和 [project-files.md](project-files.md)「缺失文件处理」处理，只有标了「如存在」的非主产物可以跳过。

可选快捷路径：按 SKILL.md 顶部「运行环境兼容性」检查当前宿主是否已部署 `story-explorer` agent，可用时一次获取上下文，任务正文统一为 `项目目录：{dir}\n查询类型：context_load\n查询参数：准备写第 {N} 章\n追踪状态：last_committed_chapter={check 的值}，state_revision={check 的值}`。

本书材料：

- `正文/第{N-1}章_*.md` — 上一章正文
- Step 1 已读的本章细纲（含钩子设计）与卷纲（当前剧情单元、卷契约与终局储备）
- `tracking_commit.py check` + `追踪/上下文.md` — `check` 无 ERROR 输出即通过，从它的紧凑 JSON 取 `last_committed_chapter` / `state_revision`，不把完整 state 加入 prompt；待回收伏笔取 `## 活跃伏笔`，角色当前状态取 `## 核心角色状态`，下一章硬承诺取 `## 下一章承诺`
- `设定/角色/{相关角色}.md`、`设定/势力/{相关势力}.md`（如存在）— 本章涉及的角色与势力（按细纲出场筛选）
- `参考资料/{topic}.md`（如存在）— 历史研究资料（由 story-researcher 产出）
- `设定/题材正文提示卡.md`（如存在）— 本书正文层题材卡；缺失不阻塞，在 Step 4 即时生成

对标书材料（都按 SKILL.md「路径与术语约定」的对标书路径查找；本书没有登记对标书时不读这一组，按 [workflow-daily.md](workflow-daily.md) 顶部「无对标项目」的口径处理）：

- `剧情/情绪模块.md` — 读者需求 / 情绪引擎、爽文套路框架、可复现模块
- `剧情/节奏.md` — 关键信息推进、情绪触动点、爆发节奏
- `拆文报告.md` — 对标参考
- `剧情/故事线.md` — 剧情单元索引，用于确定本章涉及哪些剧情单元
- `剧情/{相关剧情单元}.md` — 从索引中选择与本章相关的剧情单元文件
- `设定/世界观/*.md`（glob）— 从当前拆文产出的主题化设定中获取参考；目录缺失则记录缺口并跳过本项，不读取扁平历史路径
- `对标/{对标书名}/原文/第{N}章_*.md`（如存在）— 同位置章节参考

前两份是主产物：任一缺失就设 `missing_primary_contract: true` 并停止准备，修复动作见 project-files.md「缺失文件处理」第 3 条。

### Step 4：写前准备

三件事是核心方法在单章写作中的落地：筛选状态 → 召回模块 → 确认意图。

**状态筛选**：从 `追踪/上下文.md` 的 `## 核心角色状态` 取当前角色，从 `## 活跃伏笔` 取需回收/推进项，从 `## 下一章承诺` 取本章必须履行项，输出本节速记（格式见 `references/state-tracking.md`「本节速记」）。久别角色按名读取 `追踪/角色状态/{名}.md`；只有追查变化原因时才定点查逐章增量。续写状态卡或追踪状态不存在时按 workflow-daily.md「续写状态卡与追踪事务」的首次初始化处理，不手写替代文件。

**模块召回、题材卡与文风召回**：先答三问——① 本章目标情绪词？② 借鉴哪个参考文件的哪个技法？③ 用在哪些段落？答不出就先回读参考再动笔。第 ② 问按本章要解决的问题选一两份，不全读：

| 本章要解决 | 读 |
|---|---|
| 章首 / 章尾钩子 | `references/hooks-chapter.md` |
| 悬念编排、期待接力 | `references/hooks-suspense.md` |
| 段落内微钩子 | `references/hooks-paragraph.md` |
| 打斗、装逼打脸、爽点释放 | `references/style-combat-face.md` |
| 对话场景 | `references/dialogue-mastery.md` |
| 情感桥段、爽点与情绪升级 | `references/emotional-methods.md`、`references/plot-emotion-system.md` |
| 人物立不住、配角功能 | `references/character-design-methods.md` |
| 镜头、白描、视角、毒点 | `references/style-craft.md` |
| 卖点偏移、节奏拖沓 | `references/commercial-core-methods.md` |
| 细纲怎么演成场景、情绪落地、场景写法 | `references/writing-craft.md` |
| 段落与对话格式 | `references/format-and-structure.md`（小节结构只适用短篇） |

然后依次召回：

1. **情绪模块召回**：从 `{对标书路径}/剧情/情绪模块.md` 选出 1 个与本章目标情绪最贴近的 `selected_emotion_module`（读者需求、触发器、戏剧单元、可替换要素、反抄袭提醒）。
2. **节奏召回**：从 `{对标书路径}/剧情/节奏.md` 选出 1 条 `rhythm_reference`（关键信息 → 扩写技法 → 情绪触动点 → 爆发/冷却）。
3. **题材正文提示卡召回**：优先读 `设定/题材正文提示卡.md`；缺失则先读 `设定/题材定位.md` + `references/genre-prose-cards.md` 索引，按主题材精确匹配后只读取 `references/genre-prose-cards/` 中对应单题材卡（如 都市脑洞 / 豪门总裁 / 年代 / 双男主；低置信卡必须在意图确认标注低置信，并要求同题材对标校准），无命中再读 `references/style-genre-modules.md` 通用流派模块；只有 `设定/题材定位.md` 也缺失时，退回细纲和目标平台做低置信题材卡，并在意图确认写明。跨题材时主题材抽 3-5 条、辅题材抽 1-2 条，生成短 `genre_prose_card`（题材边界、核心逻辑、读者期待、核心爽点/情绪、正文落点、前中后期打法、节奏密度、场景颗粒、禁止漂移、本章取舍、卡片置信度）。题材卡只约束正文层题材味，不改细纲剧情、不覆盖 `selected_emotion_module` / `rhythm_reference` / `设定/文风.md`；只在内部校准取舍，正文里不得出现卡名/标签/置信度/条目/合规自评。
4. **写作方法分支解析**：从细纲提取 3-6 个场景标签，运行 `scripts/style_method.py resolve --project {项目目录} --scene-tag ...`。返回 A 时执行下面第 5、6 项的文风召回；返回 B 时把最多 8 条 `selected_rules` 作为 `compiled_method_packet`，跳过对标 `文风.md`、匹配章原文锚点和 `benchmark_style_load` 的文风部分，但仍单独加载 `剧情/情绪模块.md`、`剧情/节奏.md`、题材卡和 fresh 声音画像。显式 B 的 resolve/check 失败立即停止。
5. **文风召回**：先直接读 `设定/文风.md`（不经 explorer）：含实质内容（去空白 ≥200 字，或含 句长 / 标点 / 对话 / 锚点 / 笔调 小节且小节内有可执行约束：比例 / 例句 / 禁止或偏好描述）则置 `custom_style=true`、进入「自定义文风模式」，它作权威风格基（句长 / 软标点 / 潜台词 / 情绪交替）。A 分支把对标 / 拆文 `文风.md` 降为参考（锚点 + 句长兜底）；B 分支把 `compiled_method_packet` 降为参考，且始终不读取来源锚点。空 / 仅空白 / 仅标题 / 占位 stub（待办 / 待补充 / ___）视为不存在。没有自定义文风时，A 按对标书路径查找读 `{对标书路径}/文风.md`，多本对标书时从 `设定/题材定位.md` 读 `主对标书` 字段；A 未进入自定义文风模式且文风文件不存在则 fail-fast。B 直接使用已验证的 `compiled_method_packet`，不要求对标 `文风.md`。两条分支下情绪 / 节奏轴的 `missing_primary_contract` 都独立阻塞，自定义文风模式不豁免。
6. **A 分支匹配章节挑选**：仅 A 从 `{对标书路径}/章节/*_摘要.md` grep `基调：(紧张|轻松|悲伤|热血|爽|甜|温馨|恐怖|压抑|其他)`（全角冒号），按本章目标情绪挑章 K——多章同基调时选择规则：先看爽点类型是否接近，再看情节点数量/原文章节估算字数是否接近本章目标字数，最后取章节号最小者；必读 `{对标书路径}/章节/第K章_摘要.md`，若同章存在 `第K章_深度拆解.md` 则加读，否则回退黄金三章深度拆解/文风文件里的可借鉴技巧，不因非黄金三章缺少深度拆解而失败。B 跳过本项。
7. **结构化模块召回**：从对标的结构化子目录（角色/剧情/设定）中按本章情节检索相关模块；若与 `剧情/情绪模块.md` / `剧情/节奏.md` 冲突，权威文件优先，记录 `conflict`（优先级见 project-files.md「对标分析权威优先级」）。
8. **分支化输出**：A 输出"主对标召回摘要 + 副对标召回摘要 + selected_emotion_module + rhythm_reference + genre_prose_card + 文风召回指令 + 原文锚点片段引用"；B 输出"selected_emotion_module + rhythm_reference + genre_prose_card + compiled_method_packet"，不带匹配章、原文锚点、来源名或证据定位。**A 的多对标书召回**参 `references/cross-book-recall.md`：主对标提供文风、原文锚点与 selected_emotion_module / rhythm_reference；副对标/参考对标按阶段预算提供结构化摘要，不限制登记书目，不读取副书 `文风.md` / 原文，超过预算时裁条目不裁书目记录。

**快捷路径**：当前宿主已部署 `story-explorer` agent 时，可一次性召回文风/模块材料。

- 查询类型：`benchmark_style_load`；传入项目目录、章节号、目标基调/字数和爽点类型。
- 需要返回：`style_profile_path`、`style_profile_summary`、`selected_emotion_module`、`rhythm_reference`、来源路径、匹配章节、锚点片段、`gaps`。
- `gaps.missing_primary_contract` 为 true 时先按 `repair_action` 修复，不进入正文生成。
- explorer 不看 `设定/文风.md`：第 5 项的自定义文风判定仍由主会话自己做。

**意图确认**：综合细纲、本节速记和召回结果，用一句话写清本章意图。

- 新版细纲必须消费：章卡 7 个字段、这章怎么演（情节点序列及句末展开程度）、人物与信息差、结尾，以及写手单里的阶段位置、单元ID/位置、主角目标/关键选择、章首/章尾钩子（旧版细纲回退按内容概括、情节安排、人物关系/出场顺序、情节细化、结尾设定读取，不阻塞），并对照当前剧情单元的卷契约、本卷主推线/战果、终局底牌边界。
- **细纲优先边界**：正文只能展开本章细纲已有事件、人物、冲突、伏笔和结尾钩子；不得为了凑字或"更精彩"自造新主线、新角色、新反转、提前写后续章剧情，必要的过渡动作只能服务于细纲已列情节点。后续阶段真相、底牌、关系结论和终局矛盾不得因为章尾钩子提前泄露。反过来，细纲是"要发生什么"的契约、不是正文的形状：正文可自由编排叙述顺序、合并/穿插情节点，不必一个情节点一段、也不必按五段式顺写，把每个点演成场景而不是照抄概括语（见 `references/writing-craft.md`「从细纲到正文」）。
- **细纲语义去重**：同一要求在章卡、情节点、人物与信息差（旧版细纲回退时还包括五段式、情节安排）中重复，只算一个语义点；生成前合并，不把重复次数当强调，不沿用提纲原句逐项复述。比如多处都写"不带摄像机、先听完再决定拍不拍"，正文只通过一个自然动作或一句人物判断兑现，不能拆成「至于拍不拍，怎么拍…」「不带摄像机，不带采访灯」两轮说明。生成侧同理：细纲本身就不该重复——具体数字和台词只写在情节点序列，写手单以外全部写成跟作者口头讲这章的完整句子，全文 ≤ 字数目标×0.6（见 workflow-setup.md Phase 3「细纲长度与分工」）。
- 爽点出手前要有可指认的危机/期待铺垫；装逼/打脸/揭露章要写在场配角的差异反应。
- 高压/生死/悲痛节拍要收紧对话声线：搞笑担当让位，信息型角色不当科普嘴，对话逐句承接对方情绪。
- 检查任务卡点：本章如果有"办事被卡住"，它必须卡出信息、关系、代价、选择或伏笔变化；没有就不强补。
- 对白承担重要剧情功能（谈判、摊牌、试探、多人场）时，按 `references/dialogue-craft-moderate.md`「写前轻量对白卡」在内部列一张对白卡（结构见 `references/dialogue-scene-card.schema.json`），不落盘、不逐句规划。
- 契约风险检查：按 `references/reader-contract-and-progression.md` 判定 契约安全 / 需补强 / 契约破坏；若高光/收益被配角、机构或偶然性拿走且没有可见交换，先修纲再写。
- 例：「快节奏打脸——账单暴露→逼问→反证→公开代价；读者等了三章，这章必须一拳到位。」

### Step 5：资料研究（按需）

写作中遇到需要查证的外部事实（历史年代、地理方位、职业细节等）时，按 SKILL.md 顶部「运行环境兼容性」检查当前宿主的 `story-researcher` agent，可用时调用它搜索并输出到 `参考资料/`（使用当前平台的联网能力或只读 `browser-cdp` 路由，不调用不存在的 `WebFetch`）。agent 或联网能力不可用时，由主线程在可用能力范围内执行并明确证据缺口。研究完成后再继续写作。

### Step 6：写候选稿

按 SKILL.md 顶部「运行环境兼容性」检查并调用当前宿主的 `narrative-writer` agent；prompt 只传本章必需材料：

- 项目目录、章节、细纲文件、上一章、输出路径。
- 写前准备输出：本节速记、情绪目标、涉及角色、参考技法。
- 主对标/拆文路径、主/副对标召回摘要。
- `selected_emotion_module`、`rhythm_reference` 及来源路径。
- `genre_prose_card`（题材正文提示卡摘要，只含本章相关条目）。
- A 的文风路径、文风召回指令、原文锚点片段；B 不传这三项。
- 写作方法分支与 `compiled_method_packet`：A 不传；B 只传本章命中的抽象规则，不传整包、来源名、证据定位或语料原文。
- 作者习惯（有作者记忆时）：SKILL.md「作者记忆」查询返回的 `lines` 原样传，标明是低优先级倾向；没有就写「无」。
- 已接纳正文声音画像摘要（画像存在且 `scripts/voice_profile.py verify --project` 为 fresh 时）：只传本章相关漂移项和早期/近期范围，不传全量逐章统计；画像缺失或样本不足不阻断写作。
- 阶段位置、本章结构公式、本章可释放信息、本章禁止提前释放信息。
- 字数目标、情节点预算、格式硬约束。
- 语言契约：`language=zh`，按 SKILL.md「中文正稿契约」。
- 细纲优先边界：只展开本章细纲，不自造新剧情；细纲约束"发生什么"而非正文形状，允许合并、穿插或局部重排情节点，不得一个字段/情节点机械对应一个段落；只允许逐字使用 `复沓锚句` 登记内容。若字数目标靠现有情节点无法达标，返回 `outline_underfilled` 欠账点，由主会话补纲/确认后再写。

不把本文件整套规则复制进 prompt；细节以已加载 references 和 narrative-writer 模板为准。agent 输出写入本次候选运行目录中的候选正文文件。agent 未部署时由主线程直接写候选稿，同样只写候选文件。

主线程自己写、或审写手交回的稿时，守住两条：

- **第 1 章开场**：如果以内心戏、设定认知或独处开场，必须先把内心变化外化为可见事件（决定、误判、对话、物件变化、外部压力），再按字数目标展开；不得用大段心理独白凑字。第 1 章低于目标，或正文代入感/推进感偏薄时，优先回到细纲补有用子事件、对话交锋或选择代价，不补解释性内心戏。
- **正文元信息隔离**：`章节：第{N}章`、`上一章：正文/第{N-1}章_*.md`、`匹配第K章`、`细纲文件` 等只用于定位材料。第X章、上一章、本章、前文、后文、伏笔、细纲、读者和英文章号缩写这类写作工程词，不进标题行以外的正文；需要承接前文时，改成角色能感知的事件锚点或相对时间，例如"比第一章那三秒开火更疼"写成"比那三秒开火更疼"。例外：角色在故事世界内真实阅读/讨论"第X章"文本，或真实身为作者/读者并谈论读者身份。

### 写作技巧提醒

| 场景 | 技巧 |
|------|------|
| 开篇 500 字 | 必须有钩子，不能从天气/风景开始（除非反差极大） |
| 对话 | 推进剧情或揭示性格，不能只为了凑字数 |
| 打斗 | 不要流水账，写策略和反转，不写「你一拳我一脚」 |
| 日常 | 日常要有人物互动和伏笔，不能只是「吃饭睡觉」 |
| 任务卡点 | 角色办事被卡住，必须卡出信息/关系/代价/选择/伏笔变化；删掉无损就压缩或删除 |
| 爽点释放 | 铺垫要充分、释放要干脆，读者等得越久释放越要爽 |
| 爽点密度 | 高压/推进章每 3000-5000 字一个「爽」的情绪节点；低压/关系/修炼/信息整理章不强求，但每章仍要有往下看的理由（见 `references/outline-structure-theory.md`「章节定位与张弛」） |
| 公式约束 | 参考 `references/genre-writing-formulas.md` 中的创作公式 |
| 章尾 | 每章结尾都要有让读者想翻下一页的东西 |
| 情绪验证 | 写完每章回头检查：读者到这里应该感受到什么？感受到了吗？没感受到 → 按章节定位补：高压/推进章补冲突或钩子，低压/关系章补关系或情绪质感，别一律加爽点 |

---

## Phase 5：质量检查

Phase 5 的每一项都作用于候选稿，在作者看到并接纳之前跑完。接纳之后正文只能走大修流程（[workflow-revision.md](workflow-revision.md)），不在这里回改正式正文。

检查三个维度：**情绪交付**与**契约风险**只有模型能判断，在 Step 1 做；**技术质量**（语言、格式、句式、一致性）由确定性门禁和两道审查把关，在 Step 2、Step 3 做。需要逐项清单时读 [quality-checklist.md](quality-checklist.md) 的通用检查和长篇专项。

### Step 1：语义自查

候选稿写完、第一次 `check` 之前做。先答完、改完再过门禁：之后每改一次稿都要重跑 `check`，审查回执也可能失效。

- **情绪交付**：本章是否交付了细纲规划的目标情绪？
- **收一个、变一个、开一个**：本章兑现了哪笔期待或付了什么利息？七类状态哪项发生可见变化？章尾留下了什么可真实承接的下一步？低压/过场章可用决定、行动、关系变化、阶段目标或情绪余势，不强求硬悬念/爽点。
- **爽点与钩子**：爽点是否到位（按章节定位，高压/推进章必查）；钩子是否诚信（下一章不得撤回、误会化或切线逃债）。
- **两条可证伪核对**（不达标就修）：① 爽点出手前是否有可指认的危机/期待段落（指到具体情节点）？指不出就是空洞，补铺垫情节点（`references/plot-emotion-system.md`「设计爽点的倒推法」）；② 装逼/打脸/揭露章，在场配角是否写出差异化反应（集体震惊/各异），还是只写主角动作？没有就补在场配角反应（`references/plot-core-methods.md`）。
- **契约风险**：按 `references/reader-contract-and-progression.md` 检查因果权 + 结算权、关键节点四问、期待所有权、期待债、终局储备（透支两问）与换书债；章级推进按权威文件的七类状态分档（快节奏保留可见事件/爽点下限），强弱相对本书题材与对标判断，标记 契约安全 / 需补强 / 契约破坏；契约破坏先修正文或修后续纲。

### Step 2：过确定性门禁（`check` / `revise`）

`check` 一次跑完全部确定性门禁。终端输出逐道给出门的名称（`name`）、级别（`kind`）和结果（`status`），没通过的门附命中摘要；完整输出连同候选稿和每个脚本的 SHA-256 写在候选运行目录的 `gate-report.json`。标点和番茄竖屏排版问题由 `fix` 自动修正，`next` 会给出命令。写后 hook 仍会扫描落盘正文，那是兜底网，不替代 `check`；hook 报出的命中当轮清零。

没通过的门，按下表改稿后重新 `check`：

| 没通过的门 | 模型怎么判断、怎么改 |
|---|---|
| `language` | 它不过时其余门不跑。把未授权外语、HTML 标记改成中文表达，只重写受影响的句/段；确需逐字保留的外语按 SKILL.md「中文正稿契约」先问作者。 |
| `degeneration` | 复读、截断、拒绝语、工程词泄漏：只重写受影响句/段或章节，最多 2 次；仍失败就把证据报给作者定夺。 |
| `word_target` | 低于下限：对照细纲情节点预算找欠账点——密点（爽点/打脸/反转）被写薄就重写到对应预算；低压/关系/信息整理章补细纲内已有的铺垫、互动或表演节拍，不硬塞爽点；细纲没有足够可展开的内容时停下，输出 `outline_underfilled` 欠账点，先补纲/确认，不让正文自造新剧情。高于上限：压过场、合并疏点、删多余过渡，不删主线爽点凑数。90% 只是放行下限，改稿目标是落进 `[章目标, 章目标×1.1]`。 |
| `outline_copy` | 回到命中场景，把照搬的细纲概括语改成动作、对话、物件和角色感知。确需逐字回环的誓言、系统提示、案卷引文才登记进细纲 `复沓锚句`；不用整段概括语扩大豁免。 |
| `style_hygiene` | 表情、颜文字、火星文、标点堆砌照改。本书确实是聊天体时，由作者按 `references/style-hygiene.md` 在 `设定/文风.md` 配置。 |
| `fanqie_layout`（`layout=fanqie` 时才有） | 排版问题由 `fix` 自动拆行。`aigc-safe-g5-fanqie` 预设下它还拦零对白滑窗和高危套话：按命中的行号补独立对白行、改掉套话，再 `fix`。 |
| `punctuation` | `fix` 自动修。标点默认保留停顿符号与引号风格；只有本书文风或发布平台明确禁用时，才由作者在 `设定/门禁配置.json` 设 `punctuation.pause_mode=normalize`。 |
| `writing_method` | 显式 B 的方法包失效：停止写作，按 project-files.md「缺失文件处理」第 8 条重新走 qualify/compile/盲测/bind，不改读 A 的锚点。 |
| `accepted_voice_profile` | 只有画像过期才拦截：按 `references/accepted-voice-profile.md`「生命周期」更新画像后再 `check`。 |
| `dialogue_drift` | 按 `references/dialogue-attribution-drift.md`「正确回修」改，不机械替换所有"说/问"，也不给每句对白强塞动作。 |
| `emotion_floor` | 回到本章压力最高的 2-3 个节点补落点再复扫，不靠堆「心口一沉」刷密度。压力档自动取本章细纲「章节定位」；细纲定位写错时用 `pressure --level … --note …` 覆盖并留痕，auto 模式只能调高。 |
| `hook_strength` | 黄金三章才拦截，前三章的钩子强度是硬下限：按 `references/hooks-chapter.md` 补强章尾。 |

`dialogue_drift`、`emotion_floor`、`hook_strength` 是启发式门禁，会误报。判定为误报时：review 模式先问作者，作者确认后 `waive --gate … --reason "{作者原话}" --confirm WAIVE`；auto 模式不允许豁免，只能改稿。整本书的题材确实不适用时，由作者在 `设定/门禁配置.json` 把该门降为 advisory。

全部通过后，还有两件事要读报告做判断：

**读证据**（终端输出里带 `payload` 的四道门）：

- `prose_metrics`：短/中/长句占比、平均/中位句长、段落均长与句段比以它为唯一实测值，写手的口头估算不算数。这些统计只用于定位读感复核，不设跨题材配额；配了 `prose_bands` 时超带写进候选报告并做语义复核，不机械改文。
- `accepted_voice_profile`：已接纳基线与黄金声线样本的漂移只指出复核位置（语义见 `references/accepted-voice-profile.md`「双向漂移语义」）。回到这些段落看读感是否真的受损，受损才改，不为回到均值增删句子。
- `cross_chapter_shape`（有至少三章历史正文时才有证据包）：按 `references/cross-chapter-shape.md` 回到正文逐章回答结构五问，每个"是"附具体章节和段落证据，写进候选报告。相似度本身不阻断接纳，也不授权自动改文；必须重排已接纳旧章时转大修。
- `word_target`：实际字数与验收区间，汇报字数时用它。

**读 advisory**（终端只列没通过的门；通过的门里的提示在 `gate-report.json` 各门的 `payload.findings`，`degeneration` 的在它的 `stdout`）：

- `ai_patterns` 里这几类命中即改：`negation-parade`（「没有X，没有Y，只是Z」排比否定、「他没X，也没有Y。他只是Z」先抑后扬）、`voice-contrast`（「声音不大/不高…却…」）、`trailer-ending` / `trailer-summary`（「没人知道…」「才刚刚开始」「正朝着…压过去」「即将拉开序幕」「这一刻…」式预告或总结收尾）。单句偶发的「不是A，(而)是B」语料已退役，只当同章反复成口癖时才改。
- `formulaic-parallelism`（跨段「不是A。/也不是B。/只是C。」、`至于X不X，怎么X`、同动词 `不V A，不V B`）连同台词一起读语境，确属人物当场的功能性表达才保留。
- 其余 advisory 逐条读原文判断，确属问题才改，功能性写法标 `[需复核]`。拿不准一条是不是误杀（排比、重复、心理直述、破折号、完整对话都可能有功能）时读 `references/pattern-governance.md`「误杀边界」。
- `degeneration` 的 `meta-leak` 提示（章节结构词、台词里的工程词）按 Phase 4「写候选稿」的元信息隔离口径改成场景内表达，只有那里写的例外可保留。
- `emotion_floor` 的 advisory 按 `references/emotion-landing.md` 的落点参考表与闸口口径处理；情绪已靠台词、选择或后果落地的可不动。
- `dialogue_drift` 的 advisory（标签密度、动词集中度、跨章偏移）不单独算问题：按 `references/dialogue-craft-moderate.md`「双层验收」读对白，确有逐句报幕、空动作或声线可互换才改。
- `hook_strength` 在非黄金三章只出 advisory：它是待查清单，人工确认章尾确实没留下钩子才补，低压章可以用弱钩。
- `typos`：词典只收高置信度固定搭配误写，每条都是 advisory；先判断是不是项目有意的风格化用词，确认是真错字才改。

检测器不报、要自己看的两类：「，带着……」万能状语；叙述里给短词加引号强调（他是被请来"把关"的——检测器只在成片出现时报）。命中即改。禁用词按 `references/banned-words.md`：候选词只在检测器报超题材池阈值或成片出现时替换，偶发的参考 `references/anti-ai-writing.md` 定性裁定。

### Step 3：去味审查与一致性审查（`review` / `attest`）

两道审查都是接纳前的硬性步骤，去味在前、一致性在后。去味审查是独立于脚本检测的语义级复审——解释腔、上帝视角、精致戏剧反应堆叠只有通读才能判断；一致性审查以第 N-1 章及以前的正文和 `追踪/` 派生视图为正史，查候选稿与它们的冲突。没有两份有效回执，`approve` 会拒绝。

两道审查的做法相同：

1. 运行 `next` 给出的 `review-packet --kind …`，它生成带一次性校验码的任务 prompt（去味审查还会把候选稿复制成工作副本）。
2. 按 SKILL.md 顶部「运行环境兼容性」，把 prompt 原样交给审查包 `agent` 字段指定的 agent：去味默认 `narrative-writer`（Claude Code 亦可派发 `.claude/agents/deslop-reviewer.md`），一致性是 `consistency-checker`。任务包原样交出，不附作者习惯。
3. 把 agent 的回复原样存到审查包写明的 `report_path`，运行 `attest --kind … --report …`。去味改动由 `attest` 从工作副本写回候选稿，写回后重新 `check`。

agent 不可用时由主线程按同一 prompt 执行并照样出报告，不得省略：

- 主线程做去味审查：先按 `references/fiction-protection-ledger.md` 列出本章的硬保护项和软保护项，再按 `references/structural-audit.md` 的第一、二层审计，只改工作副本。需保真比对时用 `scripts/deslop_guard.py` 在工作副本上先过保真审计，再审改动区残留味；不因脚本命中扩大为整章重写。
- 主线程做一致性审查：参照 [quality-checklist.md](quality-checklist.md) 做同等深度的检查。

一致性报告有 S1/S2 或结论为 REJECT 时，按报告改稿，改完重新 `check` 并复审。审查之后再改稿会让回执失效：一致性回执除 `fix` 外任何改动都失效，去味回执在累计改动约四分之一正文后失效；失效时 `next` 会要求重审。

### Step 4：向作者汇报并停在接纳边界（`await-author` / `approve`）

`review` 模式：按 SKILL.md「面向作者的汇报」用白话报告候选标题、字数、关键变化、需要作者看的门禁提示（结构五问的证据、声音漂移、文风超带）和候选稿路径，然后停下。作者明确说"接受/定稿/采用这版"才执行 `approve`；"继续""续写""再写一章"不是接纳。作者要求修改时只改候选稿，从 Step 1 重新走，不触碰正式正文。

`auto` 模式：本次任务的自动定稿授权仍有效时直接 `approve`；授权何时失效见 SKILL.md「裸调用与停靠点」。

启用读者审读时，`next` 会在这一步之前给出读者审读命令，见下方「可选模型分工」。

### Step 5：接纳后写入与追踪闭环（`promote` / `tracking`）

`next` 依次给出 `promote`、追踪事务、`close`、`voice_profile.py update`（未配置画像时安全跳过）和 `story_doctor.py`。只有追踪事务要模型自己构造：

- 按 [workflow-daily.md](workflow-daily.md) 逐章执行里「立即提交一次追踪事务」的字段口径，从刚写入的正文、细纲和上一版续写状态卡提取本章唯一事务（`delta.appeared_characters` 必填，`delta.recap` 建议填），用 `scripts/tracking_commit.py commit` 提交；事务格式和失败修复见 `references/tracking-transaction.md`。
- 本章首次引入会复用的具名角色/势力时，按 workflow-setup.md Phase 3「细纲后设定补全」补建静态 `设定/` 档案。
- 任一步失败都保留候选/事务现场，不手改派生文件、不写下一章。
- 声音画像只在本章闭环之后更新，不能先把候选吸收进画像再检查它自己；黄金声线样本不自动吸收新章。可信接纳正文满五章而本书还没有画像时，按 `references/accepted-voice-profile.md` 建立已接纳基线；黄金样本只由作者从已接纳正文里挑。

接纳后才发现的问题一律走大修（[workflow-revision.md](workflow-revision.md)）。作者要把已接纳章节导出成平台纯文本时，用 `scripts/export-for-platform.js`（只做格式转换，不做登录/发布；加 `--fanqie` 对已拆行 `.md` 幂等输出、对未拆行长复句源稿无损拆行）。

### 可选模型分工

Claude Code / Antigravity 下，story-setup 部署时可按项目开关。项目存在 `.story/models/config.json`（兼容旧 `.claude/models/config.json`）时，按其中各角色的 `enabled` 改变执行者；未启用的角色保持上面的流程。

- `writer`（仅 Claude Code）：`narrative-writer` 是转发器，正文交给 agy 上的写作模型，调用方式不变。Antigravity 下正文由宿主 Gemini 直接写。
- `deslop`：`next` 在去味审查那一步给出 `run-deslop --run {候选运行目录}`，它自动签发审查包、调用 `.story/models/run-deslop-review.py`（转发方舟审查模型，与写手分开模型族）并写回回执。输出 `RUNNING {运行ID}` 时加 `--wait-run {运行ID}` 续等。
- `reader`：两道审查通过、展示给作者前，`next` 给出读者审读命令。读者只读书名、标签、核心或读者团画像、已接纳前文（默认最近 3 章）和本章正文，顺读后写读感并打十分制追读分，不给细纲、设定和追踪文件。作者要多视角时先用 `lanes` 列出车道让作者选，再 `panel {章号} --readers 车道1,车道2,…`，由总控模型分配读者身份并汇总平均分与综合意见；输出 `RUNNING {运行ID}` 时用 `wait {运行ID}` 续等。结果在 `读者审读/第NNN章.md`，展示候选时附上追读分和要点。它只是建议：不出回执、不阻断 `approve`。作者也可以随时用 `/story-review reader`（`/读者审读`）手动触发。
