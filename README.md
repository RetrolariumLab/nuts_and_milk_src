# Nuts & Milk NES source reconstruction

Readable 6502/ca65 source for the Japanese Famicom/NES release of **Nuts &
Milk**, rebuilt byte for byte from the cartridge image. The source and
extraction manifest are maintained here; original ROM images and extracted
assets stay private.

## Status

Japan (`jp`) is the only supported revision: NROM mapper 0, 16 KiB PRG and 8 KiB
CHR. The first source release will use `source-1.0`, following the
[maintained-source standard](https://github.com/Retrolarium/retrolarium-studio/blob/main/docs/source_project_standard.md);
there is no tagged source release yet. The annotated modules retain their native
placement; arbitrary code relocation is not supported. Remaining unknowns are
listed in [Limits](docs/unknowns.md).

Editing happens in Retrolarium Studio: levels and objects, CHR graphics,
palettes, terrain metatiles, the title screen, music and bounded game
parameters. Run `make studio-verify` with the matching Kit and Studio plugin,
then open `.retrolarium/jp/nuts-milk-jp.rlj`. The edited image is
`.retrolarium/jp/build/nuts-milk-edited.nes`. Automatic public Open ROM import
is not configured yet. See [Editing in Studio](docs/retrolarium.md).

## Quick start

You need Python 3.11 or later, GNU Make and a
[compatible Retrolarium Kit](https://github.com/Retrolarium/retrolarium-kit/tree/3702037246e498e422a04613b485cf3f408e80f6)
(`rltool` on `PATH`, or `RLTOOL=...`). Kit supplies and verifies ca65/ld65;
checkout setup and dependency details are in
[Builds and checks](docs/building.md).

Copy your matching ROM into the repository root as `nuts-milk-j.nes`:

```text
size:   24592 bytes
SHA256: e70b0059f7e3fea7ebaebf2bc4b80468ddad0b04e344e8e5359a3fa55f48dd28
```

Run from the repository root:

```sh
make           # list the targets
make split     # extract private assets once; overwrites asset edits
make verify    # build and compare the complete ROM byte for byte
```

The output is `build/revisions/jp/nuts-milk.nes`, with debugger and listing
files beside it. [assets/manifest.json](assets/manifest.json) names the input
and extracted ranges. `make split` overwrites `assets/generated/`, so repeat it
only when deliberately resetting asset edits. Ordinary `make build` consumes the
current assembly and assets without re-extracting them; `make verify` fails for
an intentionally modified ROM.

## Targets

```sh
make build                    # assemble current source and assets
make verify                   # require exact original ROM bytes
make verify-revisions         # verify every declared revision and required input
make profile-check            # compare native resource spans with source symbols
make studio-verify            # prepare/build Studio project; check artifact currentness
make studio-check             # unchanged Studio preparation/build against the original
make test-unit                # four synthetic input checks; no ROM needed
make test                     # unit, exact build, profile and Studio checks
make runtime-check MAME=/path/to/mame  # headless, silent startup smoke
make lint                     # shared source and text checks
make format                   # apply shared formatting
make hooks                    # install shared Git hooks
make clean                    # remove build products; retain assets and projects
```

`make help` lists the additional preparation/validation commands. Exact ROM
verification and Studio artifact currentness are different: an edited artifact
can be current without matching the original ROM.

## Tests

`make test` runs four small synthetic cases for accepted, absent, mismatched and
unsupported input, verifies the complete Japan ROM, checks eleven resource spans
against linker symbols and exercises Studio preparation/build. Missing or
mismatched required ROMs are failures. The unit fixtures contain no private ROM
data.

`make runtime-check` adds an opt-in MAME startup check. The authored
`movies/start-game.rlmovie` contains 480 frames: wait, press Start, release it.
At frames 360 and 480, the stage, spare lives and attract flag must match
`movies/start-game.check.json`. The expectations were checked against both the
original and rebuilt image. MAME runs headlessly without sound; name it with
`MAME=<path>` or remember it with `rltool movie mame <path>`.

This checks entry into the default first stage, not a longplay. The 19
real-widget GUI recipes live with Studio and still require permanent baseline
approval; see [GUI acceptance and limits](docs/retrolarium.md#acceptance-scope).

## Repository map

```text
src/            maintained ca65 modules, memory definitions and jp revision entry
config/         native linker layout, lint and resource profile/bindings
assets/         extraction manifest; private generated payloads are ignored
scripts/build/  reference-input validation helper
tests/build/    four synthetic build-input cases
movies/         startup input and bounded RAM expectations
docs/           builds, source layout, assets, Studio and open limits
nuts_milk.rlj   game descriptor used to prepare a Studio project
```

`assets/generated/`, `build/`, `.retrolarium/` and private ROMs are ignored.
Start with the [documentation index](docs/index.md) or
[source map](docs/source_layout.md).

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for source conventions, checks and commit
style. Agents start with [AGENTS.md](AGENTS.md).

## Credits

- Original game: Hudson Soft, 1984. The native program/version field credits
  KIKU and carries the date 1984-05-29.
- Reconstruction: bootstrapped with Retrolarium's disassembler and maintained
  directly as annotated assembly. Kit provides resource codecs/build services;
  Studio provides the editors, and cc65 provides ca65/ld65.

Original credits, reconstruction provenance and external tool notices are in
[NOTICE.md](NOTICE.md).

## Trademarks

This is an unofficial project for study and preservation, not affiliated with or
endorsed by the original game's rights holders. The game's name and characters
remain the property of their respective owners.

## License

No ROM images or extracted asset payloads are distributed with this repository;
you must supply the matching original image. The checkout does not currently
grant an open-source license for the reconstructed original program or the new
maintenance contributions. Original game rights remain with their respective
owners; see [NOTICE.md](NOTICE.md) for the recorded distribution scope.
