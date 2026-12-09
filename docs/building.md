# Builds and checks

Use the ROM name/hash and prerequisites in [README](../README.md). Python 3.11+,
GNU Make and Kit supply the build interface; Kit resolves verified ca65/ld65.
The complete native-span contract requires Kit commit
`3702037246e498e422a04613b485cf3f408e80f6`.

## Commands

`make split` extracts the assets once and overwrites their current contents.
`make build` assembles current source and existing assets; it never splits
again. `make verify` builds and compares the complete image with the original.
Intentional edits should build successfully and fail exact verification.
Reverting them must restore the original full hash. `make verify-revisions`
additionally requires the declared original ROM to be present and hash matched;
absent/unsupported inputs are failures.

Outputs are `build/revisions/jp/nuts-milk.nes` and its `.o`, `.lst`, `.lbl`,
`.map` and `.dbg` companions. Unknown revisions fail; Japan is the only declared
entry. `make profile-check` assembles and binds eleven resource spans to linker
symbols. `config/profile_tables.json` names them; no asset contents are copied
into it.

`make test-unit` runs four small synthetic input checks without a ROM: accepted
input, absent input, wrong same-size contents and an undeclared revision. The
helper in `scripts/build/inputs.py` validates input without extracting anything.
`make check` runs exact revision verification, profile placement and Studio
preparation/build checking. `make test` combines those two scopes. They contain
no security/ACL/race suites; those and general suites containing them run only
on GitHub under the current project policy.

## Runtime smoke

With a local MAME executable:

```sh
make runtime-check MAME="/path/to/mame"
```

This verifies the original build and runs `movies/start-game.rlmovie`
headlessly, without sound. The 480-frame input waits 180 frames, holds pad-one
Start for 30, then releases it. Checkpoints 360/480 require stage 1, two spare
lives and inactive attract mode, at the confirmed RAM addresses in
`src/memory/ram.inc`.

The movie contains only authored controller input; its check contains six small
runtime state expectations. They were checked against the private original and
the rebuilt image. This is a startup check, not a longplay, a relocated-build
claim or a Demo editor. The target never rewrites expected values automatically.
Review changed native behavior before deliberately changing a checkpoint.

## Studio and maintenance

`make prepare`, `validate`, `studio-build`, `studio-verify` and `studio-check`
use the separate [Studio project](retrolarium.md). Project currentness does not
mean equality with the original; an edited current artifact is valid.

`make lint` / `format-check` use the shared ca65/Core style; `make format`
applies it. `make hooks` installs shared Git guards. `make clean` removes only
root build products, retaining extracted edits and prepared projects.

Use `RLTOOL="python /path/to/retrolarium-kit/rltool.py"` for a Kit checkout.
`PYTHON`, `CA65`, `LD65` and `REVISION=jp` can be set explicitly. Asset/ROM runs
are local; generated products and reports remain ignored. After changing build
paths, verify a fresh tracked-file export with only the matching private ROM.
