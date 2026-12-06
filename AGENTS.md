# Agent instructions

This checkout follows Retrolarium's maintained-source standard. Its first
qualified source release will be `source-1.0`, independently of the historical
Source Reconstruction 3.1 numbering. It is not qualified yet.

- `generated/src/prg.asm` and its included modules are authoritative assembly
  despite the legacy directory name. Do not regenerate over hand edits. Change
  confirmed source in small steps and retain byte-exact Japan builds after each
  step.
- Split assets through `assets/manifest.json`; keep private inputs, extracted
  payloads, prepared projects, audio, captures and reports outside tracked
  files.
- Use `rltool lint` / `make format` for shared ca65/Core style; keep labels
  within 40 characters. The module map and exact placement assertions live in
  `generated/src/prg.asm`; README names the maintained areas.
- Keep native ownership, pointer bases, units and capacities explicit in the
  source/profile. Use semantic labels up to 40 characters and keep unknowns
  honest. Do not infer identity or write support from a plausible sprite alone.
- Kit owns codecs and source preparation/builds; Studio owns the plugin and GUI
  acceptance. Do not add a Tkinter editor, regeneration ledger, historical
  reconstruction milestones or a large audit/report pipeline.
- Follow README commands and inspect their exit status. Missing inputs and
  `BASELINE_PENDING` are not PASS. Exact builds do not prove gameplay coverage.
- Source experiments stay in this local Git checkout. Do not add a remote,
  publish the game source or create a release tag without authorization.
- Do not contact other agents or launch new agents unless the current user task
  authorizes delegation. Security/ACL/race suites run only on GitHub, not
  locally.
- Every Codex-created commit, including an amendment, contains exactly once:
  `Co-Authored-By: Codex <noreply@openai.com>`.

[Integration guide](https://github.com/Retrolarium/retrolarium-studio/blob/main/docs/adding_game.md)
·
[Source standard](https://github.com/Retrolarium/retrolarium-studio/blob/main/docs/source_project_standard.md)

The reachable local history has been cleaned of embedded ROM payload tables; all
19 rewritten states rebuild exactly. Pre-cleanup backups/rewrite evidence are
private and outside this repository: never add them as files or refs. Preserve
the original credits and distribution qualifications in [NOTICE](NOTICE.md).
Publishing the source or assigning a license remains a separate authorized task.
