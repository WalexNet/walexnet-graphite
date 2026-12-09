# Política de seguridad

[English](SECURITY.md) | **Español**

## Versiones mantenidas

Graphite 2.0.0-dev está en desarrollo. Todavía no se garantiza una versión estable 2.x ni un periodo de mantenimiento. La versión histórica 1.0.0 no tiene mantenimiento activo. Esta política debe revisarse antes de publicar 2.0.0.

## Comunicación de vulnerabilidades

Contacta de forma privada con el responsable del proyecto en walter@walex.net. Se aceptan informes en inglés o español. No publiques vulnerabilidades explotables, credenciales, configuraciones personales ni registros sin anonimizar en una incidencia pública. Indica la versión o commit afectado, distribución y versión, pasos de reproducción con un HOME aislado, comportamiento esperado y observado, y evidencias pertinentes anonimizadas. No envíes claves privadas, archivos completos del HOME ni instantáneas de copias de seguridad.

El responsable revisará los informes y coordinará las correcciones y su divulgación según los recursos disponibles; no se garantiza un plazo de respuesta.

## Límites de seguridad

Ejecuta Graphite como usuario sin privilegios. La elevación de privilegios se limita a operaciones del gestor de paquetes solicitadas explícitamente. Revisa los planes antes de aplicar cambios; conserva las instantáneas y mantenlas privadas. La reversión de configuración no deshace cambios de paquetes. Graphite utiliza rutas validadas, copias, diarios y bloqueos cooperativos; no protegen frente a modificaciones concurrentes hostiles del sistema de archivos, ejecutables arbitrarios no confiables ni fallos de durabilidad por cortes eléctricos. El entorno de pruebas con HOME temporal no es un sandbox de seguridad del sistema operativo. Las sumas de terceros detectan cambios accidentales, pero no constituyen una prueba independiente de autenticidad. Inspecciona las exportaciones antes de compartirlas.

Consulta el [alcance](docs/es/SCOPE.md), las [transacciones de configuración](docs/es/CONFIG_TRANSACTION.md), la [instalación de paquetes](docs/es/PACKAGE_INSTALLATION.md) y la [guía de contribución](CONTRIBUTING.es.md).
