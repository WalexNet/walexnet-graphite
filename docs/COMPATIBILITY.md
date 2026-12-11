# WalexNET Graphite — Compatibility

**English** | [Español](es/COMPATIBILITY.md) · [README](../README.md)

## Supported distribution families

WalexNET Graphite provides package management backends for Debian-based and Arch-based Linux distributions.

| Distribution | Package backend | Validation status |
|---|---|---|
| Manjaro | Pacman | 30/30 regression scripts passed on 11 December 2026 |
| Debian | APT | Debian Server 13.8: 30/30 scripts passed; earlier Debian 13 desktop clean installation reported successful |
| MX Linux | APT | 30/30 regression scripts passed on 11 December 2026 |
| Arch Linux | Pacman | Supported backend; validation pending |
| Ubuntu | APT | Supported backend; validation pending |
| Linux Mint | APT | Supported backend; validation pending |
| EndeavourOS | Pacman | Supported backend; validation pending |
| CachyOS | Pacman | Supported backend; validation pending |

Validation of integration commit `ab2b712` on 11 December 2026, with VERSION 2.0.1 and strict mode. Results do not certify every distribution version, hardware configuration or complete installation lifecycle.

| Environment | Kernel | Scripts passed | Failures | Skips | Duration |
|---|---|---:|---:|---:|---:|
| Manjaro (rolling) | `6.12.117-1-MANJARO` | 30/30 | 0 | 0 | 34 s |
| MX Linux (version unconfirmed) | Unconfirmed | 30/30 | 0 | 0 | 108 s |
| Debian Server 13.8 (Trixie) | `6.12.115+deb13.1-amd64` | 30/30 | 0 | 0 | 100 s |

Tests do not certify Kate graphical rendering or replace real installation testing.

Distribution detection does not guarantee that all required or optional packages are available in the configured repositories.

## Installation profiles

Graphite provides three installation profiles:

- **Lightweight:** graphical environments on computers with limited resources.
- **Workstation:** graphical environments intended for general development and administration.
- **Server:** headless environments and remote terminal sessions.

Automatic profile recommendation considers the current graphical session and available RAM. Users can explicitly select a different profile.

## Reference environments

The project uses the following environments for development and compatibility testing:

- Manjaro Linux with Hyprland and KDE Plasma.
- Debian Server without a graphical desktop.
- MX Linux with XFCE on older hardware.

These environments are test references, not installation requirements.

## Terminal compatibility

Kitty requires compatible graphics hardware and drivers. XFCE Terminal provides an alternative for systems where Kitty is unavailable or unsuitable.

Headless installations do not require a graphical terminal emulator.

Graphite adapts its terminal configuration to the applications available on the target system.

## Kate compatibility

The theme requires the desktop module, an available `kate` executable, a detected X11 or Wayland session and standard HOME-relative paths. Graphite does not install Kate automatically. The test simulates detection and does not certify rendering across all Kate or KDE Frameworks versions.

## Fonts

Some terminal symbols and prompt decorations require a compatible Nerd Font.

Font files are not distributed as part of WalexNET Graphite.

## Desktop independence

WalexNET Graphite does not configure or optimize desktop environments, display managers, window managers or compositors.

DMS, Hyprland, KDE Plasma and XFCE configurations remain outside the project's scope.

Application-specific themes and configuration files may be deployed independently of the desktop environment.

## System independence

Graphite does not directly modify:

- Kernel parameters.
- Swap or ZRAM.
- System services.
- Boot configuration.
- System journal settings.
- Network or firewall configuration.
- Storage configuration.

Package installation may nevertheless cause system changes through package maintainer scripts or upgrades. See [Package Installation](PACKAGE_INSTALLATION.md) and [Project Scope](SCOPE.md).

## Compatibility validation

A distribution should only be considered validated after successful dependency planning, configuration preflight, installation, functional verification, uninstallation and restoration tests.

Compatibility results must identify the tested distribution and version. See [Integration Testing](INTEGRATION_TESTING.md).

## Externally installed executables

Graphite recognizes Starship and Fastfetch installations that are not managed by the distribution package manager.

Supported standalone executables are reported as `external` when found in PATH and are excluded from dependency installation requests.

Packages installed through APT or Pacman retain precedence in dependency reporting.

This detection is intentionally restricted to Starship and Fastfetch. Arbitrary executables are not considered equivalent to distribution packages.

External executable versions, provenance and integrity are not independently validated by this mechanism.
