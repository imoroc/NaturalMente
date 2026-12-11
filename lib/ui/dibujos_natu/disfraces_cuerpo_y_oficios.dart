part of '../dibujos_natu.dart';

/// Disfraces de órganos y partes del cuerpo. Devuelve `null` si [id] es de otro tipo.
_EspecMono? _especMonoCuerpo(String id) {
  switch (id) {
    case 'pulmones':
      return _EspecMono(
        principal: const Color(0xFFF28B9B),
        sombra: const Color(0xFFD96A7C),
        luz: const Color(0xFFFFB3BF),
        puno: const Color(0xFFFFC8D0),
        detalle: const Color(0xFFB84A5E),
        bajoCapucha: (d) {
          for (final lado in const [-1.0, 1.0]) {
            d.ovalo(
              d.cab(lado * 0.66, -0.34),
              d.hw(0.20),
              d.hh(0.36),
              const Color(0xFFF28B9B),
              giro: lado * 0.35,
            );
            d.trazo(
              [
                d.cab(lado * 0.60, -0.56),
                d.cab(lado * 0.66, -0.34),
                d.cab(lado * 0.72, -0.14),
              ],
              const Color(0xFFFFC8D0),
              0.010,
            );
          }
          d.tubo(
            [d.cab(0, -0.60), d.cab(0, -0.96)],
            const Color(0xFFFFC8D0),
            0.046,
          );
          for (var i = 0; i < 4; i++) {
            d.trazo(
              [d.cab(-0.07, -0.68 - i * 0.07), d.cab(0.07, -0.68 - i * 0.07)],
              const Color(0xFFE08A98),
              0.010,
            );
          }
        },
        sobreTorso: (d) {
          for (final lado in const [-1.0, 1.0]) {
            d.forma(
              _curvaDisfraz([
                d.cue(lado * 0.07, -0.44),
                d.cue(lado * 0.52, -0.40),
                d.cue(lado * 0.58, 0.10),
                d.cue(lado * 0.44, 0.46),
                d.cue(lado * 0.07, 0.40),
              ]),
              const Color(0xFFF7A1AE),
            );
            d.trazo(
              [
                d.cue(lado * 0.10, -0.30),
                d.cue(lado * 0.28, -0.10),
                d.cue(lado * 0.40, 0.08),
              ],
              const Color(0xFFFFD6DB),
              0.016,
            );
            d.trazo(
              [d.cue(lado * 0.28, -0.10), d.cue(lado * 0.30, 0.20)],
              const Color(0xFFFFD6DB),
              0.012,
            );
          }
          d.tubo(
            [d.cue(0, -0.50), d.cue(0, -0.08)],
            const Color(0xFFFFC8D0),
            0.034,
          );
        },
      );
    case 'esqueleto':
      return _EspecMono(
        principal: const Color(0xFF1F2937),
        sombra: const Color(0xFF111827),
        luz: const Color(0xFF374151),
        puno: const Color(0xFFF4F1E4),
        detalle: const Color(0xFFF4F1E4),
        capucha: const Color(0xFFF4F1E4),
        sombraCapucha: const Color(0xFFD8D3BC),
        cremallera: false,
        sobreTorso: (d) {
          d.trazo(
            [d.cue(0, -0.46), d.cue(0, 0.20)],
            const Color(0xFFF4F1E4),
            0.024,
          );
          for (var i = 0; i < 5; i++) {
            d.punto(
              d.cue(0, -0.40 + i * 0.12),
              d.w * 0.014,
              const Color(0xFFF4F1E4),
            );
          }
          for (final v in const [-0.32, -0.14, 0.04, 0.22]) {
            for (final lado in const [-1.0, 1.0]) {
              d.trazo(
                [
                  d.cue(lado * 0.04, v),
                  d.cue(lado * 0.34, v - 0.04),
                  d.cue(lado * 0.46, v + 0.10),
                ],
                const Color(0xFFF4F1E4),
                0.020,
              );
            }
          }
          d.ovalo(
            d.cue(0, 0.40),
            d.bw(0.34),
            d.bh(0.14),
            const Color(0xFFF4F1E4),
          );
          d.punto(d.cue(-0.10, 0.40), d.w * 0.012, const Color(0xFF1F2937));
          d.punto(d.cue(0.10, 0.40), d.w * 0.012, const Color(0xFF1F2937));
        },
        sobreCapucha: (d) {
          d.hueso(d.cab(-0.34, -0.96), d.cab(0.34, -0.62));
          d.hueso(d.cab(0.34, -0.96), d.cab(-0.34, -0.62));
          d.trazo(
            [d.cab(0, -0.74), d.cab(0.04, -0.60), d.cab(-0.02, -0.46)],
            const Color(0xFF8A8570),
            0.010,
          );
        },
      );
    case 'corazon':
      return _EspecMono(
        principal: const Color(0xFFE63946),
        sombra: const Color(0xFFB92836),
        luz: const Color(0xFFFF7A85),
        puno: const Color(0xFFFFB3B9),
        detalle: const Color(0xFF7A1620),
        bajoCapucha: (d) {
          d.tubo(
            [d.cab(-0.10, -0.62), d.cab(-0.20, -0.92), d.cab(-0.50, -0.88)],
            const Color(0xFFD62839),
            0.030,
          );
          d.tubo(
            [d.cab(0.12, -0.62), d.cab(0.22, -0.90), d.cab(0.48, -0.84)],
            const Color(0xFF3A86FF),
            0.030,
          );
          d.tubo(
            [d.cab(0.0, -0.64), d.cab(0.0, -0.86)],
            const Color(0xFFD62839),
            0.022,
          );
        },
        sobreTorso: (d) {
          d.forma(
            d.corazonPath(d.cue(0, 0.0), d.w * 0.16),
            const Color(0xFFF2545F),
          );
          d.trazo(
            [
              d.cue(-0.56, 0.08),
              d.cue(-0.26, 0.08),
              d.cue(-0.14, -0.20),
              d.cue(0.0, 0.28),
              d.cue(0.12, -0.04),
              d.cue(0.56, 0.08),
            ],
            const Color(0xFFFFFFFF),
            0.014,
          );
        },
        sobreCapucha: (d) {
          d.forma(
            d.corazonPath(d.cab(0, -0.58), d.w * 0.045),
            const Color(0xFFFF7A85),
          );
        },
      );
    case 'cerebro':
      return _EspecMono(
        principal: const Color(0xFFC8A2E8),
        sombra: const Color(0xFFA27BCB),
        luz: const Color(0xFFE6D0F7),
        puno: const Color(0xFFFFD60A),
        detalle: const Color(0xFF6B3FA0),
        capucha: const Color(0xFFF4A6C0),
        sombraCapucha: const Color(0xFFD1779A),
        bajoCapucha: (d) {
          d.forma(
            _curvaDisfraz([
              d.cab(-0.66, -0.30),
              d.cab(-0.70, -0.70),
              d.cab(-0.36, -0.96),
              d.cab(0.10, -1.0),
              d.cab(0.50, -0.90),
              d.cab(0.72, -0.60),
              d.cab(0.66, -0.30),
            ]),
            const Color(0xFFF4A6C0),
          );
        },
        sobreTorso: (d) {
          const nodos = [
            (-0.30, -0.20),
            (0.30, -0.26),
            (0.0, 0.0),
            (-0.28, 0.24),
            (0.32, 0.20),
          ];
          for (final (a, b) in const [(0, 2), (1, 2), (2, 3), (2, 4), (0, 1)]) {
            d.trazo(
              [
                d.cue(nodos[a].$1, nodos[a].$2),
                d.cue(nodos[b].$1, nodos[b].$2),
              ],
              const Color(0xFFFFD60A),
              0.012,
            );
          }
          for (final (u, v) in nodos) {
            d.ovalo(
              d.cue(u, v),
              d.w * 0.020,
              d.w * 0.020,
              const Color(0xFFFFD60A),
            );
          }
        },
        sobreCapucha: (d) {
          for (final (u, v) in const [
            (-0.32, -0.62),
            (0.0, -0.72),
            (0.32, -0.60),
          ]) {
            d.trazo(
              [
                d.cab(u - 0.14, v + 0.06),
                d.cab(u, v - 0.06),
                d.cab(u + 0.14, v + 0.06),
              ],
              const Color(0xFFC96F93),
              0.014,
            );
          }
          d.trazo(
            [d.cab(0, -0.90), d.cab(0.02, -0.60)],
            const Color(0xFFC96F93),
            0.012,
          );
        },
      );
    case 'ojo':
      return _EspecMono(
        principal: const Color(0xFFF8F8F8),
        sombra: const Color(0xFFE1E4EA),
        luz: const Color(0xFFFFFFFF),
        puno: const Color(0xFFF2B8A0),
        detalle: const Color(0xFFD94B4B),
        piernas: const Color(0xFFF2B8A0),
        punoPiernas: const Color(0xFFD9917A),
        cremallera: false,
        tras: (d) {
          // Nervio óptico.
          d.tubo(
            [d.cue(-0.40, 0.50), d.cue(-0.78, 0.76), d.cue(-0.98, 0.54)],
            const Color(0xFFF1D77A),
            0.040,
          );
        },
        sobreTorso: (d) {
          for (final pts in [
            [d.cue(-0.58, -0.24), d.cue(-0.42, -0.08), d.cue(-0.30, 0.0)],
            [d.cue(0.58, 0.30), d.cue(0.42, 0.14), d.cue(0.30, 0.06)],
            [d.cue(-0.46, 0.38), d.cue(-0.34, 0.26), d.cue(-0.28, 0.16)],
          ]) {
            d.trazo(pts, const Color(0xFFD94B4B), 0.008);
          }
          d.ovalo(
            d.cue(0.0, 0.04),
            d.bw(0.42),
            d.bh(0.44),
            const Color(0xFF3E8ED0),
          );
          d.ovalo(
            d.cue(0.0, 0.04),
            d.bw(0.30),
            d.bh(0.32),
            const Color(0xFF2A5F9E),
            contorno: false,
          );
          d.ovalo(
            d.cue(0.0, 0.04),
            d.bw(0.16),
            d.bh(0.17),
            const Color(0xFF111827),
            contorno: false,
          );
          d.punto(d.cue(-0.09, -0.07), d.w * 0.013, const Color(0xFFFFFFFF));
        },
        sobreCapucha: (d) {
          // Pestañas y una venita.
          for (var t = 0; t <= 8; t++) {
            final ang = math.pi + math.pi * t / 8;
            d.trazo(
              [
                d.cab(math.cos(ang) * 0.74, math.sin(ang) * 0.78),
                d.cab(math.cos(ang) * 0.94, math.sin(ang) * 1.00),
              ],
              const Color(0xFF3B2314),
              0.014,
            );
          }
          d.trazo(
            [d.cab(0.56, -0.40), d.cab(0.46, -0.24), d.cab(0.40, -0.12)],
            const Color(0xFFD94B4B),
            0.008,
          );
        },
      );
    case 'musculos':
      return _EspecMono(
        principal: const Color(0xFFC2453F),
        sombra: const Color(0xFF9C2F2B),
        luz: const Color(0xFFE8736B),
        puno: const Color(0xFFF1E6D8),
        detalle: const Color(0xFF7E221F),
        cremallera: false,
        sinCapucha: true,
        bajoCapucha: (d) {
          d.gorro(const Color(0xFFC2453F));
          for (final u in const [-0.30, -0.10, 0.10, 0.30]) {
            d.trazo(
              [d.cab(u * 1.4, -0.56), d.cab(u * 1.1, -0.40)],
              const Color(0xFF7E221F),
              0.008,
            );
          }
        },
        sobreManga: (d, b, i) {
          // Bíceps abultado a mitad del brazo.
          final medio = Offset(
            d.w * (0.25 * b.hx + 0.5 * b.cx + 0.25 * b.mx),
            d.h * (0.25 * b.hy + 0.5 * b.cy + 0.25 * b.my),
          );
          final giro = math.atan2(b.my - b.hy, b.mx - b.hx);
          d.ovalo(
            medio,
            d.w * 0.075,
            d.w * 0.055,
            const Color(0xFFD65A52),
            giro: giro,
          );
          d.trazo(
            [
              medio +
                  Offset(
                    -d.w * 0.04 * math.cos(giro),
                    -d.w * 0.04 * math.sin(giro),
                  ),
              medio +
                  Offset(
                    d.w * 0.04 * math.cos(giro),
                    d.w * 0.04 * math.sin(giro),
                  ),
            ],
            const Color(0xFF7E221F),
            0.008,
          );
        },
        sobreTorso: (d) {
          // Pectorales, fibras y abdominales.
          for (final lado in const [-1.0, 1.0]) {
            d.forma(
              _curvaDisfraz([
                d.cue(lado * 0.52, -0.40),
                d.cue(lado * 0.04, -0.42),
                d.cue(lado * 0.03, -0.06),
                d.cue(lado * 0.28, 0.02),
                d.cue(lado * 0.52, -0.10),
              ]),
              const Color(0xFFD65A52),
            );
            d.trazo(
              [
                d.cue(lado * 0.44, -0.30),
                d.cue(lado * 0.20, -0.20),
                d.cue(lado * 0.08, -0.14),
              ],
              const Color(0xFF9C2F2B),
              0.008,
            );
          }
          d.trazo(
            [d.cue(0, 0.0), d.cue(0, 0.54)],
            const Color(0xFF7E221F),
            0.010,
          );
          for (var fila = 0; fila < 3; fila++) {
            for (final u in const [-0.15, 0.15]) {
              d.ovalo(
                d.cue(u, 0.14 + fila * 0.17),
                d.bw(0.12),
                d.bh(0.07),
                const Color(0xFFD65A52),
              );
            }
          }
        },
      );
    case 'oreja':
      return _EspecMono(
        principal: const Color(0xFFF2B8A0),
        sombra: const Color(0xFFD9917A),
        luz: const Color(0xFFFAD2C0),
        puno: const Color(0xFFF2B8A0),
        detalle: const Color(0xFFB8644C),
        cremallera: false,
        bajoCapucha: (d) {
          // Dos orejas enormes a los lados de la cabeza.
          for (final lado in const [-1.0, 1.0]) {
            d.forma(
              _curvaDisfraz([
                d.cab(lado * 0.58, -0.36),
                d.cab(lado * 0.88, -0.52),
                d.cab(lado * 1.06, -0.16),
                d.cab(lado * 0.98, 0.26),
                d.cab(lado * 0.72, 0.32),
                d.cab(lado * 0.62, 0.0),
              ]),
              const Color(0xFFF2B8A0),
            );
            d.trazo(
              [
                d.cab(lado * 0.72, -0.26),
                d.cab(lado * 0.90, -0.24),
                d.cab(lado * 0.88, 0.10),
                d.cab(lado * 0.74, 0.14),
              ],
              const Color(0xFFB8644C),
              0.010,
            );
          }
        },
        sobreTorso: (d) {
          // Una oreja grande dibujada en el pecho.
          d.trazo(
            [
              d.cue(0.30, -0.30),
              d.cue(0.05, -0.40),
              d.cue(-0.26, -0.22),
              d.cue(-0.32, 0.14),
              d.cue(-0.10, 0.40),
              d.cue(0.22, 0.36),
            ],
            const Color(0xFFB8644C),
            0.018,
          );
          d.trazo(
            [
              d.cue(0.16, -0.14),
              d.cue(-0.02, -0.20),
              d.cue(-0.16, -0.06),
              d.cue(-0.12, 0.20),
              d.cue(0.08, 0.24),
            ],
            const Color(0xFFD9917A),
            0.014,
          );
          d.ovalo(
            d.cue(0.12, 0.04),
            d.bw(0.07),
            d.bh(0.10),
            const Color(0xFFD9917A),
            contorno: false,
          );
        },
      );
  }
  return null;
}

/// Disfraces de oficios. Devuelve `null` si [id] es de otro tipo.
_EspecMono? _especMonoOficio(String id) {
  switch (id) {
    case 'doctor':
      return _EspecMono(
        principal: const Color(0xFFF8FAFC),
        sombra: const Color(0xFFD5DEE8),
        luz: const Color(0xFFFFFFFF),
        puno: const Color(0xFF2A9D8F),
        detalle: const Color(0xFF64748B),
        piernas: const Color(0xFF2A9D8F),
        punoPiernas: const Color(0xFFE6F4F1),
        capucha: const Color(0xFF2A9D8F),
        sombraCapucha: const Color(0xFF1F7A6F),
        cremallera: false,
        sinCapucha: true,
        bajoCapucha: (d) {
          d.forma(
            _curvaDisfraz([
              d.cab(-0.52, -0.12),
              d.cab(-0.50, -0.40),
              d.cab(-0.30, -0.62),
              d.cab(0, -0.70),
              d.cab(0.30, -0.62),
              d.cab(0.50, -0.40),
              d.cab(0.52, -0.12),
              d.cab(0.30, -0.28),
              d.cab(0, -0.34),
              d.cab(-0.30, -0.28),
            ]),
            const Color(0xFF2A9D8F),
          );
        },
        sobreTorso: (d) {
          final w = d.w;
          d.forma(
            _poligonoDisfraz([
              d.cue(-0.17, -0.52),
              d.cue(0.17, -0.52),
              d.cue(0.11, 0.56),
              d.cue(-0.11, 0.56),
            ]),
            const Color(0xFF2A9D8F),
          );
          for (final lado in const [-1.0, 1.0]) {
            d.forma(
              _poligonoDisfraz([
                d.cue(lado * 0.36, -0.50),
                d.cue(lado * 0.17, -0.52),
                d.cue(lado * 0.08, -0.04),
              ]),
              const Color(0xFFEFF3F8),
            );
            d.forma(
              _poligonoDisfraz([
                d.cue(lado * 0.52, 0.14),
                d.cue(lado * 0.24, 0.14),
                d.cue(lado * 0.24, 0.40),
                d.cue(lado * 0.52, 0.40),
              ]),
              const Color(0xFFEFF3F8),
            );
          }
          d.trazo(
            [d.cue(-0.40, 0.04), d.cue(-0.38, 0.20)],
            const Color(0xFF3A86FF),
            0.014,
          );
          d.forma(
            _poligonoDisfraz([
              d.cue(0.24, -0.24),
              d.cue(0.46, -0.24),
              d.cue(0.46, -0.08),
              d.cue(0.24, -0.08),
            ]),
            const Color(0xFFFFFFFF),
          );
          d.trazo(
            [d.cue(0.28, -0.16), d.cue(0.42, -0.16)],
            const Color(0xFF94A3B8),
            0.010,
          );
          d.tubo(
            [
              d.cue(-0.30, -0.48),
              d.cue(-0.36, -0.14),
              d.cue(-0.20, 0.10),
              d.cue(-0.10, 0.10),
            ],
            const Color(0xFF475569),
            0.012,
          );
          d.ovalo(
            d.cue(-0.08, 0.12),
            w * 0.026,
            w * 0.026,
            const Color(0xFFCBD5E1),
          );
        },
        sobreCapucha: (d) {
          d.trazo(
            [d.cab(-0.46, -0.36), d.cab(0.0, -0.42), d.cab(0.46, -0.36)],
            const Color(0xFF1F7A6F),
            0.012,
          );
          d.ovalo(
            d.cab(-0.22, -0.52),
            d.hw(0.13),
            d.hh(0.13),
            const Color(0xFFCBD5E1),
          );
          d.punto(d.cab(-0.22, -0.52), d.w * 0.012, const Color(0xFF475569));
          d.ovalo(
            d.cab(0.22, -0.52),
            d.hw(0.13),
            d.hh(0.13),
            const Color(0xFFFFFFFF),
          );
          d.trazo(
            [d.cab(0.22, -0.58), d.cab(0.22, -0.46)],
            const Color(0xFFD62828),
            0.016,
          );
          d.trazo(
            [d.cab(0.16, -0.52), d.cab(0.28, -0.52)],
            const Color(0xFFD62828),
            0.016,
          );
        },
      );
    case 'futbolista':
      return _EspecMono(
        principal: const Color(0xFFD62828),
        sombra: const Color(0xFFA81C1C),
        luz: const Color(0xFFEF5350),
        puno: const Color(0xFFFFFFFF),
        detalle: const Color(0xFFFFFFFF),
        piernas: const Color(0xFF1D3F8A),
        punoPiernas: const Color(0xFFFFFFFF),
        cremallera: false,
        sinCapucha: true,
        sobreTorso: (d) {
          for (final u in const [-0.30, 0.0, 0.30]) {
            d.trazo(
              [d.cue(u, -0.46), d.cue(u, 0.50)],
              const Color(0xFFFFFFFF),
              0.034,
            );
          }
          d.forma(
            _poligonoDisfraz([
              d.cue(-0.20, -0.52),
              d.cue(0.20, -0.52),
              d.cue(0, -0.30),
            ]),
            const Color(0xFFFFFFFF),
          );
          d.numero('10', d.cue(0, 0.14), d.w * 0.15, const Color(0xFFFFFFFF));
        },
        sobreCapucha: (d) {
          d.forma(
            _curvaDisfraz([
              d.cab(-0.52, -0.30),
              d.cab(-0.25, -0.40),
              d.cab(0, -0.42),
              d.cab(0.25, -0.40),
              d.cab(0.52, -0.30),
              d.cab(0.52, -0.16),
              d.cab(0.25, -0.26),
              d.cab(0, -0.28),
              d.cab(-0.25, -0.26),
              d.cab(-0.52, -0.16),
            ]),
            const Color(0xFFD62828),
          );
          d.trazo(
            [d.cab(-0.40, -0.30), d.cab(0, -0.37), d.cab(0.40, -0.30)],
            const Color(0xFFFFFFFF),
            0.010,
          );
        },
      );
    case 'profe':
      return _EspecMono(
        principal: const Color(0xFF3D5A80),
        sombra: const Color(0xFF2B4466),
        luz: const Color(0xFF5F7FA8),
        puno: const Color(0xFFFFFFFF),
        detalle: const Color(0xFF2B4466),
        piernas: const Color(0xFF4B5563),
        punoPiernas: const Color(0xFF1F2937),
        cremallera: false,
        sinCapucha: true,
        bajoCapucha: (d) {
          d.gorro(const Color(0xFFB8B8C8), bajo: 0.40);
        },
        sobreTorso: (d) {
          d.forma(
            _poligonoDisfraz([
              d.cue(-0.28, -0.52),
              d.cue(0.28, -0.52),
              d.cue(0.0, -0.06),
            ]),
            const Color(0xFFFFFFFF),
          );
          d.forma(
            _poligonoDisfraz([
              d.cue(-0.06, -0.34),
              d.cue(0.06, -0.34),
              d.cue(0.11, 0.22),
              d.cue(0, 0.36),
              d.cue(-0.11, 0.22),
            ]),
            const Color(0xFFD62828),
          );
          d.forma(
            _poligonoDisfraz([
              d.cue(0.24, 0.10),
              d.cue(0.48, 0.10),
              d.cue(0.48, 0.34),
              d.cue(0.24, 0.34),
            ]),
            const Color(0xFF2F4A6B),
          );
          d.trazo(
            [d.cue(0.30, 0.04), d.cue(0.30, 0.18)],
            const Color(0xFFFFFFFF),
            0.012,
          );
        },
        sobreCapucha: (d) {
          for (final lado in const [-1.0, 1.0]) {
            d.aro(
              d.cab(0.025 + lado * 0.19, -0.09),
              d.hw(0.16),
              d.hh(0.17),
              const Color(0xFF334155),
            );
          }
          d.trazo(
            [d.cab(-0.005, -0.09), d.cab(0.055, -0.09)],
            const Color(0xFF334155),
            0.014,
          );
        },
      );
    case 'policia':
      return _EspecMono(
        principal: const Color(0xFF1F3A5F),
        sombra: const Color(0xFF152A47),
        luz: const Color(0xFF3F5F8F),
        puno: const Color(0xFF111827),
        detalle: const Color(0xFFF2C94C),
        piernas: const Color(0xFF1F3A5F),
        punoPiernas: const Color(0xFF111827),
        cremallera: false,
        sinCapucha: true,
        sobreTorso: (d) {
          // Camisa con corbata, placa, cinturón y bolsillo.
          d.forma(
            _poligonoDisfraz([
              d.cue(-0.24, -0.52),
              d.cue(0.24, -0.52),
              d.cue(0.0, -0.10),
            ]),
            const Color(0xFFF2F2F2),
          );
          d.forma(
            _poligonoDisfraz([
              d.cue(-0.05, -0.40),
              d.cue(0.05, -0.40),
              d.cue(0.08, 0.12),
              d.cue(0, 0.20),
              d.cue(-0.08, 0.12),
            ]),
            const Color(0xFF111827),
          );
          d.forma(
            _poligonoDisfraz([
              d.cue(-0.46, -0.24),
              d.cue(-0.26, -0.24),
              d.cue(-0.28, -0.02),
              d.cue(-0.36, 0.06),
              d.cue(-0.44, -0.02),
            ]),
            const Color(0xFFF2C94C),
          );
          d.forma(
            _poligonoDisfraz([
              d.cue(-0.64, 0.30),
              d.cue(0.64, 0.30),
              d.cue(0.64, 0.42),
              d.cue(-0.64, 0.42),
            ]),
            const Color(0xFF111827),
          );
          d.forma(
            _poligonoDisfraz([
              d.cue(-0.07, 0.29),
              d.cue(0.07, 0.29),
              d.cue(0.07, 0.43),
              d.cue(-0.07, 0.43),
            ]),
            const Color(0xFFF2C94C),
          );
          d.forma(
            _poligonoDisfraz([
              d.cue(0.22, -0.20),
              d.cue(0.46, -0.20),
              d.cue(0.46, 0.0),
              d.cue(0.22, 0.0),
            ]),
            const Color(0xFF152A47),
          );
        },
        sobreCapucha: (d) {
          // Gorra de policía: copa, banda, visera y placa.
          d.forma(
            _curvaDisfraz([
              d.cab(-0.56, -0.22),
              d.cab(-0.58, -0.50),
              d.cab(-0.40, -0.70),
              d.cab(0.0, -0.76),
              d.cab(0.40, -0.70),
              d.cab(0.58, -0.50),
              d.cab(0.56, -0.22),
              d.cab(0.0, -0.28),
            ]),
            const Color(0xFF1F3A5F),
          );
          d.trazo(
            [d.cab(-0.55, -0.25), d.cab(0.0, -0.31), d.cab(0.55, -0.25)],
            const Color(0xFF111827),
            0.034,
          );
          d.forma(
            _curvaDisfraz([
              d.cab(-0.38, -0.26),
              d.cab(0.0, -0.17),
              d.cab(0.38, -0.26),
              d.cab(0.30, -0.34),
              d.cab(0.0, -0.40),
              d.cab(-0.30, -0.34),
            ]),
            const Color(0xFF111827),
          );
          d.forma(
            _poligonoDisfraz([
              d.cab(-0.09, -0.62),
              d.cab(0.09, -0.62),
              d.cab(0.08, -0.46),
              d.cab(0, -0.40),
              d.cab(-0.08, -0.46),
            ]),
            const Color(0xFFF2C94C),
          );
        },
      );
  }
  return null;
}
