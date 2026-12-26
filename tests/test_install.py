import contextlib
import io
import unittest
from pathlib import Path
from shutil import rmtree
from uuid import uuid4

from install import install


ROOT = Path(__file__).resolve().parents[1]


class InstallTest(unittest.TestCase):
    def test_install_repeat_and_preserve_a_conflict(self):
        profile = (ROOT / f"duo-test-{uuid4().hex}").resolve()
        self.assertEqual(profile.parent, ROOT)
        profile.mkdir()
        self.addCleanup(rmtree, profile)
        claude = profile / "claude" / "skills" / "duo" / "SKILL.md"
        codex = profile / "codex" / "skills" / "duo" / "SKILL.md"
        destinations = [claude, codex]
        source = (ROOT / "SKILL.md").read_bytes()

        codex.parent.mkdir(parents=True)
        codex.write_bytes(b"Customized skill")
        with self.assertRaisesRegex(SystemExit, "Existing version kept"):
            install(source, destinations)
        self.assertEqual(codex.read_bytes(), b"Customized skill")
        self.assertFalse(claude.exists())

        codex.unlink()
        with contextlib.redirect_stdout(io.StringIO()):
            install(source, destinations)
        self.assertEqual(claude.read_bytes(), source)
        self.assertEqual(codex.read_bytes(), source)

        with contextlib.redirect_stdout(io.StringIO()) as repeated:
            install(source, destinations)
        self.assertEqual(repeated.getvalue().count("Already installed:"), 2)


if __name__ == "__main__":
    unittest.main()
