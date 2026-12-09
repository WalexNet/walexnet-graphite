# WalexNET Graphite — Repository instructions

**English** | [Español](AGENTS.es.md)

## Scope and invariants

Read [project scope](docs/SCOPE.md) before changing behavior. Graphite manages application configurations and explicitly requested dependencies, not system optimization. Never automate service, kernel, swap, firewall, desktop or compositor changes. Run as a regular user; elevated privileges are restricted to explicit package-manager operations. Planning is the default; deployment and uninstallation require explicit confirmation. Keep package operations separate from configuration transactions.

## Architecture

- `install.sh`, `uninstall.sh`: public entry points.
- `distros/`: APT and Pacman adapters; `profiles/`, `modules/`: component selection and dependencies.
- `configs/manifest.tsv`: declarative deployment mappings; `configs/`: portable sources. Manual and experimental entries must not become automatic deployment targets.
- `lib/`: detection, package planning, manifest, preflight, actions, backup, transaction, cache, registry, adoption and uninstall logic. Consult actual implementations before modifying interfaces.
- `scripts/`: planning, diagnostics, recovery, export and other operator utilities.
- `tests/`: regression and integration coverage; `vendor/`: pinned third-party files and original licenses; `assets/`: branding.

## Safety rules

Preserve path validation, backup allowlists, ownership and permission checks, symbolic-link restrictions, transaction journals and locks. Never bypass preflight or write outside approved destinations. Capture originals before writing; preserve rollback and recovery behavior. Do not silently overwrite modified registered files, remove snapshots or rewrite registry history. Keep Bat cache reconciliation within the relevant transaction. Do not claim protection against external concurrent writes or power loss. Keep user-specific settings, editor state, credentials and exports out of Git. Do not broaden XDG support or external executable detection without explicit design and tests.

## Change workflow

Work on `develop`; keep commits focused. Inspect the affected code, document the intended change, implement the smallest coherent change and add regression coverage. Keep the canonical Starship source and generated variants synchronized. Preserve vendor license notices and update checksums deliberately when changing pinned upstream content. Do not run destructive tests against the real HOME or publish changes without explicit approval.

## Testing

Run syntax checks on changed Bash scripts and the relevant tests; run the full suite before release. Use a regular user and isolated HOME fixtures. Report failures and skips, tested distribution/version and commit. Do not modify tests merely to conceal a failure.

```bash
bash -c 'set -e; for test in tests/test-*.sh; do bash "$test"; done'
```

## Documentation and releases

Keep English and Spanish documentation equivalent, including command examples. Use `README.md` / `README.es.md`, `docs/` / `docs/es/` and matching root-level policy files. Keep links valid. Preserve original legal texts. Update both changelogs for functional changes. Do not change VERSION, create release tags or push without explicit release authorization. See [development](docs/DEVELOPMENT.md) and [contributing](CONTRIBUTING.md).
