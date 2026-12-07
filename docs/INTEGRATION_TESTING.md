# Real-configuration lifecycle integration

Run as a regular user from the repository:

```bash
./tests/test-integration-real.sh
```

The test uses the real manifest and configuration sources, not replacement
manifests or mock commands. It creates a fresh `/tmp/graphite-integration-*`
workspace, resets the environment (keeping PATH), and directs HOME, XDG config,
data, cache, runtime and state to it. It cleans up the workspace on exit.
No sudo, package installation, service changes, or real-home deployment is
performed. A dummy DISPLAY enables desktop configuration selection without
starting graphical applications. This is isolation by environment variables,
not an OS security sandbox; use trusted executables from an absolute PATH.

The test exercises installation, repeated installation, uninstallation,
undo, repeated uninstallation and reinstallation. It verifies deployed bytes,
permissions, registry membership, preservation of personal files and recovery
of seeded original files. It also checks real Vim theme/relative numbering,
Zsh syntax, Starship prompt rendering and Bat theme-list/cache reconciliation
when the relevant commands are installed. Other available applications are
checked for deployment lifecycle only, not launched. Missing commands and
manual/experimental manifest entries are not tested; inspect the printed
manifest and SKIP lines before interpreting the result.

The original fixture is deliberately minimal and is not intended to be a
usable application configuration after uninstall. The test does not run
an interactive Zsh session or validate GUI rendering. Public uninstall and
undo apply modes remain disabled. Run the existing unit/sandbox suites as
well; this integration test does not replace fault-injection coverage.
