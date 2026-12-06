# Origin, credits and distribution scope

This independent maintained-source checkout reconstructs the Japan NROM release
of **Nuts & Milk** from the privately supplied reference ROM identified in
README. Its in-game notice identifies **1984 HUDSON SOFT**. The original
program/version field credits **KIKU** and carries the date **1984-05-29**.
These are preserved original credits, not claims about the present rights
holder. The original fields remain in private split assets, without editing
their bytes.

## Source provenance and authorship

The assembly was bootstrapped locally from reviewed Retrolarium generic-003
instruction facts, then annotated and organized directly. No external game
source reconstruction is vendored in the tracked tree. Git authors/co-authors
record the reconstruction and maintenance work; they do not claim authorship of
the original game program, art, music or other native content.

Original game code and data are not relicensed by this checkout. No blanket
open-source license is assigned to the reconstructed original program. No
separate license has yet been selected for the new maintenance contributions.
This notice records attribution and provenance; permission to publish the
reconstructed original code has not been established by this technical review.

## Private inputs and history

Supply the exact private ROM listed in README. The manifest contains extraction
ranges, lengths and digests, not original payloads. ROMs, extracted resources,
builds, prepared projects, audio, screenshots and reports are not distributed in
the tracked tree or its cleaned reachable commit history.

Local history was rewritten to replace embedded payload tables with bounded
manifest-backed extraction. Early commits consequently include the split
prerequisites needed for their clean builds. Native helper byte blocks were
spelled as instructions, and stale renamed call sites in intermediate commits
were repaired without changing the reconstructed ROM. Authors, dates and
co-author trailers were retained. All 19 rewritten states rebuild exactly.
Private pre-cleanup backups and rewrite evidence live outside this repository;
never add them as files, branches, tags or other publication refs.

## External tools

These tools are separate dependencies, not vendored game source or bundled
binaries in this checkout:

| Tool                     | Declared license | Source of the notice                                         |
| ------------------------ | ---------------- | ------------------------------------------------------------ |
| Retrolarium Kit          | GPL-3.0-or-later | Kit `pyproject.toml`, README and LICENSE                     |
| Retrolarium disassembler | GPL-3.0-or-later | Disassembler `pyproject.toml`, README and LICENSE            |
| cc65 ca65/ld65           | Zlib             | Kit's pinned toolchain manifest and `licenses/cc65-Zlib.txt` |

Obtain the tools with their own accompanying license notices. Their licenses are
listed for dependency attribution; this checkout does not present them as a
license grant for the original game. MAME is an optional external Playtest tool
and is not included here.
