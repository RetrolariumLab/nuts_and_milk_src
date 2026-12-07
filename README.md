# Nuts & Milk (Japan): maintained source

Annotated ca65 source for the Japan NROM release: 16 KiB PRG and 8 KiB CHR.
Build the original image, edit assembly/private assets, or use Retrolarium
Studio. Japan (`jp`) is the only supported revision. The first `source-1.0` is
still awaiting qualification; there is no qualified release tag yet.

Start with the [documentation index](docs/index.md),
[contribution guide](CONTRIBUTING.md) or [agent instructions](AGENTS.md).
[NOTICE](NOTICE.md) records origin, credits and distribution scope; this
checkout does not grant a license to the original game program or assets.

## Quick start

You need Python 3.11+, GNU Make and Retrolarium Kit (`rltool` on `PATH`). Kit
supplies verified ca65/ld65. The matching source-layout/profile integration is
published at Kit commit `aa3a21656ef957da3e281b7f67b7a0d4cf0546e7`; an installed
package's version number alone does not establish compatibility.

Place your own matching ROM at the repository root as `nuts-milk-j.nes`:

```text
size:   24592 bytes
SHA256: e70b0059f7e3fea7ebaebf2bc4b80468ddad0b04e344e8e5359a3fa55f48dd28
```

```sh
make split     # once; overwrites extracted asset edits
make verify    # build the complete original ROM exactly
make test      # four unit cases plus exact/profile/Studio checks
```

The output is `build/revisions/jp/nuts-milk.nes`, with debugger/listing files
beside it. Ordinary builds use current source and assets; they never split
again. Use `make build` for intentional changes; exact `verify` should reject
them. To use a Kit checkout, pass
`RLTOOL="python /path/to/retrolarium-kit/rltool.py"`. More setup and command
details are in [Builds and checks](docs/building.md).

## Targets

| Target                                                    | Scope                                                                               |
| --------------------------------------------------------- | ----------------------------------------------------------------------------------- |
| `build` / `verify` / `verify-revisions`                   | Current source build / exact original / all declared revisions with required inputs |
| `assets-check` / `profile-check`                          | Required payloads / eight fixed spans against linker symbols                        |
| `test-unit` / `check` / `test`                            | Four synthetic cases / local ROM acceptance / both                                  |
| `prepare` / `validate` / `studio-build` / `studio-verify` | Isolated Studio project and artifact currentness                                    |
| `studio-check`                                            | Unchanged Studio preparation/build against the original                             |
| `runtime-check`                                           | Opt-in headless, silent MAME startup check; use `MAME=<path>`                       |
| `lint` / `format-check` / `format` / `hooks` / `clean`    | Shared maintenance tools; clean preserves assets/projects                           |

`make help` lists the commands. Missing or mismatched required inputs and
unknown revisions fail; they are not successful skips. Studio artifact
currentness and exact original-ROM verification are separate guarantees.

## Repository map

```text
assets/manifest.json      private extraction ranges and hashes
config/                  native linker layout, lint and resource profile/bindings
docs/                    builds, source layout, assets, Studio and open limits
movies/                  one authored startup input and bounded RAM expectations
scripts/build/           reference-input validation helper
src/                     maintained assembly, memory definitions and jp entry
tests/build/             four synthetic input checks; no private fixture
CONTRIBUTING.md           source, check and commit conventions
AGENTS.md                 agent entry point and integration links
nuts_milk.rlj             game descriptor for Studio preparation
```

Private `assets/generated/`, `build/` and `.retrolarium/` outputs are ignored.
The 27 maintained modules retain fixed native placement; arbitrary relocation is
not claimed. See the [source map](docs/source_layout.md) before changing code.

## Studio and support limits

Run `make studio-verify`, then open `.retrolarium/jp/nuts-milk-jp.rlj`. The
edited image is `.retrolarium/jp/build/nuts-milk-edited.nes`. Studio edits its
project documents; direct Make builds use root extracted assets. Supported
editors, shared object capacities, source refresh and preview behavior are in
[Retrolarium Studio](docs/retrolarium.md).

Nuts & Milk is not yet pinned for automatic public Open ROM import. The 19 local
GUI recipes still await permanent hash approval and complete release acceptance.
No Demo editor, arbitrary code relocation or full-game/platform acceptance is
claimed. The short [limits list](docs/unknowns.md) records unresolved contracts.

ROMs, extracted payloads, emulator states, generated projects and full reports
stay out of Git. ROM runs are local; security/ACL/race suites and broad suites
containing them run only on GitHub under the current project policy. See the
[maintained-source standard](https://github.com/Retrolarium/retrolarium-studio/blob/main/docs/source_project_standard.md)
for source release qualification.
