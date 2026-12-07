"""Tests for Homebrew cask definitions in Casks/."""

from pathlib import Path
import re
import unittest

ROOT = Path(__file__).resolve().parents[1]


class SkretCaskTest(unittest.TestCase):
    def test_cobra_completions_do_not_duplicate_completion_subcommand(self) -> None:
        cask_text = (ROOT / "Casks" / "skret.rb").read_text(encoding="utf-8")
        stanza = re.search(
            r"generate_completions_from_executable\b[\s\S]*?(?=\n\s*(?:#|end\b))",
            cask_text,
        )
        self.assertIsNotNone(stanza)
        block = stanza.group(0)
        self.assertIn("shell_parameter_format: :cobra", block)
        self.assertNotRegex(block, r'["\']completion["\']')


if __name__ == "__main__":
    unittest.main()
