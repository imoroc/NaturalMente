"""Genera los iconos de la versión web a partir de assets/icono/icono.png.

Uso: python tool/iconos_web.py  (necesita Pillow)

- web/icons/Icon-*.png: el icono completo (también sirve de «maskable»,
  porque Natu queda dentro del círculo seguro del 80 %).
- web/favicon.png y web/favicon.ico: la cara de Natu, que se reconoce mejor
  en la pestaña. El .ico hace falta porque algunos navegadores y buscadores
  piden /favicon.ico sin mirar el HTML.

Al cambiar el icono, sube también el ?v= de los enlaces en web/index.html
para que los navegadores no sigan enseñando el que tenían guardado.
"""
from pathlib import Path

from PIL import Image

RAIZ = Path(__file__).resolve().parent.parent
ORIGEN = RAIZ / 'assets' / 'icono' / 'icono.png'
# Recorte cuadrado de la cabeza de Natu (en píxeles del original de 1024).
CARA = (300, 100, 780, 580)


def guardar(imagen: Image.Image, lado: int, destino: Path) -> None:
    imagen.resize((lado, lado), Image.LANCZOS).save(destino, optimize=True)


def main() -> None:
    icono = Image.open(ORIGEN).convert('RGB')
    ancho, alto = icono.size
    assert ancho == alto, 'El icono tiene que ser cuadrado'
    escala = ancho / 1024
    iconos = RAIZ / 'web' / 'icons'
    for lado in (192, 512):
        guardar(icono, lado, iconos / f'Icon-{lado}.png')
        guardar(icono, lado, iconos / f'Icon-maskable-{lado}.png')
    cara = icono.crop(tuple(round(v * escala) for v in CARA))
    guardar(cara, 64, RAIZ / 'web' / 'favicon.png')
    cara.save(
        RAIZ / 'web' / 'favicon.ico',
        sizes=[(16, 16), (32, 32), (48, 48), (64, 64)],
    )


if __name__ == '__main__':
    main()
