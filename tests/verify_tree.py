"""Static validation for the n210-hybrid-os live-build tree."""

from __future__ import annotations

import pathlib
import re
import stat
import subprocess
import unittest
import xml.etree.ElementTree as ET

ROOT = pathlib.Path(__file__).resolve().parent.parent
PKG_DIR = ROOT / "config" / "package-lists"
PKG_RE = re.compile(r"^[a-z0-9][a-z0-9+.-]*[a-z0-9+]$")
BANNED_PKGS = {"tint2", "xfce4-whiskermenu-plugin", "zram-tools", "snapd", "flatpak", "waydroid", "plymouth"}


class TestN210HybridOsTree(unittest.TestCase):
    def test_scripts_lf_executable_and_syntax(self):
        scripts = [
            (ROOT / "build.sh", "bash"),
            (ROOT / "config/hooks/normal/0100-n210-tune.hook.chroot", "dash"),
            (ROOT / "config/includes.chroot/usr/local/sbin/n210-modules", "bash"),
            (ROOT / "config/includes.chroot/etc/skel/.config/openbox/autostart", "sh"),
        ]
        for path, shell in scripts:
            with self.subTest(script=str(path.relative_to(ROOT))):
                raw = path.read_bytes()
                self.assertNotIn(b"\r\n", raw)
                self.assertTrue(path.stat().st_mode & stat.S_IXUSR)
                res = subprocess.run([shell, "-n", str(path)], capture_output=True, text=True)
                self.assertEqual(res.returncode, 0, res.stderr)

    def test_build_sh_uses_corrected_live_build_flags(self):
        text = (ROOT / "build.sh").read_text(encoding="utf-8")
        self.assertIn("-b iso-hybrid", text)
        self.assertNotIn("--binary-images", text)
        self.assertIn('--bootloaders "syslinux,grub-efi"', text)
        self.assertIn("--chroot-squashfs-compression-type zstd", text)
        self.assertNotIn(" --compression zstd", text)

    def test_all_package_lists_valid_and_disjoint(self):
        files = sorted(PKG_DIR.glob("*.list.chroot"))
        self.assertEqual(
            [f.name for f in files],
            ["01-core.list.chroot", "02-xorg-audio.list.chroot", "03-desktop.list.chroot", "04-net-diag.list.chroot"],
        )
        seen_global: dict[str, str] = {}
        for f in files:
            raw = f.read_bytes()
            self.assertNotIn(b"\r\n", raw)
            for i, line in enumerate(raw.decode("utf-8").splitlines(), 1):
                s = line.strip()
                if not s or s.startswith("#"):
                    continue
                self.assertRegex(s, PKG_RE, f"{f.name}:{i}: invalid package {s!r}")
                self.assertNotIn(s, BANNED_PKGS, f"{f.name}:{i}: banned package {s!r}")
                self.assertNotIn(s, seen_global, f"duplicate {s!r} in {f.name} and {seen_global.get(s)}")
                seen_global[s] = f.name

    def test_openbox_rc_xml_valid(self):
        ET.parse(ROOT / "config/includes.chroot/etc/skel/.config/openbox/rc.xml")

    def test_autostart_passes_explicit_picom_config(self):
        text = (ROOT / "config/includes.chroot/etc/skel/.config/openbox/autostart").read_text(encoding="utf-8")
        self.assertIn('picom --config "$HOME/.config/picom/picom.conf"', text)


if __name__ == "__main__":
    unittest.main(verbosity=2)
