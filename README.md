# Nuts & Milk (Japan): maintained source

Annotated ca65 source for the Japan NROM release: 16 KiB PRG and 8 KiB CHR.
Build the original image, change assembly or extracted assets, or edit the game
through Retrolarium Studio. Japan (`jp`) is the only supported revision.

This is work in progress towards the first `source-1.0`, following the
[maintained-source standard](https://github.com/Retrolarium/retrolarium-studio/blob/main/docs/source_project_standard.md).
There is no qualified source release/tag yet. For agent tasks, start with
[AGENTS.md](AGENTS.md). Origin, credits and distribution scope are in
[NOTICE.md](NOTICE.md); this checkout does not grant a license to the original
game program or assets.

## Quick start

You need Python 3.11 or later, GNU Make and Retrolarium Kit (`rltool` on
`PATH`). Kit supplies and verifies ca65/ld65; a separate system cc65
installation is not required. This source layout and `profile-check` require the
corresponding development Kit changes (tested with `d0ce2a3`); an installed
package with the same version number is not sufficient proof of compatibility.

Place your own matching ROM at the repository root as `nuts-milk-j.nes`:

```text
size:   24592 bytes
SHA256: e70b0059f7e3fea7ebaebf2bc4b80468ddad0b04e344e8e5359a3fa55f48dd28
```

Then run from the repository root:

```sh
make help
make split
make verify
make profile-check
```

The ROM is `build/revisions/jp/nuts-milk.nes`; the same directory contains `.o`,
`.lst`, `.lbl`, `.map` and `.dbg` files. An untouched build must match the
complete original ROM, including header and CHR.

To use a Kit checkout instead of an installed command, pass for example
`RLTOOL="python /path/to/retrolarium-kit/rltool.py"` to Make. `PYTHON`, `CA65`
and `LD65` can also be overridden explicitly. Run `make build REVISION=jp` for
the declared revision; unknown revisions fail.

**`make split` overwrites extracted assets.** Run it once when setting up, or
deliberately to reset asset edits. Ordinary builds never split again and consume
the current assembly and assets, including your edits. Missing assets fail with
a diagnostic. `make verify` intentionally fails for a modified ROM.

## Commands

| Command                                 | Meaning                                                                  |
| --------------------------------------- | ------------------------------------------------------------------------ |
| `make split`                            | Extract the 37 private ranges using the manifest; overwrites asset edits |
| `make build`                            | Assemble current source/assets into `build/revisions/jp/`                |
| `make verify`                           | Build and require exact equality with the declared original image        |
| `make verify-revisions`                 | Verify every declared revision; missing reference ROM fails              |
| `make profile-check`                    | Build and compare eight fixed resource spans with ld65 symbols           |
| `make prepare` / `validate`             | Prepare/validate the isolated Studio project                             |
| `make studio-build` / `studio-verify`   | Build the Studio project / check its artifact is current                 |
| `make studio-check`                     | Check an unchanged Studio preparation/build against the original         |
| `make check`                            | Exact revision verification, profile placement and Studio check          |
| `make lint` / `format-check` / `format` | Shared source/text checks / apply formatting                             |
| `make hooks`                            | Install the shared Kit Git hooks                                         |
| `make clean`                            | Remove root `build/`; retain assets and Studio projects                  |

Exact ROM verification and Studio artifact currentness are different checks.
`studio-verify` accepts a deliberately edited, current artifact; it does not
claim that artifact equals the original ROM.

## Source map and editing

```text
src/revisions/jp.asm       Japan entry point
src/main.asm, src/prg.asm  container and native module order/assertions
src/system/               reset and frame services
src/game/                 session, player, actors, collisions, DESIGN and title
src/rendering/            PPU, stage/HUD, metasprites and OAM
src/audio/                native sound driver and score includes
src/data/                 stage codec
src/memory/               hardware, RAM roles and native constants
config/linker/            native NROM layout
config/game_profile.json  revision/resource ownership and editable limits
config/profile_tables.json  source labels backing eight fixed resource spans
assets/manifest.json      original asset offsets, sizes and hashes
assets/generated/        private extracted payloads, ignored by Git
build/                    assembler outputs, ignored by Git
.retrolarium/             isolated Studio projects, ignored by Git
```

All 27 included modules are maintained directly. The disassembler was a
bootstrap tool; regeneration must not overwrite annotations. Native placement
assertions in [prg.asm](src/prg.asm) preserve the fixed `$C000-$FFFF` layout.
Arbitrary code growth/relocation is not supported by this build contract.

- Change `InitialSpareLives` in [constants.inc](src/memory/constants.inc) from
  `2` to `3`, then `make build`: the start initializer gains one spare life.
  Restore `2` before exact verification. This changes spare lives, not the
  active player's current life.
- Edit a tile in `assets/generated/chr.bin`, then `make build`. The 8 KiB CHR
  asset contains two 4 KiB pattern banks, 256 NES 2bpp tiles per bank. Keep its
  size unchanged; use Studio for a visual tile editor.
- For enemy behavior, start at [ChooseEnemyRoute](src/game/enemy_ai.asm) and
  [UpdateAllEnemies](src/game/enemies.asm). Eight-byte slot fields and shared
  scratch lifetimes are named in [ram.inc](src/memory/ram.inc).
- Stage decoding is in [stage_codec.asm](src/data/stage_codec.asm); rendering
  and marker allocation are in
  [stage_render.asm](src/rendering/stage_render.asm). Prefer Studio for packed
  level edits: the 50 stages share a bounded pool.
- Audio interpretation is in [audio.asm](src/audio/audio.asm). Extracted music
  remains private; resource ownership and preview details are documented in
  [Kit's game notes](https://github.com/Retrolarium/retrolarium-kit/blob/main/docs/nuts_milk.md).

Native-span assertions detect placement drift. `profile-check` compares CHR,
levels, the two palette spans, title, score data, actor motion and terrain
metatiles with source labels. It does not prove every individual operand or
dynamic pointer is understood. Use meaningful confirmed names and retain
explicit unknowns instead of guessing them away.

## Retrolarium Studio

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

## Checks and remaining limits

Local acceptance covers fresh exact builds, intentional source and asset edits,
exact-check rejection of those edits, restoration, missing inputs, profile
drift, and combined code/document builds. GUI recipes live with Studio under
`tools/gui_regression/source_suites/nuts_milk_jp.json`; they check controlled
edits, Undo/Redo, save/reopen and full ROM hashes. Functional success and manual
approval of permanent baselines are separate. Pending baselines are not PASS.

Native DESIGN persists stage one in RAM; its non-first-stage encoder targets PRG
addresses that NROM cannot write. Studio uses Kit's offline writer. Descriptor
code four, attract execution lifetime and the record-like `$FFAB-$FFF8` tail
remain unqualified and outside promised writable resources. Unknown bytes stay
manifest-backed. The current evidence does not establish a longplay of all 50
stages or every-platform acceptance.

ROMs, extracted payloads, generated projects, captures and reports stay out of
Git. Security/ACL/race suites and broad suites containing them run only on
GitHub. Before a qualified `source-1.0`, complete manual baseline acceptance and
coordinate final immutable source/catalog/dependency pins with Kit and Studio.
Publishing this source does not qualify existing application packages.
