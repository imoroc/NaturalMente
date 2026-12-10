part of '../dibujos_natu.dart';

/// Disfraces de plantas, flores y frutos. Devuelve `null` si [id] es de otro tipo.
_EspecMono? _especMonoPlanta(String id) {
  switch (id) {
    case 'encina':
      return _EspecMono(
        principal: const Color(0xFF8B5A2B),
        sombra: const Color(0xFF6B4220),
        luz: const Color(0xFFA8733B),
        puno: const Color(0xFF4F9D3A),
        detalle: const Color(0xFF4A2D12),
        tras: (d) {
          for (final (u, v, g) in const [
            (-0.55, 0.45, 2.4),
            (0.55, 0.45, 0.7),
            (-0.35, 0.62, 2.0),
            (0.35, 0.62, 1.1),
          ]) {
            _hojaDisfraz(
              d,
              d.cue(u, v),
              d.w * 0.075,
              g,
              const Color(0xFF4F9D3A),
              const Color(0xFF2E6B2A),
            );
          }
        },
        bajoCapucha: (d) {
          for (final (u, v, g, c) in const [
            (-0.50, -0.74, -1.0, Color(0xFF4F9D3A)),
            (-0.26, -0.90, -0.5, Color(0xFF3F8A2E)),
            (0.04, -0.94, 0.0, Color(0xFF4F9D3A)),
            (0.32, -0.88, 0.5, Color(0xFF3F8A2E)),
            (0.56, -0.70, 1.0, Color(0xFF4F9D3A)),
          ]) {
            _hojaDisfraz(
              d,
              d.cab(u, v),
              d.hw(0.24),
              g,
              c,
              const Color(0xFF2E6B2A),
            );
          }
        },
        sobreTorso: (d) {
          for (final (u, v) in const [
            (-0.34, -0.18),
            (0.30, -0.08),
            (-0.22, 0.30),
            (0.34, 0.34),
          ]) {
            d.trazo(
              [
                d.cue(u, v - 0.18),
                d.cue(u + 0.05, v),
                d.cue(u - 0.02, v + 0.18),
              ],
              const Color(0xFF5E3A17),
              0.016,
            );
          }
          d.ovalo(
            d.cue(0.04, 0.06),
            d.bw(0.14),
            d.bh(0.17),
            const Color(0xFF5E3A17),
          );
          d.ovalo(
            d.cue(0.04, 0.08),
            d.bw(0.07),
            d.bh(0.09),
            const Color(0xFF3A2410),
            contorno: false,
          );
        },
        sobreCapucha: (d) {
          for (final lado in const [-1.0, 1.0]) {
            d.ovalo(
              d.cab(lado * 0.60, -0.46),
              d.w * 0.026,
              d.w * 0.032,
              const Color(0xFFB07A3C),
            );
            d.ovalo(
              d.cab(lado * 0.60, -0.54),
              d.w * 0.030,
              d.w * 0.016,
              const Color(0xFF7A4B1E),
            );
          }
        },
      );
    case 'helecho':
      return _EspecMono(
        principal: const Color(0xFF3F7D3A),
        sombra: const Color(0xFF2E6129),
        luz: const Color(0xFF6FB064),
        puno: const Color(0xFF7BC96F),
        detalle: const Color(0xFF24501F),
        tras: (d) {
          d.fronda(
            d.cue(-0.45, 0.45),
            -2.3,
            d.w * 0.20,
            const Color(0xFF58B55A),
          );
          d.fronda(d.cue(0.45, 0.45), 2.3, d.w * 0.20, const Color(0xFF58B55A));
        },
        bajoCapucha: (d) {
          d.fronda(d.cab(0, -0.5), 0, d.w * 0.20, const Color(0xFF3F9B4B));
          d.fronda(
            d.cab(-0.1, -0.5),
            -0.8,
            d.w * 0.18,
            const Color(0xFF58B55A),
          );
          d.fronda(d.cab(0.1, -0.5), 0.8, d.w * 0.18, const Color(0xFF58B55A));
        },
        sobreTorso: (d) {
          d.fronda(d.cue(0, 0.52), 0, d.w * 0.30, const Color(0xFF6FB064));
        },
        sobreCapucha: (d) {
          final espiral = <Offset>[
            for (var i = 0; i <= 14; i++)
              d.cab(
                -0.50 + math.cos(i * 0.5) * (0.02 + i * 0.006),
                -0.60 + math.sin(i * 0.5) * (0.02 + i * 0.006),
              ),
          ];
          d.trazo(espiral, const Color(0xFF9AD982), 0.014);
        },
      );
    case 'trigo':
      return _EspecMono(
        principal: const Color(0xFFE9B949),
        sombra: const Color(0xFFC9962B),
        luz: const Color(0xFFF7D77A),
        puno: const Color(0xFF4F9D3A),
        detalle: const Color(0xFF9A6B14),
        tras: (d) {
          for (final (a, b) in const [
            ((-0.50, 0.40), (-1.05, 0.72)),
            ((-0.50, 0.30), (-1.10, 0.38)),
            ((-0.50, 0.50), (-0.92, 0.94)),
          ]) {
            d.tubo(
              [d.cue(a.$1, a.$2), d.cue(b.$1, b.$2)],
              const Color(0xFFE9B949),
              0.020,
            );
          }
        },
        bajoCapucha: (d) {
          d.espiga(d.cab(-0.40, -0.56), -0.70, d.w * 0.17);
          d.espiga(d.cab(-0.20, -0.62), -0.30, d.w * 0.19);
          d.espiga(d.cab(0.0, -0.64), 0.0, d.w * 0.20);
          d.espiga(d.cab(0.20, -0.62), 0.30, d.w * 0.19);
          d.espiga(d.cab(0.40, -0.56), 0.70, d.w * 0.17);
        },
        sobreTorso: (d) {
          for (var i = -2; i <= 2; i++) {
            d.trazo(
              [d.cue(i * 0.22, -0.46), d.cue(i * 0.22, 0.50)],
              const Color(0xFFC9962B),
              0.010,
            );
          }
          d.forma(
            _curvaDisfraz([
              d.cue(-0.62, 0.20),
              d.cue(0, 0.28),
              d.cue(0.62, 0.20),
              d.cue(0.62, 0.38),
              d.cue(0, 0.46),
              d.cue(-0.62, 0.38),
            ]),
            const Color(0xFF4F9D3A),
          );
          d.ovalo(
            d.cue(0, 0.33),
            d.bw(0.12),
            d.bh(0.12),
            const Color(0xFF3F8A2E),
          );
        },
        sobreCapucha: (d) {
          d.trazo(
            [d.cab(-0.60, -0.40), d.cab(0, -0.50), d.cab(0.60, -0.40)],
            const Color(0xFF4F9D3A),
            0.020,
          );
        },
      );
    case 'fresa':
      return _EspecMono(
        principal: const Color(0xFFE63946),
        sombra: const Color(0xFFB92836),
        luz: const Color(0xFFFF7A85),
        puno: const Color(0xFF3FA34D),
        detalle: const Color(0xFF7A1620),
        bajoCapucha: (d) {
          for (final (u, v, g) in const [
            (-0.46, -0.66, -1.1),
            (-0.22, -0.84, -0.5),
            (0.0, -0.90, 0.0),
            (0.22, -0.84, 0.5),
            (0.46, -0.66, 1.1),
          ]) {
            _hojaDisfraz(
              d,
              d.cab(u, v),
              d.hw(0.24),
              g,
              const Color(0xFF3FA34D),
              const Color(0xFF2E7D32),
            );
          }
        },
        sobreTorso: (d) {
          for (final (u, v) in const [
            (-0.34, -0.30),
            (-0.10, -0.34),
            (0.14, -0.30),
            (0.36, -0.24),
            (-0.40, -0.08),
            (-0.16, -0.10),
            (0.08, -0.06),
            (0.32, -0.02),
            (-0.30, 0.16),
            (-0.06, 0.20),
            (0.18, 0.18),
            (0.38, 0.22),
            (-0.18, 0.40),
            (0.08, 0.42),
            (0.28, 0.40),
          ]) {
            d.ovalo(
              d.cue(u, v),
              d.w * 0.011,
              d.w * 0.017,
              const Color(0xFFFFE066),
              contorno: false,
            );
          }
        },
        sobreCapucha: (d) {
          for (final (u, v) in const [
            (-0.46, -0.30),
            (-0.36, -0.54),
            (0.0, -0.62),
            (0.36, -0.54),
            (0.46, -0.30),
          ]) {
            d.ovalo(
              d.cab(u, v),
              d.w * 0.010,
              d.w * 0.016,
              const Color(0xFFFFE066),
              contorno: false,
            );
          }
        },
      );
    case 'margarita':
      return _EspecMono(
        principal: const Color(0xFF6DBE5B),
        sombra: const Color(0xFF4F9D3A),
        luz: const Color(0xFF9AD982),
        puno: const Color(0xFFFFFFFF),
        detalle: const Color(0xFF2E6B2A),
        capucha: const Color(0xFFFFD23F),
        sombraCapucha: const Color(0xFFE0A800),
        tras: (d) {
          for (final lado in const [-1.0, 1.0]) {
            _hojaDisfraz(
              d,
              d.cue(lado * 0.80, 0.30),
              d.w * 0.11,
              lado * -0.6,
              const Color(0xFF4F9D3A),
              const Color(0xFF2E6B2A),
            );
          }
        },
        bajoCapucha: (d) {
          // Dos coronas de pétalos alrededor de toda la cabeza.
          for (final (n, radio, largo, desfase, color) in const [
            (20, 1.00, 0.084, 0.0, Color(0xFFF1F5F9)),
            (20, 0.90, 0.078, 0.5, Color(0xFFFFFFFF)),
          ]) {
            for (var i = 0; i < n; i++) {
              final a = 2 * math.pi * (i + desfase) / n;
              d.ovalo(
                d.cab(math.sin(a) * radio, -math.cos(a) * radio),
                d.w * largo,
                d.w * 0.036,
                color,
                giro: math.atan2(-math.cos(a), math.sin(a)),
              );
            }
          }
        },
        sobreTorso: (d) {
          for (final (u, v) in const [
            (-0.30, -0.10),
            (0.26, 0.10),
            (-0.10, 0.30),
          ]) {
            d.ovalo(
              d.cue(u, v),
              d.bw(0.08),
              d.bh(0.08),
              const Color(0xFFFFD23F),
              contorno: false,
            );
          }
        },
        sobreCapucha: (d) {
          for (final (u, v) in const [
            (-0.30, -0.56),
            (0.0, -0.64),
            (0.30, -0.56),
            (-0.52, -0.30),
            (0.52, -0.30),
          ]) {
            d.punto(d.cab(u, v), d.w * 0.010, const Color(0xFFE0A800));
          }
        },
      );
    case 'platano':
      return _EspecMono(
        principal: const Color(0xFFFFE135),
        sombra: const Color(0xFFE0B800),
        luz: const Color(0xFFFFF176),
        puno: const Color(0xFF6B4423),
        detalle: const Color(0xFF8C6A12),
        bajoCapucha: (d) {
          for (final lado in const [-1.0, 1.0]) {
            d.forma(
              _curvaDisfraz([
                d.cab(lado * 0.10, -0.60),
                d.cab(lado * 0.46, -0.78),
                d.cab(lado * 0.74, -0.98),
                d.cab(lado * 0.66, -0.66),
                d.cab(lado * 0.34, -0.52),
              ]),
              const Color(0xFFFFE135),
            );
          }
          d.forma(
            _curvaDisfraz([
              d.cab(-0.16, -0.58),
              d.cab(-0.12, -0.84),
              d.cab(0.0, -1.0),
              d.cab(0.12, -0.84),
              d.cab(0.16, -0.58),
            ]),
            const Color(0xFFFFEB5C),
          );
          d.ovalo(
            d.cab(0.0, -1.0),
            d.w * 0.020,
            d.w * 0.016,
            const Color(0xFF6B4423),
          );
        },
        sobreTorso: (d) {
          for (final u in const [-0.30, 0.0, 0.30]) {
            d.trazo(
              [d.cue(u, -0.46), d.cue(u + 0.04, 0.0), d.cue(u, 0.50)],
              const Color(0xFFE0B800),
              0.012,
            );
          }
          for (final (u, v) in const [
            (-0.36, -0.12),
            (0.34, 0.12),
            (-0.20, 0.34),
            (0.18, -0.30),
            (0.04, 0.04),
          ]) {
            d.punto(d.cue(u, v), d.w * 0.012, const Color(0xFF8C6A12));
          }
        },
        sobreCapucha: (d) {
          for (final (u, v) in const [
            (-0.40, -0.40),
            (0.40, -0.40),
            (0.0, -0.66),
          ]) {
            d.punto(d.cab(u, v), d.w * 0.010, const Color(0xFF8C6A12));
          }
        },
      );
    case 'sandia':
      return _EspecMono(
        principal: const Color(0xFFE5484D),
        sombra: const Color(0xFFC13438),
        luz: const Color(0xFFFF7A7E),
        puno: const Color(0xFF3E9B3E),
        detalle: const Color(0xFF1F1F1F),
        piernas: const Color(0xFF3E9B3E),
        punoPiernas: const Color(0xFF2A6F2A),
        capucha: const Color(0xFF3E9B3E),
        sombraCapucha: const Color(0xFF2A6F2A),
        cremallera: false,
        sobreTorso: (d) {
          for (final (u, v) in const [
            (-0.34, -0.26),
            (0.30, -0.32),
            (0.0, -0.06),
            (-0.22, 0.14),
            (0.34, 0.08),
          ]) {
            d.ovalo(
              d.cue(u, v),
              d.bw(0.06),
              d.bh(0.09),
              const Color(0xFF1F1F1F),
              giro: 0.3,
              contorno: false,
            );
          }
          // Corteza abajo: franja blanca y verde.
          d.forma(
            _poligonoDisfraz([
              d.cue(-0.70, 0.36),
              d.cue(0.70, 0.36),
              d.cue(0.70, 0.70),
              d.cue(-0.70, 0.70),
            ]),
            const Color(0xFF3E9B3E),
            contorno: false,
          );
          d.trazo(
            [d.cue(-0.70, 0.34), d.cue(0.70, 0.34)],
            const Color(0xFFEAF5D0),
            0.020,
          );
        },
        sobreCapucha: (d) {
          for (final u in const [-0.46, -0.16, 0.16, 0.46]) {
            d.trazo(
              [d.cab(u, -0.74), d.cab(u * 1.20, -0.54)],
              const Color(0xFF2A6F2A),
              0.016,
            );
          }
          for (final lado in const [-1.0, 1.0]) {
            d.trazo(
              [d.cab(lado * 0.68, -0.14), d.cab(lado * 0.64, 0.22)],
              const Color(0xFF2A6F2A),
              0.016,
            );
          }
          d.trazo(
            [d.cab(0, -0.76), d.cab(0.05, -0.92), d.cab(0.15, -0.95)],
            const Color(0xFF6B4423),
            0.018,
          );
        },
      );
    case 'diente_de_leon':
      return _EspecMono(
        principal: const Color(0xFF5CAB3B),
        sombra: const Color(0xFF438A2A),
        luz: const Color(0xFF93D06F),
        puno: const Color(0xFF5CAB3B),
        detalle: const Color(0xFF2F6B1A),
        capucha: const Color(0xFFF4F4FA),
        sombraCapucha: const Color(0xFFDCDCEA),
        cremallera: false,
        bajoCapucha: (d) {
          // La bola de semillas: rayitas finas que acaban en un penacho.
          const gris = Color(0xFFB9B9C9);
          for (var i = 0; i < 28; i++) {
            final a = 2 * math.pi * i / 28;
            final dentro = d.cab(math.cos(a) * 0.60, math.sin(a) * 0.62);
            final fuera = d.cab(math.cos(a) * 0.96, math.sin(a) * 0.98);
            d.trazo([dentro, fuera], gris, 0.014);
            for (var k = -2; k <= 2; k++) {
              final ang = a + k * 0.38;
              d.trazo(
                [
                  fuera,
                  fuera +
                      Offset(
                        math.cos(ang) * d.w * 0.030,
                        math.sin(ang) * d.w * 0.030,
                      ),
                ],
                gris,
                0.005,
              );
            }
            d.ovalo(fuera, d.w * 0.007, d.w * 0.007, const Color(0xFFFFFFFF));
          }
        },
        sobreTorso: (d) {
          // Hojas con dientes, como las del diente de león.
          for (final lado in const [-1.0, 1.0]) {
            d.forma(
              _poligonoDisfraz([
                d.cue(lado * 0.04, 0.50),
                d.cue(lado * 0.20, 0.30),
                d.cue(lado * 0.12, 0.26),
                d.cue(lado * 0.34, 0.08),
                d.cue(lado * 0.24, 0.04),
                d.cue(lado * 0.50, -0.16),
                d.cue(lado * 0.40, -0.20),
                d.cue(lado * 0.62, -0.38),
                d.cue(lado * 0.10, -0.10),
              ]),
              const Color(0xFF93D06F),
              contorno: false,
            );
          }
          d.trazo(
            [d.cue(0, 0.52), d.cue(0, -0.40)],
            const Color(0xFF438A2A),
            0.012,
          );
        },
      );
    case 'arbusto':
      return _EspecMono(
        principal: const Color(0xFF3F8F3A),
        sombra: const Color(0xFF2E6E2C),
        luz: const Color(0xFF74C25B),
        puno: const Color(0xFF8B5A2B),
        detalle: const Color(0xFF2E6E2C),
        piernas: const Color(0xFF8B5A2B),
        punoPiernas: const Color(0xFF6B4423),
        cremallera: false,
        tras: (d) {
          // Un cuerpo de arbusto redondo y gordito detrás del torso.
          for (final (u, v, r) in const [
            (-0.64, 0.04, 0.34),
            (0.64, 0.04, 0.34),
            (-0.52, 0.40, 0.30),
            (0.52, 0.40, 0.30),
            (0.0, 0.56, 0.34),
            (0.0, -0.40, 0.30),
          ]) {
            d.ovalo(
              d.cue(u, v),
              d.bw(r),
              d.bh(r) * 1.1,
              const Color(0xFF3F8F3A),
            );
          }
        },
        bajoCapucha: (d) {
          // Copa redonda de hojas alrededor de la capucha.
          for (var i = 0; i < 9; i++) {
            final a = 2 * math.pi * i / 9;
            d.ovalo(
              d.cab(math.cos(a) * 0.70, math.sin(a) * 0.72),
              d.hw(0.27),
              d.hh(0.27),
              const Color(0xFF3F8F3A),
            );
          }
        },
        sobreTorso: (d) {
          for (final (u, v) in const [
            (-0.34, -0.22),
            (0.30, -0.10),
            (-0.10, 0.22),
            (0.36, 0.30),
          ]) {
            d.ovalo(
              d.cue(u, v),
              d.bw(0.14),
              d.bh(0.10),
              const Color(0xFF74C25B),
              contorno: false,
            );
          }
          for (final (u, v) in const [
            (-0.20, 0.0),
            (0.12, -0.30),
            (0.40, 0.14),
          ]) {
            d.ovalo(
              d.cue(u, v),
              d.bw(0.07),
              d.bh(0.08),
              const Color(0xFFD62839),
            );
          }
        },
        sobreCapucha: (d) {
          _hojaDisfraz(
            d,
            d.cab(-0.30, -0.66),
            d.hw(0.26),
            -0.6,
            const Color(0xFF74C25B),
            const Color(0xFF2E6E2C),
          );
          _hojaDisfraz(
            d,
            d.cab(0.34, -0.62),
            d.hw(0.26),
            0.6,
            const Color(0xFF74C25B),
            const Color(0xFF2E6E2C),
          );
          for (final (u, v) in const [
            (-0.58, -0.40),
            (0.50, -0.56),
            (0.66, 0.14),
            (-0.66, 0.22),
          ]) {
            d.ovalo(
              d.cab(u, v),
              d.hw(0.08),
              d.hh(0.08),
              const Color(0xFFD62839),
            );
          }
        },
      );
    case 'cactus':
      return _EspecMono(
        principal: const Color(0xFF3F9F6A),
        sombra: const Color(0xFF2C7A4E),
        luz: const Color(0xFF7FD3A0),
        puno: const Color(0xFF3F9F6A),
        detalle: const Color(0xFFF5E6A0),
        piernas: const Color(0xFFC8693A),
        punoPiernas: const Color(0xFFE08A57),
        cremallera: false,
        sobreTorso: (d) {
          for (final u in const [-0.34, 0.0, 0.34]) {
            d.trazo(
              [d.cue(u, -0.46), d.cue(u * 1.1, 0.04), d.cue(u, 0.52)],
              const Color(0xFF2C7A4E),
              0.012,
            );
          }
          for (final (u, v) in const [
            (-0.17, -0.30),
            (0.17, -0.18),
            (-0.17, 0.08),
            (0.17, 0.22),
            (0.0, 0.40),
            (-0.48, 0.30),
            (0.48, -0.30),
          ]) {
            d.trazo(
              [d.cue(u - 0.04, v - 0.03), d.cue(u + 0.04, v + 0.03)],
              const Color(0xFFF5E6A0),
              0.010,
            );
            d.trazo(
              [d.cue(u - 0.04, v + 0.03), d.cue(u + 0.04, v - 0.03)],
              const Color(0xFFF5E6A0),
              0.010,
            );
          }
        },
        sobreCapucha: (d) {
          for (final u in const [-0.40, 0.0, 0.40]) {
            d.trazo(
              [d.cab(u, -0.70), d.cab(u * 1.4, -0.50)],
              const Color(0xFF2C7A4E),
              0.012,
            );
          }
          // Flor rosa en lo alto.
          final c = d.cab(0.38, -0.78);
          for (var i = 0; i < 5; i++) {
            final a = -math.pi / 2 + 2 * math.pi * i / 5;
            d.ovalo(
              c + Offset(math.cos(a) * d.w * 0.038, math.sin(a) * d.w * 0.038),
              d.w * 0.034,
              d.w * 0.022,
              const Color(0xFFF06292),
              giro: a,
            );
          }
          d.punto(c, d.w * 0.016, const Color(0xFFF2C21B));
        },
      );
    case 'zanahoria':
      return _EspecMono(
        principal: const Color(0xFFF08A1E),
        sombra: const Color(0xFFD06A0B),
        luz: const Color(0xFFFFB45A),
        puno: const Color(0xFFFFD08A),
        detalle: const Color(0xFFD06A0B),
        cremallera: false,
        sinCapucha: true,
        bajoCapucha: (d) {
          // Penacho de hojas verdes.
          d.fronda(d.cab(0.0, -0.46), 0.0, d.w * 0.30, const Color(0xFF4FA64A));
          d.fronda(
            d.cab(-0.10, -0.44),
            -0.55,
            d.w * 0.26,
            const Color(0xFF5CBB55),
          );
          d.fronda(
            d.cab(0.10, -0.44),
            0.55,
            d.w * 0.26,
            const Color(0xFF5CBB55),
          );
        },
        sobreTorso: (d) {
          for (final v in const [-0.30, -0.10, 0.10, 0.30, 0.48]) {
            d.trazo(
              [d.cue(-0.46, v), d.cue(-0.30, v + 0.03)],
              const Color(0xFFD06A0B),
              0.010,
            );
            d.trazo(
              [d.cue(0.30, v + 0.04), d.cue(0.46, v)],
              const Color(0xFFD06A0B),
              0.010,
            );
          }
          d.ovalo(
            d.cue(-0.30, -0.28),
            d.bw(0.06),
            d.bh(0.20),
            const Color(0xFFFFB45A),
            giro: 0.3,
            contorno: false,
          );
        },
      );
  }
  return null;
}
