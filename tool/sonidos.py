"""Regenera los MP3 de NaturalMente. Requiere Python 3, NumPy y FFmpeg.

Todo parte de osciladores y ruido con semilla fija, sin muestras externas.
Las alturas se indican en notas MIDI. La música y los premios comparten
la escala pentatónica de re mayor y el motivo la, mi, fa sostenido.
"""
from pathlib import Path
import subprocess

import numpy as np

DESTINO = Path(__file__).resolve().parents[1] / "assets" / "sonidos"
FS = 44100
AZAR = np.random.default_rng(1287)


def tiempo(duracion):
    return np.arange(round(duracion * FS)) / FS


class Pista:
    def __init__(self, duracion):
        self.audio = np.zeros(round(duracion * FS))

    def sumar(self, inicio, onda):
        i = round(inicio * FS)
        trozo = self.audio[i:i + len(onda)]
        trozo += onda[:len(trozo)]

    def nota(self, inicio, midi, duracion, volumen, material="madera"):
        # Los parciales de la madera desaparecen pronto. El vidrio mantiene
        # un segundo resonador ligeramente desafinado para dar movimiento.
        t = tiempo(duracion)
        fase = 2 * np.pi * 440 * 2 ** ((midi - 69) / 12) * t
        if material == "aire":
            onda = np.sin(fase + .15 * np.sin(27 * t)) + .32 * np.sin(1.004 * fase)
            envolvente = np.sin(np.pi * t / duracion) ** 2
        else:
            cristal = material == "vidrio"
            onda = np.sin(fase)
            onda += (.26 if cristal else .42) * np.sin(fase * (2.01 if cristal else 3.92)) * np.exp(-23 * t)
            onda += .14 * np.sin(5.17 * fase) * np.exp(-63 * t)
            if cristal:
                onda += .46 * np.sin(fase * 1.003)
            envolvente = (1 - np.exp(-t * 650)) * np.exp(-5.4 * t / duracion)
        self.sumar(inicio, volumen * onda * envolvente * np.clip((duracion - t) / .012, 0, 1))

    def roce(self, inicio, duracion, volumen, frecuencia):
        t = tiempo(duracion)
        ruido = AZAR.normal(size=len(t))
        espectro = np.fft.rfft(ruido)
        f = np.fft.rfftfreq(len(t), 1 / FS)
        banda = np.exp(-((f - frecuencia) / (.63 * frecuencia)) ** 2)
        onda = np.fft.irfft(espectro * banda, n=len(t))
        self.sumar(inicio, volumen * onda * np.sin(np.pi * t / duracion) ** 2)

    def guardar(self, nombre, pico, sala=.12):
        # Reflexiones discretas de amplitud decreciente y salida sin clics.
        seco = self.audio.copy()
        for i, retardo in enumerate((.029, .047, .081, .126, .184, .253)):
            n = round(retardo * FS)
            self.audio[n:] += seco[:-n] * sala * .74 ** i
        n = min(len(seco) // 3, round(.045 * FS))
        self.audio[-n:] *= np.linspace(1, 0, n)
        self.audio *= pico / np.max(np.abs(self.audio))
        subprocess.run([
            "ffmpeg", "-v", "error", "-y", "-f", "f32le", "-ar", str(FS),
            "-ac", "1", "-i", "-", "-c:a", "libmp3lame", "-b:a", "128k",
            str(DESTINO / f"{nombre}.mp3"),
        ], input=self.audio.astype("<f4").tobytes(), check=True)


def interfaz():
    for nombre, tono, pico in [("toque", 62, .26), ("seleccion", 69, .34), ("quitar", 54, .29)]:
        p = Pista(.18)
        p.nota(0, tono, .135, 1)
        p.roce(0, .018, .42, 1700)
        if nombre == "seleccion":
            p.nota(.025, 76, .14, .32, "vidrio")
        p.guardar(nombre, pico, .045)
    for i, tono in enumerate([57, 62, 66, 69, 71, 76], 1):
        p = Pista(.32)
        p.nota(0, tono, .24, 1)
        p.nota(.009, tono + 12, .28, .10 + .018 * i, "vidrio")
        p.guardar(f"paso{i}", .36)

    # Re mayor ascendente. La última nota se queda sonando sobre la tónica.
    p = Pista(.61)
    p.nota(0, 74, .30, .71)
    p.nota(.065, 78, .29, .72)
    p.nota(.135, 81, .46, .74, "vidrio")
    p.nota(.135, 74, .41, .32)
    p.guardar("acierto", .48, .09)

    for nombre, notas, pico in [
        ("pista", [(.0, 71), (.14, 66)], .33),
        ("descubrimiento", [(0, 64), (.085, 69), (.2, 78)], .42),
        ("celebracion", [(0, 57), (.06, 69), (.17, 64), (.25, 66),
                         (.43, 71), (.51, 69), (.72, 74), (.74, 62)], .56),
    ]:
        p = Pista(notas[-1][0] + .58)
        for i, (inicio, tono) in enumerate(notas):
            p.nota(inicio, tono, .39, .87)
            if i == len(notas) - 1:
                p.nota(inicio, tono + 12, .55, .28, "vidrio")
        p.guardar(nombre, pico)


def sobres():
    p = Pista(.46)
    p.roce(0, .35, .43, 2400)
    for i in range(25):
        p.roce(.012 * i + AZAR.uniform(0, .006), AZAR.uniform(.009, .032),
               AZAR.uniform(.35, 1), AZAR.uniform(2200, 5500))
    p.nota(.268, 55, .16, .37)
    p.roce(.23, .21, .5, 930)
    p.guardar("rasgado", .46, .04)

    for nivel, (nombre, notas) in enumerate([
        ("comun", [(0, 69), (.092, 76)]),
        ("especial", [(0, 69), (.08, 76), (.21, 78)]),
        ("epica", [(0, 69), (.065, 76), (.13, 78), (.26, 83), (.37, 81)]),
        ("legendaria", [(0, 69), (.06, 76), (.12, 78), (.235, 83),
                        (.34, 81), (.53, 86), (.57, 74)]),
    ]):
        p = Pista([.58, .92, 1.26, 1.84][nivel])
        p.nota(0, 50, .31 + .12 * nivel, .78)
        p.roce(0, .19 + .083 * nivel, .29, 1750)
        for i, (inicio, tono) in enumerate(notas):
            p.nota(inicio, tono, .4 + .19 * nivel, .66 * .91 ** i,
                   "madera" if nivel == 0 else "vidrio")
        if nivel >= 2:
            for tono in [57, 62, 66]:
                p.nota(0, tono, .92 + .4 * (nivel - 2), .135, "aire")
        if nivel == 3:
            for i, tono in enumerate([90, 86, 81, 88, 83, 78]):
                p.nota(.65 + i * .082, tono, .58, .13 * .83 ** i, "vidrio")
        p.guardar(nombre, .48 + nivel * .035, .12 + .034 * nivel)


def musica():
    # 16 compases de 4 tiempos a 72 ppm. Las frases dejan espacio para la voz.
    pulso = 60 / 72
    p = Pista(64 * pulso)
    acordes = [(50, 57, 66), (47, 54, 62), (43, 50, 59), (45, 52, 62)]
    frases = [(69, 64, 66), (62, 66, 71), (69, 66, 62), (64, 62),
              (66, 69, 76), (74, 71), (69, 62, 66), (64,)]
    for i in range(16):
        inicio = i * 4 * pulso
        acorde = acordes[i % 4]
        for j, tono in enumerate(acorde):
            p.nota(inicio, tono, 4 * pulso, .20 - .034 * j, "aire")
            p.nota(inicio + (.5 + j) * pulso, tono + 12, 1.17, .11)
        for j, tono in enumerate(frases[i % 8]):
            if i < 8 or i % 2 == 0:
                p.nota(inicio + (.14, 1.63, 2.22)[j] * pulso, tono, 1.35,
                       .19, "vidrio" if i >= 8 else "madera")
    p.guardar("musica", .29, .22)


if __name__ == "__main__":
    interfaz()
    sobres()
    musica()
