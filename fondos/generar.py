#!/usr/bin/env python3
"""Genera los fondos 重音テト × Gruvbox (escritorio y pantalla de bloqueo).

Solo hace falta para cambiar el diseño: los PNG ya están en el repo.
Necesita Pillow y las fuentes Noto Sans/Serif CJK JP (se buscan con fc-match):
    python3 fondos/generar.py [ancho alto]
El aura repite la de los shaders de Ghostty (GhosttyTheme/shaders/teto.glsl):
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
    """Ruido muy suave para que los degradados no formen bandas."""
    ruido = Image.effect_noise((W, H), 64).point(lambda v: 128 + (v - 128) * cantidad // 64)
    ruido = Image.merge("RGB", (ruido, ruido, ruido))
    rgb = img.convert("RGB")
    return ImageChops.add(ImageChops.subtract(rgb, Image.new("RGB", (W, H), (2, 2, 2))),
                          ImageChops.subtract(ruido, Image.new("RGB", (W, H), (126, 126, 126))))


def main():
    img = letras(pentagrama(base()))
    escritorio = grano(img)
    escritorio.save(AQUI / "teto.png", optimize=True)
    # Bloqueo: el mismo fondo, desenfocado y más oscuro, para que destaque el anillo de swaylock
    bloqueo = img.convert("RGB").filter(ImageFilter.GaussianBlur(18 * K))
    bloqueo = Image.blend(bloqueo, Image.new("RGB", (W, H), FONDO), 0.35)
    grano(bloqueo.convert("RGBA")).save(AQUI / "teto-bloqueo.png", optimize=True)
    print(f"fondos {W}×{H} en {AQUI}")


if __name__ == "__main__":
    main()
