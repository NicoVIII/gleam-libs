# Agent instructions

- **Renovate updates everything except devcontainer features, which stay with Dependabot.** This departs from the standard on purpose, on trial for [NicoVIII/standards#13](https://github.com/NicoVIII/standards/issues/13). Do not add other ecosystems to `dependabot.yml`.
- **Only `foundation` issues carry a scope label**, the ones whose description starts with `Scope:`.

## Standards

The standards this repository follows are pinned in `docs/standards/`; an empty folder is filled by `git submodule update --init`. A task usually falls under several of them: before starting, read every one whose work the task includes.

- `code-style.md`: writing or reviewing any code.
- `language-choice.md`: adding a script, a tool or a language.
- `architecture.md`: designing, changing or reviewing module structure, domain types, boundaries or error handling.
- `testing.md`: writing, placing or reviewing tests, or verifying by hand that a change works.
- `repo-setup.md`: changing tooling: task runner, hooks, CI, devcontainer, dependency updates, releases, repository settings.
- `library.md`: changing the toolchain, target platforms or dependency versions of a package, or cutting a release.
- `documentation.md`: writing or reviewing a README, `AGENTS.md`, a changelog entry or other docs.
- `github.md`: filing, refining, labelling or closing an issue.
- `commit-messages.md`: writing a commit message.

The pin moves only with an audit against the new version, so a Renovate pull request for it is not merged: it signals that an audit is due.
