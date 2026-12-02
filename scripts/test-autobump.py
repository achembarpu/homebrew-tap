#!/usr/bin/env python3
"""Exercise autobump with real Git branches and fake Homebrew and GitHub."""

import json
import os
from pathlib import Path
import subprocess
import tempfile
import unittest


SCRIPT = Path(__file__).with_name("autobump.sh")
REPO = "owner/homebrew-tap"
FAKE_TOOL = r'''
import json
import os
from pathlib import Path
import subprocess
import sys

tool = Path(sys.argv[0]).name
args = sys.argv[1:]
fixture_path = Path(os.environ["FIXTURE"])
fixture = json.loads(fixture_path.read_text())
fixture["calls"].append([tool, *args])
exit_status = 0

if tool == "brew":
    command = args[0]
    if command == "--repository":
        print(os.environ["TAP_ROOT"])
    else:
        package = args[-1].split("/")[-1]
        release = fixture["releases"][package]
        kind, path, latest = release["kind"], release["path"], release["latest"]
        if command == "livecheck":
            print(json.dumps([{kind: package, "version": {
                "latest": latest, "outdated": latest != release["current"],
            }}]))
        else:
            assert args == [f"bump-{kind}-pr", "--write-only", "--commit", f"--version={latest}",
                            f"owner/tap/{package}"], args
            Path(path).write_text(f"version {latest}\n")
            if release.get("fail_bump"):
                exit_status = 1
            else:
                subprocess.run(["git", "commit", "-qm", release["title"], "--", path], check=True)
elif args[0] == "api":
    assert "repos/owner/homebrew-tap/pulls" in args and "base=main" in args, args
    pulls = fixture["pulls"]
    head = next((arg.removeprefix("head=owner:") for arg in args if arg.startswith("head=owner:")), None)
    if head is not None:
        assert "state=all" in args, args
        states = [pr["state"] for pr in pulls if pr["head"]["ref"] == head]
        if states:
            print("open" if "open" in states else states[0])
    else:
        assert "--paginate" in args and "state=open" in args, args
        print(json.dumps([pr for pr in pulls if pr["state"] == "open"]))
else:
    assert args[0] == "pr" and "--search" not in args, args
    command = args[1]
    if command == "create":
        if fixture.get("fail_create"):
            exit_status = 1
        else:
            head = args[args.index("--head") + 1]
            title = args[args.index("--title") + 1]
            fixture["pulls"].append({
                "number": 300 + len(fixture["pulls"]), "state": "open", "title": title,
                "head": {"ref": head, "repo": {"full_name": "owner/homebrew-tap"}},
            })
    elif command == "close":
        pr = next(pr for pr in fixture["pulls"] if pr["number"] == int(args[2]))
        pr["state"] = "closed"
    else:
        raise AssertionError(args)

fixture_path.write_text(json.dumps(fixture))
sys.exit(exit_status)
'''


def pull_request(number, title, branch, *, state="open", repo=REPO):
    return {
        "number": number,
        "state": state,
        "title": title,
        "head": {"ref": branch, "repo": {"full_name": repo}},
    }


class AutobumpTests(unittest.TestCase):
    def setUp(self):
        directory = tempfile.TemporaryDirectory(prefix="autobump-test-")
        self.addCleanup(directory.cleanup)
        root = Path(directory.name)
        self.tap = root / "tap"
        self.tap.mkdir()
        self.origin = root / "origin.git"
        self.fixture_path = root / "fixture.json"
        self.summary = root / "summary.md"
        tools = root / "bin"
        tools.mkdir()
        for name in ("brew", "gh"):
            executable = tools / name
            executable.write_text("#!/usr/bin/env python3\n" + FAKE_TOOL)
            executable.chmod(0o755)
        self.env = dict(os.environ, PATH=f"{tools}{os.pathsep}{os.environ['PATH']}",
                        GIT_CONFIG_GLOBAL=os.devnull, GIT_CONFIG_NOSYSTEM="1",
                        TAP_ROOT=str(self.tap), FIXTURE=str(self.fixture_path),
                        GITHUB_REPOSITORY=REPO, GITHUB_STEP_SUMMARY=str(self.summary))

        self.fixture = {"calls": [], "pulls": [], "releases": {}}
        self.git("init", "--bare", "-q", str(self.origin))
        self.git("init", "-q", "-b", "main")
        self.git("config", "core.fsmonitor", "false")
        self.git("config", "user.name", "Autobump Tests")
        self.git("config", "user.email", "autobump@example.invalid")
        self.git("config", "commit.gpgsign", "false")
        self.git("remote", "add", "origin", str(self.origin))

    def git(self, *args):
        return subprocess.check_output(["git", *args], cwd=self.tap, env=self.env, text=True).strip()

    def add_release(self, name, kind, current, latest, *, title=None, fail_bump=False):
        directory = "Casks" if kind == "cask" else "Formula"
        path = f"{directory}/{name}.rb"
        (self.tap / directory).mkdir(exist_ok=True)
        (self.tap / path).write_text(f"version {current}\n")
        self.fixture["releases"][name] = dict(kind=kind, path=path, current=current, latest=latest,
                                               title=title or f"{name} {latest}", fail_bump=fail_bump)
        return path

    def publish_base(self):
        self.git("add", ".")
        self.git("commit", "-qm", "tap base")
        self.git("push", "-q", "origin", "main")

    def run_autobump(self, *packages, exit_status=0):
        self.fixture_path.write_text(json.dumps(self.fixture))
        start = self.git("rev-parse", "HEAD")
        result = subprocess.run(["bash", str(SCRIPT), "owner/tap", "main", *packages],
                                env=self.env, text=True, capture_output=True)
        self.fixture = json.loads(self.fixture_path.read_text())
        self.assertEqual(result.returncode, exit_status, result.stdout + result.stderr)
        self.assertEqual(self.git("rev-parse", "HEAD"), start)
        self.assertEqual(self.git("branch", "--show-current"), "main")
        self.assertEqual(self.git("status", "--short"), "")

    def test_publishes_after_previous_happier_bump_merged(self):
        path = self.add_release("happier", "cask", "0.2.26", "0.2.27")
        self.publish_base()
        self.fixture["pulls"] = [pull_request(279, "happier 0.2.26", "bump-happier-0.2.26", state="closed")]

        self.run_autobump("happier")

        ref = "bump-happier-0.2.27"
        self.assertEqual(self.git("--git-dir", str(self.origin), "show", f"{ref}:{path}"), "version 0.2.27")
        self.assertEqual(self.fixture["pulls"][-1], pull_request(301, "happier 0.2.27", ref))
        self.fixture["calls"].clear()
        self.run_autobump("happier")
        self.assertFalse(any(call[1:2] == ["bump-cask-pr"] for call in self.fixture["calls"]))
        self.assertEqual(len(self.fixture["pulls"]), 2)

    def test_leaves_the_same_closed_release_and_current_formula_alone(self):
        self.add_release("happier", "cask", "0.2.26", "0.2.27")
        self.add_release("prime-agent", "formula", "0.10.7", "0.10.7")
        self.publish_base()
        closed_pr = pull_request(282, "happier 0.2.27", "bump-happier-0.2.27", state="closed")
        self.fixture["pulls"] = [closed_pr]

        self.run_autobump("happier", "prime-agent")

        self.assertEqual(self.git("--git-dir", str(self.origin), "for-each-ref", "--format=%(refname:short)"), "main")
        self.assertEqual(self.fixture["pulls"], [closed_pr])

    def test_recovers_pushed_branch_and_then_closes_old_pr(self):
        self.add_release("mac-dictate-anywhere", "cask", "2.12.21,63", "2.12.23,65",
                         title="mac-dictate-anywhere 2.12.23")
        self.publish_base()
        old_pr = pull_request(283, "mac-dictate-anywhere 2.12.22", "bump-mac-dictate-anywhere-2.12.22-64")
        self.fixture["pulls"] = [old_pr]
        self.fixture["fail_create"] = True

        branch = "bump-mac-dictate-anywhere-2.12.23-65"
        self.run_autobump("mac-dictate-anywhere", exit_status=1)
        before = self.git("--git-dir", str(self.origin), "rev-parse", branch)
        self.assertEqual(self.fixture["pulls"], [old_pr])
        (self.tap / "unrelated.md").write_text("New base commit\n")
        self.publish_base()
        self.fixture["fail_create"] = False

        self.run_autobump("mac-dictate-anywhere")

        self.assertEqual(self.git("--git-dir", str(self.origin), "rev-parse", branch), before)
        self.assertEqual(self.fixture["pulls"][0]["state"], "closed")
        self.assertEqual(self.fixture["pulls"][1], pull_request(301, "mac-dictate-anywhere 2.12.23", branch))

    def test_failed_cask_update_leaves_formula_bump_isolated(self):
        self.add_release("happier", "cask", "0.2.26", "0.2.27", fail_bump=True)
        path = self.add_release("prime-agent", "formula", "0.10.6", "0.10.7")
        self.publish_base()

        self.run_autobump("happier", "prime-agent", exit_status=1)

        self.assertEqual(self.summary.read_text(), "### Failed package bumps\n- happier\n")
        branch = "bump-prime-agent-0.10.7"
        self.assertEqual(self.git("--git-dir", str(self.origin), "diff", "--name-only", "main", branch), path)
        self.assertEqual(self.fixture["pulls"], [pull_request(300, "prime-agent 0.10.7", branch)])


if __name__ == "__main__":
    unittest.main()
