# Source layout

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
assertions in [prg.asm](../src/prg.asm) preserve the fixed `$C000-$FFFF` layout.
Arbitrary code growth/relocation is not supported by this build contract.

- Change `InitialSpareLives` in [constants.inc](../src/memory/constants.inc)
  from `2` to `3`, then `make build`: the start initializer gains one spare
  life. Restore `2` before exact verification. This changes spare lives, not the
  active player's current life.
- Edit a tile in `assets/generated/chr.bin`, then `make build`. The 8 KiB CHR
  asset contains two 4 KiB pattern banks, 256 NES 2bpp tiles per bank. Keep its
  size unchanged; use Studio for a visual tile editor.
- For enemy behavior, start at [ChooseEnemyRoute](../src/game/enemy_ai.asm) and
  [UpdateAllEnemies](../src/game/enemies.asm). Eight-byte slot fields and shared
  scratch lifetimes are named in [ram.inc](../src/memory/ram.inc).
- Stage decoding is in [stage_codec.asm](../src/data/stage_codec.asm); rendering
  and marker allocation are in
  [stage_render.asm](../src/rendering/stage_render.asm). Prefer Studio for
  packed level edits: the 50 stages share a bounded pool.
- Audio interpretation is in [audio.asm](../src/audio/audio.asm). Extracted
  music remains private; resource ownership and preview details are documented
  in
  [Kit's game notes](https://github.com/Retrolarium/retrolarium-kit/blob/main/docs/nuts_milk.md).

Native-span assertions detect placement drift. `profile-check` compares CHR,
levels, the two palette spans, title, score data, actor motion and terrain
metatiles with source labels. It does not prove every individual operand or
dynamic pointer is understood. Use meaningful confirmed names and retain
explicit unknowns instead of guessing them away.

## Include order and storage

The Japan revision entry includes `main.asm`, which includes `prg.asm`. That map
includes memory definitions and the 27 native modules in CPU order. Modules
share one translation unit and global routine labels; folders are maintenance
groups, not independently linked banks. NROM PRG starts at `$C000`; header and
CHR are separate linker segments. The linker configuration remains native and
fixed.

`memory/hardware.inc` names NES registers. `memory/constants.inc` names
confirmed input/route masks, stage count and initial spare lives.
`memory/ram.inc` records state plus explicitly scoped aliases for reused
scratch. Enemy state is copied from three eight-byte slots through one work
record; work-OAM is four sprite entries. Follow the caller and field lifetime
when using an alias.

Stage indexes are one-based; score storage is in binary units of ten. Attract
durations count control reads, potentially several per video frame, and zero
means 256 reads. Pixel, tile and stage-cell coordinates are distinct. These
facts and routine side effects belong beside their consumers; an address label
does not establish an otherwise unqualified role.

Keep branch/routine names within the shared 40-character limit. Preserve
explicit `a:` addressing where present: changing an address mode can alter
instruction size, cycles and fixed native placement. See
[Contributing](../CONTRIBUTING.md).
