"""Check the reference input without overwriting extracted asset edits."""

from __future__ import annotations

import argparse
import hashlib
import json
from pathlib import Path


def verify_input(root: Path, revision: str) -> Path:
    manifest = json.loads((root / "assets/manifest.json").read_text(encoding="utf-8"))
    image = next((item for item in manifest["images"] if item["id"] == revision), None)
    if image is None:
        raise ValueError(f"Unsupported revision: {revision}")
    path = root / image["file"]
    if not path.is_file():
        raise ValueError(f"Missing input: {image['file']}")
    data = path.read_bytes()
    if len(data) != image["size"] or hashlib.sha1(data).hexdigest() != image["sha1"]:
        raise ValueError(f"Mismatched input: {image['file']}")
    return path


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", type=Path, default=Path(__file__).resolve().parents[2])
    parser.add_argument("--revision", default="jp")
    args = parser.parse_args()
    try:
        path = verify_input(args.root, args.revision)
    except (OSError, ValueError, KeyError) as error:
        parser.exit(1, f"error: {error}\n")
    print(f"[OK] reference input matches {args.revision}: {path.name}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
