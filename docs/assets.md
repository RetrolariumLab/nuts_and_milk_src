# Private extracted assets

The tracked [manifest](../assets/manifest.json) names the Japan image and 37
ranges with original offsets, lengths and SHA-1 digests. It contains extraction
facts, not asset contents. `make split` validates the reference before writing
`assets/generated/`; those payloads remain ignored by Git.

| Owner                       | Examples                                                   | Consuming source                                       |
| --------------------------- | ---------------------------------------------------------- | ------------------------------------------------------ |
| Container and graphics      | header, 8 KiB CHR                                          | `src/main.asm`                                         |
| Packed stages               | 50-stage shared pool and unclassified tail                 | `src/prg.asm`, `src/data/stage_codec.asm`              |
| Palettes                    | base and stage rows                                        | `src/system/boot.asm`                                  |
| Screens and descriptors     | title, stage/HUD packets, terrain metatiles, markers       | `src/game/title.asm`, `src/rendering/stage_render.asm` |
| Audio                       | score lanes, base periods, noise periods                   | `src/audio/audio.asm`                                  |
| Actor behavior/presentation | motion, configurations, pose maps, reward OAM              | adjacent modules under `src/game/`                     |
| Native parameters           | stage timers, bonus steps, decimal divisors, attract input | labels beside their consuming routines                 |

The manifest is authoritative for the complete file list and sizes. Payloads are
included with bounded `.incbin` directives and symbolic labels; do not copy them
into long `.byte` tables, Python lists or public JSON fixtures. Preserve
unclassified bytes as named private ranges.

## Editing without losing changes

`make split` overwrites extracted files. Run it once for setup, or deliberately
to reset asset edits. `make build` uses current payloads and never extracts
again; keep native capacities/sizes intact. `make clean` retains assets. A
direct CHR edit followed by build must change CHR in the ROM; exact verification
should fail until the original asset is restored.

CHR holds two 4 KiB banks of 256 NES 2bpp tiles. Use Studio for visual editing.
Its source snapshot has independently extracted baseline assets; root asset
edits belong to the direct Make build, and Studio edits its project documents.
See [Studio integration](retrolarium.md) for refresh/merge behavior.

ROMs, extracted art/audio/data, generated projects, emulator states, images and
reports stay out of Git. Controller movies and bounded runtime expectations are
tests, not extracted ROM content. See [NOTICE](../NOTICE.md) for provenance.
