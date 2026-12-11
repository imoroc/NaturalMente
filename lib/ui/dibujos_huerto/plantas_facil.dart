part of '../dibujos_huerto.dart';

/// Trazos de las plantas del nivel fácil, o `null` si [planta] es de otro.
List<_Trazo>? _trazosPlantaFacil(String planta) {
  switch (planta) {
    case 'zanahoria':
      final eje = _suave(const [
        Offset(150, 190),
        Offset(152, 232),
        Offset(148, 272),
        Offset(151, 308),
      ]);
      double w(double t) =>
          1.2 + 21 * math.pow(1 - t, .8) * math.min(1, .72 + t * 6);
      return [
        // Pelillos finos a los lados de la raíz.
        for (final (t, lado) in [
          (.3, -1.0),
          (.42, 1.0),
          (.55, -1.0),
          (.68, 1.0),
          (.8, -1.0),
        ])
          () {
            final (p, _) = _sobre(eje, t);
            final borde = p + Offset(lado * w(t) * .9, 0);
            return _Trazo(
              ParteHuerto.raiz,
              _rama(
                [
                  borde,
                  borde + Offset(lado * 8, 4),
                  borde + Offset(lado * 13, 10),
                ],
                1.3,
                .5,
              ),
              const Color(0xFFF2C79A),
            );
          }(),
        _Trazo(
          ParteHuerto.raiz,
          _cinta(eje, w),
          const Color(0xFFF97316),
          borde: const Color(0xFFB45309),
          cosecha: true,
          redondo: true,
          lineas: [
            for (final (t, lado) in [
              (.18, -1.0),
              (.28, 1.0),
              (.4, -1.0),
              (.52, 1.0),
              (.63, -1.0),
              (.75, 1.0),
            ])
              () {
                final (p, _) = _sobre(eje, t);
                return [
                  p + Offset(lado * w(t), 0),
                  p + Offset(lado * w(t) * .35, 2.5),
                ];
              }(),
          ],
          colorLineas: const Color(0xFFC2410C),
          grosorLineas: 1.5,
        ),
        // El penacho: tallitos largos con hojas muy recortadas.
        for (final (ang, largo) in [
          (-1.05, 78.0),
          (-.68, 100.0),
          (-.32, 116.0),
          (0.0, 124.0),
          (.32, 114.0),
          (.66, 98.0),
          (1.02, 80.0),
        ])
          ..._hojaCompuesta(
            [
              const Offset(150, 192),
              _polar(const Offset(150, 192), ang * .55, largo * .45),
              _polar(const Offset(150, 192), ang, largo),
            ],
            ang.abs() > .5 ? const Color(0xFF3E9443) : const Color(0xFF2E8B3E),
            hojuela: 13,
            pares: 4,
            perfil: _dentada(_ovada, 4, .4),
            venas: 0,
            abre: .95,
          ),
      ];
    case 'lechuga':
      const centro = Offset(150, 198);
      return [
        ..._raices(const Offset(150, 206), largo: 56),
        _Trazo(
          ParteHuerto.tallo,
          _ovalo(150, 202, 30, 12),
          const Color(0xFFE2EFB0),
        ),
        // Un corro de hojas: las de fuera, oscuras y abiertas; las de dentro,
        // tiernas y recogidas.
        for (final (ang, largo, ancho, color) in [
          (-1.42, 96.0, 32.0, const Color(0xFF4D8B1F)),
          (1.42, 96.0, 32.0, const Color(0xFF4D8B1F)),
          (-1.05, 100.0, 38.0, const Color(0xFF5E9E22)),
          (1.05, 100.0, 38.0, const Color(0xFF5E9E22)),
          (-.66, 96.0, 40.0, const Color(0xFF74B52A)),
          (.66, 96.0, 40.0, const Color(0xFF74B52A)),
          (-.3, 88.0, 38.0, const Color(0xFF8DC834)),
          (.3, 88.0, 38.0, const Color(0xFF8DC834)),
          (0.0, 74.0, 34.0, const Color(0xFFB4DE5A)),
          (-.12, 54.0, 24.0, const Color(0xFFDDF2A0)),
          (.12, 54.0, 24.0, const Color(0xFFDDF2A0)),
        ])
          _lamina(
            ParteHuerto.hoja,
            [
              centro,
              _polar(centro, ang * .75, largo * .5) + const Offset(0, -4),
              _polar(centro, ang, largo),
            ],
            ancho,
            color,
            perfil: _ondulada(_redondeada, 11, .07),
            angulo: 1.0,
            cosecha: true,
          ),
      ];
    case 'tomatera':
      return [
        ..._raices(const Offset(150, 204)),
        // La caña que la sujeta, con su atadura.
        _Trazo(
          null,
          _tramo(const Offset(178, 214), const Offset(178, 24), 5),
          const Color(0xFFCDA76A),
        ),
        _Trazo(
          ParteHuerto.tallo,
          _rama(
            const [
              Offset(150, 200),
              Offset(147, 156),
              Offset(154, 110),
              Offset(150, 64),
              Offset(153, 34),
            ],
            8,
            4,
          ),
          _tallo,
        ),
        _Trazo(
          ParteHuerto.tallo,
          _rama(
            const [Offset(152, 130), Offset(186, 114), Offset(208, 120)],
            5,
            3,
          ),
          _tallo,
        ),
        _Trazo(
          ParteHuerto.tallo,
          _rama(
            const [Offset(151, 86), Offset(122, 74), Offset(104, 80)],
            4.5,
            3,
          ),
          _tallo,
        ),
        ..._hojaCompuesta(
          const [Offset(148, 174), Offset(120, 168), Offset(86, 154)],
          _verde,
          hojuela: 17,
          perfil: _dentada(_ovada, 5),
        ),
        ..._hojaCompuesta(
          const [Offset(149, 160), Offset(184, 158), Offset(220, 166)],
          _verde,
          hojuela: 17,
          perfil: _dentada(_ovada, 5),
        ),
        ..._hojaCompuesta(
          const [Offset(152, 108), Offset(124, 100), Offset(96, 104)],
          const Color(0xFF36A350),
          hojuela: 14,
          perfil: _dentada(_ovada, 5),
        ),
        ..._hojaCompuesta(
          const [Offset(152, 66), Offset(180, 56), Offset(204, 44)],
          const Color(0xFF36A350),
          hojuela: 14,
          perfil: _dentada(_ovada, 5),
        ),
        // Un ramillete de flores amarillas arriba y otro a la izquierda.
        for (final (desde, c) in [
          (const Offset(153, 40), const Offset(140, 26)),
          (const Offset(153, 40), const Offset(164, 20)),
          (const Offset(106, 80), const Offset(96, 64)),
        ]) ...[
          _Trazo(ParteHuerto.flor, _rama([desde, c], 1.6, 1.2), _tallo),
          ..._flor(
            c,
            9,
            const Color(0xFFFACC15),
            centro: const Color(0xFFD9A406),
            puntiaguda: true,
            giro: c.dx * .1,
          ),
        ],
        // Los tomates cuelgan en racimo, cada uno con su rabito.
        ..._tomate(
          const Offset(206, 146),
          16,
          const Color(0xFFE53935),
          const Offset(200, 119),
        ),
        ..._tomate(
          const Offset(180, 156),
          13,
          const Color(0xFFF4511E),
          const Offset(192, 117),
        ),
        ..._tomate(
          const Offset(230, 156),
          12,
          const Color(0xFFEF5350),
          const Offset(206, 120),
        ),
        ..._tomate(
          const Offset(108, 104),
          12,
          const Color(0xFF9CCC3C),
          const Offset(108, 80),
        ),
      ];
    case 'brocoli':
      const ramitos = [
        (-28.0, 4.0, 15.0),
        (28.0, 4.0, 15.0),
        (-15.0, -12.0, 17.0),
        (15.0, -12.0, 17.0),
        (0.0, 2.0, 17.0),
        (0.0, -26.0, 15.0),
        (-36.0, -8.0, 11.0),
        (36.0, -8.0, 11.0),
      ];
      return [
        ..._raices(const Offset(150, 206)),
        _Trazo(
          ParteHuerto.tallo,
          _rama(
            const [Offset(150, 202), Offset(151, 150), Offset(150, 104)],
            24,
            18,
          ),
          const Color(0xFFAFD27A),
          lineas: const [
            [Offset(144, 196), Offset(145, 150), Offset(145, 112)],
            [Offset(156, 196), Offset(156, 150), Offset(155, 112)],
          ],
          colorLineas: const Color(0xFF8DB85A),
        ),
        // Hojas grandes de color verde azulado, con nervios claros.
        for (final (y, ang, largo) in [
          (192.0, -1.32, 104.0),
          (192.0, 1.32, 104.0),
          (172.0, -.92, 108.0),
          (172.0, .92, 108.0),
          (150.0, -.6, 84.0),
          (150.0, .6, 84.0),
        ])
          _lamina(
            ParteHuerto.hoja,
            [
              Offset(150, y),
              _polar(Offset(150, y), ang * .8, largo * .5) +
                  const Offset(0, -10),
              _polar(Offset(150, y), ang, largo),
            ],
            largo * .25,
            y < 160 ? const Color(0xFF5C9A74) : const Color(0xFF4A8664),
            perfil: _ondulada(_ovada, 5),
            venas: 5,
            colorVenas: const Color(0xFFD4E8DA),
          ),
        // Bajo la cabeza, los ramitos que la sostienen.
        for (final (dx, dy, _) in ramitos)
          _Trazo(
            ParteHuerto.flor,
            _rama(
              [const Offset(150, 110), Offset(150 + dx * .9, 92 + dy + 6)],
              5,
              4,
            ),
            const Color(0xFF9BC46A),
            cosecha: true,
          ),
        // La cabeza: ramilletes de capullos verdes muy apretados.
        for (final (dx, dy, r) in ramitos) ...[
          _Trazo(
            ParteHuerto.flor,
            _radial(
              Offset(150 + dx, 90 + dy),
              (a) => r * (1 + .07 * math.sin(7 * a + dx)),
            ),
            const Color(0xFF2E7A3E),
            cosecha: true,
            redondo: true,
          ),
          _Trazo(
            ParteHuerto.flor,
            _union([
              for (var i = 0; i < 7; i++)
                _circulo(
                  _polar(Offset(150 + dx, 90 + dy), i * .9 + dx, r * .55).dx,
                  _polar(Offset(150 + dx, 90 + dy), i * .9 + dx, r * .55).dy,
                  r * .24,
                ),
              _circulo(150 + dx, 90 + dy, r * .26),
            ]),
            const Color(0xFF4FA05D),
            plano: true,
            cosecha: true,
          ),
        ],
      ];
    case 'esparrago':
      return [
        // La garra: raíces gruesas y carnosas que salen de lado.
        for (final (dx, dy) in [
          (-78.0, 26.0),
          (-56.0, 58.0),
          (-24.0, 80.0),
          (8.0, 86.0),
          (40.0, 74.0),
          (66.0, 50.0),
          (84.0, 22.0),
        ])
          _Trazo(
            ParteHuerto.raiz,
            _rama(
              [
                const Offset(150, 218),
                Offset(150 + dx * .5, 218 + dy * .4 + 4),
                Offset(150 + dx, 218 + dy),
              ],
              10,
              5,
            ),
            const Color(0xFFE3CFA0),
          ),
        _Trazo(
          ParteHuerto.tallo,
          _radial(
                const Offset(150, 215),
                (a) => 30 * (1 + .06 * math.sin(6 * a)),
                ancho: 1.1,
                giro: math.pi / 2,
              )
              .transform(Matrix4.diagonal3Values(1, .34, 1).storage)
              .shift(const Offset(0, 142)),
          const Color(0xFFBFA171),
        ),
        // Los espárragos que brotan, con sus escamas y la punta cerrada.
        for (final (x, top, g) in [
          (122.0, 112.0, 13.0),
          (150.0, 90.0, 14.0),
          (176.0, 124.0, 12.0),
        ]) ...[
          _Trazo(
            ParteHuerto.tallo,
            _rama(
              [
                Offset(x, 214),
                Offset(x + 1.5, (214 + top) / 2),
                Offset(x, top + 8),
              ],
              g,
              g * .86,
            ),
            const Color(0xFF86BC3F),
            cosecha: true,
            lineas: [
              [Offset(x - g * .2, 210), Offset(x - g * .15, top + 14)],
            ],
            colorLineas: const Color(0xFFB4DA78),
            grosorLineas: 2,
          ),
          _Trazo(
            ParteHuerto.tallo,
            _perfil(
              Offset(x, top + 16),
              Offset(x, top - 9),
              (t) => g * .56 * math.sin(math.pi * math.pow(t, .55)),
            ),
            const Color(0xFF7D8A3E),
            borde: const Color(0xFF4D5A22),
            cosecha: true,
            lineas: [
              [Offset(x - g * .35, top + 10), Offset(x, top - 2)],
              [Offset(x + g * .35, top + 10), Offset(x, top - 2)],
            ],
            colorLineas: const Color(0xFF8E5C93),
            grosorLineas: 1.6,
          ),
          for (var k = 1; k <= 4; k++)
            _Trazo(
              ParteHuerto.tallo,
              _perfil(
                Offset(x + (k.isEven ? g * .5 : -g * .5), top + 14 + k * 19),
                Offset(x + (k.isEven ? g * .1 : -g * .1), top + 3 + k * 19),
                (t) => 3 * math.sin(math.pi * math.pow(t, .5)),
              ),
              const Color(0xFF6E7F34),
              plano: true,
              cosecha: true,
            ),
        ],
        // Una mata que se dejó crecer: un plumero con bolitas rojas.
        _Trazo(
          ParteHuerto.tallo,
          _rama(
            const [Offset(246, 212), Offset(244, 120), Offset(248, 34)],
            5,
            2.5,
          ),
          _tallo,
        ),
        for (final (y, lado) in [
          (52.0, -1.0),
          (62.0, 1.0),
          (78.0, -1.0),
          (90.0, 1.0),
          (106.0, -1.0),
          (120.0, 1.0),
          (136.0, -1.0),
        ]) ...[
          _Trazo(
            ParteHuerto.hoja,
            _cinta(
              _suave([
                Offset(246, y),
                Offset(246 + lado * 16, y - 10),
                Offset(246 + lado * 34, y - 14),
              ]),
              (t) =>
                  6.5 *
                  math.sin(math.pi * math.pow(t, .7)) *
                  (1 - .55 * ((t * 9) % 1)),
            ),
            const Color(0xFF8FCB5C),
            borde: const Color(0xFF5E9A35),
          ),
        ],
        for (final (desde, x, y) in [
          (const Offset(240, 108), 228.0, 122.0),
          (const Offset(252, 122), 262.0, 136.0),
          (const Offset(240, 138), 232.0, 152.0),
        ]) ...[
          _Trazo(
            ParteHuerto.fruto,
            _rama([desde, Offset(x, y - 5)], 1.2),
            _tallo,
          ),
          _Trazo(
            ParteHuerto.fruto,
            _circulo(x, y, 5.5),
            const Color(0xFFDC2626),
            redondo: true,
          ),
        ],
      ];
    case 'fresera':
      const corona = Offset(150, 198);
      List<_Trazo> trifoliada(double ang, double largo, double tam) {
        final punta = _polar(corona, ang, largo);
        return [
          _Trazo(
            ParteHuerto.hoja,
            _rama(
              [corona, _polar(corona, ang * .7, largo * .55), punta],
              3,
              2.2,
            ),
            const Color(0xFF7DA23A),
          ),
          for (final d in [-.8, 0.0, .8])
            _lamina(
              ParteHuerto.hoja,
              [
                punta,
                _polar(punta, ang + d, tam * .5),
                _polar(punta, ang + d * 1.1, tam),
              ],
              tam * .4,
              const Color(0xFF2F9A4A),
              perfil: _dentada(_ovada, 8, .14),
              venas: 5,
              angulo: .75,
            ),
        ];
      }
      List<_Trazo> fresa(
        Offset c,
        Offset desde,
        Color color, {
        bool madura = true,
      }) {
        final arriba = c + const Offset(0, -12);
        return [
          _Trazo(
            ParteHuerto.fruto,
            _rama(
              [
                desde,
                Offset.lerp(desde, arriba, .5)! + const Offset(0, -10),
                arriba,
              ],
              2.2,
              1.8,
            ),
            const Color(0xFF7DA23A),
          ),
          _Trazo(
            ParteHuerto.fruto,
            _perfil(
              arriba,
              c + const Offset(0, 20),
              (t) =>
                  14 *
                  math.pow(math.sin(math.pi * math.pow(t, .55)), .8).toDouble(),
            ),
            color,
            cosecha: true,
            redondo: true,
          ),
          _Trazo(
            ParteHuerto.fruto,
            _union([
              for (final (dx, dy) in [
                (-6.0, -4.0),
                (0.0, -6.0),
                (6.0, -4.0),
                (-8.0, 3.0),
                (-2.0, 1.0),
                (4.0, 2.0),
                (9.0, 4.0),
                (-5.0, 9.0),
                (2.0, 9.0),
                (-1.0, 15.0),
              ])
                _ovalo(c.dx + dx, c.dy + dy, 1.8, 2.8),
            ]),
            madura ? const Color(0xFFFDE68A) : const Color(0xFFBFD88A),
            plano: true,
            cosecha: true,
          ),
          _Trazo(
            ParteHuerto.fruto,
            _caliz(arriba, 11, n: 6, giro: .2),
            const Color(0xFF2F8A3A),
            cosecha: true,
          ),
        ];
      }
      return [
        ..._raices(const Offset(150, 204), largo: 48),
        // El estolón y la plantita hija, con sus raíces.
        _Trazo(
          ParteHuerto.tallo,
          _rama(
            const [Offset(158, 198), Offset(212, 186), Offset(262, 197)],
            3.2,
            2.6,
          ),
          const Color(0xFFB45343),
        ),
        ..._raices(
          const Offset(262, 202),
          largo: 18,
          abre: .25,
          n: 3,
          grosor: 2,
        ),
        for (final d in [-.6, 0.0, .6])
          _lamina(
            ParteHuerto.hoja,
            [
              const Offset(262, 196),
              _polar(const Offset(262, 196), d, 10),
              _polar(const Offset(262, 196), d, 20),
            ],
            7,
            const Color(0xFF3FAA58),
            perfil: _dentada(_ovada, 5, .14),
            venas: 2,
          ),
        ...trifoliada(-1.25, 52, 26),
        ...trifoliada(1.25, 50, 26),
        ...trifoliada(-.62, 84, 34),
        ...trifoliada(0.0, 100, 34),
        ...trifoliada(.62, 84, 34),
        _Trazo(
          ParteHuerto.flor,
          _rama(
            const [Offset(150, 196), Offset(110, 168), Offset(88, 146)],
            2.2,
            1.8,
          ),
          const Color(0xFF7DA23A),
        ),
        ..._flor(
          const Offset(86, 138),
          11,
          Colors.white,
          centro: const Color(0xFFE5C619),
        ),
        ...fresa(
          const Offset(116, 178),
          const Offset(146, 190),
          const Color(0xFFE11D48),
        ),
        ...fresa(
          const Offset(186, 172),
          const Offset(154, 190),
          const Color(0xFFDC2645),
        ),
        ...fresa(
          const Offset(214, 160),
          const Offset(170, 172),
          const Color(0xFFE9F2C4),
          madura: false,
        ),
      ];
  }
  return null;
}
