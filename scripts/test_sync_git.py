#!/usr/bin/env python3
"""Test the Git transport deadline and exit handling."""

from contextlib import redirect_stderr
import io
import os
from pathlib import Path
import tempfile
import time
import unittest
from unittest.mock import patch

import sync_git


class GitDeadlineTest(unittest.TestCase):
    def test_preserves_git_exit_code(self):
        with patch.object(sync_git.subprocess, "Popen") as popen:
            popen.return_value.wait.return_value = 23
            popen.return_value.poll.return_value = 23
            self.assertEqual(sync_git.main(["push", "origin", "main"]), 23)
            popen.assert_called_once_with(
                ["git", "push", "origin", "main"], start_new_session=True,
            )

    def test_timeout_kills_git_and_credential_helpers(self):
        with tempfile.TemporaryDirectory(prefix="config-sync-timeout-") as temp:
            root = Path(temp)
            started = root / "started"
            leaked = root / "leaked"
            git = root / "git"
            git.write_text(
                '#!/bin/sh\n'
                '(sleep 0.5; printf leaked > "$LEAK_MARKER") &\n'
                'printf started > "$START_MARKER"\n'
                'wait\n'
            )
            git.chmod(0o755)
            error = io.StringIO()
            with patch.dict(os.environ, {
                "PATH": f"{root}:{os.environ['PATH']}",
                "START_MARKER": str(started),
                "LEAK_MARKER": str(leaked),
            }), patch.object(sync_git, "TIMEOUT_SECONDS", 0.2), redirect_stderr(error):
                self.assertEqual(sync_git.main(["push", "origin", "main"]), 124)
            self.assertTrue(started.exists(), "fixture did not reach the credential helper")
            self.assertIn("timed out", error.getvalue())
            self.assertIn("unlock your login keyring/keychain", error.getvalue())
            self.assertIn("Check the remote HEAD", error.getvalue())
            time.sleep(0.7)
            self.assertFalse(leaked.exists(), "credential helper survived the deadline")

    def test_interrupt_terminates_git_process_group(self):
        with patch.object(sync_git.subprocess, "Popen") as popen, \
                patch.object(sync_git.os, "killpg") as killpg:
            process = popen.return_value
            process.wait.side_effect = [KeyboardInterrupt, 0]
            process.poll.return_value = None
            self.assertEqual(sync_git.main(["fetch", "origin"]), 130)
            killpg.assert_called_once_with(process.pid, sync_git.signal.SIGKILL)


if __name__ == "__main__":
    unittest.main()
