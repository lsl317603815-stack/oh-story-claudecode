# 退役 TRAE / WorkBuddy

`previous_targets` 含 `trae` 或 `workbuddy`、而本次 `target_cli` 不含它时，由 [SKILL.md](../SKILL.md)「按宿主部署」读取本文件，只执行被移除的那个宿主的一节，然后执行「退役验收」。`$PYBIN`、递归复制安全预检与部署标记按 SKILL.md 的同名定义执行。

退役只动有归属证据的 oh-story 管理资产，证据与部署时是同一套：TRAE 用 [deploy-trae.md](deploy-trae.md)「TRAE 归属与备份门」的表，WorkBuddy 用 [deploy-workbuddy.md](deploy-workbuddy.md)「归属」一节（各只读那一节）。没有证据的同名项是用户文件，原样保留。

两个宿主的项目 runner 在每个事件入口都读部署标记：标记里有有效 `target_cli` 且不含本宿主时，以空 stdout 成功返回。它只是退役中途失败时的防线，注册和可被平台发现的资产仍要按下面清干净。

## 退役 TRAE

1. 把即将改动的 `.trae/` 管理资产按完整相对路径备份到 `.trae/.oh-story-backups/<UTC时间戳>/`。
2. 运行 `"$PYBIN" "{story-setup skill目录}/scripts/merge-trae-hooks.py" --existing "{项目}/.trae/hooks.json" --template "{story-setup skill目录}/references/trae/hooks/disabled-hooks.json" --output "{项目}/.trae/hooks.json"`：从 `.trae/hooks.json` 移除且仅移除 `story_trae_hook.js` 注册，用户 hooks 与顶层字段保留。再跑一次，前后文件字节相同。
3. 删除有归属证据的 `.trae/skills`、`commands`、`agents`、`rules` 管理项和两个管理 hook 脚本；根 `AGENTS.md` 里只移除 TRAE BEGIN/END 管理块。

## 退役 WorkBuddy

1. 把即将改动的项目管理资产备份到 `.codebuddy/.oh-story-backups/<UTC时间戳>/`。
2. 运行 `"$PYBIN" "{story-setup skill目录}/scripts/merge-workbuddy-settings.py" --existing "{项目}/.codebuddy/settings.json" --template "{story-setup skill目录}/references/workbuddy/hooks/disabled-hooks.json" --output "{项目}/.codebuddy/settings.json"`：从 `.codebuddy/settings.json` 移除项目的 oh-story Hook 注册，用户设置和 hooks 保留。再跑一次，前后文件字节相同。
3. 删除有归属证据的 `.codebuddy/skills`、`commands`、`agents`、`rules` 管理项和项目 hook 脚本；当前唯一的 memory 文件里只移除 WorkBuddy BEGIN/END 块。该 memory 文件由 story-setup 创建、且移除后只剩空白时，备份后删除；其余情况保留文件。
4. 退役范围是这个项目。用户级或 plugin 级的 oh-story 不受影响；已启用的 plugin 由 CodeBuddy 的 plugin 管理命令单独卸载。

## 退役验收

五项都成立才算退役完成：

- 该宿主的 oh-story 管理 Hook 注册数为 0
- 管理的 Skill / Command / Agent / Rule / memory 块不再被该平台发现
- 用户资产字节未变
- 备份可回滚
- 再跑一次本节对应的退役步骤是 no-op

退役完成的宿主才从部署标记的 `target_cli` 里去掉。任一项不成立时，该宿主继续留在 `target_cli` 里（它的资产仍会被平台发现）。

## 安装报告必须提示

- 退役了哪个宿主、备份目录在哪。
- 退役未完成时：已退役到哪一步、还剩哪些路径。
