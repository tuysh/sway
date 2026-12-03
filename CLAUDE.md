# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Qué es este repo

Configuración personal del escritorio Sway de un equipo con **Fedora Sway Atomic 44**, pensada para
reproducirse en otra máquina con `./install.sh`. Cubre sway (teclado, touchpad, atajos, apariencia,
ventanas flotantes), waybar, rofi, tema GTK e iconos (Thunar), fondo, bloqueo, notificaciones y
modo oscuro, todo con un mismo estilo «重音テト × Gruvbox».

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
scripts/login.sh [foto]     # tema de SDDM (inicio de sesión) y foto de perfil; pide sudo, lo ejecuta el usuario
python3 iconos/generar.py   # regenera los SVG del tema de iconos Teto
python3 fondos/generar.py   # regenera los fondos (necesita Pillow y Noto Sans/Serif CJK JP)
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
| `iconos/Teto/` (carpeta entera) | `~/.local/share/icons/Teto` |
| `cursor/index.theme` | `~/.local/share/icons/default/index.theme` (el cursor lo descarga `scripts/cursor.sh` en `~/.local/share/icons/Bibata-Modern-Ice`) |
| `fondos/*.png` | `~/.local/share/backgrounds/` |
| `swaylock/config`, `swaynag/config`, `dunst/dunstrc`, `mako/config` | `~/.config/<programa>/` |
| `scripts/bloquear.sh`, `scripts/notificaciones.sh`, `scripts/emergentes.py` | `~/.config/sway/` (los llaman los atajos y `45-flotantes.conf`) |
| `thunar/ghostty.desktop` | `~/.local/share/xfce4/helpers/` |
| `sddm/teto/` (copia, con `scripts/login.sh`) | `/usr/local/share/sddm/themes/teto` (y la foto de perfil en `/usr/local/share/sddm/faces/`) |

`enlazar` (en `install.sh`) respalda como `.bak.<fecha>` cualquier archivo normal que encuentre
en el destino antes de poner el enlace. Dos cosas no son enlaces porque el archivo también guarda
ajustes del usuario: la clave `TerminalEmulator` de `~/.config/xfce4/helpers.rc` y las claves de
`gtk-N.0/settings.ini` (`scripts/modo-oscuro.sh`); se editan clave a clave.

**Orden de carga.** `/etc/sway/config` (variables y atajos base) se lee primero. Su `include`
final usa `layered-include`, que junta las tres carpetas y las ordena **por nombre de archivo, sin
importar la capa**: los fragmentos del repo (`10-`…`50-`) se cargan *antes* que
`60-bindings-*.conf`, `65-mode-passthrough.conf`, `90-bar.conf` y `90-swayidle.conf` de
`/usr/share/sway/config.d/`. Consecuencias:

- Las variables (`$mod`, `$term`, `$menu`) ya están sustituidas en los atajos de `/etc/sway/config`.
  Cambiar `set $term` no basta: hay que volver a declarar el `bindsym` (ver `30-atajos.conf`).
- En cambio, una variable definida aquí sí llega a los fragmentos del sistema de número mayor:
  `set $lock_timeout` / `$screen_timeout` (`90-swayidle.conf`), `$brightness_step`, etc.
- Antes de añadir un atajo, comprueba que no choque con los del sistema: `/etc/sway/config` y
  `/usr/share/sway/config.d/60-bindings-*.conf`, `65-mode-passthrough.conf`.
- Para reemplazar a propósito un atajo de `/etc/sway/config` usa `bindsym --no-warn`; sin él sway
  muestra la barra de error. Un atajo que choque con uno de `60-bindings-*` daría el aviso allí
  (el del sistema se carga después y gana): hay que usar otra tecla o sustituir el fragmento.
- El código de esa config está en <https://gitlab.com/fedora/sigs/sway/sway-config-fedora>.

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
  `margin-left/right` de `waybar/comun.jsonc`. Los mismos números se repiten en `install.sh`.
- **Terminal desplegable:** el `app_id` `teto.desplegable` aparece en el atajo y en la regla
  `for_window` de `45-flotantes.conf` (Ghostty exige un `--class` con formato `a.b`).
- **Cursor:** Bibata Modern Ice a 24 px. `scripts/cursor.sh` descarga una versión fija
  (`VERSION`, comprobada con `SHA256`) en `~/.local/share/icons`, salvo que ya esté (también
  en el sistema, paquete `bibata-cursor-themes`). El nombre y el tamaño se repiten en
  `40-apariencia.conf` (`seat * xcursor_theme`, que además exporta `XCURSOR_THEME`/`XCURSOR_SIZE`
  a lo que lanza sway), `scripts/modo-oscuro.sh` (`gsettings` y `settings.ini`, para GTK) y
  `cursor/index.theme` (tema `default`, para X11). Las aplicaciones ya abiertas no cambian de
  cursor hasta reiniciarlas. El inicio de sesión (SDDM) no lo usa: el usuario `sddm` no ve
  `~/.local/share/icons`. En sway sin pantalla no se dibuja el cursor (no hay ratón), así que
  no sale en las capturas.
- **Fuente:** waybar, rofi y sway usan «JetBrainsMono Nerd Font», instalada por `scripts/fuentes.sh`
  en `~/.local/share/fonts`. Sin ella los iconos de la barra salen como cuadros.
- **Atajos:** `README.md` tiene la tabla completa de atajos; actualízala al cambiar un `bindsym`.
  `rofi/atajos.sh` (Super+F1) la lee de ahí: filas `| atajo | acción |` bajo `## Atajos`,
  hasta el siguiente `## `, con exactamente dos columnas. Super+L bloquea (`--no-warn`: en
  `/etc/sway/config` era `focus right`), así que el foco a la derecha solo va con la flecha.
- **Tema de iconos:** el nombre `Teto` es el de la carpeta (`iconos/Teto/`, destino
  `icons/Teto` en `install.sh`, ruta en `iconos/generar.py`) y se repite en
  `iconos/Teto/index.theme`, `scripts/modo-oscuro.sh`, `rofi/config.rasi` y `dunst/dunstrc`.
  mako no puede usarlo: solo busca en carpetas con el tamaño en el nombre (`48x48/…`).
- **Fondos:** tres, uno por momento: `teto-login.png` (partitura en blanco; lo copia
  `scripts/login.sh` al tema de SDDM), `teto.png` (la canción sonando;
  `~/.local/share/backgrounds/teto.png` en `40-apariencia.conf`) y `teto-bloqueo.png` (vinilo en
  pausa; `swaylock/config`). El vinilo va centrado porque el anillo de swaylock (radio 88 +
  grosor 8 = 92 px) cae en su etiqueta (`ETIQUETA`, 170 px en `fondos/generar.py`). El anillo
  va en píxeles lógicos y el fondo se escala con la pantalla: en 1280×720 lógicos (1080p a
  escala 1,5) la etiqueta queda en 113 px, así que tiene que sobrar holgura a 1080p; si cambia
  `indicator-radius`, revisa `ETIQUETA`. El pentagrama del login se abre en `LOGIN_CENTRO`
  (0.5, 0.47), que es donde `sddm/teto/Main.qml` pone el retrato (`cx`, `cy`: el 0.47 se repite
  allí); el fondo del login no lleva firma porque SDDM lo recorta según la proporción de la
  pantalla: la escribe el tema.
- **Radios:** ventanas 12 px (`corner_radius`), rofi 16 px, notificaciones 14 px. Los
  `layer_effects` de `50-swayfx.conf` repiten el radio de cada capa para que el desenfoque y la
  sombra no asomen por las esquinas.
- **Notificaciones:** a 12 px del borde y de la barra (`offset` en dunst, `margin` en mako), igual
  que los márgenes de las ventanas.

### Paleta

Tomada de `~/Proyectos/GhosttyTheme` (repo aparte con el tema de Ghostty; su `install.sh` copia en
vez de enlazar) y repetida a mano en waybar, rofi (también `energia.sh`), GTK,
`40-apariencia.conf`, `50-swayfx.conf`, dunst, mako, swaylock y swaynag (estos dos sin `#`),
`sddm/teto/Main.qml` y los dos `generar.py` (tras cambiarlos hay que regenerar iconos y fondos):

| Uso | Color |
|---|---|
| fondo / fondo vista / paneles | `#1d2021` / `#282828` / `#32302f` |
| texto / texto brillante / atenuado | `#ebdbb2` / `#fbf1c7` / `#a89984` |
| carmesí (acento principal) | `#e84a6f` |
| rosa / rubor | `#f4708e` / `#f2a6c8` |
| vino (selección, bordes suaves) | `#a92f50` |

Detalles de estilo recurrentes (el README tiene la tabla de dónde aparece cada uno): degradado
carmesí→rosa con texto oscuro en lo activo, `テト` y `♪` como motivos, esquinas redondeadas
(12–16 px), islas con borde vino translúcido, línea carmesí→rubor que se desvanece bajo las
barras (viene de `GhosttyTheme/gtk/teto.css`), selección en listas con barrita carmesí a la
izquierda (viene de rofi) y aura carmesí abajo a la derecha (viene de los shaders de Ghostty).
Antes de inventar un recurso nuevo, reutiliza uno de estos.

### Waybar

`~/.config/waybar` es un enlace a la carpeta `waybar/` entera. Hay varios **diseños
intercambiables**: cada uno es un par `<nombre>.jsonc` + `<nombre>.css`, y el activo son los
enlaces relativos `config.jsonc` y `style.css` (se versionan como enlaces). `waybar/cambiar.sh`
los reapunta y recarga waybar con `SIGUSR2`; sin argumentos abre un menú de rofi, `lista` los
enumera. Se lanza también con `Super+Shift+W` y con clic derecho en la insignia テト.

- La parte izquierda de la barra, la bandeja plegable, los orbes de energía y de «no molestar»
  y la paleta viven en `comun.jsonc` y `comun.css`; cada diseño hace
  `"include": ["~/.config/waybar/comun.jsonc"]` y `@import "comun.css";` y define el centro y la
  derecha. Un diseño puede redefinir `modules-left` (lo del archivo principal gana a lo incluido).
- **El usuario usa `cinta`**, y es el diseño más trabajado: toda la barra son segmentos
  solapados (izquierda: insignia → espacios → `sway/window`; derecha: brillo, Bluetooth, volumen,
  red, batería), más `mpris`, `custom/silencio` y `custom/energia`. Los demás diseños conservan
  la estructura anterior.
- En `cinta` los segmentos parecen montar unos sobre otros, pero **ninguno dibuja fuera de su
  caja**. La caja de cada segmento empieza con una franja de 32 px del color del segmento
  anterior; encima va la etiqueta, separada 18 px del borde (`margin-left`, que en la etiqueta
  sí funciona) y con el borde izquierdo redondeado. En esos 18 px cae su sombra, una
  `box-shadow` exterior que sigue la curva y se desvanece. Son 18 porque la sombra
  (`-8px 0 6px -4px`) alcanza eso: con 10 px, su cola caía en la caja del vecino y se
  borraba cuando este se repintaba solo (pasar el cursor por la insignia, cambiar el volumen),
  dejando un escalón recto; si cambia la sombra, cambia también la separación. La franja la
  pinta la caja de
  eventos del módulo (`#cinta > *`, `#reloj > *:last-child`), la caja `#window` para el título,
  y el fondo del grupo `#pista` para la unión insignia → espacios (`sway/workspaces` no tiene
  caja propia): esa franja de `#pista` tiene que acabar donde los espacios ya son opacos
  (ahora 90 px); si es más larga, con un solo espacio y sin ventanas asoma por las esquinas
  derechas de la píldora. Y va como bloque de color (`image(@blush)` con `background-size` y
  `background-position`), **no como degradado con más de dos paradas duras**
  (`transparent 30px, @blush 30px, @blush 90px, transparent 90px`): GTK calcula cada parada
  sumando sobre la anterior y, con ciertos anchos del grupo (3 o 9 espacios, algunos títulos),
  el redondeo las desordena y el color rellena el grupo entero. Las franjas de dos paradas
  (`@bg 32px, transparent 32px`) no tienen ese problema.
  **No vuelvas a `margin-left` negativo**: waybar repinta caja a caja, y lo que
  un módulo dibuja sobre la caja del vecino se pierde o parpadea (al cambiar de escritorio
  asomaba la insignia rosa bajo los espacios; al silenciar el volumen desaparecía el borde
  redondeado de la red; al bajar la batería quedaba una franja del color viejo). El margen de
  CSS no sirve en la caja de eventos (GTK3 lo ignora).
- **La sombra la proyecta el segmento de la derecha**, nunca el de la izquierda: una sombra
  `inset` en el borde derecho del vecino es una franja recta que no sigue la curva y deja un
  corte entre los dos (el usuario lo vio como «una línea sólida»). Y el color de la franja es
  el del vecino **sin oscurecer**: lo oscurece la sombra. Si el vecino acaba en degradado, hay
  que hacer que acabe en un color liso (la insignia termina en rubor, y `#pista` sigue con él).
- Por eso los colores de la cinta de estado van **por posición** (`:nth-last-child`, contando
  desde la batería) y no por módulo: la caja de un segmento no sabe qué módulo tiene a la
  izquierda, pero sí su posición. Si falta un módulo (sin brillo, sin Bluetooth, sin batería)
  la escala se recoloca sola. Las reglas de estado llevan `#cinta` delante para ganar a las de
  posición.
- Todo fondo que queda bajo las esquinas de otro segmento es **opaco**. Y la sombra no puede
  asomar por las esquinas redondeadas de la derecha (sobre el fondo transparente, con el
  desenfoque de SwayFX, se ve como un fondo oscuro): en los segmentos redondeados enteros
  (hora, batería, título, espacios sin ventanas) va más desplazada y contraída
  (`-12px 0 6px -8px`). Compruébalo comparando una captura con sombra y otra sin ella: solo
  deben cambiar las franjas de unión.
- Para probar la barra: los fallos de transparencia no se ven sobre el fondo oscuro, usa
  `swaymsg 'output * bg #d5c4a1 solid_color'`; los de repintado solo salen **después de un
  cambio**, no en la primera captura: cambia de escritorio y captura varios fotogramas seguidos,
  y silencia/sube el volumen antes de capturar la cinta de estado. Prueba también el arranque
  (un solo espacio y ninguna ventana) y varios anchos del grupo de la izquierda: 3 y 9
  espacios con el actual vacío. Para saber si un fondo asoma, compara la captura con otra
  hecha con ese fondo quitado: solo deben cambiar las uniones.
- Opciones de `cinta.jsonc` que ya fallaron: en `rewrite` (std::regex sobre bytes) las rayas
  «—» y «–» no pueden ir en una clase `[—–-]`, van como alternativas `(—|–|-)`; en `mpris`,
  `dynamic-len` sin `title-len` no recorta el título, lo descarta entero; `backlight` y
  `pulseaudio` necesitan `smooth-scrolling-threshold` para que el touchpad no los dispare; un
  reproductor detenido deja la etiqueta vacía a la vista, por eso el fondo va en
  `#mpris.playing, #mpris.paused`.
- `waybar/silencio.sh` alimenta `custom/silencio` (texto vacío = módulo oculto);
  `scripts/notificaciones.sh` manda `SIGRTMIN+8` a waybar para que cambie al instante.
- La primera línea de cada `<nombre>.jsonc` es `// desc: …`; `cambiar.sh` la muestra en el menú.
- Para añadir un diseño basta crear el par de archivos; `cambiar.sh` lo detecta solo. Añádelo a
  la tabla del README y regenera `vista-previa.png` (una fila por diseño: 34 px de rótulo con
  nombre y `// desc:` más 56 px de captura de la barra).
- El módulo `bluetooth` necesita el bus de sistema de D-Bus: sin él waybar no arranca. Importa
  solo al probar en un contenedor (`dbus-daemon --system --fork`).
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

### Ventanas emergentes

Sway ya hace flotar por su cuenta las ventanas que se declaran diálogo: en Wayland, las que
tienen ventana padre o tamaño fijo (mínimo = máximo); en X11, las modales, las de tamaño fijo y
las de tipo dialog/utility/toolbar/splash. `45-flotantes.conf` añade reglas por `window_role`,
`window_type` y `app_id`. Se escapan las que se crean como ventanas normales: diálogos que la
aplicación abre sin ventana padre (el «Renombrar» de Thunar, de 300×129, y sus avisos de
progreso) y las emergentes del navegador. Una emergente abierta por una página (`window.open`: el «Iniciar sesión con Google») llega a
sway como una ventana más de Firefox: mismo `app_id` (`org.mozilla.firefox` en Fedora, `firefox`
en el binario de Mozilla), título con el mismo formato (`<página> — Mozilla Firefox`), sin
padre ni tipo de diálogo. Ninguna regla `for_window` la distingue, y una regla por título
haría flotar también la ventana principal al visitar esa página (sway reevalúa las reglas
cuando cambia el título). Lo único distinto es el tamaño con el que nace, que sway guarda como
`geometry` en el árbol aunque la ventana esté en mosaico.

Chromium y las aplicaciones Electron hacen lo mismo, igual que algunos avisos (progreso de
copia, etc.).

`scripts/emergentes.py` (lanzado con `exec_always` desde `45-flotantes.conf`) escucha los
eventos `window` por el socket de sway, sin dependencias, y hace flotante la ventana nueva de
**cualquier aplicación** en cualquiera de estos dos casos:

1. **Muy pequeña:** nace con menos del 40 % del ancho **y** del alto del espacio
   (`MUY_PEQUENA`). Así nacen los diálogos; una ventana principal no (foot, 700×500, pasa del
   40 % de alto en 1080p, y más con escala). Recoge los diálogos sin padre aunque la
   aplicación no tenga otra ventana (Thunar en modo demonio).
2. **Pequeña y con ventana de origen:** nace con menos del 60 % del ancho y del 90 % del alto
   (`ANCHO_MAX`, `ALTO_MAX`; en mosaico, media pantalla ocupa casi todo el alto o todo el
   ancho), **y** la misma aplicación (mismo `app_id`, o clase en X11) ya tiene otra ventana con
   al menos 1,5 veces su área (`MAYOR`): la que la abrió. Sin esta condición flotaría toda
   ventana que nace con un tamaño por defecto pequeño: una segunda terminal nace igual que la
   primera y se queda en el mosaico. Esto también evita que la primera ventana de un
   navegador nazca flotante.

`IGNORAR` (expresión regular sobre `app_id` o clase) excluye aplicaciones. Los casos que
fallan: una aplicación cuya ventana principal nace por debajo del 40 % (kitty por defecto,
640×400), o cuya ventana nueva normal nace bastante más pequeña que otra ya abierta (un
navegador cuya última ventana usada fue un cuarto de pantalla, con otra grande abierta).
Nacerán flotantes, y `Super+Shift+Espacio` las devuelve. Detalles que ya costaron:

- Hacer flotar la ventana en el mismo instante en que nace la deja con el tamaño de mosaico
  (todavía está contestando a esa orden de tamaño): por eso `flotar()` comprueba poco después
  y, si hace falta, pone el tamaño natural con `resize set`.
- `exec_always` lo relanza en cada recarga; un cerrojo (`flock` en `$XDG_RUNTIME_DIR`) deja una
  sola copia, y el proceso termina solo cuando sway cierra el socket. Tras editar el script
  hay que matarlo (`pkill -f emergentes.py`) antes de recargar.
- `~/.config/sway/emergentes.py --ver` no toca nada y escribe qué decidiría con cada ventana
  nueva (tamaño con el que nace, la mayor de su aplicación y veredicto): sirve para ajustar los
  umbrales.
- Sway no da por IPC la ventana padre ni el `transient_for` de X11: por eso todo sale del tamaño.
- Para probarlo sin navegador: `foot -a app --window-size-pixels=1600x1000` y luego
  `foot -a app --window-size-pixels=500x600` (la segunda flota; con un solo `foot` no). El
  «Renombrar» de Thunar se abre sin teclado con `gdbus call --session --dest
  org.xfce.FileManager --object-path /org/xfce/FileManager --method
  org.xfce.FileManager.RenameFile "file:///ruta/archivo" "" ""` (con `thunar --daemon` en
  marcha). En sway sin pantalla, `wtype` y `swaymsg seat - cursor` no le llegan a Thunar.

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

### GTK, Thunar e iconos

`gtk/gtk-3.0.css` se aplica a **todas** las aplicaciones GTK3, no solo a Thunar: también a waybar
(sus diseños ganan porque usan selectores con `#id`; tras tocar reglas genéricas como `button`,
`scale` o `tooltip`, compara una captura de la barra antes y después). La parte específica de
Thunar va al final, bajo `.thunar`. Clases que pone Thunar (de su código, `thunar/*.c`):
`.thunar` (ventana), `.path-bar` / `.location-button` (ruta en botones), `.shortcuts-pane` y
`.sidebar` (panel lateral), `.standard-view` (vista de archivos), `.split-view-inactive-pane`,
`.preview-pane`, `.disk-space-usage-bar`, y `vte-terminal` / `#ssh-indicator` para la terminal
integrada (≥ 4.21). Cosas que ya costaron:

- Thunar tiñe el icono seleccionado **multiplicándolo** por el `background-color` de la vista en
  estado `:selected` (o `:active` si la ventana no tiene el foco). Con un color opaco u oscuro el
  icono sale negro: por eso ambos son carmesí/vino translúcidos.
- El divisor de `GtkPaned` se pinta con `background-image: image(color)`; un `background-color`
  rellena toda la zona de agarre y asoma junto a la barra de estado.
- La especificidad manda: Adwaita usa `notebook > header > tabs > tab`; un selector más corto
  con `:checked` pierde contra la regla base.
- Los menús de GTK3 en Wayland son ventanas con transparencia: las esquinas redondas y la sombra
  van en `.csd.popup decoration`, no en `menu`.
- `gtk/gtk-4.0.css` define los colores dos veces: variables `:root { --accent-bg-color… }`
  (libadwaita ≥ 1.6) y `@define-color` (anteriores). GTK < 4.16 avisa de `:root` y lo ignora.

`iconos/Teto/` es un tema de iconos que hereda de Adwaita y solo redibuja carpetas, hogar,
escritorio, papelera, equipo, discos, Bluetooth y `application-x-executable` (el icono de reserva
de rofi: Adwaita ya solo lo tiene simbólico, y sin él las entradas sin icono dejan un hueco). Los
SVG los escribe `iconos/generar.py` (no los edites a mano). Thunar pide `go-home`, no `user-home`, para la carpeta personal del panel lateral.
No hay `icon-theme.cache`: GTK lee la carpeta directamente.

Los iconos de la bandeja de la barra también salen de este tema: las aplicaciones mandan un
nombre de icono y waybar lo busca en el tema activo. blueman usa `blueman-tray` (encendido),
`blueman-active` (conectado) y `blueman-disabled` (apagado); para cambiar los de otra aplicación
de la bandeja hay que añadir en `iconos/generar.py` los nombres que pida (búscalos en su
código o en `/usr/share/icons/hicolor`) y regenerar: el generador borra de esas carpetas
cualquier SVG que no escriba él.

### Inicio de sesión (SDDM)

Fedora Sway arranca con SDDM, cuyo greeter (Qt 6) corre sobre un sway propio
(`/etc/sway/sddm-greeter.config`). El tema es `sddm/teto/Main.qml`, QML con solo `QtQuick` básico
(sin Controls ni efectos, para que sirva igual en Qt 5.15 y Qt 6). `scripts/login.sh [foto]` lo
copia a `/usr/local/share/sddm/themes/teto` (`/usr` es de solo lectura) junto con
`fondos/teto-login.png` y tres pesos de la fuente (Bold, ExtraBold, Medium) —el usuario `sddm` no
ve `~/.local/share/fonts`, por eso el QML los carga con `FontLoader`— y escribe
`/etc/sddm.conf.d/10-teto.conf` con `ThemeDir`, `Current` y `FacesDir`. Tras editar el QML hay que
volver a ejecutar `scripts/login.sh`: aquí se copia, no se enlaza.

El diseño es «la partitura en blanco»: el retrato va en el hueco del pentagrama del fondo, con
el reloj arriba, y nombre y contraseña debajo. Todo se mide en `u` (1 en 1920×1080) y cuelga de
`cx`/`cy`, el centro del retrato, calculado sobre el fondo ya recortado. Piezas: `reloj` (Canvas:
texto con degradado y resplandor), `escenario` (ecualizador de 72 barras, `anillo` del compás,
cuentas vecinas y retrato), `rotulo`, `campos` y las cuatro esquinas. `raiz.energia` sube con cada
tecla y mueve el ecualizador; un `Timer` de 100 ms lo anima junto con el anillo. La contraseña
es un `TextInput` invisible: lo que se ve son notas cuya altura sale de su posición (lista fija
`alturas`), nunca de la letra tecleada.

**Foto de perfil.** SDDM busca `<FacesDir>/<usuario>.face.icon`, luego `~/.face.icon` y luego
`/var/lib/AccountsService/icons/<usuario>`, pero el greeter corre como el usuario `sddm` y no
puede leer las carpetas personales (modo 700): por eso `scripts/login.sh` copia la foto (el
argumento, o `~/.face.icon` / `~/.face`) a `/usr/local/share/sddm/faces/` y apunta `FacesDir`
ahí. Quien no tiene foto recibe de SDDM un retrato genérico (`…/faces/.face.icon`), que el tema
cambia por la inicial. La lista de usuarios sale de `userModel` (campos `name`, `realName`,
`icon`, `homeDir`); el tema no decide quién aparece: eso se ajusta en `/etc/sddm.conf.d/`
(`[Users] HideUsers=`, `MinimumUid=`, `MaximumUid=`), y con más de 7 cuentas SDDM deja de dar
fotos (`DisableAvatarsThreshold`).

Cosas que ya costaron:

- **El retrato redondo son tiras.** QtQuick básico solo recorta en rectángulo. Un `Canvas` con
  `clip()` recorta en círculo, pero carga la imagen por su cuenta: ignora `autoTransform` (las
  fotos de teléfono salen tumbadas) y `sourceSize`, aunque se le pase un elemento `Image`. Por
  eso `Retrato` apila tiras de 1 o 2 px (un `Item` con `clip` y dentro la `Image`, todas con la
  misma fuente: se decodifica una vez) y un aro encima tapa el escalón del borde. Las
  posiciones van redondeadas a píxeles enteros.
- **Nada de `shadowBlur` ni de animaciones que no paran.** El resplandor de la hora era un
  `shadowBlur` del lienzo: tardaba cerca de un segundo por pintada y se repintaba cada segundo,
  así que el hilo de la interfaz vivía bloqueado (teclear iba a tirones; con
  `QSG_RENDER_LOOP=basic`, 8 cuadros por segundo). Ahora el halo son contornos anchos casi
  transparentes (`strokeText`), la hora solo se repinta al cambiar el minuto y los dos puntos
  laten cambiando de opacidad. Y cualquier animación continua (un `Behavior` alimentado por un
  temporizador, un `SequentialAnimation` infinito) obliga a redibujar la pantalla 60 veces por
  segundo: en reposo el pulso va a 6 por segundo y sin interpolar, y solo acelera un momento
  tras cada tecla. Para medirlo: el arnés con `QSG_RENDER_LOOP=basic` o
  `QT_QUICK_BACKEND=software`, contando `onFrameSwapped` y el tiempo de CPU por hilo
  (`/proc/<pid>/task/*/stat`); en reposo debe quedar por debajo de ~15 cuadros por segundo y
  con el hilo principal casi parado.
- **Context2D cambia entre Qt 5 y Qt 6:** el peso de `ctx.font` va de 0 a 99 en Qt 5 y de 1 a
  1000 en Qt 6; un número fuera de rango deja la letra por defecto (el reloj salía diminuto).
  Se usa la palabra `bold`.
- **El cursor de la contraseña se fuerza al final, salvo con texto seleccionado.** Lo que se ve
  es el cursor tras la última nota, así que el de verdad no puede quedar en medio (Inicio,
  flechas). Pero Qt borra con Ctrl+Retroceso seleccionando primero: si se devuelve el cursor
  en ese instante la selección se deshace y no se borra nada (se enviaría la contraseña vieja
  más la nueva). Por eso `alFinal()` mira `selectedText` y se llama también desde
  `onSelectedTextChanged`.
- **La foto se carga con `asynchronous: true`** (una de 12 MP tarda décimas de segundo en
  decodificarse y en el hilo de la interfaz es pantalla en negro al arrancar); mientras carga
  no se enseña la inicial. El fondo sí es síncrono: sin él no hay nada que enseñar.
- `userModel` y `sessionModel` no se pueden indexar desde QML: un `Repeater` invisible crea un
  elemento por fila y se lee con `itemAt(i)`.
- «♪» no está en JetBrains Mono Nerd Font (saldría de otra fuente, si la hay): se usa el glifo
  de nota de Nerd Font. Los glifos van como UTF-8 literal, igual que en waybar.
- En pantallas que no son 16:9 el fondo se recorta (`PreserveAspectCrop`): nada del fondo
  puede depender de las esquinas, y `cy` se calcula con el recorte.

Para verlo sin cerrar sesión: `sddm-greeter-qt6 --test-mode --theme <carpeta>` (usuarios
reales, pero sin sesiones, sin nombre de equipo ni botones de energía) o `qml6 sddm/probar.qml`,
un arnés que simula los objetos de SDDM (`sddm`, `userModel`, `sessionModel`, `keyboard`,
`config`) y deja ver todos los estados: la contraseña `teto` «acierta» y cualquier otra falla. En
un contenedor: `Xvfb` + `QT_QPA_PLATFORM=xcb`, teclas con `xdotool` y captura con `import
-window root`; las animaciones van lentas ahí, hay que esperar unos 6 s antes de capturar. No
hagas clic en los orbes de energía al probar con SDDM de verdad.

### Bloqueo, avisos y notificaciones

- `scripts/bloquear.sh` envuelve `swaylock -f`; con `apagar` lanza un `swayidle` propio que apaga
  la pantalla a los 3 s y lo quita al desbloquear. El bloqueo por inactividad lo hace Fedora
  (`90-swayidle.conf`) con el mismo `swaylock`, así que comparte `swaylock/config`.
- `swaynag/config`: `[error]` es la barra de errores de config de sway; `[warning]`, la de
  preguntas.
- Fedora Sway no fija el demonio de notificaciones; se tematizan dunst y mako, y
  `scripts/notificaciones.sh` usa el que esté en marcha. Los avisos de volumen y brillo del
  sistema llevan `-h int:value:N`: salen con barra de progreso.
- `rofi/teto.rasi` tiene dos zonas: el `estandarte` (caja con el degradado de la insignia y
  `textbox-nombre` con 重音テト en vertical) y `contenido`. Los `textbox-*` propios se estiran
  por defecto: el de ayuda lleva `expand: false`, o le quita media altura a la lista. Los menús
  pequeños (`energia.sh`, `waybar/cambiar.sh`) ocultan lo que no usan con `-theme-str`
  (`estandarte { enabled: false; }`…).
- `rofi/energia.sh` es el menú de energía. Los iconos Nerd Font van como UTF-8 literal: escritos
  con `$'\U…'` dependen del locale con que arranque sway y pueden salir como texto.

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

Sin el equipo delante (p. ej. en un contenedor) casi todo se puede ver igual con sway sin
pantalla: `WLR_BACKENDS=headless WLR_RENDERER=pixman WLR_LIBINPUT_NO_DEVICES=1 dbus-run-session
sway -c prueba.conf`, donde `prueba.conf` define `$mod`, un `output HEADLESS-1 resolution
1920x1080`, incluye `~/.config/sway/config.d/*.conf` y lanza waybar; después `grim` captura como
siempre. `thunar <archivo>` abre la carpeta con ese archivo seleccionado, `xfconf-query -c thunar`
cambia vista y estilo de ruta sin ratón, `pkill -USR1 swaylock` desbloquea, y rofi (si es la
versión X11) corre en `Xvfb`. No confirmes «Apagar» ni «Reiniciar» al probar el menú de energía.

Para la barra hace falta un waybar reciente (el de Ubuntu 24.04 no entiende la marca `L` del
reloj ni los cajones): se compila desde el código (`meson`/`ninja`, con `gtk-layer-shell` ≥ 0.9
como subproyecto). Los datos se simulan: `pulseaudio` con un `module-null-sink`, un servicio
MPRIS de mentira en el bus de sesión, y la batería montando una carpeta falsa sobre
`/sys/class/power_supply` con `bwrap --bind` (archivos `type`, `status`, `capacity`, `uevent`,
`energy_now`, `energy_full`). Brillo y Bluetooth no se pueden simular así; para la captura se
sustituyen por `custom/*` con el mismo formato y los selectores CSS renombrados.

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
  grim/slurp/grimshot, swaylock, swayidle, pavucontrol, nm-applet, blueman, brightnessctl,
  playerctl. El demonio de notificaciones (dunst o mako) depende de la imagen: compruébalo con
  `pgrep -a dunst mako` antes de dar algo por hecho.
