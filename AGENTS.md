# Agent instructions

Follow the
[maintained-source standard](https://github.com/Retrolarium/retrolarium-studio/blob/main/docs/source_project_standard.md)
and
[integration guide](https://github.com/Retrolarium/retrolarium-studio/blob/main/docs/adding_game.md).
The first qualified release will be `source-1.0`; qualification is still
pending.

- Read [README](README.md), [docs/index.md](docs/index.md) and
  [CONTRIBUTING](CONTRIBUTING.md) for setup, source map, commands and limits.
  Assembly under `src/` is authoritative. Never regenerate over hand edits. Keep
  native placement assertions in `src/prg.asm` and the Japan entry in
  `src/revisions/`.
- Four synthetic input cases live in `tests/build/`; run `make test-unit` after
  build-helper changes. `make runtime-check` is an opt-in headless/silent MAME
  startup smoke, not a longplay. Do not automatically rewrite its expected RAM
  states to hide a behavioral difference.
- After a bounded annotation change, run `make verify` and `make profile-check`.
  Intentional behavior/asset edits use `make build`; exact verification must
  reject them, then pass again after restoration. A matching original hash alone
  does not prove edited-source or edited-asset builds work.
- `make split` overwrites private assets. Ordinary builds consume existing
  assets; Studio preparation has its own immutable snapshot and document edits.
  Use `make studio-check` for integration changes. `studio-verify` checks
  project currentness, not equality with the original ROM.
- Keep confirmed RAM lifetimes, register effects, pointer bases, units,
  ownership/aliases and capacities explicit. Semantic names follow the shared
  40-character limit. Keep unresolved behavior qualified; label counts are not
  an acceptance criterion.
- Use `make lint` / `format` for shared ca65/Core style. Add focused checks
  where behavior needs them; codecs and previews belong in Kit, GUI cases in
  Studio. Do not recreate research milestones, Tkinter editors or report
  pipelines.
- Keep ROMs, extracted payloads, prepared projects, audio, captures and reports
  out of tracked files. Preserve [NOTICE](NOTICE.md). Never restore private
  pre-cleanup backups as publication files or Git refs.
- Check branch/base, dirty files and dependency identities. Preserve unrelated
  work. The current user task controls commits, pushes, PRs and releases; an
  existing remote does not authorize publication or a release tag.
- Missing inputs, skips and `BASELINE_PENDING` are not PASS. State actual GUI
  and runtime coverage; exact builds do not prove full-game equivalence.
- Security/ACL/race suites and broad suites containing them run only on GitHub.
  Do not launch/contact other agents unless the current task authorizes it.
- Every Codex-created commit, including amendments, contains exactly once:
  `Co-Authored-By: Codex <noreply@openai.com>`.
