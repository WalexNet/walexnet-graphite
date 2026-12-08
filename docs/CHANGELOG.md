# Changelog

## 1.0.0 — 2026-12-04

Primera consolidación: configuraciones separadas, temas Lazarus/Geany, soporte Kitty, Nerd Fonts, Starship Powerline y prompt transitorio, Fastfetch con alineación manual, Conky persistente, Xfconf y optimización ZRAM/journal. Pendiente prueba integral en instalación limpia y fijar versiones de dependencias externas.

## 2.0.0-dev

- Manifest-based configuration exporter.
- Configuration export dry-run mode.
- Export path validation and symbolic link rejection.
- Automated configuration export test suite.
- Configuration export documentation.
- Detection of externally installed Starship and Fastfetch executables.
- External executable paths and counters in dependency reports.
- Automated external package compatibility tests.

## Changed
- Replaced recursive configuration discovery with explicit manifest-based
  export selection.

## Fixed
- Prevented redundant package installation requests for supported
  standalone executables already available in PATH.
