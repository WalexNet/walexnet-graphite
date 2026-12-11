# WalexNET Graphite — Integration testing

**English** | [Español](es/INTEGRATION_TESTING.md)

## Real-configuration lifecycle integration

Run as a regular user from the repository root:

```bash
./tests/test-integration-real.sh
```

The test uses the real manifest and configuration sources, not replacement manifests or mock commands. It creates a fresh `/tmp/graphite-integration-*` workspace, resets the environment (keeping PATH), and directs HOME, XDG config, data, cache, runtime and state to it. It cleans up the workspace on exit. No sudo, package installation, service changes or real-home deployment is performed. A dummy DISPLAY enables desktop configuration selection without starting graphical applications. This is isolation by environment variables, not an OS security sandbox; use trusted executables from an absolute PATH.

## Coverage and limitations

The test exercises installation, repeated installation, uninstallation, undo, repeated uninstallation and reinstallation. It verifies deployed bytes, permissions, registry membership, preservation of personal files and recovery of seeded original files. It also checks real Vim theme/relative numbering, Zsh syntax, Starship prompt rendering and Bat theme-list/cache reconciliation when the relevant commands are installed. Other available applications are checked for deployment lifecycle only, not launched. Missing commands and manual/experimental manifest entries are not tested; inspect the printed manifest and SKIP lines before interpreting the result.

The original fixture is deliberately minimal and is not intended to be a usable application configuration after uninstall. The test does not run an interactive Zsh session or validate GUI rendering.

## Public CLI coverage

Public transactional uninstall and undo are now documented as available. The separate CLI test uses real Vim configuration, a temporary HOME and a pseudoterminal to check apply, undo, refusal without interaction, cancellation and modified-file conflicts; it skips if Vim or `script` is missing. See [uninstallation](UNINSTALLATION.md).

```bash
./tests/test-uninstall-cli.sh
```

## Kate integration test

```bash
bash tests/test-kate.sh
```

Uses the real theme and manifest entry, isolated HOME and simulated Kate detection. Covers X11, Wayland, missing graphical session or executable; path authorization, symlinks, preflight and XDG roots; installation, permissions, idempotence, registry, backups, export, uninstall, restoration, historical adoption and preservation of personal modifications and other themes. It does not require Kate or validate graphical rendering.

## Complete regression suite

Run each test independently as a regular user. From the repository root, the following Bash example stops at the first failing test:

```bash
bash -c 'set -e; for test in tests/test-*.sh; do bash "$test"; done'
```

The integration test does not replace unit, sandbox or fault-injection coverage. Record the commit, distribution and version, results and any skipped checks. A passing suite is not proof of complete application compatibility or power-loss durability. See [compatibility](COMPATIBILITY.md) and [configuration transactions](CONFIG_TRANSACTION.md).

## Documentation validation

The documentation test requires Python 3 (standard library only). It checks EN/ES pairs, language selectors, code blocks and relative Markdown and HTML links following repository conventions. It does not verify translation quality, anchor fragments or external URLs.

```bash
bash tests/test-documentation.sh
```

## Integrated regression runner

The repository includes a portable regression runner. Strict mode rejects explicit skip markers. GitHub Actions runs it in Debian and Arch containers as a regular user. Container tests do not certify graphical rendering or every distribution. Logs are retained as workflow artifacts.

```bash
./scripts/run-tests.sh
./scripts/run-tests.sh --strict
```
