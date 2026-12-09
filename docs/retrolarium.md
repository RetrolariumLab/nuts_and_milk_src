# Editing in Retrolarium Studio

With the matching Kit and Studio plugin, run `make studio-verify`, then open
`.retrolarium/jp/nuts-milk-jp.rlj`. The edited ROM is
`.retrolarium/jp/build/nuts-milk-edited.nes`.

Preparation copies maintained source into a project and extracts its own
hash-matched original assets. Edits to root `assets/generated/` belong to the
direct Make build; Studio edits its project documents. Refresh carries saved
document edits forward only when their original baseline remains compatible. Its
source snapshot is immutable: edit maintained code in the repository and prepare
again. Kit assembles that source and merges document changes, preserving
independent code edits and rejecting incompatible writes to the same byte.
Before merging edits, the matching Kit also checks all eleven editable native
spans against fresh linker symbols, including the three record tables. Updating
an older checkout requires both the complete `config/profile_tables.json` and
the compatible Kit revision linked in the build documentation.

Editors cover all 50 stages, title screen, both CHR banks, four shared terrain
metatiles, palettes, fixed-cadence score pitches, helicopter
motion/configuration and bounded stage settings. A stage has at most three
enemies, two springs and five shared fruit slots; free a compatible slot before
adding to a full category. Additional actor/hazard animation views reuse
editable CHR with read-only native frame mappings. Music and sound effects are
separate groups; Listen is host-side synthesis from extracted parameters,
including conditional noise auditions.

Playtest uses MAME and a separate launch image for stage/player overrides. Saved
ROM bytes remain unchanged. Automated development runs are silent; ordinary
Studio playback retains sound. There is no Demo editor: attract-stream writable
lifetime bounds remain unqualified.

## Acceptance scope

Kit/Studio own the codecs and GUI tests; they are not duplicated here. The local
source suite has 19 recipes covering editor roundtrips and bounded silent MAME
Playtest. Each applicable edit checks original/edit/Undo/Redo/reopen ROM builds.
Three representative recipes were rerun after the source-layout/build changes;
this is not a new complete 19-case acceptance of those changes.

All permanent hashes remain pending manual review and independent repeats.
`BASELINE_PENDING` is not PASS. A qualified source tag, public catalog import
and release-package acceptance are separate remaining steps. See
[unknowns and limits](unknowns.md),
[Kit notes](https://github.com/Retrolarium/retrolarium-kit/blob/main/docs/nuts_milk.md)
and
[Studio GUI guide](https://github.com/Retrolarium/retrolarium-studio/blob/main/docs/gui_source_projects.md).
