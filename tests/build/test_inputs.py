"""Only input acceptance/rejection; synthetic bytes, no private ROM fixture."""

import hashlib
import json
from pathlib import Path
import sys
import tempfile
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "scripts/build"))
from inputs import verify_input


class ReferenceInputTests(unittest.TestCase):
    def setUp(self):
        temporary = tempfile.TemporaryDirectory()
        self.addCleanup(temporary.cleanup)
        self.root = Path(temporary.name)
        (self.root / "assets").mkdir()
        self.image = self.root / "fixture.dat"
        data = b"synthetic reference input"
        self.image.write_bytes(data)
        manifest = {
            "images": [{"id": "jp", "file": self.image.name, "size": len(data), "sha1": hashlib.sha1(data).hexdigest()}]
        }
        (self.root / "assets/manifest.json").write_text(json.dumps(manifest), encoding="utf-8")

    def test_matching_input_is_accepted(self):
        self.assertEqual(verify_input(self.root, "jp"), self.image)

    def test_missing_input_is_rejected(self):
        self.image.unlink()
        with self.assertRaisesRegex(ValueError, "Missing input"):
            verify_input(self.root, "jp")

    def test_same_size_wrong_content_is_rejected(self):
        self.image.write_bytes(b"!" * self.image.stat().st_size)
        with self.assertRaisesRegex(ValueError, "Mismatched input"):
            verify_input(self.root, "jp")

    def test_undeclared_revision_is_rejected(self):
        with self.assertRaisesRegex(ValueError, "Unsupported revision"):
            verify_input(self.root, "other")


if __name__ == "__main__":
    unittest.main()
