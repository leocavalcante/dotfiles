#!/usr/bin/env python3
"""Regression tests for the right-side tmux status details."""

import os
from pathlib import Path
import subprocess
import tempfile
import unittest


SCRIPT = Path(__file__).with_name("tmux-status")


class TmuxStatusTest(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.home = Path(temp.name)
        self.project = self.home / "proj"
        self.project.mkdir()
        self.calls = self.home / "calls"
        bin_dir = self.home / "bin"
        bin_dir.mkdir()
        for name in ("date", "pmset", "termux-battery-status"):
            command = bin_dir / name
            command.write_text(f'#!/bin/sh\nprintf "%s\\n" "{name}" >> "$HOME/calls"\n')
            command.chmod(0o755)
        self.env = dict(os.environ, HOME=str(self.home),
                        PATH=f"{bin_dir}:{os.environ['PATH']}")
        for name in ("AWS_PROFILE", "PREFIX", "TERMUX_VERSION", "SSH_CONNECTION"):
            self.env.pop(name, None)

    def status(self, path, **env):
        result = subprocess.run(["sh", str(SCRIPT), str(path)],
                                env={**self.env, **env}, capture_output=True,
                                text=True, timeout=5)
        self.assertEqual(result.returncode, 0, result.stderr)
        return result.stdout

    def test_omits_date_time_and_battery(self):
        for env in ({}, {"TERMUX_VERSION": "test", "SSH_CONNECTION": "test"}):
            with self.subTest(env=env):
                self.assertEqual(self.status(self.project, AWS_PROFILE="dev", **env),
                                 "dev  ")
        self.assertFalse(self.calls.exists(), "Time and battery must not be queried")

    def test_shows_branch_without_directory(self):
        subprocess.run(["git", "init", "-q", "-b", "feature", str(self.project)],
                       env=self.env, check=True)
        git = ["git", "-C", str(self.project)]
        subprocess.run([*git, "-c", "user.name=Test", "-c", "user.email=test@example.com",
                        "commit", "-q", "--allow-empty", "--no-gpg-sign", "-m", "test: create fixture"],
                       env=self.env, check=True)
        self.assertEqual(self.status(self.project, AWS_PROFILE="dev"), "feature  dev  ")

    def test_home_without_details_is_empty(self):
        self.assertEqual(self.status(self.home), "")


if __name__ == "__main__":
    unittest.main()
