# Configuración de Sway (Fedora Sway Atomic)

Escritorio «重音テト × Gruvbox»: fragmentos para `~/.config/sway/config.d/` y, a juego, la barra,
el lanzador, el gestor de archivos, las notificaciones, la pantalla de bloqueo y el fondo.
La config del sistema (`/etc/sway/config`) ya incluye esa carpeta, así que no hace falta copiar
el config completo.

![Escritorio: Thunar, notificaciones y fondo](capturas/escritorio.png)

## Instalar

    ./install.sh

Tres pasos piden contraseña, así que se ejecutan aparte, en una terminal:

    scripts/swayfx.sh    # reemplaza sway por SwayFX (esquinas redondeadas, sombras); reinicia después
    scripts/zsh.sh       # instala zsh y lo deja como shell por defecto
    scripts/login.sh     # tema Teto en la pantalla de inicio de sesión (SDDM); se ve al cerrar sesión
    scripts/login.sh ~/Imágenes/yo.jpg    # lo mismo, y además pone esa imagen como tu foto de perfil

`scripts/zsh.sh` se ejecuta dos veces: la primera instala el paquete (hay que reiniciar) y la
segunda cambia el shell por defecto (hay que cerrar sesión).

`install.sh` solo crea enlaces: si en el destino ya había un archivo tuyo, lo guarda al lado
como `.bak.<fecha>`. Las aplicaciones GTK abiertas (Thunar, etc.) toman el tema al reiniciarlas.

## Contenido

- `config.d/10-teclado.conf` — teclado español latinoamericano (`latam`).
- `config.d/20-touchpad.conf` — tap para clic, scroll natural, gestos de 3 dedos.
- `config.d/30-atajos.conf` — atajos extra.
- `config.d/40-apariencia.conf` — fondo, márgenes entre ventanas, bordes y colores.
- `config.d/45-flotantes.conf` — ventanas flotantes: atajos, reglas y terminal desplegable.
- `config.d/50-swayfx.conf` — esquinas redondeadas, sombras y desenfoque (solo con SwayFX).
- `scripts/swayfx.sh` — reemplaza sway por SwayFX con `rpm-ostree` (requiere reiniciar).
- `waybar/` — barra con varios diseños intercambiables (ver «Diseños de la barra»).
- `rofi/` — tema del lanzador (con el estandarte 重音テト a la izquierda) y menú de energía
  (`energia.sh`).
- `gtk/` — tema Teto sobre Adwaita oscuro para Thunar y el resto de aplicaciones GTK3/GTK4.
- `iconos/Teto/` — tema de iconos: carpetas, papelera, equipo, discos, Bluetooth (bandeja y
  aplicación de blueman) y el programa genérico (reserva de rofi) en la paleta; el resto se hereda de Adwaita. Se regenera con
  `python3 iconos/generar.py`.
- `sddm/teto/` y `scripts/login.sh` — pantalla de inicio de sesión, «la partitura en blanco»: un
  pentagrama cruza la pantalla y se abre en el centro, donde va tu foto de perfil como la primera
  nota. Arriba, la hora en grande; alrededor de la foto, un anillo que da una vuelta por minuto
  y un ecualizador que late y salta con cada tecla; debajo, el saludo, tu nombre y la contraseña,
  que se escribe como notas sobre un pentagrama (entrar es darle a ▶). Con varias cuentas, las
  vecinas asoman a los lados (clic o flechas ← →), y «otra cuenta» deja escribir un nombre que no
  salga en la lista. En las esquinas: equipo, energía, sesión y teclado.
  - **Foto de perfil:** `scripts/login.sh ruta/a/tu-foto.jpg` (PNG o JPEG; la recorta en círculo y
    endereza las de teléfono). Sin argumento usa `~/.face.icon` o `~/.face` si existen, y si no hay
    foto sale tu inicial.
  - Tras cambiar algo del tema hay que volver a ejecutar `scripts/login.sh` (se copia, no se
    enlaza). Se deshace con `sudo rm /etc/sddm.conf.d/10-teto.conf`.
- `fondos/` — tres fondos, tres tiempos de la misma canción: la partitura en blanco (inicio de
  sesión), la canción sonando (escritorio) y un vinilo en pausa (bloqueo). Se rehacen con
  `python3 fondos/generar.py`.
- `swaylock/`, `swaynag/` — pantalla de bloqueo y barras de aviso de sway.
- `dunst/`, `mako/` — notificaciones (Fedora Sway usa dunst; mako por si lo prefieres).
- `thunar/` — «Abrir terminal aquí» de Thunar con Ghostty.
- `scripts/bloquear.sh`, `scripts/notificaciones.sh` — lo que ejecutan los atajos de bloqueo
  y de notificaciones.
- `scripts/emergentes.py` — hace flotantes las ventanas emergentes que las aplicaciones abren
  como ventanas normales (el «Iniciar sesión con Google» de Firefox, Chromium o Electron) y que
  sway metería en el mosaico, y los diálogos que no dicen de qué ventana salen (el «Renombrar»
  de Thunar): las que nacen muy pequeñas, o pequeñas junto a otra ventana más grande de la misma
  aplicación.
- `scripts/modo-oscuro.sh` — modo oscuro, tema de iconos, cursor y fuente monoespaciada (gsettings).
- `zsh/` y `scripts/zsh.sh` — zsh como shell por defecto, oh-my-zsh y prompt con tema Teto.
- `scripts/fuentes.sh` — instala JetBrainsMono Nerd Font en `~/.local/share/fonts`.
- `scripts/cursor.sh` y `cursor/index.theme` — cursor Bibata Modern Ice en
  `~/.local/share/icons` (sway, GTK y, con el tema `default`, las aplicaciones X11).

![Lanzador](capturas/lanzador.png)

Los tres fondos cuentan la misma canción en tres tiempos: en el inicio de sesión, la partitura
en blanco; en el escritorio, la canción sonando; en el bloqueo, un vinilo en pausa.

![Inicio de sesión](capturas/login.png)

![Bloqueo](capturas/bloqueo.png)

## Un mismo estilo en todo

| Motivo | Dónde aparece |
|---|---|
| Degradado carmesí→rosa con texto oscuro | Insignia テト y su versión grande en el lanzador, espacio activo, carpeta actual en la ruta de Thunar, botones principales, carpetas, y en el login la hora, el retrato sin foto y el botón ▶ |
| Línea carmesí→rubor que se desvanece | Barra de título de Ghostty, barra de Thunar, cabeceras GTK |
| Selección con barrita carmesí a la izquierda | rofi, panel lateral de Thunar, menús contextuales |
| Islas oscuras con borde vino y esquinas de 12–16 px | Módulos de waybar, rofi, notificaciones, menús, campos de texto, esquinas y campos del login |
| Aura carmesí abajo a la derecha | Shaders de Ghostty, fondo de escritorio y de bloqueo |

En Thunar, con `Ver ▸ Selector de ubicación ▸ Estilo de botones` cada carpeta de la ruta es una
píldora y la actual lleva el degradado de la insignia. La terminal integrada de las versiones
nuevas (4.21+) toma los colores del tema con el esquema «Sistema».

## Atajos (`Super` = tecla Windows)

| Atajo | Acción |
|---|---|
| Super+Enter | Terminal (Ghostty) |
| Super+D | Lanzador de aplicaciones (rofi) |
| Super+Shift+D | Cambiar de ventana (rofi) |
| Super+Shift+W | Menú de diseños de la barra |
| Super+N | Archivos (Thunar) |
| Super+Shift+B | Firefox |
| Super+F1 | Esta lista de atajos (con buscador) |
| Super+Shift+A | Control de volumen (pavucontrol) |
| Super+Q / Super+Shift+Q | Cerrar ventana |
| Super+L / Super+Escape / tecla de candado (Fn) | Bloquear pantalla |
| Super+Shift+Escape | Salvapantallas: bloquear y apagar la pantalla (vuelve al mover el ratón) |
| Super+Shift+E | Menú de energía: bloquear, suspender, cerrar sesión, reiniciar, apagar |
| Super+Shift+N | Volver a mostrar la última notificación |
| Super+Ctrl+N | No molestar (pausar / reanudar notificaciones) |
| Super+Shift+C | Recargar configuración |
| Super+←↑↓→ / H J K | Mover el foco (a la derecha solo con →: Super+L bloquea) |
| Super+U | Ir a la ventana que pide atención |
| Super+Shift+←↑↓→ | Mover la ventana |
| Super+1…0 | Ir al espacio 1…10 |
| Super+Shift+1…0 | Mandar ventana al espacio 1…10 |
| Super+Tab | Volver al espacio anterior |
| Super+Ctrl+←/→ | Espacio anterior/siguiente |
| Super+Ctrl+Shift+←/→ | Llevar la ventana al espacio anterior/siguiente e ir con ella |
| Super+F | Pantalla completa |
| Super+Shift+Espacio | Alternar flotante |
| Super+G | Flotante centrada (60 % × 70 %) |
| Super+C | Centrar ventana flotante |
| Super+P | Fijar flotante en todos los espacios |
| Super+Ñ | Terminal desplegable |
| Super+Espacio | Foco entre flotantes y mosaico |
| Super+arrastrar (clic izq. / der.) | Mover / redimensionar flotante |
| Super+B / Super+V | Dividir horizontal / vertical |
| Super+W / S / E | Pestañas / apilado / dividido |
| Super+R | Modo redimensionar (flechas, Esc para salir) |
| Super+Alt+←↑↓→ | Redimensionar directamente (40 px) |
| Super+- / Super+Shift+- | Mostrar / enviar al scratchpad |
| Impr Pant (+Alt / +Ctrl) | Captura de pantalla / ventana / área a archivo |
| Super+Shift+S | Captura de área al portapapeles |
| Super+Ctrl+S | Captura de la ventana al portapapeles |
| Super+Impr Pant | Captura de pantalla al portapapeles |

## Diseños de la barra

La parte izquierda (insignia テト y espacios de trabajo) es común; el centro y la derecha
cambian según el diseño. Para elegir: `Super+Shift+W`, clic derecho en la insignia テト, o
`waybar/cambiar.sh <nombre>`. La insignia abre el lanzador con clic izquierdo y el menú de
energía con clic central.

En `cinta`: la canción (cualquier reproductor MPRIS) se pausa con clic, pasa a la siguiente con
clic derecho y a la anterior con clic central; el orbe amarillo de «no molestar» solo aparece
mientras las notificaciones están en pausa (clic para reanudarlas); el orbe de energía abre el
menú y con clic derecho bloquea; la rueda sobre brillo o volumen los ajusta.

![Diseños de la barra](waybar/vista-previa.png)

| Diseño | Idea |
|---|---|
| `kanji` | Sin iconos: etiquetas en kanji (音 sonido, 波 wifi, 電 batería) y fecha japonesa |
| `capsulas` | Cada dato en su cápsula, con el icono en un disco degradado |
| `cinta` | Toda la barra en segmentos solapados: insignia → espacios → ventana activa a la izquierda; brillo, Bluetooth, volumen, red y batería del vino al rosa a la derecha; canción que suena, «no molestar» y botón de energía |
| `orbes` | Círculos de un icono que se despliegan al pasar el cursor (deslizadores de volumen y brillo) |
| `neon` | Píldoras de cristal oscuro con contorno y texto luminosos |
| `islas` | El diseño original: islas sobrias con iconos clásicos |

## Prompt de zsh

Tema propio de oh-my-zsh (`zsh/teto.zsh-theme`): el marco `╭─ … ╰─ ♪` de fastfetch, la insignia
`テト` de la barra y notación musical para git y los errores.

![Prompt de zsh](zsh/vista-previa.png)

| Símbolo | Significado |
|---|---|
| `♫ rama` | Rama de git; `♮` si está limpia |
| `+` `!` `?` `✘` `»` `=` `≡` | Preparado, modificado, sin seguimiento, borrado, renombrado, en conflicto, stash |
| `♯` / `♭` tras la rama | Commits por subir / por bajar |
| `♪` / `♭` al inicio | La orden anterior salió bien / falló |
| `♭ N` a la derecha | Código de error; si la orden no existe, además `君は実に馬鹿だな` |
| `♩ 2.3s` | Duración de la orden (si tardó 2 s o más) |
| `⬢ nombre` | Estás dentro de un contenedor (distrobox/toolbox) |

Ajustes opcionales en `~/.zshrc.local`: `TETO_PROMPT_COMPACTO=1` (una sola línea) y
`TETO_PROMPT_FRASE=0` (sin la frase).

### Gestos del touchpad (3 dedos)

| Gesto | Acción |
|---|---|
| Deslizar ← / → | Espacio siguiente / anterior |
| Deslizar ↑ | Cambiar de ventana |
