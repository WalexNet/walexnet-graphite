# WalexNET Graphite — Repository instructions

**English** | [Español](AGENTS.es.md)

## Scope and invariants

Read [project scope](docs/SCOPE.md) before changing behavior. Graphite manages application configurations and explicitly requested dependencies, not system optimization. Never automate service, kernel, swap, firewall, desktop or compositor changes. Run as a regular user; elevated privileges are restricted to explicit package-manager operations. Planning is the default; deployment and uninstallation require explicit confirmation. Keep package operations separate from configuration transactions. Full installation may also install user-local fonts and change the current user’s login shell through explicitly confirmed, unprivileged chsh. Keep these operations separately recorded; do not imply configuration rollback reverses them.

## Architecture

- `install.sh`, `uninstall.sh`: public entry points.
- `distros/`: APT and Pacman adapters; `profiles/`, `modules/`: component selection and dependencies.
- `configs/manifest.tsv`: declarative deployment mappings; `configs/`: portable sources. Manual and experimental entries must not become automatic deployment targets.
- `lib/`: detection, package planning, manifest, preflight, actions, backup, transaction, cache, registry, adoption and uninstall logic. Consult actual implementations before modifying interfaces.
- `scripts/`: planning, diagnostics, recovery, export and other operator utilities.
- `tests/`: regression and integration coverage; `vendor/`: pinned third-party files and original licenses; `assets/`: branding.

### Library responsibilities

| Library | Responsibility |
|---|---|
| `lib/actions.sh` | Explicit action planning and vendor checks; Bat executable selection. |
| `lib/adoption.sh` | Historical adoption planning and journal provenance; no HOME configuration writes. |
| `lib/backup.sh` | Authorized paths, safe directory checks and user configuration snapshots. |
| `lib/cache.sh` | Bat cache target validation, staging journal and preservation of replaced files. |
| `lib/common.sh` | Repository root, version, default dry-run and shared utilities. |
| `lib/config.sh` | Validated configuration file deployment; depends on common and backup. |
| `lib/detect.sh` | System and distribution detection, including MX identity. |
| `lib/manifest.sh` | Read-only inventory and declarative mapping validation. |
| `lib/modules.sh` | Available module selection and required/optional package lists. |
| `lib/packages.sh` | Package abstraction and selection of APT/Pacman adapters. |
| `lib/preflight.sh` | Read-only candidate validation using manifest, config, backup and actions. |
| `lib/profiles.sh` | Validation and loading of installation profiles. |
| `lib/registry.sh` | Committed journal replay and persistent registry index in sequence order. |
| `lib/transaction.sh` | Shared transaction planning and coordination with cache and registry. |
| `lib/undo-uninstall.sh` | Undo planning for the latest committed uninstall, checking prior bytes and modes. |
| `lib/uninstall.sh` | Registry-based read-only uninstall planning and transactional uninstall. |

Public modules are `core`, `terminal`, `editors`, `development`, `networking` and `desktop`. Do not reintroduce `system` as a public module because it appears in a historical manifest validation. Review the full implementation before changing internal contracts.

Additional libraries: `lib/full.sh` coordinates full-profile selection and dependency verification; `lib/compatibility.sh` owns command links; `lib/fonts.sh` owns the pinned font bundle; `lib/shell.sh` owns login-shell changes; `lib/language.sh` provides shared language selection; `lib/menu.sh` handles interactive choices and bilingual presentation. Keep their ownership records separate from configuration journals. The menu is read-only until an action is chosen and confirmed. Preserve explicit Starship preferences and profile markers. Never change global desktop font settings.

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
