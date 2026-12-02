# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Qué es este repo

Configuración personal del escritorio Sway de un equipo con **Fedora Sway Atomic 44**, pensada para
reproducirse en otra máquina con `./install.sh`. Cubre sway (teclado, touchpad, atajos, apariencia,
ventanas flotantes), waybar, rofi, tema GTK y modo oscuro, todo con un mismo estilo
«重音テト × Gruvbox».

El compositor instalado es **SwayFX 0.6** (fork de sway 1.12, vía COPR `swayfx/swayfx`), que reemplaza
al paquete `sway` con `rpm-ostree override`.

Todo el repo (comentarios, nombres de archivo, README) está en **español**, y el usuario escribe en
español. Mantén ese idioma.

## Órdenes

```bash
./install.sh                # enlaza todo en ~/.config, instala la fuente, activa modo oscuro y recarga sway
swaymsg reload              # recargar tras editar un archivo ya enlazado (también reinicia waybar)
sway -C                     # valida la sintaxis de la config (no detecta todo, ver «Verificación»)
scripts/swayfx.sh           # instala SwayFX; pide sudo y reinicio, así que lo ejecuta el usuario
scripts/zsh.sh              # zsh + oh-my-zsh; desde una terminal instala el paquete y hace chsh
```

`install.sh` es idempotente y es el único punto de entrada: cualquier archivo nuevo fuera de
`config.d/` debe añadirse ahí para que la instalación siga siendo reproducible.

## Arquitectura

**No existe `~/.config/sway/config`, y no hay que crearlo.** Se usa la config del sistema
(`/etc/sway/config`), cuya última línea incluye, por capas, `/usr/share/sway/config.d/*.conf`,
`/etc/sway/config.d/*.conf` y `~/.config/sway/config.d/*.conf`. Este repo solo aporta fragmentos a esa
última carpeta. Crear un `config` de usuario sustituiría la config del sistema entera (barra,
volumen, brillo, capturas, autostart, integración con systemd).

`install.sh` crea **enlaces simbólicos** desde `~/.config` hacia el repo, así que editar un archivo
aquí cambia la config viva; basta `swaymsg reload`. Destinos:

| Repo | Destino |
|---|---|
| `config.d/*.conf` | `~/.config/sway/config.d/` |
| `waybar/` (carpeta entera) | `~/.config/waybar` (la lanza el sistema: `bar { swaybar_command waybar }`) |
| `rofi/` | `~/.config/rofi/` |
| `gtk/gtk-N.0.css` | `~/.config/gtk-N.0/gtk.css` |

Los fragmentos de `config.d/` se cargan en orden numérico y **después** de toda la config del
sistema. Consecuencias:

- Las variables (`$mod`, `$term`, `$menu`) ya están sustituidas en los atajos del sistema. Cambiar
  `set $term` no basta: hay que volver a declarar el `bindsym` (ver `30-atajos.conf`).
- Antes de añadir un atajo, comprueba que no choque con los del sistema: `/etc/sway/config` y
  `/usr/share/sway/config.d/60-bindings-*.conf`, `65-mode-passthrough.conf`.
- Para reemplazar a propósito un atajo existente usa `bindsym --no-warn`; sin él sway muestra la
  barra roja de error.

- La inclusión es «por capas»: un fragmento de usuario con el **mismo nombre** que uno del sistema
  lo sustituye (p. ej. un `90-bar.conf` propio desactiva la barra de Fedora). Evita reutilizar
  nombres de `/usr/share/sway/config.d/` salvo que esa sea la intención.

`config.d/50-swayfx.conf` contiene órdenes que solo entiende SwayFX. `install.sh` lo enlaza solo si
`sway --version` dice «swayfx», y lo detecta por el nombre del archivo: cualquier fragmento con
órdenes de SwayFX debe llevar `swayfx` en el nombre.

### Reglas de sintaxis de sway que ya causaron errores

- **Sin comentarios al final de línea.** Sway solo acepta `#` al inicio de la línea; `tap enabled  # x`
  es un error.
- `gaps` y `default_border` del config solo afectan a espacios y ventanas **nuevos**; por eso
  `install.sh` los aplica además con `swaymsg` a lo ya abierto.
- Los colores `client.*` aceptan `#RRGGBBAA`; el borde «invisible» de las ventanas sin foco es
  `#00000000`.

### Valores acoplados entre archivos

- **Márgenes:** `gaps outer 4` + `gaps inner 8` (`40-apariencia.conf`) = 12 px, igual que
  `margin-left/right` de `waybar/config.jsonc`. Los mismos números se repiten en `install.sh`.
- **Terminal desplegable:** el `app_id` `teto.desplegable` aparece en el atajo y en la regla
  `for_window` de `45-flotantes.conf` (Ghostty exige un `--class` con formato `a.b`).
- **Fuente:** waybar, rofi y sway usan «JetBrainsMono Nerd Font», instalada por `scripts/fuentes.sh`
  en `~/.local/share/fonts`. Sin ella los iconos de la barra salen como cuadros.
- **Atajos:** `README.md` tiene la tabla completa de atajos; actualízala al cambiar un `bindsym`.

### Paleta

Tomada de `~/Proyectos/GhosttyTheme` (repo aparte con el tema de Ghostty; su `install.sh` copia en
vez de enlazar) y repetida a mano en waybar, rofi, GTK y `40-apariencia.conf`:

| Uso | Color |
|---|---|
| fondo / fondo vista / paneles | `#1d2021` / `#282828` / `#32302f` |
| texto / texto brillante / atenuado | `#ebdbb2` / `#fbf1c7` / `#a89984` |
| carmesí (acento principal) | `#e84a6f` |
| rosa / rubor | `#f4708e` / `#f2a6c8` |
| vino (selección, bordes suaves) | `#a92f50` |

Detalles de estilo recurrentes: degradado carmesí→rosa en insignias, `テト` y `♪` como motivos,
esquinas redondeadas (12–16 px).

### Waybar

`~/.config/waybar` es un enlace a la carpeta `waybar/` entera. Hay varios **diseños
intercambiables**: cada uno es un par `<nombre>.jsonc` + `<nombre>.css`, y el activo son los
enlaces relativos `config.jsonc` y `style.css` (se versionan como enlaces). `waybar/cambiar.sh`
los reapunta y recarga waybar con `SIGUSR2`; sin argumentos abre un menú de rofi, `lista` los
enumera. Se lanza también con `Super+Shift+W` y con clic derecho en la insignia テト.

- La parte izquierda de la barra, la bandeja plegable y la paleta viven en `comun.jsonc` y
  `comun.css`; cada diseño hace `"include": ["~/.config/waybar/comun.jsonc"]` y
  `@import "comun.css";` y solo define el centro y la derecha. Al usuario le gusta la parte
  izquierda tal como está: no la cambies sin que lo pida.
- La primera línea de cada `<nombre>.jsonc` es `// desc: …`; `cambiar.sh` la muestra en el menú.
- Para añadir un diseño basta crear el par de archivos; `cambiar.sh` lo detecta solo. Añádelo a
  la tabla del README y regenera `vista-previa.png`.
- Los iconos son glifos Nerd Font (zona de uso privado) escritos como UTF-8 literal; al editarlos
  conviene generarlos con `python3` y `chr(0x…)` en vez de teclearlos. Los grupos `group/x` se
  estilan en CSS como `#x`, y las instancias `modulo#y` como `#modulo.y`.
- En el formato de `clock` no cabe marcado Pango dentro de `{:…}` (da «invalid specifier»), y los
  nombres de día y mes solo salen en español con la marca `L`: `{:L%a %d %b}`. Para hora y fecha
  con estilos distintos se usan dos instancias (`clock` y `clock#fecha`) en un grupo.
- La altura de la barra es de 36 px: márgenes verticales grandes en un módulo la hacen crecer y
  waybar avisa con «Requested height … less than the minimum height».
- Los estados que solo aparecen al pasar el cursor (cajones de `orbes`) se pueden capturar moviendo
  el puntero con `swaymsg seat - cursor set X Y` antes de `grim`.

### Zsh

`scripts/zsh.sh` (lo llama `install.sh`) clona oh-my-zsh en `~/.oh-my-zsh`, enlaza `zsh/zshrc` a
`~/.zshrc` y `zsh/teto.zsh-theme` a `~/.oh-my-zsh/custom/themes/`. Los pasos que piden contraseña
(`rpm-ostree install zsh`, `chsh`) solo se intentan si hay terminal (`[ -t 0 ]`); sin ella imprime
qué falta. El `.zshrc` carga además `~/.config/ghostty/shell/teto.zsh` (colores de fzf y man, del
repo GhosttyTheme) y `~/.zshrc.local` para ajustes no versionados.

El prompt (`zsh/teto.zsh-theme`) es propio: marco `╭─ … ╰─ ♪` como el de fastfetch, insignia `テト`
con degradado por celda y notación musical (`♫` rama, `♮` limpio, `♯`/`♭` por subir/bajar, `♭` si la
orden falló). El usuario rechazó un prompt de segmentos tipo powerline por «genérico»: no vuelvas a
ese estilo. Detalles que no se ven a simple vista:

- oh-my-zsh calcula git en segundo plano y solo lo activa si `PROMPT` contiene el texto literal
  `$(git_prompt_info)`; por eso la ruta y la parte derecha se arman en el gancho `precmd`, pero esa
  llamada se deja escrita tal cual.
- No metas `%F{…}` dentro de `${var:+…}`: la llave de cierre corta la expansión. Arma el texto en
  `precmd` y usa una variable simple.
- Para probarlo no basta `zsh -i -c`: sin editor de línea no llegan los resultados asíncronos de
  git, y si se le inyectan todas las órdenes de golpe tampoco. Hay que teclearlas con pausas en un
  pty dentro de una terminal real y capturar esa ventana (ver «Verificación»).

Un paquete recién añadido con `rpm-ostree` no existe hasta reiniciar, pero se puede probar antes
montando el `/usr` del despliegue pendiente:
`bwrap --bind / / --ro-bind /ostree/deploy/fedora/deploy/<hash>.0/usr /usr --dev-bind /dev /dev --proc /proc /usr/bin/zsh -i -c '…'`.

`gtk/gtk-3.0.css` se aplica a **todas** las aplicaciones GTK3, no solo a Thunar.

## Verificación

No hay tests. Tras cada cambio:

```bash
pkill swaynag; swaymsg reload; sleep 2; pgrep -a swaynag || echo "sin errores"
```

`sway -C` no detecta los avisos de «Overwriting binding»; la señal fiable es si reaparece el
`swaynag` de error tras recargar. Para waybar: `journalctl --user --since "-1min" | grep waybar`.
Para rofi: `rofi -dump-theme >/dev/null`. Para GTK: lanzar la aplicación desde terminal y buscar
«Theme parsing» en stderr.

Los cambios visuales se comprueban con una captura (`grim [-g "x,y WxH"] archivo.png`) y leyendo
la imagen. La barra está siempre a la vista, pero **no captures a ciegas una zona de la pantalla
para ver una ventana de prueba**: el usuario sigue trabajando, puede cambiar de espacio y la
captura se lleva otra ventana suya. Para ventanas de prueba usa una salida virtual, que además no
le roba el foco:

```bash
swaymsg create_output                                   # crea HEADLESS-1
swaymsg output HEADLESS-1 pos 10000 0 res 1100x760
swaymsg 'assign [app_id="teto.prueba"] output HEADLESS-1'
swaymsg 'no_focus [app_id="teto.prueba"]'
ghostty --class=teto.prueba -e … &                      # la ventana nace en la salida virtual
grim -o HEADLESS-1 captura.png
swaymsg output HEADLESS-1 unplug; swaymsg reload        # el reload borra las reglas temporales
```

Un proceso lanzado por el agente hereda `SHELL` de su propio entorno, que puede no ser el shell
actual del usuario; para probar zsh en Ghostty lánzalo explícitamente (`-e zsh` o `SHELL=/usr/bin/zsh`).

## Entorno

- **Sistema inmutable:** no hay `dnf`. Los paquetes del sistema van con `rpm-ostree` y requieren
  `sudo` con contraseña (no disponible para el agente) y reinicio: prepara un script y pide al
  usuario que lo ejecute. Prefiere instalar a nivel de usuario (`~/.local/share`, `~/.config`).
  `rpm-ostree search <nombre>` sirve para consultar los repos.
- **Teclado `latam`:** los atajos deben usar teclas que existan en esa distribución (`ntilde` es
  válida como keysym).
- **Bash con `set -euo pipefail`:** no uses `orden | grep -q` en condiciones; el SIGPIPE hace fallar
  la tubería. Compara contra una variable o redirige a `/dev/null`.
- Programas disponibles: ghostty (terminal por defecto), foot, rofi 2.0, waybar, thunar, firefox,
  grim/slurp/grimshot, swaylock, pavucontrol, nm-applet, blueman, brightnessctl, playerctl.
