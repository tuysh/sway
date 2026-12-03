#!/usr/bin/env python3
"""Genera el tema de iconos «Teto»: carpetas carmesí→rosa sobre Adwaita.

Solo redibuja carpetas, hogar, escritorio, papelera, equipo, discos, Bluetooth (blueman) y el icono de programa
genérico; el resto (iconos simbólicos, aplicaciones, tipos de archivo) se hereda de Adwaita. Ejecutar tras cambiar algo:
    python3 iconos/generar.py
"""
from pathlib import Path

TEMA = Path(__file__).resolve().parent / "Teto" / "scalable"
DEST = TEMA / "places"
DISP = TEMA / "devices"
ESTADO = TEMA / "status"
APPS = TEMA / "apps"

# Paleta 重音テト × Gruvbox (la misma de waybar, rofi y GTK)
BG, CREMA, CREMA2 = "#1d2021", "#fbf1c7", "#ebdbb2"
ATENUADO = "#a89984"
CARMESI, ROSA, RUBOR, VINO = "#e84a6f", "#f4708e", "#f2a6c8", "#a92f50"
VINO_OSCURO = "#7a2139"

DEFS = f"""<defs>
  <linearGradient id="frente" x1="10" y1="46" x2="118" y2="114" gradientUnits="userSpaceOnUse">
    <stop offset="0" stop-color="{CARMESI}"/><stop offset="0.6" stop-color="{ROSA}"/><stop offset="1" stop-color="{RUBOR}"/>
  </linearGradient>
  <linearGradient id="fondo" x1="0" y1="22" x2="0" y2="100" gradientUnits="userSpaceOnUse">
    <stop offset="0" stop-color="{VINO}"/><stop offset="1" stop-color="{VINO_OSCURO}"/>
  </linearGradient>
  <linearGradient id="brillo" x1="0" y1="46" x2="0" y2="60" gradientUnits="userSpaceOnUse">
    <stop offset="0" stop-color="#fff" stop-opacity="0.35"/><stop offset="1" stop-color="#fff" stop-opacity="0"/>
  </linearGradient>
</defs>"""

ATRAS = ('<path fill="url(#fondo)" d="M14 30c0-4.4 3.6-8 8-8h24c3 0 5.5 1.5 7 4l3 5c1 2 3 3 5 3h45'
         'c4.4 0 8 3.6 8 8v58H14z"/>')
PAPEL = (f'<rect x="26" y="34" width="76" height="40" rx="4" fill="{CREMA2}"/>'
         f'<rect x="21" y="39" width="86" height="40" rx="4" fill="{CREMA}"/>')
FRENTE = ('<path fill="url(#frente)" d="M10 54c0-4.4 3.6-8 8-8h92c4.4 0 8 3.6 8 8v48c0 6.6-5.4 12-12 12'
          'H22c-6.6 0-12-5.4-12-12z"/>'
          '<path fill="url(#brillo)" d="M10 54c0-4.4 3.6-8 8-8h92c4.4 0 8 3.6 8 8v6H10z"/>')
# Carpeta abierta (al arrastrar encima): el frente se inclina y el papel asoma más
PAPEL_ABIERTA = (f'<rect x="26" y="28" width="76" height="40" rx="4" fill="{CREMA2}"/>'
                 f'<rect x="21" y="33" width="86" height="40" rx="4" fill="{CREMA}"/>')
FRENTE_ABIERTA = ('<path fill="url(#frente)" d="M16 58h96c4 0 7 3.5 6.4 7.5L113 104c-.8 5.8-5.4 10-11 10'
                  'H26c-5.6 0-10.2-4.2-11-10L9.6 65.5C9 61.5 12 58 16 58z"/>')

# Emblemas, centrados en (64, 81), en el tono del fondo como el texto de la insignia テト
E = f'fill="{BG}" fill-opacity="0.78"'
def S(ancho=5):
    return (f'fill="none" stroke="{BG}" stroke-opacity="0.78" stroke-width="{ancho}" '
            'stroke-linecap="round" stroke-linejoin="round"')
EMBLEMAS = {
    "folder": "",
    # ♪
    "folder-music": f'<g {E}><ellipse cx="57" cy="92" rx="8.5" ry="6.5" transform="rotate(-22 57 92)"/>'
                    f'<rect x="61.5" y="64" width="5" height="29" rx="2"/>'
                    f'<path d="M64 64c4 6 14 6 14 16 0 3-1 5-2.5 7 0-6-5-9-11.5-10z"/></g>',
    # líneas de texto
    "folder-documents": f'<g {S()}><path d="M48 70h32M48 80h32M48 90h20"/></g>',
    # flecha hacia abajo sobre una bandeja
    "folder-download": f'<g {S()}><path d="M64 64v24M53 78l11 11 11-11M48 96h32"/></g>',
    # montaña y sol
    "folder-pictures": f'<g {E}><circle cx="74" cy="70" r="5"/><path d="M44 96l13-17 8 10 6-6 13 13z"/></g>',
    # ▶
    "folder-videos": f'<g {E}><path d="M57 66.5v29a2 2 0 0 0 3 1.7l23-14.5a2 2 0 0 0 0-3.4L60 64.8a2 2 0 0 0-3 1.7z"/></g>',
    # regla y escuadra
    "folder-templates": f'<g {S()}><rect x="47" y="66" width="34" height="30" rx="3" stroke-dasharray="6 5"/></g>',
    # compartir
    "folder-publicshare": f'<g {E}><circle cx="52" cy="81" r="6"/><circle cx="76" cy="69" r="6"/><circle cx="76" cy="93" r="6"/></g>'
                          f'<g {S(4)}><path d="M52 81l24-12M52 81l24 12"/></g>',
    # globo
    "folder-remote": f'<g {S(4)}><circle cx="64" cy="81" r="15"/><path d="M49 81h30M64 66c-8 9-8 21 0 30M64 66c8 9 8 21 0 30"/></g>',
}
ALIAS = {
    "folder-open": "folder", "folder-visiting": "folder", "inode-directory": "folder",
}
# Thunar usa «go-home» (no «user-home») para la carpeta personal del panel lateral
ALIAS_HOGAR = ["user-home", "go-home"]

# Hogar: casa con puerta, sobre la carpeta
CASA = f'<path {E} fill-rule="evenodd" d="M64 63l20 16h-5v17H49V79h-5zM60 96V85h8v11z"/>'
# Escritorio: monitor
MONITOR = f'<g {S(4.5)}><rect x="46" y="66" width="36" height="24" rx="3"/><path d="M58 98h12M64 90v8"/></g>'


def svg(*partes):
    return ('<svg xmlns="http://www.w3.org/2000/svg" width="128" height="128" viewBox="0 0 128 128">'
            + DEFS + "".join(partes) + "</svg>\n")


def carpeta(emblema, abierta=False):
    if abierta:
        return svg(ATRAS, PAPEL_ABIERTA, FRENTE_ABIERTA, emblema)
    return svg(ATRAS, PAPEL, FRENTE, emblema)


def papelera(llena):
    papeles = ""
    if llena:
        papeles = (f'<rect x="40" y="24" width="30" height="38" rx="3" fill="{CREMA2}" transform="rotate(-14 55 43)"/>'
                   f'<rect x="58" y="22" width="30" height="38" rx="3" fill="{CREMA}" transform="rotate(10 73 41)"/>')
    return svg(
        papeles,
        # cuerpo
        '<path fill="url(#frente)" d="M30 46h68l-6.5 60c-.6 5.2-5 9-10.2 9H46.7c-5.2 0-9.6-3.8-10.2-9z"/>',
        '<path fill="url(#brillo)" d="M30 46h68l-.7 8H30.9z"/>',
        f'<g fill="none" stroke="{BG}" stroke-opacity="0.45" stroke-width="5" stroke-linecap="round">'
        '<path d="M51 60l2 42M64 60v42M77 60l-2 42"/></g>',
        # tapa
        '<rect fill="url(#fondo)" x="22" y="34" width="84" height="13" rx="6.5"/>',
        f'<path fill="none" stroke="{VINO}" stroke-width="5" stroke-linecap="round" d="M52 34v-5a4 4 0 0 1 4-4h16a4 4 0 0 1 4 4v5"/>',
    )


def equipo():
    """Monitor con el prompt ♪ ❯ de zsh y el aura carmesí de los shaders de Ghostty."""
    return svg(
        '<defs><radialGradient id="aura" cx="98" cy="84" r="60" gradientUnits="userSpaceOnUse">'
        f'<stop offset="0" stop-color="{CARMESI}" stop-opacity="0.55"/><stop offset="1" stop-color="{CARMESI}" stop-opacity="0"/>'
        '</radialGradient></defs>',
        f'<path fill="{VINO}" d="M54 96h20l3 14H51z"/><rect x="40" y="108" width="48" height="7" rx="3.5" fill="url(#fondo)"/>',
        '<rect x="10" y="20" width="108" height="80" rx="10" fill="url(#frente)"/>',
        f'<rect x="17" y="27" width="94" height="66" rx="5" fill="{BG}"/>',
        '<rect x="17" y="27" width="94" height="66" rx="5" fill="url(#aura)"/>',
        f'<g fill="none" stroke-linecap="round" stroke-linejoin="round" stroke-width="5">'
        f'<path stroke="{CARMESI}" d="M30 48l9 8-9 8"/><path stroke="{CREMA}" d="M47 64h18"/></g>',
    )


def disco():
    return svg(
        '<rect x="12" y="38" width="104" height="56" rx="12" fill="url(#fondo)"/>',
        '<rect x="12" y="34" width="104" height="52" rx="12" fill="url(#frente)"/>',
        '<path fill="url(#brillo)" d="M12 46c0-6.6 5.4-12 12-12h80c6.6 0 12 5.4 12 12v2H12z"/>',
        f'<g stroke="{BG}" stroke-opacity="0.45" stroke-width="4" stroke-linecap="round">'
        '<path d="M28 60h40M28 70h28"/></g>',
        f'<circle cx="98" cy="64" r="6" fill="{CREMA}"/>',
    )


def usb():
    return svg(
        f'<rect x="46" y="12" width="36" height="30" rx="4" fill="{CREMA2}"/>',
        f'<g fill="{BG}" fill-opacity="0.5"><rect x="54" y="20" width="7" height="8" rx="1"/><rect x="67" y="20" width="7" height="8" rx="1"/></g>',
        '<rect x="36" y="38" width="56" height="80" rx="12" fill="url(#frente)"/>',
        '<path fill="url(#brillo)" d="M36 50c0-6.6 5.4-12 12-12h32c6.6 0 12 5.4 12 12v2H36z"/>',
        f'<g {S(4.5)}><path d="M64 98V66M56 74l8-8 8 8M64 88l-9-6M64 82l9-6"/></g>',
    )


# Runa de Bluetooth: un solo trazo grueso, para que se lea a 16 px en la bandeja de la barra
RUNA = "M40 42l48 44-24 24V18l24 24-48 44"


def bluetooth(estado):
    """Iconos de la bandeja de blueman: encendido (rubor), conectado (degradado + ondas), apagado."""
    trazo = 'fill="none" stroke-width="12" stroke-linecap="round" stroke-linejoin="round"'
    if estado == "conectado":
        return svg(
            '<defs><linearGradient id="runa" x1="40" y1="18" x2="88" y2="110" gradientUnits="userSpaceOnUse">'
            f'<stop offset="0" stop-color="{CARMESI}"/><stop offset="1" stop-color="{ROSA}"/></linearGradient></defs>',
            f'<path {trazo} stroke="url(#runa)" d="{RUNA}"/>',
            f'<circle cx="16" cy="64" r="8" fill="{RUBOR}"/><circle cx="112" cy="64" r="8" fill="{RUBOR}"/>',
        )
    if estado == "apagado":
        return svg(f'<path {trazo} stroke="{ATENUADO}" stroke-opacity="0.7" d="{RUNA}"/>',
                   f'<path fill="none" stroke="{ATENUADO}" stroke-width="10" stroke-linecap="round" d="M20 108L108 20"/>')
    return svg(f'<path {trazo} stroke="{RUBOR}" d="{RUNA}"/>')


def bluetooth_app():
    """Icono de aplicación (lanzador, gestor de dispositivos): ficha en degradado con la runa oscura."""
    return svg(
        '<rect x="14" y="18" width="100" height="100" rx="26" fill="url(#fondo)"/>',
        '<rect x="14" y="10" width="100" height="100" rx="26" fill="url(#frente)"/>',
        f'<g transform="translate(64 60) scale(0.72) translate(-64 -64)"><path fill="none" stroke="{BG}" '
        f'stroke-opacity="0.82" stroke-width="12" stroke-linecap="round" stroke-linejoin="round" d="{RUNA}"/></g>',
    )


def ejecutable():
    """Programa sin icono propio (el de reserva de rofi, y los ejecutables en Thunar): la ficha de bluetooth_app
    con el prompt ❯_ de equipo(). Adwaita ya no tiene este icono a color, solo el simbólico."""
    return svg(
        '<rect x="14" y="18" width="100" height="100" rx="26" fill="url(#fondo)"/>',
        '<rect x="14" y="10" width="100" height="100" rx="26" fill="url(#frente)"/>',
        f'<g {S(11)}><path d="M40 42l18 18-18 18"/><path d="M66 80h22"/></g>',
    )


def limpiar(carpeta):
    carpeta.mkdir(parents=True, exist_ok=True)
    for viejo in carpeta.glob("*.svg"):
        viejo.unlink()


def main():
    DEST.mkdir(parents=True, exist_ok=True)
    for viejo in DEST.glob("*.svg"):
        viejo.unlink()
    for nombre, emblema in EMBLEMAS.items():
        (DEST / f"{nombre}.svg").write_text(carpeta(emblema))
    (DEST / "folder-drag-accept.svg").write_text(carpeta("", abierta=True))
    for alias, origen in ALIAS.items():
        (DEST / f"{alias}.svg").write_text((DEST / f"{origen}.svg").read_text())
    for nombre in ALIAS_HOGAR:
        (DEST / f"{nombre}.svg").write_text(carpeta(CASA))
    DISP.mkdir(parents=True, exist_ok=True)
    for viejo in DISP.glob("*.svg"):
        viejo.unlink()
    (DISP / "computer.svg").write_text(equipo())
    (DISP / "drive-harddisk.svg").write_text(disco())
    (DISP / "drive-harddisk-system.svg").write_text(disco())
    (DISP / "drive-removable-media.svg").write_text(usb())
    (DISP / "drive-removable-media-usb.svg").write_text(usb())
    (DEST / "user-desktop.svg").write_text(carpeta(MONITOR))
    # «Examinar la red» del panel lateral de Thunar y los servidores remotos
    for nombre in ("network-workgroup", "network-server"):
        (DEST / f"{nombre}.svg").write_text(carpeta(EMBLEMAS["folder-remote"]))
    (DEST / "user-trash.svg").write_text(papelera(False))
    (DEST / "user-trash-full.svg").write_text(papelera(True))
    # Bluetooth: blueman pide blueman-tray / -active / -disabled para la bandeja
    limpiar(ESTADO)
    for nombres, estado in ((("blueman-tray", "bluetooth", "bluetooth-paired"), "encendido"),
                            (("blueman-active", "bluetooth-active"), "conectado"),
                            (("blueman-disabled", "bluetooth-disabled"), "apagado")):
        for nombre in nombres:
            (ESTADO / f"{nombre}.svg").write_text(bluetooth(estado))
    limpiar(APPS)
    for nombre in ("blueman", "blueman-device", "preferences-system-bluetooth"):
        (APPS / f"{nombre}.svg").write_text(bluetooth_app())
    # rofi lo usa de reserva (`fallback-icon` en rofi/config.rasi) para las entradas sin icono
    (APPS / "application-x-executable.svg").write_text(ejecutable())
    print(f"{len(list(TEMA.glob('*/*.svg')))} iconos en {TEMA}")


if __name__ == "__main__":
    main()
