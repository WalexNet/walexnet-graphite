# Contributing to WalexNET Graphite

**English** | [Español](CONTRIBUTING.es.md)

Contributions in English or Spanish are welcome. Read [AGENTS.md](AGENTS.md), the [project scope](docs/SCOPE.md) and [development guide](docs/DEVELOPMENT.md) first.

## Reporting issues

Include the distribution and version, Graphite version and commit, selected profile/modules, command, expected and actual results, and relevant sanitized logs. Indicate whether the issue occurs in dry-run, sandbox or apply. Remove personal paths, credentials, addresses and configuration contents before sharing. Do not attach full backups or registry snapshots. For suspected security issues, avoid public disclosure of sensitive details.

## Proposing changes

Discuss changes to scope, privilege boundaries, manifest destinations, registry format or transaction behavior before implementation. Create a focused branch from `develop` in your local clone:

```bash
git switch develop
git switch -c feature/example
```

Keep unrelated changes separate. Use descriptive commit messages (for example `fix:`, `feat:`, `docs:`, `test:`). Do not commit generated editor state, local configurations or logs. Preserve existing license notices.

## Testing and review

Run relevant tests and the complete suite before submitting a change:

```bash
bash -c 'set -e; for test in tests/test-*.sh; do bash "$test"; done'
git diff --check
```

Use a regular user, trusted executables and isolated test environments. Include regression coverage for fixes, negative cases for security boundaries, and migration/recovery coverage where appropriate. Report skipped checks. See [integration testing](docs/INTEGRATION_TESTING.md).

## Documentation and submission

Update both language versions for changed behavior; keep commands and technical identifiers identical. Describe the purpose, affected components, test results and limitations in the pull request targeting `develop` when the public repository is available. Do not include unrelated formatting changes or publish release tags as part of a contribution.

## License

Contributions to Graphite are submitted under GPL-3.0-or-later; bundled third-party components retain their own licenses. Only submit material you have the right to distribute. See [LICENSE](LICENSE) and [third-party components](docs/THIRD_PARTY.md).
