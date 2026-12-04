# Desarrollo y escritorio

Lazarus 4.0, FPC 3.2.2, Geany 2.1, Python 3.13.5, GCC 14.2.0, Git 2.47.3, Fastfetch 2.45.0, Xfce Terminal 1.1.4.

Lazarus: iniciar una vez, comprobar FPC, fuentes y Make. AnchorDocking habilitado en el equipo original; no recompilar el IDE innecesariamente. Seleccionar AcerGraphite, fuente JetBrainsMono Nerd Font Mono 10, margen 100. Geany: seleccionar Acer Graphite, fuente 10, margen 100, UTF-8 y 4 espacios. Terminal integrada Zsh y colores #d8dee9 / #171b22. Estos ajustes del IDE son manuales.

Xfce Terminal se configura por Xfconf, no por terminalrc. Starship usa un fondo común para módulos opcionales para evitar separadores repetidos; plugin zsh-transient-prompt después de Starship. Fastfetch utiliza RGB ANSI con prefijo # en formatos, etiquetas de 12 caracteres y display.key.width=0. Por SSH no detectará necesariamente DE/WM ni fuente local.

Conky: ventana normal, debajo de aplicaciones, retraso 5 segundos al inicio. Verificar tras cerrar sesión. Autostarts no deseados se pueden ocultar individualmente con Hidden=true en copias de los .desktop en ~/.config/autostart (blueman, magnus, onboard, orca, print-applet, notas y notificadores MX); no se automatiza para conservar preferencias de accesibilidad.
