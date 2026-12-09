# WalexNET Graphite — Desarrollo

[English](../DEVELOPMENT.md) | **Español**

## Trabajo en el proyecto

Utiliza una cuenta sin privilegios. Trabaja en `develop`, limita cada cambio a su objetivo y revisa el [alcance del proyecto](SCOPE.md) antes de incorporar funcionalidades. Graphite no es una herramienta de optimización del sistema operativo.

Consulta las [instrucciones del repositorio](../../AGENTS.es.md) y la [guía de contribución](../../CONTRIBUTING.es.md) antes de modificar el código.

## Configuración e integración de aplicaciones

- Mantén las configuraciones portables en `configs/` y utiliza `configs/manifest.tsv` para definir el despliegue. No copies ajustes personales al repositorio.
- Mantén el prompt canónico de Starship en `configs/starship/starship.toml`; regenera ambas variantes tras modificarlo y regístralas juntas en Git.

```bash
./scripts/generate-starship.sh
```

- Conserva el fondo común de los módulos opcionales de Starship para evitar separadores repetidos. Inicializa `zsh-transient-prompt` después de Starship.
- Conserva los formatos RGB ANSI de Fastfetch, incluido el prefijo `#` donde corresponda, las etiquetas de 12 caracteres y `display.key.width=0`. Las sesiones SSH pueden no detectar el escritorio, gestor de ventanas o fuente locales.
- XFCE Terminal puede gestionar sus ajustes mediante Xfconf; no presupongas que editar `terminalrc` modifica una sesión en ejecución. Graphite distribuye un esquema de colores de aplicación, no ajustes del escritorio.
- Conky Classic y Minimal son configuraciones manuales o experimentales; Graphite no inicia Conky ni modifica las entradas de inicio automático del escritorio.

## Comprobaciones manuales de editores

Inicia Lazarus una vez y verifica FPC, Make y las fuentes. Selecciona el esquema del editor de código WalexNET Graphite y comprueba su nombre real en el IDE. En Geany, selecciona el esquema Graphite distribuido. La estación original utilizaba JetBrainsMono Nerd Font Mono 10, margen de 100 columnas, UTF-8 y sangría de cuatro espacios. Son preferencias manuales opcionales, no requisitos del instalador. La terminal integrada original utilizaba Zsh y los colores de texto y fondo `#d8dee9` / `#171b22`. No recompiles Lazarus ni habilites AnchorDocking únicamente para aplicar un esquema de colores.

## Entorno histórico de referencia

La estación inicial utilizaba Lazarus 4.0, FPC 3.2.2, Geany 2.1, Python 3.13.5, GCC 14.2.0, Git 2.47.3, Fastfetch 2.45.0 y XFCE Terminal 1.1.4. Son datos históricos, no dependencias fijadas ni versiones mínimas compatibles.

## Verificación

```bash
bash -n install.sh
bash -n uninstall.sh
./tests/test-integration-real.sh
```

Ejecuta también la suite de regresión completa; consulta las [pruebas de integración](INTEGRATION_TESTING.md). Utiliza ejecutables de confianza y entornos de prueba aislados. Actualiza conjuntamente la documentación inglesa y española. No declares compatibilidad a partir de una prueba que omitió la aplicación correspondiente.
