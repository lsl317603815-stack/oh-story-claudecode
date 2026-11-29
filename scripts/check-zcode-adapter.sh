#!/usr/bin/env bash
# Deterministic checks for the ZCode plugin and story-setup deployment surface.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
cd "$REPO_ROOT"

fail() { echo "FAIL: $*" >&2; exit 1; }
assert_file() { [ -f "$1" ] || fail "required file missing: $1"; }
assert_grep() { grep -Eq "$1" "$2" || fail "$3 ($2)"; }

ROOT="skills/story-setup/references/zcode"
HOOK="$ROOT/hooks/story_zcode_hook.js"
HOOK_CORE="$ROOT/hooks/story_hook_core.js"

echo "ZCode adapter check"
echo "==================="
echo "Repo: $REPO_ROOT"

for file in \
  .zcode-plugin/plugin.json \
  marketplace.json \
  "$ROOT/AGENTS.md.tmpl" \
  "$ROOT/config.json.patch" \
  "$ROOT/hooks/hooks.json" \
  "$HOOK" \
  "$HOOK_CORE" \
  scripts/generate-zcode-agents.py \
  scripts/test-zcode-agents.py; do
  assert_file "$file"
done
[ -d "$ROOT/agents" ] || fail "required directory missing: $ROOT/agents"

for file in .zcode-plugin/plugin.json marketplace.json "$ROOT/config.json.patch" "$ROOT/hooks/hooks.json"; do
  python3 -m json.tool "$file" >/dev/null
done
node --check "$HOOK"
node --check "$HOOK_CORE"
echo "  OK JSON/JavaScript syntax"

python3 - <<'PY'
import json, re
from pathlib import Path

plugin = json.loads(Path('.zcode-plugin/plugin.json').read_text())
assert re.fullmatch(r'[a-z0-9][a-z0-9._-]{0,127}', plugin['name'])
assert plugin['name'] == 'oh-story'
assert plugin['skills'] == 'skills'
assert plugin['commands'] == 'skills/story-setup/references/zcode/commands'
assert plugin['agents'] == 'skills/story-setup/references/zcode/agents'
assert plugin['hooks'] == 'skills/story-setup/references/zcode/hooks/hooks.json'
for key in ('channels', 'lspServers', 'outputStyles', 'settings'):
    assert key not in plugin, f'non-runnable ZCode component declared: {key}'

market = json.loads(Path('marketplace.json').read_text())
assert market['name'] == 'oh-story-zcode'
assert market['version'] == 1
assert len(market['plugins']) == 1
entry = market['plugins'][0]
assert entry['name'] == plugin['name'] and entry['source'] == './'
assert entry['version'] == plugin['version']
assert plugin['version'] == Path('skills/story/VERSION').read_text().strip()
PY
echo "  OK native plugin/marketplace manifest"

python3 - <<'PY'
import re
from pathlib import Path

skills = sorted(Path('skills').glob('*/SKILL.md'))
commands = sorted(Path('skills/story-setup/references/zcode/commands').glob('*.md'))
assert len(skills) == 21, f'expected 21 skills, got {len(skills)}'
assert len(commands) == 21, f'expected 21 commands, got {len(commands)}'
expected = {p.parent.name for p in skills}
assert {p.stem for p in commands} == expected

for skill in skills:
    text = skill.read_text(encoding='utf-8')
    front = text.split('---', 2)[1]
    name = re.search(r'^name:\s*["\']?([^"\'\n]+)', front, re.M)
    desc = re.search(r'^description:\s*(.+)$', front, re.M)
    assert name and name.group(1).strip() == skill.parent.name, skill
    assert desc, f'{skill}: missing description'
    value = desc.group(1).strip().strip('"\'')
    assert len(value) <= 1024, f'{skill}: description too long'

allowed = {'description', 'argument-hint', 'allowed-tools', 'model', 'skills', 'disable-noninteractive'}
for command in commands:
    assert re.fullmatch(r'[a-z0-9][a-z0-9_:-]{0,63}', command.stem), command
    text = command.read_text(encoding='utf-8')
    assert text.startswith('---\n'), command
    front, body = text.split('---', 2)[1:]
    keys = {line.split(':', 1)[0] for line in front.splitlines() if ':' in line}
    assert keys <= allowed, f'{command}: unsupported keys {keys - allowed}'
    assert 'description' in keys and 'skills' in keys
    assert '$ARGUMENTS' in body
PY
echo "  OK 21 Skills + 21 Commands (schema and one-to-one names)"

python3 - <<'PY'
import json
from pathlib import Path

supported = {'SessionStart', 'UserPromptSubmit', 'PreToolUse', 'PermissionRequest', 'PostToolUse', 'PostToolUseFailure', 'Stop'}
# 事件 → 允许的 handler。只按集合校验 handler 名（"名字在白名单里就行"）等于放过
# "SessionStart 挂 post-tool-prose-check" 这类整块复制粘贴后忘改 args[1] 的错：
# story_zcode_hook.js 只看 process.argv[2] 分派，从不比对 hook_event_name，运行时表现是
# 会话起点静默不注入上下文 / 写后检查拿到错 payload 后什么都不报。必须逐事件锁死。
EVENT_HANDLERS = {
    'SessionStart': {'session-start'},
    'PreToolUse': {'pre-tool-prose-guard', 'pre-tool-commit-advisory'},
    'PostToolUse': {'post-tool-prose-check'},
}
plugin = json.loads(Path('skills/story-setup/references/zcode/hooks/hooks.json').read_text())['hooks']
config = json.loads(Path('skills/story-setup/references/zcode/config.json.patch').read_text())['hooks']
assert config['enabled'] is True
assert set(plugin) == set(EVENT_HANDLERS)
assert set(config['events']) == set(plugin)
assert set(plugin) <= supported

def flatten(events):
    # 必须把事件名一起带出来：丢掉 event key 就没法把 handler 绑回它该服务的事件。
    return [(event, hook) for event, groups in events.items() for group in groups for hook in group['hooks']]

plugin_hooks = flatten(plugin)
workspace_hooks = flatten(config['events'])
assert len(plugin_hooks) == len(workspace_hooks) == 4
expected_routes = {(event, handler) for event, handlers in EVENT_HANDLERS.items() for handler in handlers}
# 两份注册各自独立对表：只改 hooks.json 不改 config.json.patch（或反之）的漂移同样要红，
# 二者是手工分开维护的，且 check-shared-files.sh 刻意把 hooks.json 排除在字节 parity 之外。
for source, pairs in (('hooks.json', plugin_hooks), ('config.json.patch', workspace_hooks)):
    for event, hook in pairs:
        assert set(hook) <= {'type', 'command', 'args', 'timeoutMs'}
        assert hook['type'] == 'process' and hook['command'] == 'node'
        assert hook['args'][1] in EVENT_HANDLERS[event], (
            f'{source}: {event} 路由到了错误的 handler', hook['args'][1], sorted(EVENT_HANDLERS[event]))
    routes = {(event, hook['args'][1]) for event, hook in pairs}
    assert routes == expected_routes, (
        f'{source}: event→handler 注册漂移', sorted(expected_routes - routes), sorted(routes - expected_routes))
post_groups = plugin['PostToolUse']
assert len(post_groups) == 1 and post_groups[0]['matcher'] == 'Bash|Write|Edit|ApplyPatch'
# 路由测试（防"直调 runner 绕过 matcher"的假绿）：pre-tool-prose-guard 的 matcher 在 plugin
# 与 workspace config 两份里必须一致，且能路由 test-zcode-hooks 会喂给它的每种工具——含
# ApplyPatch（写正文的 apply-patch 目标必须真被 matcher 送进 handler，而不只是 runner 直调可拦）。
import re
def prose_guard_matcher(events):
    for group in events['PreToolUse']:
        if any(h['args'][1] == 'pre-tool-prose-guard' for h in group['hooks']):
            return group['matcher']
    return None
mc = prose_guard_matcher(config['events'])
mp = prose_guard_matcher(plugin)
assert mc is not None and mc == mp, ('pre-tool-prose-guard matcher drift between config and plugin', mc, mp)
for tool in ('Bash', 'Write', 'Edit', 'ApplyPatch'):
    assert re.search(mc, tool), ('pre-tool-prose-guard matcher does not route tool', tool, mc)
for _event, hook in plugin_hooks:
    assert hook['args'][0].startswith('${ZCODE_PLUGIN_ROOT}/')
for _event, hook in workspace_hooks:
    assert hook['args'][0] == '${ZCODE_PROJECT_DIR}/.zcode/hooks/story_zcode_hook.js'
PY
echo "  OK supported events + strict process-hook shape"

if grep -RqsE 'PreCompact|PostCompact|SessionEnd|SubagentStop|Notification' "$ROOT/hooks" "$ROOT/config.json.patch"; then
  fail "ZCode adapter contains unsupported hook events"
fi
python3 scripts/generate-zcode-agents.py --check
python3 scripts/test-zcode-agents.py
python3 - <<'PY'
import importlib.util
from pathlib import Path

root = Path('skills/story-setup/references/zcode/agents')
templates = {path.stem for path in Path('skills/story-setup/references/templates/agents').glob('*.md')}
files = sorted(root.glob('*.md'))
assert {path.stem for path in files} == templates and len(files) == 8, sorted(path.stem for path in files)

spec = importlib.util.spec_from_file_location('zcode_agent_generator_check', Path('scripts/generate-zcode-agents.py'))
assert spec and spec.loader
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)

# injectAgentsMd: false — ZCode 3.7+ 默认把 AGENTS.md 注入子代理，角色只需各自的 prompt（上游 #528）
allowed = {'name', 'description', 'model', 'tools', 'disallowedTools', 'maxTurns', 'injectAgentsMd'}
for path in files:
    meta, body = module.parse_frontmatter(path.read_text(encoding='utf-8'))
    assert set(meta) <= allowed, (path, set(meta) - allowed)
    assert {'name', 'description', 'model', 'tools', 'maxTurns'} <= set(meta), path
    assert meta.get('injectAgentsMd') == 'false', path
    assert meta['name'] == path.stem
    assert meta['model'] == 'inherit'
    assert module.parse_tool_list(meta['tools'], 'tools'), path
    assert '.claude/skills/' not in body and '当前 Claude 部署' not in body
    assert 'Agent(subagent_type' not in body

# 只读角色在 ZCode 上也必须只读。
for name in ('chapter-extractor', 'consistency-checker', 'revision-governor', 'story-explorer'):
    meta, _ = module.parse_frontmatter((root / f'{name}.md').read_text(encoding='utf-8'))
    assert module.parse_tool_list(meta['tools'], 'tools') == {'Read', 'Glob', 'Grep'}, name
    assert module.parse_tool_list(meta['disallowedTools'], 'disallowedTools') == {'Write', 'Edit', 'Bash'}, name
PY
echo "  OK plugin Agents (8 generated roles; bounded tools; no Claude-only inline hooks)"
[ ! -e "$ROOT/rules" ] || fail "ZCode has no .zcode/rules discovery surface"

assert_grep '\$story-long-write|\$story-setup' "$ROOT/AGENTS.md.tmpl" 'ZCode AGENTS template must document $skill invocation'
assert_grep 'oh-story 插件注册' "$ROOT/AGENTS.md.tmpl" "ZCode AGENTS template must route roles through plugin registration"
assert_grep 'project custom agents unavailable.*solo' "$ROOT/AGENTS.md.tmpl" "ZCode AGENTS template must keep the capability-based solo fallback"
# story-setup 入口按宿主只读一份部署文件；ZCode 的清单、config 合并与 hooks 互斥都在 deploy-zcode.md。
ZCODE_DEPLOY_DOC="skills/story-setup/references/deploy-zcode.md"
assert_file "$ZCODE_DEPLOY_DOC"
assert_grep 'target_cli = zcode|target_cli.*zcode' skills/story-setup/SKILL.md "story-setup must document zcode target_cli"
assert_grep 'references/deploy-zcode\.md' skills/story-setup/SKILL.md "story-setup entry must route zcode to its deploy file"
assert_grep 'references/zcode/config\.json\.patch' "$ZCODE_DEPLOY_DOC" "story-setup manifest missing ZCode config patch"
# 组合安装验证代理（CI 无 ZCode 运行时）：插件 manifest 与 workspace config 注册同一批 hooks，
# 部署算法必须记录二者互斥（装插件则跳过 config hooks 合并），否则 PreToolUse/PostToolUse 双触发。
assert_grep 'hooks 互斥' "$ZCODE_DEPLOY_DOC" "story-setup must document the plugin/workspace hooks mutex (skip config hooks merge when plugin installed, avoid double-firing)"
# 互斥的合格状态要可数：装了插件，workspace config 里这批注册就是 0 条。
assert_grep '已装插件.*注册数为 0' "$ZCODE_DEPLOY_DOC" "ZCode deploy file must state the plugin branch as zero workspace hook registrations"
assert_grep '\.zcode/skills/story-setup/references/agent-references' "$ZCODE_DEPLOY_DOC" "story-setup missing ZCode reference path"

python3 - <<'PY'
from pathlib import Path

# 防旧的「ZCode 固定降级」判断回流：派发角色的入口都要按插件注册状态分流。
for skill in ('story', 'story-long-write', 'story-short-write', 'story-long-analyze', 'story-import', 'story-deslop', 'story-review'):
    path = Path('skills') / skill / 'SKILL.md'
    text = path.read_text(encoding='utf-8')
    # 宿主派发说明在各 skill 的 references/agent-hosts.md（共享副本），SKILL.md 只留指针：
    # 读「SKILL.md + 它指向的 agent-hosts.md」，与 check-trae-runtime-routing.sh 同一约定。
    hosts = path.parent / 'references' / 'agent-hosts.md'
    if 'references/agent-hosts.md' in text and hosts.is_file():
        text += '\n' + hosts.read_text(encoding='utf-8')
    assert 'ZCode' in text and '插件' in text and '注册' in text, path
    assert 'ZCode 3.3.4' not in text, f'{path}: stale fixed-version solo routing'
PY

echo "  OK deployment instructions + explicit capability boundaries"
echo ""
echo "OK: ZCode adapter checks passed"
