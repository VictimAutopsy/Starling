import hashlib
import io
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import unittest
from unittest.mock import patch

SOURCE = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(SOURCE))
import update


class Updates(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.root = Path(temp.name)
        self.pack = self.root / update.PACK
        self.pack.write_bytes(b"working")
        self.payload = update.HEADER + bytes(2048)
        self.release = dict(id=12, tag_name="harbor-3-1", draft=False, prerelease=False,
                            assets=[dict(id=1, name=update.PACK, size=len(self.payload),
                                         digest="sha256:" + hashlib.sha256(self.payload).hexdigest())])

    def install(self, data):
        with patch.object(update, "fetch", return_value=io.BytesIO(data)):
            return update.apply(self.root, self.release)

    def test_upgrade_and_recovery(self):
        self.install(self.payload)
        self.assertEqual(self.pack.read_bytes(), self.payload)
        self.assertEqual(self.install(b""), "Already current")
        self.release["id"] = 2
        self.assertEqual(self.install(b""), "Already current")
        with patch.object(update, "ROOT", self.root), patch.object(sys, "argv", ["update.py", "--rollback"]):
            update.main()
        self.assertEqual(self.pack.read_bytes(), b"working")
        self.assertTrue((self.root / "updates.off").exists())

    def test_invalid(self):
        for data in [self.payload[:-1], self.payload + b"x", self.payload[:-1]+b"x", bytes(len(self.payload))]:
            with self.assertRaises(ValueError):
                self.install(data)
            self.assertEqual(self.pack.read_bytes(), b"working")
            self.assertFalse((self.root / ".harbor-release").exists())

    def test_offline(self):
        with patch.object(update, "fetch", side_effect=TimeoutError):
            with self.assertRaises(TimeoutError):
                update.apply(self.root, self.release)
        self.assertEqual(self.pack.read_bytes(), b"working")

    def test_launcher_fallback(self):
        shutil.copy(SOURCE / "Play-Deck.sh", self.root)
        (self.root / "update.py").write_text("raise SystemExit(1)")
        runtime = self.root / "godot-runtime"
        runtime.write_text('#!/bin/sh\necho "$@"\n')
        runtime.chmod(0o700)
        out = subprocess.check_output(["sh", self.root / "Play-Deck.sh", "--headless"], text=True)
        self.assertIn("--main-pack Starling.pck", out)
        self.assertTrue(out.strip().endswith("--headless -- deck"))

    def test_no_credentials(self):
        with patch.object(update, "urlopen") as request:
            update.fetch("assets/1", True)
            req = request.call_args.args[0]
            self.assertNotIn("Authorization", req.headers)
            self.assertFalse(req.has_header("Authorization"))
            self.assertEqual(req.full_url, update.API + "assets/1")

    def test_no_setup_on_sd_card(self):
        with patch.object(update, "ROOT", self.root), patch.object(update, "latest", return_value=self.release), \
             patch.object(update, "fetch", return_value=io.BytesIO(self.payload)), \
             patch.object(update.os, "link", side_effect=OSError):
            self.assertIn("Installed", update.main())
        self.assertEqual(self.pack.read_bytes(), self.payload)
        self.assertEqual((self.root / "Starling.previous.pck").read_bytes(), b"working")


if __name__ == "__main__":
    unittest.main()
