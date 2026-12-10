# WalexNET Graphite — Project Scope

**English** | [Español](es/SCOPE.md)

## Purpose

WalexNET Graphite is a modular Linux configuration toolkit focused on terminal productivity, development tools and a consistent visual identity across supported applications.

The project targets Debian-based and Arch-based Linux distributions, including desktop workstations, lightweight computers and headless servers.

## Included functionality

- Shell configuration and command-line productivity.
- Terminal configuration and color schemes.
- Editor configuration and syntax highlighting.
- Shared visual identity and color palette.
- Installation of required and optional application dependencies.
- Distribution detection and installation profiles.
- Configuration validation and deployment planning.
- Transactional configuration installation and uninstallation.
- Persistent installation registry.
- Configuration backups, restoration and recovery.
- Adoption of existing Graphite installations.
- Compatibility testing and technical documentation.
- Explicit full installation, user-local managed fonts, command compatibility links and reversible login shell setup.

## Excluded functionality

WalexNET Graphite does not perform operating system optimization or general system maintenance.

The following operations are explicitly outside the project scope:

- Removal of orphaned or unused packages.
- Removal of installed applications or fonts not owned by Graphite.
- Enabling, disabling or masking system services.
- Boot process optimization.
- Kernel parameter modifications.
- Swap and ZRAM configuration.
- System journal configuration.
- Storage and filesystem optimization.
- Firewall and network configuration changes.
- Desktop environment and compositor modifications.

System-specific optimization procedures must remain independent of WalexNET Graphite.

## Installation principles

The installer must run as an unprivileged user. Elevated privileges may only be requested when explicitly installing application dependencies through the distribution package manager.

No-argument interactive execution opens a menu; planning and menu display do not authorize changes.

Configuration changes must be explicitly requested, validated and recoverable.

Existing user configurations must be protected through the project's backup and transaction mechanisms.

Local customizations and personal data must not be distributed as part of the project.

WalexNET Graphite must not modify the configuration of DMS, Hyprland, KDE Plasma, XFCE or other desktop environments.

## Compatibility

The project may detect operating system characteristics, hardware resources, available applications and graphical environments to determine compatibility and recommend suitable installation profiles.

Detection does not authorize modifications to the operating system.

## Development policy

New features must remain within the project scope and preserve the integrity of the configuration manifest, transaction system, installation registry and restoration mechanisms.

Changes must be accompanied by appropriate tests and documentation.
