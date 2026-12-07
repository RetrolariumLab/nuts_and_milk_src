# Contributing

Read the [source map](docs/source_layout.md), [build contract](docs/building.md)
and [known limits](docs/unknowns.md). Agent work also follows
[AGENTS.md](AGENTS.md). Maintain annotated source directly; do not regenerate
over hand edits.

## Checks matched to the change

- Documentation: shared formatting and working relative links.
- Build/input helpers: `make test-unit` (four synthetic tests).
- Annotations or native layout/profile changes: `make verify` and
  `make profile-check`; `make check` also exercises Studio preparation/build.
- Deliberate source/asset behavior changes: `make build` must retain the edit;
  exact verification must reject it and pass again after restoration.
- Startup, control-flow or emulator changes: add `make runtime-check` with a
  local MAME. It is headless and silent. The movie target never updates expected
  state automatically. Additional gameplay evidence is needed for broader
  claims.

`make test` combines the four unit cases with exact/profile/Studio acceptance.
Private ROM acceptance stays local. Security/ACL/race suites and broad suites
containing them run only on GitHub under the current project policy.

## Source conventions

Keep includes in native address order and preserve placement assertions. Use
confirmed UpperCamelCase symbols within 40 characters, with qualified lifetimes
for scratch aliases. Retain deliberate `a:` address modes. Use labels for known
references; keep unknown behavior explicit. Make small changes and inspect full
ROM differences rather than accepting a new hash without its intended semantics.

Apply `make format` and check `make lint`. Git hooks are installed with
`make hooks`. Codecs, previews and GUI cases belong to their Kit/Studio layers;
add source-specific tests only when they check meaningful behavior.

## Changes and private data

Keep each commit focused. Use English result-oriented subjects without a
trailing period, and describe the reason and actual validation. Every
Codex-created commit, including amendments, contains exactly once:

```text
Co-Authored-By: Codex <noreply@openai.com>
```

Keep ROMs, extracted payloads, prepared projects, builds and full reports out of
Git. Preserve [NOTICE](NOTICE.md); do not assign a license to original game
content. Follow the user's current commit/push/release scope. Mechanical source
reorganization can be ignored in blame using `.git-blame-ignore-revs`;
annotation and behavior changes must remain visible.
