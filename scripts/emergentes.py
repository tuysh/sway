#!/usr/bin/env python3
"""Ventanas emergentes de cualquier aplicación, flotantes.

Sway ya hace flotar las ventanas que se declaran diálogo (con ventana padre, tamaño fijo o tipo
«dialog»), y `45-flotantes.conf` añade reglas para otras. Pero hay aplicaciones que crean sus
emergentes como ventanas normales y corrientes: cuando una página abre el «Iniciar sesión con
Google», Firefox (y Chromium, y las aplicaciones Electron) crea una ventana con el mismo app_id
y el mismo formato de título que cualquier otra, sin nada que diga «soy un diálogo». No hay
regla `for_window` que la distinga, y sway la mete en el mosaico.

Lo mismo pasa con muchos diálogos que la aplicación abre sin decir de qué ventana salen (el
«Renombrar» de Thunar, sus avisos de progreso): sway solo hace flotar por su cuenta los que
tienen ventana padre.

Lo único que los delata es el tamaño con el que nacen, que sway guarda como tamaño «natural»
(campo `geometry` del árbol) aunque la ventana esté en mosaico. Una ventana nueva es emergente
si:

- nace muy pequeña (menos del 40 % del ancho y del alto del espacio): ninguna ventana
  principal nace así, los diálogos sí; o bien
- nace pequeña (menos del 60 % del ancho y del 90 % del alto) y la misma aplicación ya tiene
  abierta otra ventana bastante más grande (la que la abrió).

La segunda condición hace falta porque muchas aplicaciones abren cada ventana nueva con un
tamaño por defecto pequeño (foot, 700×500): una segunda terminal nace igual que la primera y
se queda en el mosaico, mientras que una emergente nace más pequeña que la ventana de la que
sale.

Lo lanza `config.d/45-flotantes.conf` con `exec_always`. Habla con sway por su socket (el
protocolo de i3), sin dependencias. Se apaga solo cuando sway se cierra.

Para ver qué decide con cada ventana:  ~/.config/sway/emergentes.py --ver
"""
import fcntl
import json
import os
import re
import socket
import struct
import sys
import time

# Una ventana que nace con menos de esta fracción del ancho Y del alto del espacio es siempre
# emergente (un diálogo de 300×129, como el «Renombrar» de Thunar)
MUY_PEQUENA = 0.40
# Una que nace con menos de esta fracción del ancho Y del alto lo es si otra ventana de la misma
# aplicación tiene al menos MAYOR veces su área. Media pantalla en mosaico mide casi todo el alto
# (o todo el ancho), así que no entra.
ANCHO_MAX = 0.60
ALTO_MAX = 0.90
MAYOR = 1.5
# Aplicaciones a las que no tocar nunca (expresión regular sobre el app_id o la clase de X11)
IGNORAR = re.compile(r"^teto\.")

MAGIA = b"i3-ipc"
ORDEN, SUSCRIBIR, ARBOL = 0, 2, 4


def conectar():
    s = socket.socket(socket.AF_UNIX, socket.SOCK_STREAM)
    s.connect(os.environ["SWAYSOCK"])
    return s


def enviar(s, tipo, texto=""):
    datos = texto.encode()
    s.sendall(MAGIA + struct.pack("<II", len(datos), tipo) + datos)


def leer_exacto(s, n):
    trozos = b""
    while len(trozos) < n:
        t = s.recv(n - len(trozos))
        if not t:
            raise ConnectionError("sway cerró el socket")
        trozos += t
    return trozos


def recibir(s):
    cabecera = leer_exacto(s, 14)
    largo, tipo = struct.unpack("<II", cabecera[6:])
    return tipo, json.loads(leer_exacto(s, largo))


def pedir(tipo, texto=""):
    """Una petición suelta, por una conexión aparte de la de los eventos."""
    with conectar() as s:
        enviar(s, tipo, texto)
        return recibir(s)[1]


def espacio_de(nodo, ident, espacio=None):
    """Rectángulo del espacio de trabajo que contiene la ventana `ident`."""
    if nodo.get("type") == "workspace":
        espacio = nodo
    if nodo.get("id") == ident:
        return espacio["rect"] if espacio else None
    for hijo in nodo.get("nodes", []) + nodo.get("floating_nodes", []):
        r = espacio_de(hijo, ident, espacio)
        if r:
            return r
    return None


def buscar(nodo, ident):
    if nodo.get("id") == ident:
        return nodo
    for hijo in nodo.get("nodes", []) + nodo.get("floating_nodes", []):
        r = buscar(hijo, ident)
        if r:
            return r
    return None


def flotar(ventana):
    """Hace flotante la ventana y se asegura de que quede con el tamaño con el que nació.

    Recién creada, la ventana todavía está contestando al tamaño de mosaico que le dio sway:
    si se la hace flotar en ese instante puede quedarse con ese tamaño en vez del suyo. Por eso
    se comprueba un momento después y, si hace falta, se le pone el tamaño a mano."""
    ident = ventana["id"]
    natural = ventana["geometry"]
    pedir(ORDEN, "[con_id=%d] floating enable, move position center" % ident)
    for _ in range(3):
        time.sleep(0.15)
        ahora = buscar(pedir(ARBOL), ident)
        if not ahora or ahora.get("type") != "floating_con":
            return
        marco, dentro = ahora["rect"], ahora["window_rect"]
        if (dentro["width"], dentro["height"]) == (natural["width"], natural["height"]):
            return
        # Lo que añade el marco (bordes y título). Si la ventana aún no tiene tamaño, o la
        # diferencia no es la de un marco, las medidas no sirven todavía: se espera a la siguiente
        extra_ancho = marco["width"] - dentro["width"]
        extra_alto = marco["height"] - dentro["height"]
        if dentro["width"] <= 0 or dentro["height"] <= 0 or not (0 <= extra_ancho <= 64 and 0 <= extra_alto <= 96):
            continue
        pedir(ORDEN, "[con_id=%d] resize set width %d px height %d px, move position center" % (
            ident, extra_ancho + natural["width"], extra_alto + natural["height"]))


def aplicacion(nodo):
    """app_id en Wayland, clase en X11."""
    return nodo.get("app_id") or (nodo.get("window_properties") or {}).get("class") or ""


def ventanas(nodo):
    if nodo.get("pid") and nodo.get("type") in ("con", "floating_con"):
        yield nodo
    for hijo in nodo.get("nodes", []) + nodo.get("floating_nodes", []):
        yield from ventanas(hijo)


def area(nodo):
    g = nodo.get("geometry") or {}
    return g.get("width", 0) * g.get("height", 0)


def es_emergente(ventana, espacio, hermanas):
    """`hermanas`: las demás ventanas abiertas de la misma aplicación."""
    g = ventana.get("geometry") or {}
    ancho, alto = g.get("width", 0), g.get("height", 0)
    if not ancho or not alto or not espacio:
        return False
    if ancho < espacio["width"] * MUY_PEQUENA and alto < espacio["height"] * MUY_PEQUENA:
        return True
    if not (ancho < espacio["width"] * ANCHO_MAX and alto < espacio["height"] * ALTO_MAX):
        return False
    return any(area(h) >= MAYOR * ancho * alto for h in hermanas)


def main():
    ver = "--ver" in sys.argv[1:]
    if "SWAYSOCK" not in os.environ:
        sys.exit("emergentes.py: no hay SWAYSOCK (¿se está ejecutando fuera de sway?)")

    # Una sola copia por sesión: `exec_always` lo relanza en cada recarga de la configuración
    if not ver:
        ruta = os.path.join(os.environ.get("XDG_RUNTIME_DIR", "/tmp"),
                            "teto-emergentes.%s.lock" % os.path.basename(os.environ["SWAYSOCK"]))
        cerrojo = open(ruta, "w")
        try:
            fcntl.flock(cerrojo, fcntl.LOCK_EX | fcntl.LOCK_NB)
        except OSError:
            return

    eventos = conectar()
    enviar(eventos, SUSCRIBIR, '["window"]')
    recibir(eventos)
    while True:
        try:
            _, ev = recibir(eventos)
        except (ConnectionError, OSError):
            return
        if ev.get("change") != "new":
            continue
        v = ev.get("container") or {}
        app = aplicacion(v)
        if not app or IGNORAR.match(app):
            continue
        arbol = pedir(ARBOL)
        espacio = espacio_de(arbol, v.get("id"))
        hermanas = [h for h in ventanas(arbol) if h["id"] != v.get("id") and aplicacion(h) == app]
        emergente = es_emergente(v, espacio, hermanas)
        if ver:
            g = v.get("geometry") or {}
            mayor = max((h["geometry"] for h in hermanas), key=lambda x: x["width"] * x["height"], default=None)
            print("%s  nace %s×%s  espacio %s×%s  mayor de su aplicación %s  →  %s" % (
                app, g.get("width"), g.get("height"),
                espacio and espacio["width"], espacio and espacio["height"],
                mayor and "%d×%d" % (mayor["width"], mayor["height"]) or "ninguna",
                "emergente (flotante)" if emergente else "normal (mosaico)"), flush=True)
            continue
        if emergente and v.get("type") == "con" and not v.get("fullscreen_mode"):
            flotar(v)


if __name__ == "__main__":
    main()
