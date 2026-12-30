"""Chay install.sh trong HOME gia, voi niri/noctalia/curl gia."""
import os
import shutil
import subprocess
import tempfile
import tomllib
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def find_bash():
    # Windows: "bash" co the la WSL, nen lay bash di kem Git.
    if os.name == "nt":
        for parent in Path(shutil.which("git")).parents:
            if (parent / "bin" / "bash.exe").exists():
                return str(parent / "bin" / "bash.exe")
    return "bash"


class InstallTest(unittest.TestCase):
    def setUp(self):
        (ROOT / ".tmp").mkdir(exist_ok=True)
        self.home = Path(tempfile.mkdtemp(dir=ROOT / ".tmp"))
        self.addCleanup(shutil.rmtree, self.home, True)
        self.config = self.home / ".config" / "niri" / "config.kdl"
        self.alacritty = self.home / ".config" / "alacritty" / "alacritty.toml"
        self.noctalia = self.home / ".config" / "noctalia" / "zz-rice.toml"
        self.config.parent.mkdir(parents=True)
        self.alacritty.parent.mkdir(parents=True)
        self.config.write_text("goc\n", newline="\n")
        self.alacritty.write_text("cu\n", newline="\n")
        self.stub("niri")
        self.stub("noctalia")
        self.stub("curl", 'echo img > "$3"')

    def stub(self, name, body="exit 0"):
        path = self.home / "bin" / name
        path.parent.mkdir(exist_ok=True)
        path.write_text(f"#!/bin/sh\n{body}\n", newline="\n")
        path.chmod(0o755)

    def run_install(self, *args):
        # PATH dat ben trong bash de stub dung truoc curl that.
        script = 'export PATH="$(cd "$HOME/bin" && pwd):$PATH"; exec bash install.sh "$@"'
        return subprocess.run(
            [find_bash(), "-c", script, "x", *args], cwd=ROOT,
            env={**os.environ, "HOME": self.home.as_posix()},
            capture_output=True,
        )

    def test_install_twice_then_restore(self):
        for _ in range(2):
            self.assertEqual(self.run_install().returncode, 0)
        self.assertEqual(self.config.read_text().count("rice.kdl"), 1)
        tomllib.loads(self.alacritty.read_text(encoding="utf-8"))
        tomllib.loads(self.noctalia.read_text(encoding="utf-8"))
        self.assertEqual(self.run_install("restore").returncode, 0)
        self.assertEqual(self.config.read_text(), "goc\n")
        self.assertEqual(self.alacritty.read_text(), "cu\n")
        self.assertFalse(self.noctalia.exists())

    def test_fastfetch_backup_and_restore(self):
        fetch = self.home / ".config" / "fastfetch" / "config.jsonc"
        # khong co cau hinh cu: restore xoa file cua rice
        self.assertEqual(self.run_install().returncode, 0)
        self.assertTrue(fetch.exists())
        self.assertEqual(self.run_install("restore").returncode, 0)
        self.assertFalse(fetch.exists())
        # co cau hinh cu: restore tra lai, ke ca sau khi cai 2 lan
        fetch.write_text("cu\n", newline="\n")
        for _ in range(2):
            self.assertEqual(self.run_install().returncode, 0)
        self.assertEqual(self.run_install("restore").returncode, 0)
        self.assertEqual(fetch.read_text(), "cu\n")

    def test_niri_error_rolls_back(self):
        self.stub("niri", "exit 1")
        self.assertEqual(self.run_install().returncode, 1)
        self.assertEqual(self.config.read_text(), "goc\n")
        self.assertEqual(self.alacritty.read_text(), "cu\n")

    def test_noctalia_error_drops_bar_file(self):
        self.stub("noctalia", '[ "$1" = config ] && exit 1\nexit 0')
        self.assertEqual(self.run_install().returncode, 0)
        self.assertFalse(self.noctalia.exists())


if __name__ == "__main__":
    unittest.main()
