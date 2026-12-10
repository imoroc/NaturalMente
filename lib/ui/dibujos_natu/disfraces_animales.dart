part of '../dibujos_natu.dart';

/// Disfraces de animales. Devuelve `null` si [id] es de otro tipo.
_EspecMono? _especMonoAnimal(String id) {
  switch (id) {
    case 'delfin':
      return _EspecMono(
        principal: const Color(0xFF4F8FC0),
        sombra: const Color(0xFF3A74A3),
        luz: const Color(0xFF9BCBEA),
        puno: const Color(0xFFEAF5FC),
        detalle: const Color(0xFF2D5F8A),
        tras: (d) {
          d.forma(
            _curvaDisfraz([
              d.cue(-0.50, 0.30),
              d.cue(-0.80, 0.34),
              d.cue(-0.98, 0.14),
              d.cue(-1.10, 0.10),
              d.cue(-0.98, 0.40),
              d.cue(-1.12, 0.70),
              d.cue(-0.96, 0.66),
              d.cue(-0.76, 0.52),
              d.cue(-0.50, 0.50),
            ]),
            const Color(0xFF3A74A3),
          );
        },
        bajoCapucha: (d) {
          for (final lado in const [-1.0, 1.0]) {
            d.forma(
              _curvaDisfraz([
                d.cab(lado * 0.60, -0.14),
                d.cab(lado * 0.92, -0.04),
                d.cab(lado * 1.02, 0.22),
                d.cab(lado * 0.70, 0.20),
              ]),
              const Color(0xFF3A74A3),
            );
          }
          d.forma(
            _curvaDisfraz([
              d.cab(-0.28, -0.60),
              d.cab(-0.08, -0.92),
              d.cab(0.28, -1.04),
              d.cab(0.20, -0.78),
              d.cab(0.40, -0.60),
            ]),
            const Color(0xFF3A74A3),
          );
          d.trazo(
            [d.cab(-0.14, -0.66), d.cab(0.02, -0.84), d.cab(0.20, -0.96)],
            const Color(0xFF9BCBEA),
            0.012,
          );
        },
        sobreTorso: (d) {
          d.ovalo(
            d.cue(0.0, 0.24),
            d.bw(0.46),
            d.bh(0.56),
            const Color(0xFFEAF5FC),
          );
          for (final v in const [0.10, 0.28, 0.46]) {
            d.trazo(
              [d.cue(-0.22, v), d.cue(0, v + 0.05), d.cue(0.22, v)],
              const Color(0xFFBFDDF0),
              0.010,
            );
          }
          for (final (u, v) in const [
            (-0.44, -0.22),
            (-0.36, -0.06),
            (0.40, -0.30),
          ]) {
            d.punto(d.cue(u, v), d.w * 0.010, const Color(0xFF9BCBEA));
          }
        },
        sobreCapucha: (d) {
          d.trazo(
            [d.cab(0, -0.74), d.cab(0.0, -0.46)],
            const Color(0xFF2D5F8A),
            0.010,
          );
          for (final lado in const [-1.0, 1.0]) {
            d.trazo(
              [d.cab(lado * 0.52, -0.30), d.cab(lado * 0.62, -0.10)],
              const Color(0xFF9BCBEA),
              0.012,
            );
          }
        },
      );
    case 'oso':
      return _EspecMono(
        principal: const Color(0xFF9A6234),
        sombra: const Color(0xFF7A4A24),
        luz: const Color(0xFFBE8556),
        puno: const Color(0xFFE9C9A0),
        detalle: const Color(0xFF5E3A17),
        tras: (d) {
          d.ovalo(
            d.cue(-0.62, 0.40),
            d.bw(0.22),
            d.bh(0.24),
            const Color(0xFF9A6234),
          );
          d.ovalo(
            d.cue(-0.62, 0.40),
            d.bw(0.10),
            d.bh(0.11),
            const Color(0xFFBE8556),
            contorno: false,
          );
        },
        bajoCapucha: (d) {
          for (final lado in const [-1.0, 1.0]) {
            d.ovalo(
              d.cab(lado * 0.52, -0.54),
              d.hw(0.26),
              d.hh(0.28),
              const Color(0xFF9A6234),
            );
            d.ovalo(
              d.cab(lado * 0.52, -0.52),
              d.hw(0.14),
              d.hh(0.15),
              const Color(0xFFD9A58C),
              contorno: false,
            );
          }
        },
        sobreTorso: (d) {
          d.ovalo(
            d.cue(0.0, 0.14),
            d.bw(0.42),
            d.bh(0.50),
            const Color(0xFFE9C9A0),
          );
          d.ovalo(
            d.cue(0.0, 0.24),
            d.bw(0.13),
            d.bh(0.11),
            const Color(0xFFC99A6B),
            contorno: false,
          );
          for (final (u, v) in const [
            (-0.16, 0.06),
            (-0.06, -0.03),
            (0.06, -0.03),
            (0.16, 0.06),
          ]) {
            d.ovalo(
              d.cue(u, v),
              d.bw(0.05),
              d.bh(0.06),
              const Color(0xFFC99A6B),
              contorno: false,
            );
          }
        },
        sobreCapucha: (d) {
          d.trazo(
            [d.cab(0, -0.74), d.cab(0.0, -0.46)],
            const Color(0xFF5E3A17),
            0.010,
          );
          d.trazo(
            [d.cab(-0.14, -0.70), d.cab(-0.10, -0.52)],
            const Color(0xFFBE8556),
            0.012,
          );
        },
      );
    case 'pinguino':
      return _EspecMono(
        principal: const Color(0xFF2B2F3A),
        sombra: const Color(0xFF1C1F27),
        luz: const Color(0xFF4A5063),
        puno: const Color(0xFFF8F8F8),
        detalle: const Color(0xFF8A90A3),
        piernas: const Color(0xFFF59E0B),
        punoPiernas: const Color(0xFFE08600),
        tras: (d) {
          d.forma(
            _poligonoDisfraz([
              d.cue(-0.50, 0.30),
              d.cue(-0.92, 0.62),
              d.cue(-0.44, 0.56),
            ]),
            const Color(0xFF1C1F27),
          );
        },
        sobreTorso: (d) {
          d.ovalo(
            d.cue(0.0, 0.14),
            d.bw(0.44),
            d.bh(0.66),
            const Color(0xFFF8F8F8),
          );
          d.trazo(
            [d.cue(-0.26, 0.32), d.cue(0, 0.38), d.cue(0.26, 0.32)],
            const Color(0xFFD9DCE3),
            0.010,
          );
        },
        sobreCapucha: (d) {
          for (final lado in const [-1.0, 1.0]) {
            d.forma(
              _curvaDisfraz([
                d.cab(lado * 0.10, -0.70),
                d.cab(lado * 0.40, -0.92),
                d.cab(lado * 0.64, -0.88),
                d.cab(lado * 0.42, -0.76),
              ]),
              const Color(0xFFFDE047),
            );
          }
          d.trazo(
            [d.cab(0, -0.74), d.cab(0.0, -0.46)],
            const Color(0xFF4A5063),
            0.010,
          );
        },
      );
    case 'tucan':
      return _EspecMono(
        principal: const Color(0xFF22252E),
        sombra: const Color(0xFF14161C),
        luz: const Color(0xFF3F4452),
        puno: const Color(0xFFFDE047),
        detalle: const Color(0xFF8A90A3),
        piernas: const Color(0xFF5B8DB8),
        punoPiernas: const Color(0xFFFDE047),
        tras: (d) {
          for (final (v, g) in const [
            (0.30, 0.0),
            (0.48, 0.18),
            (0.64, 0.34),
          ]) {
            d.forma(
              _curvaDisfraz([
                d.cue(-0.50, v),
                d.cue(-0.90, v + g),
                d.cue(-1.12, v + g + 0.10),
                d.cue(-0.88, v + g + 0.18),
                d.cue(-0.50, v + 0.16),
              ]),
              const Color(0xFFE63946),
            );
          }
        },
        sobreManga: (d, b, i) {
          // Los brazos son las alas: plumas negras en abanico desde mitad del brazo.
          final hombro = Offset(d.w * b.hx, d.h * b.hy);
          final vec = Offset(d.w * b.mx, d.h * b.my) - hombro;
          final base = hombro + vec * 0.45;
          final giroBrazo = math.atan2(vec.dy, vec.dx);
          final largo = vec.distance * 0.85 + d.w * 0.04;
          for (final k in const [-0.42, -0.21, 0.0, 0.21, 0.42]) {
            final ang = giroBrazo + k;
            final dir = Offset(math.cos(ang), math.sin(ang));
            d.ovalo(
              base + dir * (largo * 0.5),
              largo * 0.5,
              d.w * 0.028,
              k.abs() > 0.3 ? const Color(0xFF14161C) : const Color(0xFF22252E),
              giro: ang,
            );
            d.ovalo(
              base + dir * (largo * 0.96),
              d.w * 0.022,
              d.w * 0.015,
              const Color(0xFFFDE047),
              giro: ang,
              contorno: false,
            );
          }
        },
        sobreTorso: (d) {
          d.ovalo(
            d.cue(0, -0.16),
            d.bw(0.46),
            d.bh(0.36),
            const Color(0xFFFFF3B0),
          );
          d.ovalo(
            d.cue(0, 0.42),
            d.bw(0.40),
            d.bh(0.16),
            const Color(0xFFE63946),
          );
        },
        sobreCapucha: (d) {
          d.forma(
            _curvaDisfraz([
              d.cab(-0.10, -0.68),
              d.cab(0.40, -0.92),
              d.cab(0.92, -0.84),
              d.cab(0.88, -0.66),
              d.cab(0.40, -0.60),
            ]),
            const Color(0xFFF59E0B),
          );
          d.trazo(
            [d.cab(0.0, -0.70), d.cab(0.40, -0.80), d.cab(0.82, -0.76)],
            const Color(0xFFFDE047),
            0.016,
          );
          d.ovalo(
            d.cab(0.90, -0.76),
            d.hw(0.06),
            d.hh(0.09),
            const Color(0xFF22252E),
          );
        },
      );
    case 'pulpo':
      return _EspecMono(
        principal: const Color(0xFF9B5DE5),
        sombra: const Color(0xFF7A3FC4),
        luz: const Color(0xFFC9A6F2),
        puno: const Color(0xFFD9C2F5),
        detalle: const Color(0xFF5B2A9E),
        tras: (d) {
          for (final lado in const [-1.0, 1.0]) {
            d.tubo(
              [
                d.cue(lado * 0.45, 0.35),
                d.cue(lado * 0.80, 0.50),
                d.cue(lado * 0.98, 0.76),
                d.cue(lado * 0.80, 0.92),
              ],
              const Color(0xFF9B5DE5),
              0.04,
            );
          }
        },
        bajoCapucha: (d) {
          d.forma(
            _curvaDisfraz([
              d.cab(-0.62, -0.20),
              d.cab(-0.70, -0.60),
              d.cab(-0.36, -0.94),
              d.cab(0.10, -1.02),
              d.cab(0.50, -0.88),
              d.cab(0.72, -0.50),
              d.cab(0.62, -0.20),
            ]),
            const Color(0xFF9B5DE5),
          );
          for (final (u, v, r) in const [
            (-0.30, -0.78, 0.02),
            (0.10, -0.90, 0.026),
            (0.40, -0.70, 0.02),
            (-0.46, -0.52, 0.016),
          ]) {
            d.punto(d.cab(u, v), d.w * r, const Color(0xFFD9C2F5));
          }
        },
        sobreTorso: (d) {
          for (final (u, v) in const [
            (-0.28, -0.20),
            (0.0, -0.26),
            (0.28, -0.20),
            (-0.20, 0.04),
            (0.20, 0.04),
            (-0.30, 0.28),
            (0.0, 0.22),
            (0.30, 0.28),
          ]) {
            d.ovalo(
              d.cue(u, v),
              d.w * 0.022,
              d.w * 0.022,
              const Color(0xFFD9C2F5),
            );
            d.punto(d.cue(u, v), d.w * 0.008, const Color(0xFF9B5DE5));
          }
        },
        sobreCapucha: (d) {
          for (final lado in const [-1.0, 1.0]) {
            d.tubo(
              [
                d.cab(lado * 0.66, 0.05),
                d.cab(lado * 0.80, 0.34),
                d.cab(lado * 0.62, 0.66),
              ],
              const Color(0xFF9B5DE5),
              0.032,
            );
          }
        },
      );
    case 'mariposa':
      return _EspecMono(
        principal: const Color(0xFFF4A261),
        sombra: const Color(0xFFD9803F),
        luz: const Color(0xFFFFC88A),
        puno: const Color(0xFF5B3A29),
        detalle: const Color(0xFF5B3A29),
        tras: (d) {
          for (final lado in const [-1.0, 1.0]) {
            d.forma(
              _curvaDisfraz([
                d.cue(lado * 0.45, -0.35),
                d.cue(lado * 0.85, -0.85),
                d.cue(lado * 1.15, -0.70),
                d.cue(lado * 1.12, -0.15),
                d.cue(lado * 0.85, 0.02),
                d.cue(lado * 0.55, 0.0),
              ]),
              const Color(0xFFFF8FAB),
            );
            d.forma(
              _curvaDisfraz([
                d.cue(lado * 0.45, 0.0),
                d.cue(lado * 0.90, 0.10),
                d.cue(lado * 1.05, 0.45),
                d.cue(lado * 0.88, 0.72),
                d.cue(lado * 0.58, 0.50),
              ]),
              const Color(0xFFFFB3C7),
            );
            d.ovalo(
              d.cue(lado * 0.88, -0.42),
              d.bw(0.20),
              d.bh(0.24),
              const Color(0xFFFFE066),
            );
            d.punto(
              d.cue(lado * 0.88, -0.42),
              d.w * 0.016,
              const Color(0xFF9B2226),
            );
            d.punto(
              d.cue(lado * 0.80, 0.36),
              d.w * 0.016,
              const Color(0xFFFFE066),
            );
          }
        },
        bajoCapucha: (d) {
          for (final lado in const [-1.0, 1.0]) {
            d.tubo(
              [
                d.cab(lado * 0.15, -0.66),
                d.cab(lado * 0.30, -0.82),
                d.cab(lado * 0.40, -0.94),
              ],
              const Color(0xFF5B3A29),
              0.010,
            );
            d.ovalo(
              d.cab(lado * 0.42, -0.96),
              d.w * 0.026,
              d.w * 0.026,
              const Color(0xFFFFB703),
            );
          }
        },
        sobreTorso: (d) {
          for (final v in const [-0.24, -0.04, 0.16, 0.36]) {
            d.trazo(
              [
                d.cue(-0.56, v - 0.04),
                d.cue(0, v + 0.06),
                d.cue(0.56, v - 0.04),
              ],
              const Color(0xFFD9803F),
              0.026,
            );
          }
        },
        sobreCapucha: (d) {
          for (final (u, v) in const [
            (-0.30, -0.56),
            (0.0, -0.64),
            (0.30, -0.56),
          ]) {
            d.punto(d.cab(u, v), d.w * 0.016, const Color(0xFFFFE066));
          }
        },
      );
    case 'ardilla':
      return _EspecMono(
        principal: const Color(0xFFD2691E),
        sombra: const Color(0xFFAE5316),
        luz: const Color(0xFFEA8F4E),
        puno: const Color(0xFFFBE3C2),
        detalle: const Color(0xFF7A3A12),
        tras: (d) {
          d.forma(
            _curvaDisfraz([
              d.cue(-0.60, 0.50),
              d.cue(-0.95, 0.56),
              d.cue(-1.22, 0.32),
              d.cue(-1.28, -0.12),
              d.cue(-1.14, -0.52),
              d.cue(-0.96, -0.30),
              d.cue(-0.86, 0.04),
              d.cue(-0.70, 0.22),
            ]),
            const Color(0xFFE07B39),
          );
          d.trazo(
            [d.cue(-1.0, 0.40), d.cue(-1.14, 0.0), d.cue(-1.08, -0.34)],
            const Color(0xFFF4C28F),
            0.022,
          );
          d.trazo(
            [d.cue(-0.88, 0.28), d.cue(-1.0, 0.0), d.cue(-0.94, -0.18)],
            const Color(0xFFAE5316),
            0.012,
          );
        },
        bajoCapucha: (d) {
          for (final lado in const [-1.0, 1.0]) {
            d.forma(
              _poligonoDisfraz([
                d.cab(lado * 0.62, -0.30),
                d.cab(lado * 0.46, -0.96),
                d.cab(lado * 0.14, -0.58),
              ]),
              const Color(0xFFD2691E),
            );
            d.forma(
              _poligonoDisfraz([
                d.cab(lado * 0.52, -0.40),
                d.cab(lado * 0.44, -0.78),
                d.cab(lado * 0.26, -0.54),
              ]),
              const Color(0xFFD9A58C),
              contorno: false,
            );
          }
        },
        sobreTorso: (d) {
          d.ovalo(
            d.cue(0.0, 0.14),
            d.bw(0.40),
            d.bh(0.52),
            const Color(0xFFFBE3C2),
          );
          d.ovalo(
            d.cue(0.0, 0.18),
            d.bw(0.12),
            d.bh(0.16),
            const Color(0xFF8B5A2B),
          );
          d.ovalo(
            d.cue(0.0, 0.08),
            d.bw(0.15),
            d.bh(0.07),
            const Color(0xFF6B4220),
          );
        },
        sobreCapucha: (d) {
          d.trazo(
            [d.cab(0, -0.74), d.cab(0.0, -0.46)],
            const Color(0xFF7A3A12),
            0.010,
          );
        },
      );
    case 'aguila':
      return _EspecMono(
        principal: const Color(0xFF7A4E2D),
        sombra: const Color(0xFF5C3A20),
        luz: const Color(0xFFA6744A),
        puno: const Color(0xFF5C3A20),
        detalle: const Color(0xFF4A2E18),
        piernas: const Color(0xFFE0A526),
        punoPiernas: const Color(0xFFB7791F),
        capucha: const Color(0xFFF4F1E4),
        sombraCapucha: const Color(0xFFD9D4C0),
        cremallera: false,
        tras: (d) {
          // Cola: tres plumas en abanico.
          for (final (u, v, giro) in const [
            (-0.62, 0.50, 0.55),
            (-0.52, 0.62, 0.20),
            (-0.36, 0.68, -0.10),
          ]) {
            d.ovalo(
              d.cue(u, v),
              d.bw(0.32),
              d.bh(0.09),
              const Color(0xFF7A4E2D),
              giro: giro,
            );
            d.ovalo(
              d.cue(u - 0.12, v + 0.02),
              d.bw(0.09),
              d.bh(0.05),
              const Color(0xFFF4F1E4),
              giro: giro,
              contorno: false,
            );
          }
        },
        sobreManga: (d, b, i) {
          // Los brazos son las alas: plumas en abanico desde mitad del brazo.
          final hombro = Offset(d.w * b.hx, d.h * b.hy);
          final vec = Offset(d.w * b.mx, d.h * b.my) - hombro;
          final base = hombro + vec * 0.45;
          final giroBrazo = math.atan2(vec.dy, vec.dx);
          final largo = vec.distance * 0.85 + d.w * 0.04;
          for (final k in const [-0.42, -0.21, 0.0, 0.21, 0.42]) {
            final ang = giroBrazo + k;
            final dir = Offset(math.cos(ang), math.sin(ang));
            d.ovalo(
              base + dir * (largo * 0.5),
              largo * 0.5,
              d.w * 0.028,
              k.abs() > 0.3 ? const Color(0xFF5C3A20) : const Color(0xFF7A4E2D),
              giro: ang,
            );
            d.ovalo(
              base + dir * (largo * 0.96),
              d.w * 0.022,
              d.w * 0.015,
              const Color(0xFFF4F1E4),
              giro: ang,
              contorno: false,
            );
          }
        },
        sobreTorso: (d) {
          // Plumas del pecho en filas de medias lunas.
          for (var fila = 0; fila < 4; fila++) {
            final v = -0.28 + fila * 0.20;
            for (var i = 0; i < 3; i++) {
              final u = -0.34 + i * 0.34 + (fila.isOdd ? 0.17 : 0.0);
              d.trazo(
                [d.cue(u - 0.12, v), d.cue(u, v + 0.07), d.cue(u + 0.12, v)],
                const Color(0xFFA6744A),
                0.012,
              );
            }
          }
        },
        sobreCapucha: (d) {
          // Pico amarillo y ceño de águila sobre la capucha blanca.
          d.forma(
            _poligonoDisfraz([
              d.cab(-0.20, -0.72),
              d.cab(0.20, -0.72),
              d.cab(0.14, -0.54),
              d.cab(0.02, -0.38),
              d.cab(-0.04, -0.50),
            ]),
            const Color(0xFFF2C94C),
          );
          for (final lado in const [-1.0, 1.0]) {
            d.trazo(
              [
                d.cab(lado * 0.50, -0.54),
                d.cab(lado * 0.34, -0.60),
                d.cab(lado * 0.22, -0.56),
              ],
              const Color(0xFF4A2E18),
              0.016,
            );
          }
        },
      );
    case 'zorro':
      return _EspecMono(
        principal: const Color(0xFFE8742A),
        sombra: const Color(0xFFC45A18),
        luz: const Color(0xFFF59A55),
        puno: const Color(0xFF4A2E1A),
        detalle: const Color(0xFF8E3C0F),
        piernas: const Color(0xFF4A2E1A),
        punoPiernas: const Color(0xFF2E1B0F),
        cremallera: false,
        tras: (d) {
          // Cola grande y peluda con la punta blanca.
          d.forma(
            _curvaDisfraz([
              d.cue(0.42, 0.40),
              d.cue(0.78, 0.52),
              d.cue(1.08, 0.34),
              d.cue(1.18, 0.02),
              d.cue(0.98, 0.10),
              d.cue(0.74, 0.20),
              d.cue(0.50, 0.14),
            ]),
            const Color(0xFFE8742A),
          );
          d.forma(
            _curvaDisfraz([
              d.cue(1.18, 0.02),
              d.cue(1.06, 0.12),
              d.cue(0.98, 0.10),
              d.cue(1.06, 0.30),
              d.cue(1.14, 0.22),
            ]),
            const Color(0xFFFFF4E8),
          );
        },
        bajoCapucha: (d) {
          // Orejas puntiagudas.
          for (final lado in const [-1.0, 1.0]) {
            d.forma(
              _poligonoDisfraz([
                d.cab(lado * 0.20, -0.66),
                d.cab(lado * 0.38, -1.12),
                d.cab(lado * 0.62, -0.58),
              ]),
              const Color(0xFFE8742A),
            );
            d.forma(
              _poligonoDisfraz([
                d.cab(lado * 0.30, -0.70),
                d.cab(lado * 0.40, -0.96),
                d.cab(lado * 0.52, -0.66),
              ]),
              const Color(0xFF4A2E1A),
              contorno: false,
            );
          }
        },
        sobreTorso: (d) {
          // Pechera blanca.
          d.ovalo(
            d.cue(0.0, 0.18),
            d.bw(0.40),
            d.bh(0.66),
            const Color(0xFFFFF4E8),
            contorno: false,
          );
          d.forma(
            _poligonoDisfraz([
              d.cue(-0.30, -0.50),
              d.cue(-0.14, -0.30),
              d.cue(0.0, -0.50),
              d.cue(0.14, -0.30),
              d.cue(0.30, -0.50),
              d.cue(0.0, -0.10),
            ]),
            const Color(0xFFFFF4E8),
            contorno: false,
          );
        },
        sobreCapucha: (d) {
          // Mofletes blancos en punta y bigotes.
          for (final lado in const [-1.0, 1.0]) {
            d.forma(
              _poligonoDisfraz([
                d.cab(lado * 0.52, 0.04),
                d.cab(lado * 0.80, 0.18),
                d.cab(lado * 0.56, 0.26),
                d.cab(lado * 0.74, 0.40),
                d.cab(lado * 0.46, 0.40),
              ]),
              const Color(0xFFFFF4E8),
              contorno: false,
            );
          }
          d.trazo(
            [d.cab(0, -0.76), d.cab(0, -0.46)],
            const Color(0xFF8E3C0F),
            0.010,
          );
        },
      );
    case 'rana':
      return _EspecMono(
        principal: const Color(0xFF6DBF3B),
        sombra: const Color(0xFF4E9A2A),
        luz: const Color(0xFFA5E06F),
        puno: const Color(0xFFB7E58A),
        detalle: const Color(0xFF2F6B1A),
        cremallera: false,
        sobreTorso: (d) {
          d.ovalo(
            d.cue(0.0, 0.12),
            d.bw(0.46),
            d.bh(0.62),
            const Color(0xFFF3F0B0),
            contorno: false,
          );
          for (final (u, v) in const [
            (-0.50, -0.20),
            (-0.46, 0.14),
            (0.50, -0.26),
            (0.48, 0.20),
          ]) {
            d.punto(d.cue(u, v), d.w * 0.016, const Color(0xFF4E9A2A));
          }
        },
        sobreCapucha: (d) {
          // Ojos saltones.
          for (final lado in const [-1.0, 1.0]) {
            d.ovalo(
              d.cab(lado * 0.40, -0.70),
              d.hw(0.30),
              d.hh(0.30),
              const Color(0xFF6DBF3B),
            );
            d.ovalo(
              d.cab(lado * 0.40, -0.70),
              d.hw(0.20),
              d.hh(0.21),
              const Color(0xFFFFFFFF),
            );
            d.punto(
              d.cab(lado * 0.40, -0.68),
              d.w * 0.017,
              const Color(0xFF1F1F1F),
            );
            d.ovalo(
              d.cab(lado * 0.64, 0.16),
              d.hw(0.08),
              d.hh(0.07),
              const Color(0xFFF4A6A6),
              contorno: false,
            );
          }
        },
      );
    case 'cangrejo':
      return _EspecMono(
        principal: const Color(0xFFE4572E),
        sombra: const Color(0xFFB8401F),
        luz: const Color(0xFFF08A5D),
        puno: const Color(0xFFE4572E),
        detalle: const Color(0xFF8E2F14),
        cremallera: false,
        tras: (d) {
          // Tres patitas a cada lado.
          for (final lado in const [-1.0, 1.0]) {
            for (var i = 0; i < 3; i++) {
              d.tubo(
                [
                  d.cue(lado * 0.50, 0.10 + i * 0.15),
                  d.cue(lado * 0.82, 0.04 + i * 0.15),
                  d.cue(lado * 0.96, 0.28 + i * 0.15),
                ],
                const Color(0xFFE4572E),
                0.016,
              );
            }
          }
        },
        sobreManga: (d, b, i) {
          // Pinza: dos lóbulos sobre la mano.
          final centro = Offset(d.w * b.mx, d.h * b.my);
          final r = d.w * 0.07;
          d.ovalo(
            centro + Offset(0, r * 0.35),
            r * 0.70,
            r * 0.60,
            const Color(0xFFE4572E),
          );
          d.ovalo(
            centro + Offset(-r * 0.45, -r * 0.35),
            r * 0.45,
            r * 0.80,
            const Color(0xFFE4572E),
            giro: -0.35,
          );
          d.ovalo(
            centro + Offset(r * 0.45, -r * 0.35),
            r * 0.45,
            r * 0.80,
            const Color(0xFFE4572E),
            giro: 0.35,
          );
        },
        sobreTorso: (d) {
          for (final (u, v) in const [
            (-0.32, -0.26),
            (0.0, -0.30),
            (0.32, -0.26),
            (-0.18, 0.02),
            (0.18, 0.02),
            (0.0, 0.30),
          ]) {
            d.ovalo(
              d.cue(u, v),
              d.bw(0.12),
              d.bh(0.07),
              const Color(0xFFF08A5D),
              contorno: false,
            );
          }
        },
        sobreCapucha: (d) {
          // Ojos sobre tallos.
          for (final lado in const [-1.0, 1.0]) {
            d.tubo(
              [d.cab(lado * 0.28, -0.60), d.cab(lado * 0.30, -0.88)],
              const Color(0xFFE4572E),
              0.020,
            );
            d.ovalo(
              d.cab(lado * 0.30, -0.94),
              d.hw(0.17),
              d.hh(0.17),
              const Color(0xFFFFFFFF),
            );
            d.punto(
              d.cab(lado * 0.30, -0.93),
              d.w * 0.014,
              const Color(0xFF1F1F1F),
            );
          }
        },
      );
  }
  return null;
}
