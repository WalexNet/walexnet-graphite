# WalexNET Graphite — Pruebas de integración

[English](../INTEGRATION_TESTING.md) | **Español**

## Integración del ciclo de vida con configuraciones reales

Ejecuta como usuario sin privilegios desde la raíz del repositorio:

```bash
./tests/test-integration-real.sh
```

La prueba utiliza el manifiesto y las configuraciones reales, no manifiestos de sustitución ni comandos simulados. Crea un espacio nuevo `/tmp/graphite-integration-*`, restablece el entorno (conservando PATH) y dirige HOME y los directorios XDG de configuración, datos, caché, ejecución y estado a ese espacio. Lo elimina al finalizar. No utiliza sudo, instala paquetes, modifica servicios ni despliega en el HOME real. Un DISPLAY ficticio permite seleccionar configuraciones gráficas sin iniciar aplicaciones. Es aislamiento mediante variables de entorno, no un sandbox de seguridad del sistema operativo; utiliza ejecutables de confianza desde un PATH absoluto.

## Cobertura y limitaciones

La prueba comprueba instalación, instalación repetida, desinstalación, reversión, desinstalación repetida y reinstalación. Verifica los bytes desplegados, permisos, pertenencia al registro, conservación de archivos personales y recuperación de archivos originales preparados para la prueba. También comprueba el tema y numeración relativa de Vim real, la sintaxis de Zsh, la representación del prompt de Starship y la lista de temas y conciliación de caché de Bat cuando los comandos correspondientes están instalados. Las demás aplicaciones disponibles se comprueban únicamente respecto al ciclo de despliegue, sin iniciarlas. No se prueban comandos ausentes ni entradas manuales o experimentales del manifiesto; revisa el manifiesto mostrado y las líneas SKIP antes de interpretar el resultado.

La configuración original de prueba es deliberadamente mínima y no pretende ser una configuración de aplicación utilizable tras desinstalar. La prueba no ejecuta una sesión interactiva de Zsh ni valida la representación gráfica.

## Cobertura de la interfaz pública

La desinstalación transaccional pública y su reversión ya se documentan como disponibles. La prueba independiente de la CLI utiliza una configuración real de Vim, un HOME temporal y un pseudoterminal para comprobar aplicación, reversión, rechazo sin interacción, cancelación y conflictos por archivos modificados; se omite si faltan Vim o `script`. Consulta [desinstalación](UNINSTALLATION.md).

```bash
./tests/test-uninstall-cli.sh
```

## Prueba de integración de Kate

```bash
bash tests/test-kate.sh
```

Utiliza el tema y la entrada del manifiesto reales, HOME aislado y detección simulada de Kate. Comprueba X11, Wayland y ausencia de sesión gráfica o ejecutable; autorización de rutas, enlaces simbólicos, preflight y raíces XDG; instalación, permisos, idempotencia, registro, copias, exportación, desinstalación, restauración, adopción histórica y conservación de modificaciones personales y otros temas. No requiere instalar Kate ni valida su representación gráfica.

## Suite de regresión completa

Ejecuta cada prueba de forma independiente como usuario sin privilegios. Desde la raíz del repositorio, este ejemplo en Bash se detiene ante la primera prueba fallida:

```bash
bash -c 'set -e; for test in tests/test-*.sh; do bash "$test"; done'
```

La prueba de integración no sustituye las pruebas unitarias, de sandbox ni de inyección de fallos. Registra el commit, la distribución y su versión, los resultados y las comprobaciones omitidas. Una suite superada no demuestra compatibilidad completa de las aplicaciones ni durabilidad ante cortes de alimentación. Consulta [compatibilidad](COMPATIBILITY.md) y [transacciones de configuración](CONFIG_TRANSACTION.md).

## Validación de documentación

La prueba de documentación requiere Python 3 (solo biblioteca estándar). Comprueba pares EN/ES, selectores de idioma, bloques de código y enlaces relativos Markdown y HTML según las convenciones del repositorio. No verifica la calidad de la traducción, los fragmentos de anclaje ni las URL externas.

```bash
bash tests/test-documentation.sh
```

## Ejecutor de regresión integrado

El repositorio incluye un ejecutor de regresión portable. El modo estricto rechaza los marcadores explícitos de omisión. GitHub Actions lo ejecuta en contenedores Debian y Arch como usuario sin privilegios. Las pruebas en contenedores no certifican la representación gráfica ni todas las distribuciones. Los logs se conservan como artefactos del workflow.

```bash
./scripts/run-tests.sh
./scripts/run-tests.sh --strict
```
