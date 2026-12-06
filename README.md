# Nuts & Milk (Japan): maintained source

This is the local source checkout for the Japan NROM release: 16 KiB PRG and 8
KiB CHR. It is being prepared for its first `source-1.0` release, under the
[maintained-source standard](https://github.com/Retrolarium/retrolarium-studio/blob/main/docs/source_project_standard.md).
That release is not qualified or tagged yet. Only Japan is declared; other ROM
revisions are not implied.

The 6502 assembly was bootstrapped from reviewed Retrolarium generic-003 facts
and is now maintained directly. Original game code and asset ownership are not
relicensed by this checkout. Private ROMs and extracted payloads are not
redistributed. Publication notices/licensing still need review before release.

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

Despite its historical directory name, `generated/src/prg.asm` is authoritative
maintained assembly. Its `boot.asm` module owns reset and NMI, while
`hardware.inc` and `ram.inc` name the confirmed hardware/RAM accesses. Never
regenerate over these files. `generated/main.asm` and `generated/linker.cfg`
preserve the native `$C000-$FFFF` PRG layout. Reset, NMI, IRQ and initialization
helpers have initial semantic names; most routines and RAM locations still need
annotation.

`assets/manifest.json` splits the header, CHR, program credit and ten native PRG
resources. Assembly includes those PRG payloads through `incbin`: levels,
main/stage palettes, title packets, audio streams, helicopter
configuration/motion, stage timers/bonus steps and terrain metatiles. Each
extraction records its original range and SHA-1. Payloads under
`generated/assets/` remain ignored. Untouched instructions, resource positions
and existing address labels are preserved.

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

## Remaining release work

- Annotate remaining routines, RAM, tables and references in small exact-build
  steps; retain explicit unknowns and obey the shared 40-character label limit.
- Split the remaining identified code-owned preview tables where appropriate;
  review pointer ownership before replacing fixed addresses or claiming
  relocation.
- Organize source modules and add the shared dialect lint configuration without
  introducing a regeneration pipeline or historical audit target collection.
- Qualify all promised editor workflows, manually approve the output baselines
  after three clean repeats, and record actual runtime/platform scope.
- Review publication notices and remove private payloads from the publication
  history; create the game repository only when authorized, then coordinate its
  immutable source/catalog pins before tagging `source-1.0`.

Private GUI evidence remains outside this repository. Functional roundtrips are
verified separately from permanent baseline approval. Security/ACL/race and
broad suites containing them run only on GitHub under the current project
policy.
