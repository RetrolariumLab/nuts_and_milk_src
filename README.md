# Nuts & Milk (Japan): maintained source

This is the maintained-source checkout for the Japan NROM release: 16 KiB PRG
and 8 KiB CHR. It is being prepared for its first `source-1.0` release, under
the
[maintained-source standard](https://github.com/Retrolarium/retrolarium-studio/blob/main/docs/source_project_standard.md).
That release is not qualified or tagged yet. Only Japan is declared; other ROM
revisions are not implied.

The 6502 assembly was bootstrapped from reviewed Retrolarium generic-003 facts
and is now maintained directly. Original game code and asset ownership are not
relicensed by this checkout. Private ROMs and extracted payloads are not
redistributed. [Origin, credits and distribution scope](NOTICE.md) records the
original Hudson Soft/KIKU credits and dependency notices. Publication permission
and licensing of the reconstructed original program remain unestablished.

## Build and edit

Use the matching Retrolarium Kit with its pinned ca65/ld65 toolchain. Supply
your own matching ROM as `nuts-milk-j.nes`:

```text
size:   24592 bytes
SHA256: e70b0059f7e3fea7ebaebf2bc4b80468ddad0b04e344e8e5359a3fa55f48dd28
```

Run from this directory; the same CLI works without Make:

```sh
rltool assets split --image jp
rltool studio prepare nuts_milk.rlj --revision jp
rltool studio validate .retrolarium/jp/nuts-milk-jp.rlj
rltool studio build .retrolarium/jp/nuts-milk-jp.rlj
rltool studio verify .retrolarium/jp/nuts-milk-jp.rlj
rltool studio check nuts_milk.rlj --revision jp
```

`make help` lists the equivalent shortcuts. Missing ROMs are failures, not
successful revision checks. Open `.retrolarium/jp/nuts-milk-jp.rlj` in Studio.
Output is `.retrolarium/jp/build/nuts-milk-edited.nes`; an untouched build must
match the full input SHA-256. Use Kit's ordinary refresh flow after source
changes; it preserves saved edits only when their original baseline remains
compatible.

## Source and resources

Despite its historical directory name, `generated/src/prg.asm` is the
authoritative module/linker map. Its 27 included assembly modules are maintained
directly; never regenerate over them. Native-span assertions retain the original
`$C000-$FFFF` layout. Builds currently promise fixed placement, not relocation.

| Area                      | Source modules                                                                 |
| ------------------------- | ------------------------------------------------------------------------------ |
| Entry, sessions and input | `boot`, `game_flow`, `main_loop`, `controls`, `title`                          |
| Player and collisions     | `player_lives`, `player_motion`, `player_oam`, `collision`                     |
| Actors and movement       | `enemies`, `enemy_ai`, `helicopter`, `bonus_actors`, `fruit`, `springs_motion` |
| Scenes and drawing        | `round_goal`, `rewards`, `stage_render`, `metasprite`, `oam_helpers`           |
| Shared services           | `score`, `stage_codec`, `ppu_coordinates`, `ppu_queue`, `ppu_control`, `audio` |

Files are under `generated/src/` with `.asm` extensions. `hardware.inc` names
NES registers; `ram.inc` names confirmed persistent state and qualified aliases
for reused scratch. Important units, native entry/ownership boundaries and
remaining uncertainties are documented beside the consuming routines. Some local
branch labels retain CPU addresses; these are navigation anchors, not claims of
full engine understanding.

`assets/manifest.json` extracts 37 ranges (header, CHR and 35 PRG ranges), each
with original offsets, sizes and SHA-1. Assembly consumes the private payloads
with `incbin`; original asset byte tables are not embedded in source. The split
includes levels, palettes, screen/goal/reward packets, descriptors, audio and
motion parameters, the attract input program and the unclassified PRG tail.
`generated/assets/` stays ignored. Alignment fill remains ordinary assembly.

`rltool lint` applies the shared ca65, label-length, text and Core format
checks. `make format` applies those shared formatters and `make format-check`
checks without changing files. There is no game-specific regeneration/audit
pipeline.

`config/game_profile.json` defines native ownership and capacities. Kit owns
codecs, views and builds; Studio owns the Qt plugin. The editors cover all 50
stages, title screen, both CHR banks, four shared terrain metatiles, palettes,
fixed score pitches, helicopter motion/configuration and bounded stage settings.
The level object limits are three enemies, two springs and five shared fruit
slots per stage; free a compatible slot before adding to a full category.

Music and sound effects occupy separate groups. Kit synthesizes previews from
extracted native parameters, including conditional noise auditions; it does not
execute the game's driver for Listen. Additional animation views reuse editable
CHR but keep native frame/state mapping read only. See Kit's
[Nuts & Milk notes](https://github.com/Retrolarium/retrolarium-kit/blob/main/docs/nuts_milk.md)
and
[audio names](https://github.com/Retrolarium/retrolarium-kit/blob/main/docs/nuts_milk_audio.md).

Playtest uses normal gameplay initialization in MAME. Stage/player overrides
exist only in a separate launch image; saved ROM bytes stay unchanged. Automated
runs use silent mode. Ordinary Studio playback retains sound. Attract play reads
a fixed 18-record button/countdown program. Its durations count control reads
(sometimes several per video frame), and zero represents 256 reads. There is no
Demo editor yet: writable stream/lifetime bounds still need qualification. The
private split preserves the native program exactly.

## Qualified limits and release work

The maintained source has semantic routine entries, organized native modules,
manifest-backed data and exact Japan builds. This is preparation for a source
release, not a tagged or published acceptance claim.

- Native DESIGN persists stage one in RAM. Its retained non-first-stage encoder
  targets PRG addresses, which NROM cannot write; Studio uses Kit's offline
  writer instead.
- The meaning of descriptor code four, the execution lifetime of the attract
  input program and the record-like `$FFAB-$FFF8` tail remain unqualified. They
  are preserved exactly and are outside the promised writable resources. Shared
  scratch and unused helpers retain explicit qualifications in source.
- GUI evidence covers controlled edits, save/reopen, Undo/Redo, audio synthesis
  and bounded silent MAME Playtest. It does not imply a longplay of all 50
  stages or every-platform acceptance. Permanent output baselines require manual
  review and three clean repeats; the runner never approves them automatically.
- The initial 19 historical states have been cleaned of embedded payload tables
  and each rebuilds exactly. The private backup and rewrite evidence stay
  outside this repository. Do not restore them as publication branches or tags.
- Before publication, resolve the permission/licensing scope described in
  [NOTICE](NOTICE.md); this technical cleanup does not establish a
  redistribution license for the reconstructed original game program.
- Coordinate immutable source/catalog commit and content pins with Kit and
  Studio, final acceptance and `source-1.0`. The latest integration corrections
  are still local; publishing this work-in-progress source does not release
  those Kit/Studio changes or qualify existing application packages.

Private GUI evidence remains outside this repository. Functional roundtrips are
verified separately from permanent baseline approval. Security/ACL/race and
broad suites containing them run only on GitHub under the current project
policy.
