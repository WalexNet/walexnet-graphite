# Contribuir a WalexNET Graphite

[English](CONTRIBUTING.md) | **Español**

Se aceptan contribuciones en inglés o español. Consulta primero [AGENTS.es.md](AGENTS.es.md), el [alcance del proyecto](docs/es/SCOPE.md) y la [guía de desarrollo](docs/es/DEVELOPMENT.md).

## Informar de incidencias

Incluye la distribución y versión, versión y commit de Graphite, perfil y módulos seleccionados, comando, resultado esperado y obtenido, y registros relevantes saneados. Indica si ocurre en dry-run, sandbox o apply. Elimina rutas personales, credenciales, direcciones y contenido de configuración antes de compartir. No adjuntes copias completas ni instantáneas del registro. Ante posibles problemas de seguridad, evita publicar detalles sensibles.

## Proponer cambios

Discute los cambios de alcance, límites de privilegios, destinos del manifiesto, formato del registro o comportamiento transaccional antes de implementarlos. Crea una rama específica desde `develop` en tu clon local:

```bash
git switch develop
git switch -c feature/example
```

Separa los cambios no relacionados. Utiliza mensajes de commit descriptivos (por ejemplo `fix:`, `feat:`, `docs:`, `test:`). No registres estado generado de editores, configuraciones locales ni logs. Conserva los avisos de licencia existentes.

## Pruebas y revisión

Ejecuta las pruebas pertinentes y la suite completa antes de enviar un cambio:

```bash
bash -c 'set -e; for test in tests/test-*.sh; do bash "$test"; done'
git diff --check
```

Utiliza un usuario sin privilegios, ejecutables de confianza y entornos de prueba aislados. Incluye cobertura de regresión para correcciones, casos negativos para límites de seguridad y cobertura de migración/recuperación cuando corresponda. Informa de las comprobaciones omitidas. Consulta [pruebas de integración](docs/es/INTEGRATION_TESTING.md).

## Documentación y envío

Actualiza ambas versiones de idioma cuando cambie el comportamiento; conserva idénticos los comandos e identificadores técnicos. Describe el objetivo, componentes afectados, resultados de pruebas y limitaciones en la pull request dirigida a `develop` cuando esté disponible el repositorio público. No incluyas cambios de formato no relacionados ni publiques etiquetas de versión como parte de una contribución.

## Licencia

Las contribuciones a Graphite se presentan bajo GPL-3.0-or-later; los componentes de terceros incluidos conservan sus licencias. Envía únicamente material que tengas derecho a distribuir. Consulta [LICENSE](LICENSE) y [componentes de terceros](docs/es/THIRD_PARTY.md).
