# Configuración de Sway (Fedora Sway Atomic)

Fragmentos para `~/.config/sway/config.d/`. La config del sistema (`/etc/sway/config`)
ya incluye esa carpeta, así que no hace falta copiar el config completo.

## Instalar

    ./install.sh

Dos pasos piden contraseña y reinicio, así que se ejecutan aparte, en una terminal:

    scripts/swayfx.sh    # reemplaza sway por SwayFX (esquinas redondeadas, sombras)
    scripts/zsh.sh       # instala zsh y lo deja como shell por defecto

`scripts/zsh.sh` se ejecuta dos veces: la primera instala el paquete (hay que reiniciar) y la
segunda cambia el shell por defecto (hay que cerrar sesión).

## Contenido

- `config.d/10-teclado.conf` — teclado español latinoamericano (`latam`).
- `config.d/20-touchpad.conf` — tap para clic, scroll natural, gestos de 3 dedos.
- `config.d/30-atajos.conf` — atajos extra.
- `config.d/40-apariencia.conf` — márgenes entre ventanas, bordes y colores.
- `config.d/45-flotantes.conf` — ventanas flotantes: atajos, reglas y terminal desplegable.
- `config.d/50-swayfx.conf` — esquinas redondeadas, sombras y desenfoque (solo con SwayFX).
- `scripts/swayfx.sh` — reemplaza sway por SwayFX con `rpm-ostree` (requiere reiniciar).
- `gtk/` — colores Teto sobre Adwaita oscuro para Thunar y otras aplicaciones GTK.
- `rofi/` — tema del lanzador a juego.
- `scripts/modo-oscuro.sh` — modo oscuro para aplicaciones GTK y navegadores.
- `zsh/` y `scripts/zsh.sh` — zsh como shell por defecto, oh-my-zsh y prompt con tema Teto.
- `waybar/` — barra con varios diseños intercambiables (ver «Diseños de la barra»).
- `scripts/fuentes.sh` — instala JetBrainsMono Nerd Font en `~/.local/share/fonts`.

## Atajos (`Super` = tecla Windows)

| Atajo | Acción |
|---|---|
| Super+Enter | Terminal (Ghostty) |
| Super+D | Lanzador de aplicaciones (rofi) |
| Super+Shift+D | Cambiar de ventana (rofi) |
| Super+Shift+W | Menú de diseños de la barra |
| Super+N | Archivos (Thunar) |
| Super+Shift+B | Firefox |
| Super+Shift+Q | Cerrar ventana |
| Super+Escape | Bloquear pantalla |
| Super+Shift+E | Salir de sway |
| Super+Shift+C | Recargar configuración |
| Super+←↑↓→ / H J K L | Mover el foco |
| Super+Shift+←↑↓→ | Mover la ventana |
| Super+1…0 | Ir al espacio 1…10 |
| Super+Shift+1…0 | Mandar ventana al espacio 1…10 |
| Super+Tab | Volver al espacio anterior |
| Super+Ctrl+←/→ | Espacio anterior/siguiente |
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
| Super+- / Super+Shift+- | Mostrar / enviar al scratchpad |
| Impr Pant (+Alt / +Ctrl) | Captura de pantalla / ventana / área a archivo |
| Super+Shift+S | Captura de área al portapapeles |
| Super+Impr Pant | Captura de pantalla al portapapeles |

## Diseños de la barra

La parte izquierda (insignia テト y espacios de trabajo) es común; el centro y la derecha
cambian según el diseño. Para elegir: `Super+Shift+W`, clic derecho en la insignia テト, o
`waybar/cambiar.sh <nombre>`.

![Diseños de la barra](waybar/vista-previa.png)

| Diseño | Idea |
|---|---|
| `kanji` | Sin iconos: etiquetas en kanji (音 sonido, 波 wifi, 電 batería) y fecha japonesa |
| `capsulas` | Cada dato en su cápsula, con el icono en un disco degradado |
| `cinta` | Segmentos solapados que van del vino al rosa |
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
