#!/usr/bin/env python3
"""Genera los fondos 重音テト × Gruvbox: inicio de sesión, escritorio y bloqueo.

Solo hace falta para cambiar el diseño: los PNG ya están en el repo.
Necesita Pillow y las fuentes Noto Sans/Serif CJK JP (se buscan con fc-match):
    python3 fondos/generar.py [ancho alto]
Para la clave de sol del fondo de inicio hace falta además alguna fuente que la tenga
(FreeSerif, Noto Music…); sin ella se dibuja una nota.
El aura del escritorio repite la de los shaders de Ghostty (GhosttyTheme/shaders/teto.glsl):
carmesí en la esquina inferior derecha y rubor en la superior izquierda.
"""
import math
import random
import subprocess
import sys
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageFont

AQUI = Path(__file__).resolve().parent
W, H = (int(sys.argv[1]), int(sys.argv[2])) if len(sys.argv) == 3 else (1920, 1080)
K = H / 1080  # todo se dibuja para 1080 px de alto y se escala

FONDO, FONDO_VISTA = (29, 32, 33), (40, 40, 40)
CARMESI, ROSA, RUBOR, VINO = (232, 74, 111), (244, 112, 142), (242, 166, 200), (169, 47, 80)
CREMA, ATENUADO = (251, 241, 199), (168, 153, 132)
# Centro del retrato en la pantalla de inicio (fracción del ancho y del alto): ver login()
LOGIN_CENTRO = (0.5, 0.47)
# Radio de la etiqueta del vinilo del bloqueo, a 1080 px de alto. Dentro va el anillo de
# swaylock (swaylock/config: indicator-radius 88 + la mitad de indicator-thickness 8 = 92 px),
# que no se escala con el fondo: en 1280×720 lógicos (1080p a escala 1,5, o 1440p a 2) el
# fondo se reduce a 2/3 y la etiqueta queda en 113 px, todavía holgada
ETIQUETA = 170


def fuente(patron, tam):
    """Carga una fuente por patrón de fontconfig, p. ej. «Noto Sans CJK JP:bold».

    Así sirve en cualquier distribución: cada una guarda Noto CJK en una carpeta distinta
    (en Fedora, los paquetes google-noto-sans-cjk-fonts y google-noto-serif-cjk-fonts).
    """
    sal = subprocess.run(["fc-match", "-f", "%{family}\\n%{file}\\n%{index}", patron],
                         capture_output=True, text=True, check=True).stdout.split("\n")
    familia, archivo, indice = sal[0], sal[1], int(sal[2] or 0)
    if "CJK" not in familia:
        raise SystemExit(f"falta la fuente «{patron}» (fontconfig ofrece «{familia}» en su lugar)")
    return ImageFont.truetype(archivo, int(tam * K), index=indice)


def aura(cx, cy, radio, color, fuerza):
    """Capa RGBA con un resplandor radial (exponencial, como en el shader)."""
    escala = 8  # se calcula pequeño y se amplía: sin bandas y rápido
    w, h = W // escala, H // escala
    capa = Image.new("L", (w, h))
    px = capa.load()
    for y in range(h):
        for x in range(w):
            d = math.hypot(x * escala - cx, y * escala - cy) / radio
            px[x, y] = int(255 * fuerza * math.exp(-d * 2.1))
    capa = capa.resize((W, H), Image.BICUBIC)
    color_capa = Image.new("RGBA", (W, H), color + (0,))
    color_capa.putalpha(capa)
    return color_capa


def base():
    img = Image.new("RGB", (W, H), FONDO)
    # viñeta inversa: el centro un poco más claro (fondo de Ghostty), los bordes más oscuros
    img = Image.alpha_composite(img.convert("RGBA"), aura(W * 0.5, H * 0.45, H * 1.3, FONDO_VISTA, 0.9))
    img = Image.alpha_composite(img, aura(W, H, H * 1.05, CARMESI, 0.42))
    img = Image.alpha_composite(img, aura(0, 0, H * 0.8, RUBOR, 0.13))
    return img


def pentagrama(img):
    """Cinco líneas onduladas que cruzan la pantalla, de carmesí a rubor, con notas ♪."""
    capa = Image.new("RGBA", (W, H))
    d = ImageDraw.Draw(capa)
    sep = 15 * K
    puntos_linea = []
    for i in range(5):
        pts = []
        for x in range(-20, W + 21, 6):
            t = x / W
            y = H * (0.80 - 0.42 * t) + math.sin(t * math.tau * 1.15 + 0.6) * 46 * K + (i - 2) * sep
            pts.append((x, y))
        puntos_linea.append(pts)
        for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
            t = x0 / W
            col = tuple(int(CARMESI[c] + (RUBOR[c] - CARMESI[c]) * t) for c in range(3))
            alfa = int(105 * (0.35 + 0.65 * math.sin(math.pi * min(max(t, 0), 1))))
            d.line([(x0, y0), (x1, y1)], fill=col + (alfa,), width=max(1, int(2 * K)))

    # notas sobre el pentagrama
    nota = fuente("Noto Sans CJK JP:bold", 64)
    rng = random.Random(401)  # 1 de abril, cumpleaños de Teto
    for t, tam, col in ((0.16, 58, CARMESI), (0.27, 46, ROSA), (0.43, 66, CARMESI),
                        (0.58, 50, RUBOR), (0.71, 60, ROSA), (0.86, 44, RUBOR)):
        idx = int(t * (len(puntos_linea[0]) - 1))
        x, y = puntos_linea[rng.randint(0, 4)][idx]
        f = nota.font_variant(size=int(tam * K))
        glifo = rng.choice("♪♫")
        d.text((x, y - tam * K * 0.95), glifo, font=f, fill=col + (200,), anchor="ms")
    brillo = capa.filter(ImageFilter.GaussianBlur(6 * K))
    img = Image.alpha_composite(img, brillo)
    img = Image.alpha_composite(img, capa)
    return img


def letras(img):
    capa = Image.new("RGBA", (W, H))
    d = ImageDraw.Draw(capa)
    # 重音テト en vertical, grande y tenue, junto al borde derecho
    grande = fuente("Noto Serif CJK JP:bold", 150)
    x = W - 150 * K
    y = H * 0.13
    for ch in "重音テト":
        d.text((x, y), ch, font=grande, fill=VINO + (70,), anchor="mt")
        y += 168 * K
    # firma abajo a la izquierda
    peq = fuente("Noto Sans CJK JP:bold", 22)
    d.text((64 * K, H - 92 * K), "KASANE TETO  ×  GRUVBOX", font=peq, fill=ATENUADO + (150,), anchor="ls")
    d.text((64 * K, H - 58 * K), "♪ 0401 · テト", font=peq.font_variant(size=int(20 * K)),
           fill=CARMESI + (190,), anchor="ls")
    return Image.alpha_composite(img, capa)


def grano(img, cantidad=3):
    """Ruido muy suave para que los degradados no formen bandas.

    Con semilla fija: regenerar sin cambiar el diseño da exactamente los mismos archivos.
    """
    ruido = Image.frombytes("L", (W, H), random.Random(401).randbytes(W * H))
    ruido = ruido.point(lambda v: 128 + (v - 128) * cantidad // 128)
    ruido = Image.merge("RGB", (ruido, ruido, ruido))
    rgb = img.convert("RGB")
    return ImageChops.add(ImageChops.subtract(rgb, Image.new("RGB", (W, H), (2, 2, 2))),
                          ImageChops.subtract(ruido, Image.new("RGB", (W, H), (126, 126, 126))))


def fuente_con(caracter, tam):
    """Una fuente instalada que tenga ese carácter (la clave de sol no está en Noto CJK), o None."""
    sal = subprocess.run(["fc-list", f":charset={ord(caracter):x}", "file"],
                         capture_output=True, text=True).stdout.split("\n")
    archivos = sorted(l.rstrip(": ") for l in sal if l.strip())
    # mejor una fuente de texto o de música que una de mapa de bits como Unifont
    archivos.sort(key=lambda a: ("unifont" in a.lower(), "serif" not in a.lower() and "music" not in a.lower()))
    return ImageFont.truetype(archivos[0], int(tam * K)) if archivos else None


def firma(img, alinear="izquierda"):
    """«KASANE TETO × GRUVBOX» y «♪ 0401 · テト» en una esquina inferior."""
    capa = Image.new("RGBA", (W, H))
    d = ImageDraw.Draw(capa)
    peq = fuente("Noto Sans CJK JP:bold", 22)
    x, ancla = (64 * K, "ls") if alinear == "izquierda" else (W - 64 * K, "rs")
    d.text((x, H - 92 * K), "KASANE TETO  ×  GRUVBOX", font=peq, fill=ATENUADO + (150,), anchor=ancla)
    d.text((x, H - 58 * K), "♪ 0401 · テト", font=peq.font_variant(size=int(20 * K)),
           fill=CARMESI + (190,), anchor=ancla)
    return Image.alpha_composite(img, capa)


def login():
    """Inicio de sesión: la partitura en blanco, antes de que empiece la canción.

    Un solo pentagrama cruza la pantalla a la altura del retrato (clave de sol, compás «04/01»
    y compases en silencio) y se desvanece al llegar al centro: ahí va el retrato de quien
    entra, que queda sobre el pentagrama como la primera nota. Alrededor, ondas concéntricas
    muy tenues. El aura va al revés que en el escritorio (carmesí abajo a la izquierda) para
    que se note el cambio al entrar.

    El centro (LOGIN_CENTRO) tiene que coincidir con el del retrato en sddm/teto/Main.qml.
    """
    cx, cy = W * LOGIN_CENTRO[0], H * LOGIN_CENTRO[1]
    img = Image.new("RGB", (W, H), FONDO).convert("RGBA")
    img = Image.alpha_composite(img, aura(cx, cy, H * 1.3, FONDO_VISTA, 0.9))
    img = Image.alpha_composite(img, aura(0, H, H * 1.05, CARMESI, 0.40))
    img = Image.alpha_composite(img, aura(W, 0, H * 0.8, RUBOR, 0.13))
    # un foco cálido detrás del retrato
    img = Image.alpha_composite(img, aura(cx, cy, H * 0.42, CARMESI, 0.16))

    capa = Image.new("RGBA", (W, H))
    d = ImageDraw.Draw(capa)

    # ondas: el sonido que todavía no ha salido
    for n, radio in enumerate(range(300, 1500, 110)):
        alfa = int(30 * (1 - n / 11) ** 1.6)
        r = radio * K
        d.ellipse([cx - r, cy - r, cx + r, cy + r], outline=RUBOR + (alfa,), width=max(1, int(1.5 * K)))

    # el pentagrama: cinco líneas de carmesí a rubor, desvanecidas en los bordes de la
    # pantalla y abiertas en el centro para dejar sitio al retrato
    sep = 22 * K
    arriba = cy - 2 * sep
    hueco, rampa = 250 * K, 170 * K

    def presencia(x):
        lejos = min(1.0, max(0.0, (abs(x - cx) - hueco) / rampa))
        return lejos * (0.30 + 0.70 * math.sin(math.pi * min(max(x / W, 0), 1)))

    for i in range(5):
        y = arriba + i * sep
        for x in range(0, W, 4):
            t = x / W
            col = tuple(int(CARMESI[c] + (RUBOR[c] - CARMESI[c]) * t) for c in range(3))
            alfa = int(125 * presencia(x))
            if alfa:
                d.line([(x, y), (x + 4, y)], fill=col + (alfa,), width=max(1, int(2 * K)))

    # clave de sol (o una nota, si no hay ninguna fuente con ese símbolo) y compás 04/01. El
    # primer compás comparte sitio con los dos, y su silencio, con el retrato vecino de SDDM
    # justo detrás de la barra: van lo más a la izquierda que permite el recorte en 3:2
    clave_x, compas_x = 240 * K, 370 * K
    clave = fuente_con("\U0001D11E", 205)
    cifras = fuente("Noto Serif CJK JP:bold", 48)
    if clave:
        d.text((clave_x, cy + 1.1 * sep), "\U0001D11E", font=clave, fill=CARMESI + (215,), anchor="ms")
    else:
        d.text((clave_x, cy + sep), "♪", font=fuente("Noto Sans CJK JP:bold", 150),
               fill=CARMESI + (215,), anchor="ms")
    d.text((compas_x, cy - sep), "04", font=cifras, fill=ROSA + (220,), anchor="mm")
    d.text((compas_x, cy + sep), "01", font=cifras, fill=ROSA + (220,), anchor="mm")

    # barras de compás y un silencio de redonda en los compases de los lados. Nada importante
    # va cerca de los bordes: SDDM recorta el fondo en pantallas que no son 16:9 (en 3:2 se
    # pierden 150 px de cada lado) y la clave quedaría partida
    barras = [W * 0.29, W * 0.71, W * 0.90]
    for x in barras:
        d.line([(x, arriba), (x, arriba + 4 * sep)], fill=RUBOR + (int(80 * presencia(x)),),
               width=max(1, int(2 * K)))
    for x in ((compas_x + 35 * K + barras[0]) / 2, (barras[1] + barras[2]) / 2):
        d.rectangle([x - 20 * K, arriba + sep, x + 20 * K, arriba + sep * 1.5], fill=ATENUADO + (130,))

    brillo = capa.filter(ImageFilter.GaussianBlur(6 * K))
    img = Image.alpha_composite(Image.alpha_composite(img, brillo), capa)

    # viñeta: los bordes un poco más oscuros, para que la mirada se quede en el centro
    sombra = Image.new("L", (W // 8, H // 8))
    px = sombra.load()
    for y in range(H // 8):
        for x in range(W // 8):
            dist = math.hypot((x * 8 - cx) / (W * 0.62), (y * 8 - cy) / (H * 0.78))
            px[x, y] = int(120 * min(1.0, max(0.0, dist - 0.55) / 0.75) ** 1.5)
    negro = Image.new("RGBA", (W, H), (10, 11, 12, 0))
    negro.putalpha(sombra.resize((W, H), Image.BICUBIC))
    img = Image.alpha_composite(img, negro)
    # Sin firma: el fondo se recorta según la proporción de la pantalla y la esquina se
    # perdería. La escribe el tema (sddm/teto/Main.qml), abajo a la derecha
    return img


def bloqueo():
    """Pantalla de bloqueo: la pausa. Un vinilo detenido cuyo centro es el anillo de swaylock."""
    img = Image.new("RGB", (W, H), FONDO).convert("RGBA")
    img = Image.alpha_composite(img, aura(W * 0.5, H * 0.5, H * 0.62, CARMESI, 0.34))
    img = Image.alpha_composite(img, aura(W * 0.5, H * 0.5, H * 1.4, FONDO_VISTA, 0.6))

    # surcos: se dibujan al doble de tamaño y se reducen, para que los círculos salgan suaves
    cx, cy = W, H
    capa = Image.new("RGBA", (W * 2, H * 2))
    d = ImageDraw.Draw(capa)
    rng = random.Random(401)
    r = (ETIQUETA + 8) * K
    while r < 452 * K:
        mezcla = rng.random()
        col = tuple(int(VINO[c] + (CARMESI[c] - VINO[c]) * mezcla) for c in range(3))
        alfa = rng.choice((26, 34, 34, 44, 44, 60, 92))
        d.ellipse([cx - 2 * r, cy - 2 * r, cx + 2 * r, cy + 2 * r], outline=col + (alfa,), width=2)
        r += rng.choice((5, 6, 6, 7, 9, 14)) * K
    # borde del disco y de la etiqueta (dentro de ella va el anillo de swaylock)
    for radio, color, alfa, ancho in ((455 * K, CARMESI, 150, 4), (ETIQUETA * K, ROSA, 130, 3)):
        d.ellipse([cx - 2 * radio, cy - 2 * radio, cx + 2 * radio, cy + 2 * radio],
                  outline=color + (alfa,), width=ancho)
    capa = capa.resize((W, H), Image.LANCZOS)

    # dos reflejos opuestos, como la luz sobre un disco
    reflejo = Image.new("RGBA", (W, H))
    dr = ImageDraw.Draw(reflejo)
    caja = [W / 2 - 455 * K, H / 2 - 455 * K, W / 2 + 455 * K, H / 2 + 455 * K]
    for angulo in (-52, 128):
        dr.pieslice(caja, angulo - 13, angulo + 13, fill=RUBOR + (34,))
    hueco = Image.new("L", (W, H), 255)
    e = ETIQUETA * K
    ImageDraw.Draw(hueco).ellipse([W / 2 - e, H / 2 - e, W / 2 + e, H / 2 + e], fill=0)
    reflejo.putalpha(ImageChops.multiply(reflejo.getchannel("A"), hueco))
    reflejo = reflejo.filter(ImageFilter.GaussianBlur(22 * K))

    img = Image.alpha_composite(Image.alpha_composite(img, reflejo), capa)
    texto = Image.new("RGBA", (W, H))
    peq = fuente("Noto Sans CJK JP:bold", 22)
    ImageDraw.Draw(texto).text((W / 2, H - 58 * K), "♪  en pausa  ·  テト", font=peq,
                               fill=ATENUADO + (170,), anchor="ms")
    return Image.alpha_composite(img, texto)


def main():
    # Tres tiempos de la misma canción: la partitura en blanco (inicio de sesión),
    # la canción sonando (escritorio) y la pausa (bloqueo)
    grano(login()).save(AQUI / "teto-login.png", optimize=True)
    grano(letras(pentagrama(base()))).save(AQUI / "teto.png", optimize=True)
    grano(bloqueo()).save(AQUI / "teto-bloqueo.png", optimize=True)
    print(f"fondos {W}×{H} en {AQUI}")


if __name__ == "__main__":
    main()
