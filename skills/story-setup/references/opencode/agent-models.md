# OpenCode Agent 模型配置

由 [deploy-opencode.md](../deploy-opencode.md)「OpenCode 部署算法」在 `.opencode/agents/` 部署完成后读取，按下面四节的顺序执行。OpenCode 子代理不指定模型时继承主模型，低成本 Agent 也会消耗主模型额度；这里检测用户可用的模型，按等级写入各 agent 的 `model:`。「模型缓存」是 deploy-opencode.md 在覆盖 `.opencode/agents/` 之前记下的 agent 名 → 模型 ID。

## 分级表

每个等级管哪些 Agent、怎么问，只在这张表里定义；下文和安装报告里的 agent 名都从「对应 Agent」列取。

| 等级 | 匹配关键词 | 对应 Agent | 提问 | 「跳过，用主模型」的说明 |
|------|-----------|-----------|------|------------------------|
| 低端 | `haiku`, `flash`, `mini`, `nano`, `lite` | chapter-extractor, consistency-checker, story-explorer | 为低成本 Agent 选择模型 | 成本可能较高 |
| 中端 | `sonnet`, `plus` | story-researcher, narrative-writer, character-designer, revision-governor | 为写作质量关键 Agent 选择模型 | 主模型质量通常足够 |
| 高端 | `opus`, `pro`, `ultra`, `max` | story-architect | 为总指挥 Agent 选择模型 | 成本可能较高 |

## 获取模型列表

优先在项目根执行 `opencode api model.list -H "x-opencode-directory:<项目根绝对路径>"`，输出 JSON：`data[]` 每项的 `providerID/id` 即模型 ID，`cost[]` 为每百万 token 的 input/output 单价（空数组即无成本数据），`limit.context` 为上下文长度。它不可用或解析失败时回退到 `opencode models` 纯文本（每行 `provider/model`）。两条命令都用 60000ms（60 秒）超时，因为首次运行需加载 models.dev 缓存。

- 成功 → 进入「模型分级」。
- 超时 → 重试一次（缓存可能未预热）。
- 两条命令都失败（命令不存在、输出为空等）或重试后仍超时 → 自动检测失败：把模型缓存里的值回填到对应 agent 的 `model:`，跳过后面三节，安装报告输出「报告输出」里的手动配置指南。

## 模型分级

**有 `model.list` 成本数据时按成本分级**：按每个模型的实际 cost 从低到高分档，低端取最便宜/免费档，中端取中价档，高端取最贵或上下文/能力最强档。免费模型按真实 cost=0 归低端，名字里的营销词不参与判断（如 `nemotron-3-ultra-free` 名含 `ultra` 但 cost=0，归低端）。无 cost 数据的模型同样进入候选。

**只有 `opencode models` 输出或无 cost 时按关键词分级**：取模型 ID 最后一个 `/` 之后的模型名，按 `-`、`.`、`_` 分割为段，逐段精确匹配分级表的关键词（不区分大小写）。例如 `minimax-m3` 拆为 `[minimax, m3]`，不匹配 `mini` 也不匹配 `max`；`claude-haiku-4.5` 拆为 `[claude, haiku, 4, 5]`，匹配 `haiku`。关键词分级是启发式，安装报告里标注 `分级依据：关键词（heuristic）`。

- 一个模型匹配多个等级的关键词时取最高等级。
- 关键词分级下没匹配任何关键词的模型仍作为候选的附加建议，并在安装报告列出，提示"可通过自定义输入使用"。
- 同一等级内有多个供应商时，知名供应商（anthropic、openai、google、deepseek）的模型排在前面。

## 逐级交互选择

按低端 → 中端 → 高端顺序，每级用 AskUserQuestion 问一次。**每一级无论候选数是否为 0 都要问**：候选为 0 时用户仍要能选到「自定义输入」。

```
问题："{提问}（{该级对应 Agent}）："
选项：
  - provider/model-id
  - provider/model-id
  - 自定义输入（手动输入完整模型 ID，ID 拼写错误要到运行时才会暴露；中端另加：请勿使用低端模型，会影响正文质量）
  - 保留现有模型
  - 跳过，用主模型（{该级的说明}）
```

- 候选模型最多显示 5 个，超过则截断并提示"更多模型请使用自定义输入"。
- `自定义输入`：用户输入 `provider/model-id` 完整 ID；写入前校验为单行、无控制字符、匹配 `^[A-Za-z0-9._-]+/[A-Za-z0-9._:+-]+$`，不符则提示重输或改选跳过。
- `保留现有模型`：该级至少有一个 agent 在模型缓存里有值时才显示。选它即把模型缓存里的值逐 agent 写回，重新部署时保住用户上次的配置。
- `跳过，用主模型`：显式清除，该级 agent 不写 `model:`，继承主模型。
- 候选为 0 时在问题说明里加一句，并列出未分级/未入档的模型供参考：
  - 低端："未检测到低成本模型，{该级对应 Agent} 将使用主模型，成本可能较高"
  - 中端："未检测到匹配的中端模型。{该级对应 Agent} 将使用主模型。如主模型质量足够此配置合理；如需降本，请用自定义输入指定不低于主模型质量的中端模型，或从下方未分级模型里选。"
  - 高端："未检测到高端模型，{该级对应 Agent} 将使用主模型"

## 写入 model 字段

对每个选了模型的 agent 文件（`.opencode/agents/*.md`），在 frontmatter 末尾、closing `---` 之前，以**零缩进的顶层字段**写入 `model:`，位置在 `permission:` 映射或 `permissions:` 规则列表等多行块之外。值含 YAML 特殊字符时加引号。

```yaml
---
description: ...
mode: subagent
permission:
  read: allow
  edit: deny
steps: 12
model: provider/model-id
---
```

- agent 文件已有顶层 `model:` 时替换它的值，文件里始终只有一个 `model:` 键。
- `保留现有模型`：写回模型缓存里该 agent 的值。
- `跳过，用主模型`：该 agent 不写 `model:`。
- 没问到的等级（流程中途停下）：把模型缓存里的值回填到该级 agent 的 `model:`。

## 报告输出

配置完成后，安装报告里按高端 → 中端 → 低端列出分级表的每个 agent，各一行；继承主模型的写「主模型」：

```
Agent 模型配置：
  <agent 名>          → <等级>模型（provider/model-id）
```

自动检测失败时改为输出手动配置指南，agent 列表填回填后仍没有 `model:` 的低端 agent：

```
无法自动检测模型列表。以下 Agent 未配置模型，将使用主模型，成本可能较高：
  - <agent 名>（建议使用低成本模型）

手动配置方法：编辑 .opencode/agents/{agent名}.md，在 frontmatter 中添加：
  model: provider/model-id

可用模型列表可通过 opencode models 查看；成本与上下文长度见 opencode api model.list 的 cost/limit 字段。
模型库与定价见 OpenCode 官方模型源 https://models.dev/。
```
