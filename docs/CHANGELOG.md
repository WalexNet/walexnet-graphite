# Changelog

**English** | [Español](es/CHANGELOG.md)

## 2.1.0 — 2026-12-11

- WalexNET Graphite theme for Kate, managed by the desktop module without automatically installing the editor or activating the theme.
- Manifest, backup, transaction, registry, historical adoption, export and uninstall integration. Only the theme file is authorized; preferences and other themes remain untouched.
- New `tests/test-kate.sh` test. Validation of commit `ab2b712` (11 December 2026): 30/30 scripts on each environment, Manjaro (34 s), MX Linux (108 s) and Debian Server 13.8 (100 s); no failures or skips. Tests do not certify Kate graphical rendering.

## 2.0.1 — 2026-12-11

- Interactive English/Spanish installation menu and direct full-profile installation and package preview.
- Available optional dependencies included; Free Pascal and Lazarus excluded in full mode.
- Managed bat/fd links, user-local Nerd Font installation with a pinned checksum, and reversible login shell setup.
- Persistent Starship profile selection, improved completion notice and clock glyph U+F017.
- Reported validation: 29/29 regression scripts on Manjaro and clean Debian 13 desktop installation; Zsh and fzf work after a new session. Final uninstall and release validation remain pending.

## 2.0.0 — 2026-12-09

### Added

- Modular installation architecture, APT and Pacman adapters, distribution detection and installation profiles.
- Shared Graphite themes, configurable Starship variants and adaptive Fastfetch branding.
- Declarative configuration manifest, read-only action planning and deployment preflight.
- Explicit required and optional package installation, separate from configuration deployment.
- Isolated sandbox deployment, transactional configuration apply, backups, rollback and interrupted-transaction recovery.
- Persistent installation registry, historical adoption, transactional uninstall and undo of the latest completed uninstall.
- Bat cache publication and reconciliation with transaction journals.
- Manifest-based configuration export, dry-run, path validation and symbolic-link rejection.
- Detection of externally installed Starship and Fastfetch executables, including paths and counters in dependency reports.
- Automated regression, lifecycle integration, export and external-package compatibility tests.
- Bilingual English and Spanish documentation, development and contribution guidelines.

### Changed

- Separated operating-system optimization from Graphite's application-configuration scope.
- Replaced recursive configuration discovery with explicit manifest-based export selection.
- Updated the hexagonal Graphite logo with an orange NET accent and removed obsolete Acer resources from the current tree.

### Fixed

- Debian and MX Linux compatibility adaptations.
- Redundant package installation requests for supported standalone executables already available in PATH.
- Portable fzf integration.

### Validation

- Regression suite: 19/19 scripts passed on Manjaro and MX Linux during development. Full release validation and per-test skip review remain pending.

## 1.0.0 — 2026-12-04

Initial consolidation: separate configurations, Lazarus/Geany themes, Kitty support, Nerd Fonts, Starship Powerline and transient prompt, manually aligned Fastfetch, persistent Conky, Xfconf and ZRAM/journal optimization. At that stage, full clean-install testing and pinning external dependency versions remained pending. System optimization is historical functionality, not part of the 2.0 scope.
