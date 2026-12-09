# Validación previa de configuraciones

[English](../CONFIG_PREFLIGHT.md) | **Español**

## Uso

```bash
./scripts/preflight-configs.sh --modules core,terminal,editors,desktop
```

La validación previa reutiliza las comprobaciones del despliegue en modo de simulación únicamente para los candidatos y después verifica las acciones planificadas (incluidas las sumas de verificación de los componentes incluidos en `vendor/`). No escribe archivos del usuario ni directorios de estado.

## Restricciones

Las raíces XDG personalizadas de configuración y datos y `ZDOTDIR` se rechazan hasta que exista soporte. La validación previa no constituye una transacción, un bloqueo ni una garantía frente a cambios concurrentes del sistema de archivos. Se conservan las entradas existentes de la lista de rutas autorizadas para copias de seguridad por compatibilidad con instantáneas anteriores. Durante la integración del manifiesto solo se añadieron a esa lista las rutas exactas de los temas de Bat y XFCE. No se añaden destinos de DMS ni Hyprland.

Consulta [Transacciones de configuración](CONFIG_TRANSACTION.md) para el despliegue y la recuperación.
