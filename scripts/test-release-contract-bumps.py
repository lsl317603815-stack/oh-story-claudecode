#!/usr/bin/env python3
"""Git-fixture regressions for check-release-contract-bumps.py."""

from __future__ import annotations

import json
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path


SCRIPT = Path(__file__).resolve().with_name("check-release-contract-bumps.py")


class ReleaseContractBumpTests(unittest.TestCase):
    def setUp(self) -> None:
        self.temp = tempfile.TemporaryDirectory(prefix="ohstory-contract-bump-")
        self.root = Path(self.temp.name)
        self.git("init", "-q")
        self.git("config", "user.name", "Contract Test")
        self.git("config", "user.email", "contract-test@example.invalid")

        (self.root / "scripts").mkdir()
        (self.root / ".codebuddy-plugin").mkdir()
        (self.root / "skills/story-data-analyze/agents/workbuddy").mkdir(parents=True)
        (self.root / "skills/story-setup/references/templates").mkdir(parents=True)
        (self.root / "skills/story-setup/scripts").mkdir()
        self.write_contract("1.2.7", 24)
        self.write("skills/story-setup/SKILL.md", "# story-setup\n")
        self.write("skills/story-setup/references/templates/agent.md", "agent v1\n")
        self.write("skills/story-setup/scripts/install.py", "print('v1')\n")
        self.write("scripts/generate-workbuddy-adapter.py", "# generator v1\n")
        self.write(".codebuddy-plugin/plugin.json", "{}\n")
        self.write("skills/story-data-analyze/agents/workbuddy/data.md", "agent v1\n")
        self.commit("v0.7.5 baseline")
        self.git("tag", "v0.7.5")

    def tearDown(self) -> None:
        self.temp.cleanup()

    def git(self, *args: str) -> subprocess.CompletedProcess[str]:
        result = subprocess.run(
            ["git", *args],
            cwd=self.root,
            text=True,
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
            check=False,
        )
        if result.returncode != 0:
            self.fail("git {} failed: {}".format(" ".join(args), result.stderr))
        return result

    def write(self, relative: str, content: str) -> None:
        path = self.root / relative
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(content, encoding="utf-8")

    def write_contract(self, setup: str, agents: int) -> None:
        self.write(
            "scripts/current-contract.json",
            json.dumps(
                {"setup_skill_version": setup, "agents_version": agents},
                indent=2,
            )
            + "\n",
        )

    def commit(self, message: str) -> None:
        self.git("add", ".")
        self.git("commit", "-qm", message)

    def run_gate(self, *extra: str) -> subprocess.CompletedProcess[str]:
        return subprocess.run(
            [sys.executable, str(SCRIPT), "--repo-root", str(self.root), *extra],
            text=True,
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
            check=False,
        )

    def test_same_versions_fail_when_both_payloads_change_from_v075(self) -> None:
        self.write("skills/story-setup/SKILL.md", "# story-setup\nnew protocol\n")
        self.write(
            "skills/story-setup/references/templates/agent.md",
            "agent v2\n",
        )
        self.commit("change setup and deployed payload without bumps")

        result = self.run_gate("--base-tag", "v0.7.5")
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("setup_skill_version must increase", result.stderr)
        self.assertIn("agents_version must increase", result.stderr)
        self.assertIn("base 1.2.7, current 1.2.7", result.stderr)
        self.assertIn("base 24, current 24", result.stderr)

    def test_host_deploy_docs_require_setup_bump(self) -> None:
        # 部署协议按宿主拆到 references/deploy-<宿主>.md 与三份条件文件里；它们与 SKILL.md
        # 同属部署协议，改了就得提 setup_skill_version。它们仍在 references/ 下，所以
        # agents_version 的要求照旧。
        for index, relative in enumerate(
            (
                "skills/story-setup/references/deploy-codex.md",
                "skills/story-setup/references/deploy-claude-code.md",
                "skills/story-setup/references/retire-trae-workbuddy.md",
                "skills/story-setup/references/model-routing.md",
                "skills/story-setup/references/opencode/agent-models.md",
            )
        ):
            with self.subTest(relative=relative):
                if index:
                    self.git("checkout", "-q", "v0.7.5", "--", ".")
                    self.git("clean", "-qfd")
                self.write(relative, "protocol {}\n".format(index))
                self.commit("change deployment protocol doc {}".format(index))
                result = self.run_gate("--base-tag", "v0.7.5")
                self.assertNotEqual(result.returncode, 0)
                self.assertIn("setup_skill_version must increase", result.stderr)
                self.assertIn(relative, result.stderr)
                self.assertIn("agents_version must increase", result.stderr)

    def test_payload_only_change_does_not_require_setup_bump(self) -> None:
        # 模板等部署产物不是协议文档：只要求 agents_version，setup 轴不受牵连。
        self.write("skills/story-setup/references/templates/agent.md", "agent v2\n")
        self.write("skills/story-setup/references/deployment-notes.md", "not a protocol doc\n")
        self.commit("change deployed payload only")

        result = self.run_gate("--base-tag", "v0.7.5")
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("agents_version must increase", result.stderr)
        self.assertNotIn("setup_skill_version must increase", result.stderr)

    def test_correct_independent_bumps_pass(self) -> None:
        self.write("skills/story-setup/SKILL.md", "# story-setup\nnew protocol\n")
        self.write("skills/story-setup/scripts/install.py", "print('v2')\n")
        self.write_contract("1.2.8", 25)
        self.commit("change payloads with contract bumps")

        result = self.run_gate("--base-tag", "v0.7.5")
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn("setup_skill_version 1.2.7 -> 1.2.8", result.stdout)
        self.assertIn("agents_version 24 -> 25", result.stdout)

    def test_no_relevant_change_passes_without_bumps_and_auto_finds_tag(self) -> None:
        self.write("README.md", "unrelated release note\n")
        self.commit("unrelated change")

        result = self.run_gate()
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn("against v0.7.5", result.stdout)

    def test_versions_cannot_roll_back_without_payload_changes(self) -> None:
        self.write_contract("1.2.6", 23)
        self.commit("attempt contract rollback")

        result = self.run_gate("--base-tag", "v0.7.5")
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("setup_skill_version must not decrease", result.stderr)
        self.assertIn("agents_version must not decrease", result.stderr)

    def test_workbuddy_payload_changes_require_agents_bump(self) -> None:
        for index, relative in enumerate(
            (
                ".codebuddy-plugin/plugin.json",
                "scripts/generate-workbuddy-adapter.py",
                "skills/story-data-analyze/agents/workbuddy/data.md",
            )
        ):
            with self.subTest(relative=relative):
                # Each subtest gets its own commit on top of the same tagged baseline;
                # restoring the prior payload keeps only this path changed versus v0.7.5.
                if index:
                    self.git("checkout", "-q", "v0.7.5", "--", ".")
                self.write(relative, "changed {}\n".format(index))
                self.commit("change WorkBuddy deployment payload {}".format(index))
                result = self.run_gate("--base-tag", "v0.7.5")
                self.assertNotEqual(result.returncode, 0)
                self.assertIn("agents_version must increase", result.stderr)

    def test_product_version_only_manifest_change_needs_no_agents_bump(self) -> None:
        # manage-version.py moves this field on every release; a PATCH release
        # must not be forced to invalidate every deployed project.
        self.write(".codebuddy-plugin/plugin.json", '{"version": "0.7.6"}\n')
        self.commit("bump public product version only")

        result = self.run_gate("--base-tag", "v0.7.5")
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn("agents_version 24 -> 24", result.stdout)

    def test_manifest_change_beyond_version_still_requires_agents_bump(self) -> None:
        self.write(
            ".codebuddy-plugin/plugin.json",
            '{"version": "0.7.6", "agents": ["./skills/story-setup/references/workbuddy/agents/"]}\n',
        )
        self.commit("bump version and change what plugin mode deploys")

        result = self.run_gate("--base-tag", "v0.7.5")
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("agents_version must increase", result.stderr)
        self.assertIn(".codebuddy-plugin/plugin.json", result.stderr)


if __name__ == "__main__":
    unittest.main()
