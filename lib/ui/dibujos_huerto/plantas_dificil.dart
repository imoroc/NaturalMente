part of '../dibujos_huerto.dart';

/// Trazos de las plantas del nivel difícil, o `null` si [planta] es de otro.
List<_Trazo>? _trazosPlantaDificil(String planta) {
  const base = Offset(150, _suelo);
  switch (planta) {
    case 'trigo':
      return [
        ..._raices(const Offset(150, 204), largo: 80, n: 9, grosor: 2.2),
        for (final (fin, ladoHoja) in [
          (const Offset(100, 50), -1.0),
          (const Offset(126, 34), 1.0),
          (const Offset(152, 22), -1.0),
          (const Offset(178, 34), 1.0),
          (const Offset(204, 52), 1.0),
        ]) ...[
          _Trazo(
            ParteHuerto.tallo,
            _rama(
              [
                base,
                Offset.lerp(base, fin, .5)! + Offset((fin.dx - 150) * .1, 0),
                fin + const Offset(0, 46),
              ],
              4.4,
              3,
            ),
            const Color(0xFFD9B54B),
          ),
          // Hojas largas y finas que se doblan.
          () {
            final nudo = Offset.lerp(base, fin + const Offset(0, 46), .38)!;
            return _lamina(
              ParteHuerto.hoja,
              [
                nudo,
                nudo + Offset(ladoHoja * 26, -30),
                nudo + Offset(ladoHoja * 56, -22),
                nudo + Offset(ladoHoja * 70, 2),
              ],
              4.6,
              const Color(0xFFAFC45A),
              perfil: (t) =>
                  math.pow(1 - t, .6).toDouble() * math.min(1, t * 8 + .35),
              venas: 0,
            );
          }(),
          // La espiga: dos filas de granos, que son las semillas, con barbas.
          for (var i = 0; i < 8; i++)
            for (final lado in [-1.0, 1.0]) ...[
              () {
                final (p, u) = _sobre([fin + const Offset(0, 46), fin], i / 8);
                final n = Offset(-u.dy, u.dx);
                final grano = p + n * lado * 4.6;
                return _Trazo(
                  null,
                  _tramo(grano + u * 4, grano + u * 24 + n * lado * 8, .9),
                  const Color(0xFFC9A23A),
                  plano: true,
                );
              }(),
              () {
                final (p, u) = _sobre([fin + const Offset(0, 46), fin], i / 8);
                final n = Offset(-u.dy, u.dx);
                final grano = p + n * lado * 4.6;
                return _Trazo(
                  ParteHuerto.semilla,
                  _ovalo(
                    grano.dx,
                    grano.dy,
                    7.5,
                    11.5,
                    math.atan2(u.dx, -u.dy) + lado * .42,
                  ),
                  const Color(0xFFE8B84E),
                  borde: const Color(0xFF9A6B12),
                  cosecha: true,
                  redondo: true,
                );
              }(),
            ],
        ],
      ];
    case 'olivo':
      final copa = _union([
        for (final (x, y, r) in [
          (78.0, 84.0, 30.0),
          (222.0, 82.0, 30.0),
          (110.0, 52.0, 34.0),
          (190.0, 52.0, 34.0),
          (150.0, 36.0, 36.0),
          (150.0, 76.0, 38.0),
          (112.0, 92.0, 26.0),
          (188.0, 92.0, 26.0),
        ])
          _radial(
            Offset(x, y),
            (a) => r * (1 + .07 * math.sin(7 * a + x) + .04 * math.cos(13 * a)),
            ancho: 1.12,
          ),
      ]);
      // Hojitas finas que miran hacia fuera y un poco hacia abajo.
      final hojitas = <(Offset, Offset, int)>[
        for (var i = 0; i < 170; i++)
          if (copa.contains(Offset(50 + (i * 37) % 204, 4 + (i * 53) % 118)))
            () {
              final p = Offset(50 + (i * 37) % 204, 4 + (i * 53) % 118);
              var d = p - const Offset(150, 70);
              d = d.distance == 0 ? const Offset(0, 1) : d / d.distance;
              final u = _girar(d + const Offset(0, .5), math.sin(i * 2.3) * .5);
              return (p, p + u / u.distance * 13, i % 3);
            }(),
      ];
      return [
        for (final (dx, dy) in [
          (-64.0, 40.0),
          (-24.0, 84.0),
          (20.0, 82.0),
          (62.0, 44.0),
        ])
          _Trazo(
            ParteHuerto.raiz,
            _rama(
              [
                const Offset(150, 206),
                Offset(150 + dx * .5, 206 + dy * .35),
                Offset(150 + dx, 206 + dy),
              ],
              13,
              4,
            ),
            const Color(0xFF8B6A4A),
          ),
        // Tronco retorcido y viejo, con la corteza rugosa.
        _Trazo(
          ParteHuerto.tallo,
          _cinta(
            _suave(const [
              Offset(150, 212),
              Offset(142, 182),
              Offset(155, 150),
              Offset(144, 124),
              Offset(150, 104),
            ]),
            (t) => 19 - 8 * t + 8 * math.pow(1 - t, 5),
          ),
          const Color(0xFF8D7B68),
          borde: const Color(0xFF4E3F30),
          lineas: [
            for (final d in [-9.0, -3.0, 4.0, 10.0])
              [
                for (final p in _suave(const [
                  Offset(150, 208),
                  Offset(138, 180),
                  Offset(158, 150),
                  Offset(144, 124),
                  Offset(150, 106),
                ]))
                  p + Offset(d * (1 - (208 - p.dy) / 220), 0),
              ],
          ],
          colorLineas: const Color(0xFF5E4C3A),
          grosorLineas: 1.6,
        ),
        for (final ctrl in const [
          [Offset(146, 114), Offset(118, 96), Offset(92, 84)],
          [Offset(152, 112), Offset(182, 94), Offset(210, 80)],
          [Offset(150, 108), Offset(146, 78), Offset(152, 50)],
        ])
          _Trazo(
            ParteHuerto.tallo,
            _rama(ctrl, 11, 4.5),
            const Color(0xFF8D7B68),
          ),
        // La copa: un manto de hojas finas, verdes por arriba y plateadas
        // por debajo.
        _Trazo(
          ParteHuerto.hoja,
          copa,
          const Color(0xFF86A387),
          borde: const Color(0xFF4F6B54),
        ),
        for (final (tono, color) in const [
          (0, Color(0xFF55745A)),
          (1, Color(0xFFDCE5D8)),
          (2, Color(0xFFA9C0A6)),
        ])
          _Trazo(
            ParteHuerto.hoja,
            _union([
              for (final (a, b, t) in hojitas)
                if (t == tono)
                  _perfil(a, b, (t) => 2.6 * _lanceolada(t), pasos: 10),
            ]),
            color,
            plano: true,
          ),
        for (final c in const [
          Offset(118, 42),
          Offset(186, 36),
          Offset(150, 22),
        ])
          ..._flor(
            c,
            4,
            const Color(0xFFFFFBEB),
            n: 4,
            centro: const Color(0xFFE3C46A),
          ),
        // Racimos de aceitunas colgando de la copa.
        for (final (desde, olivas) in [
          (
            const Offset(86, 108),
            const [Offset(78, 120), Offset(92, 124), Offset(84, 134)],
          ),
          (
            const Offset(214, 106),
            const [Offset(208, 118), Offset(222, 122), Offset(214, 132)],
          ),
          (const Offset(148, 110), const [Offset(140, 122), Offset(156, 126)]),
        ]) ...[
          for (final o in olivas)
            _Trazo(
              ParteHuerto.fruto,
              _rama([desde, o + const Offset(0, -6)], 1.2),
              const Color(0xFF6B7F4A),
            ),
          for (final (i, o) in olivas.indexed)
            _Trazo(
              ParteHuerto.fruto,
              _ovalo(o.dx, o.dy, 11, 15, .25),
              i.isEven ? const Color(0xFF3B1F4A) : const Color(0xFF7D8B3A),
              cosecha: true,
              redondo: true,
            ),
        ],
      ];
    case 'remolacha':
      final eje = _suave(const [
        Offset(150, 186),
        Offset(152, 236),
        Offset(149, 300),
      ]);
      double w(double t) =>
          1.5 + 36 * math.pow(1 - t, 1.15) * math.min(1, .78 + t * 4);
      return [
        _Trazo(
          ParteHuerto.raiz,
          _rama(
            const [Offset(149, 296), Offset(151, 306), Offset(148, 316)],
            2.4,
            .8,
          ),
          _raizClara,
        ),
        for (final (t, lado) in [
          (.35, -1.0),
          (.45, 1.0),
          (.58, -1.0),
          (.7, 1.0),
        ])
          () {
            final (p, _) = _sobre(eje, t);
            final b = p + Offset(lado * w(t) * .95, 0);
            return _Trazo(
              ParteHuerto.raiz,
              _rama(
                [b, b + Offset(lado * 9, 5), b + Offset(lado * 15, 12)],
                1.4,
                .5,
              ),
              _raizClara,
            );
          }(),
        _Trazo(
          ParteHuerto.raiz,
          _cinta(eje, w),
          const Color(0xFFF3EEDD),
          borde: const Color(0xFFA8A08A),
          cosecha: true,
          redondo: true,
          lineas: [
            for (final (t, lado) in [
              (.25, -1.0),
              (.38, 1.0),
              (.52, -1.0),
              (.66, 1.0),
            ])
              () {
                final (p, _) = _sobre(eje, t);
                return [
                  p + Offset(lado * w(t), -2),
                  p + Offset(lado * w(t) * .3, 4),
                ];
              }(),
          ],
          colorLineas: const Color(0xFFC9C1A8),
          grosorLineas: 1.4,
        ),
        _Trazo(
          ParteHuerto.tallo,
          _ovalo(150, 189, 46, 14),
          const Color(0xFFC7D88C),
          lineas: const [
            [Offset(136, 186), Offset(142, 190)],
            [Offset(158, 186), Offset(164, 190)],
          ],
          colorLineas: const Color(0xFF9AAE5E),
        ),
        // Hojas grandes y brillantes, con el rabillo claro.
        for (final (ang, largo) in [
          (-1.3, 94.0),
          (1.3, 94.0),
          (-.86, 112.0),
          (.86, 112.0),
          (-.4, 122.0),
          (.42, 118.0),
          (0.0, 108.0),
        ]) ...[
          _Trazo(
            ParteHuerto.hoja,
            _rama(
              [
                const Offset(150, 186),
                _polar(const Offset(150, 186), ang * .8, largo * .32),
              ],
              5,
              4,
            ),
            const Color(0xFFD5E8A6),
          ),
          _lamina(
            ParteHuerto.hoja,
            [
              _polar(const Offset(150, 186), ang * .8, largo * .3),
              _polar(const Offset(150, 186), ang * .9, largo * .65) +
                  const Offset(0, -6),
              _polar(const Offset(150, 186), ang, largo),
            ],
            largo * .22,
            ang.abs() < .5 ? const Color(0xFF3AAA58) : const Color(0xFF2E9B4F),
            perfil: _ondulada(_ovada, 6, .07),
            venas: 5,
            colorVenas: const Color(0xFFD8F0DE),
          ),
        ],
      ];
    case 'roble':
      final copa = _union([
        for (final (x, y, r) in [
          (88.0, 76.0, 30.0),
          (212.0, 76.0, 30.0),
          (118.0, 46.0, 34.0),
          (182.0, 46.0, 34.0),
          (150.0, 30.0, 32.0),
          (150.0, 70.0, 38.0),
          (112.0, 88.0, 26.0),
          (188.0, 88.0, 26.0),
        ])
          _radial(
            Offset(x, y),
            (a) => r * (1 + .06 * math.sin(9 * a + x) + .03 * math.cos(15 * a)),
            ancho: 1.1,
          ),
      ]);
      return [
        for (final (dx, dy) in [
          (-70.0, 36.0),
          (-30.0, 80.0),
          (4.0, 92.0),
          (34.0, 78.0),
          (70.0, 38.0),
        ])
          _Trazo(
            ParteHuerto.raiz,
            _rama(
              [
                const Offset(150, 206),
                Offset(150 + dx * .5, 206 + dy * .35),
                Offset(150 + dx, 206 + dy),
              ],
              14,
              4,
            ),
            const Color(0xFF7A5232),
          ),
        // El tronco, del que sale la madera.
        _Trazo(
          ParteHuerto.tallo,
          _cinta(
            _suave(const [
              Offset(150, 212),
              Offset(148, 160),
              Offset(151, 104),
            ]),
            (t) => 21 - 7 * t + 9 * math.pow(1 - t, 6),
          ),
          _madera,
          borde: const Color(0xFF4A2C14),
          cosecha: true,
          lineas: [
            for (final d in [-12.0, -6.0, 0.0, 6.0, 12.0])
              [
                for (var y = 208.0; y > 104; y -= 8)
                  Offset(
                    150 +
                        d * (1 - (208 - y) / 300) +
                        1.6 * math.sin(y * .25 + d),
                    y,
                  ),
              ],
          ],
          colorLineas: const Color(0xFF4F2E16),
          grosorLineas: 1.6,
        ),
        for (final ctrl in const [
          [Offset(148, 120), Offset(120, 98), Offset(92, 82)],
          [Offset(152, 116), Offset(182, 96), Offset(210, 80)],
          [Offset(150, 110), Offset(149, 80), Offset(151, 54)],
        ])
          _Trazo(ParteHuerto.tallo, _rama(ctrl, 12, 4), _madera),
        // La copa, con hojas lobuladas.
        _Trazo(
          ParteHuerto.hoja,
          copa,
          const Color(0xFF4F7F1E),
          borde: const Color(0xFF34561A),
        ),
        _Trazo(
          ParteHuerto.hoja,
          _union([
            for (var i = 0; i < 26; i++)
              if (copa.contains(
                Offset(70 + (i * 41) % 160, 12 + (i * 29) % 96),
              ))
                _perfil(
                  Offset(70 + (i * 41) % 160, 12 + (i * 29) % 96),
                  _polar(
                    Offset(70 + (i * 41) % 160, 12 + (i * 29) % 96),
                    i * 1.3,
                    16,
                  ),
                  (t) =>
                      5.5 *
                      _hojaAncho(t) *
                      (.55 + .45 * math.sin(t * 4 * math.pi).abs()),
                  pasos: 30,
                ),
          ]),
          const Color(0xFF7BAA3C),
          borde: const Color(0xFF3F6A1C),
        ),
        // Los amentos (flores) y las bellotas con su caperuza.
        for (final x in [102.0, 198.0])
          _Trazo(
            ParteHuerto.flor,
            _union([
              for (var k = 0; k < 6; k++)
                _circulo(x + math.sin(k * .8) * 2, 104 + k * 4.5, 2.6),
            ]),
            const Color(0xFFD9B84A),
          ),
        for (final (desde, x, y) in [
          (const Offset(126, 104), 122.0, 114.0),
          (const Offset(126, 104), 134.0, 116.0),
          (const Offset(176, 104), 172.0, 116.0),
          (const Offset(176, 104), 184.0, 114.0),
          (const Offset(86, 100), 84.0, 112.0),
          (const Offset(216, 100), 218.0, 110.0),
        ]) ...[
          _Trazo(
            ParteHuerto.fruto,
            _rama([desde, Offset(x, y - 6)], 1.4),
            const Color(0xFF6B4423),
          ),
          _Trazo(
            ParteHuerto.fruto,
            _ovalo(x, y + 5, 10, 15),
            const Color(0xFFC08A2E),
            redondo: true,
          ),
          _Trazo(
            ParteHuerto.fruto,
            Path.combine(
              PathOperation.intersect,
              _ovalo(x, y, 13, 12),
              Path()..addRect(Rect.fromLTWH(x - 8, y - 8, 16, 9)),
            ),
            const Color(0xFF7A5A2E),
            lineas: [
              [Offset(x - 6, y - 1), Offset(x + 6, y - 1)],
              [Offset(x - 5, y - 4), Offset(x + 5, y - 4)],
            ],
            colorLineas: const Color(0xFF5A3E1C),
          ),
        ],
      ];
    case 'algodonero':
      _Trazo palmada(Offset c, double giro, double r) => _Trazo(
        ParteHuerto.hoja,
        _union([
          _circulo(
            _polar(c, giro, r * .3).dx,
            _polar(c, giro, r * .3).dy,
            r * .36,
          ),
          for (final d in [-1.0, -.5, 0.0, .5, 1.0])
            _perfil(
              c,
              _polar(c, giro + d, r * (1 - d.abs() * .28)),
              (t) => r * .27 * _ovada(t),
            ),
        ]),
        _verde,
        borde: _verdeOscuro,
        lineas: [
          for (final d in [-.95, -.48, 0.0, .48, .95])
            [c, _polar(c, giro + d, r * (1 - d.abs() * .3) * .85)],
        ],
        colorLineas: const Color(0xFFA6DDB4),
      );
      return [
        _Trazo(
          ParteHuerto.raiz,
          _rama(
            const [Offset(150, 202), Offset(152, 250), Offset(149, 300)],
            9,
            1.5,
          ),
          _raizClara,
        ),
        ..._raices(const Offset(150, 222), largo: 46, grosor: 2.4),
        _Trazo(
          ParteHuerto.tallo,
          _rama(
            const [
              Offset(150, 200),
              Offset(148, 140),
              Offset(152, 90),
              Offset(150, 56),
            ],
            7,
            4,
          ),
          const Color(0xFF8B4A2B),
        ),
        for (final ctrl in const [
          [Offset(150, 150), Offset(186, 132), Offset(220, 122)],
          [Offset(150, 120), Offset(118, 100), Offset(92, 90)],
          [Offset(151, 96), Offset(174, 82), Offset(190, 70)],
        ])
          _Trazo(ParteHuerto.tallo, _rama(ctrl, 5, 3), const Color(0xFF8B4A2B)),
        for (final (desde, c, g, r) in [
          (const Offset(149, 176), const Offset(104, 166), -1.2, 30.0),
          (const Offset(150, 168), const Offset(198, 172), 1.25, 30.0),
          (const Offset(150, 134), const Offset(116, 130), -1.0, 25.0),
          (const Offset(176, 82), const Offset(200, 96), 1.3, 22.0),
          (const Offset(120, 102), const Offset(110, 120), -2.2, 20.0),
        ]) ...[
          _Trazo(
            ParteHuerto.hoja,
            _rama([desde, c], 2),
            const Color(0xFF7A9A3A),
          ),
          palmada(c, g, r),
        ],
        // La flor, grande, de color crema y con el centro granate.
        _Trazo(
          ParteHuerto.flor,
          _caliz(const Offset(150, 52), 12, n: 3),
          const Color(0xFF4E8A2E),
        ),
        for (var i = 0; i < 5; i++)
          _Trazo(
            ParteHuerto.flor,
            _radial(
              _polar(const Offset(150, 40), i * 2 * math.pi / 5 + .3, 10),
              (a) => 10 * (1 + .1 * math.cos(2 * a)),
              ancho: .85,
              giro: i * 2 * math.pi / 5 + .3,
              pasos: 40,
            ),
            const Color(0xFFFDF2C8),
            borde: const Color(0xFFD9B44A),
          ),
        _Trazo(ParteHuerto.flor, _circulo(150, 40, 6), const Color(0xFF9F1239)),
        _Trazo(
          ParteHuerto.flor,
          _circulo(150, 40, 2.6),
          const Color(0xFFFACC15),
        ),
        // Una cápsula cerrada (verde) y otra abierta, con el algodón.
        _Trazo(
          ParteHuerto.fruto,
          _union([
            for (final d in [-.7, 0.0, .7])
              _perfil(
                const Offset(92, 100),
                _polar(const Offset(92, 100), math.pi + d, 15),
                (t) => 6 * _ovada(t),
              ),
          ]),
          const Color(0xFF4E8A2E),
        ),
        _Trazo(
          ParteHuerto.fruto,
          _perfil(
            const Offset(92, 94),
            const Offset(92, 126),
            (t) => 10 * math.sin(math.pi * math.pow(t, .65)),
          ),
          const Color(0xFF79A845),
          redondo: true,
        ),
        for (final g in [-2.4, -1.3, 1.3, 2.4])
          _Trazo(
            ParteHuerto.fruto,
            _perfil(
              const Offset(224, 130),
              _polar(const Offset(224, 130), g, 28),
              (t) => 7 * _lanceolada(t),
            ),
            const Color(0xFF7A4A24),
          ),
        _Trazo(
          ParteHuerto.semilla,
          _union([
            for (final (dx, dy, r) in [
              (0.0, 0.0, 14.0),
              (-15.0, 5.0, 12.0),
              (15.0, 5.0, 12.0),
              (-9.0, -12.0, 12.0),
              (10.0, -12.0, 12.0),
              (0.0, 14.0, 11.0),
              (-20.0, -4.0, 9.0),
              (20.0, -4.0, 9.0),
            ])
              _circulo(224 + dx, 116 + dy, r),
          ]),
          Colors.white,
          borde: const Color(0xFF9C958A),
          cosecha: true,
          redondo: true,
        ),
      ];
    case 'menta':
      return [
        // El tallo que corre bajo tierra, con raíces en los nudos.
        _Trazo(
          ParteHuerto.tallo,
          _rama(
            const [
              Offset(46, 220),
              Offset(100, 210),
              Offset(150, 214),
              Offset(206, 208),
              Offset(258, 220),
            ],
            7,
            5,
          ),
          const Color(0xFFD9BC94),
          lineas: const [
            [Offset(88, 205), Offset(88, 218)],
            [Offset(150, 208), Offset(150, 221)],
            [Offset(212, 202), Offset(212, 215)],
          ],
          colorLineas: const Color(0xFFA88A62),
          grosorLineas: 1.6,
        ),
        for (final x in [88.0, 150.0, 212.0])
          ..._raices(Offset(x, 216), largo: 34, abre: .45, n: 4, grosor: 2.2),
        for (final (x, top) in [
          (88.0, 100.0),
          (150.0, 62.0),
          (212.0, 92.0),
        ]) ...[
          _Trazo(
            ParteHuerto.tallo,
            _rama(
              [Offset(x, 212), Offset(x + 1, (212 + top) / 2), Offset(x, top)],
              5,
              4,
            ),
            const Color(0xFF6E8E3A),
          ),
          // Hojas por parejas, anchas, dentadas y arrugadas.
          for (var k = 0; (182 - k * 30) > top + 24; k++)
            for (final lado in [-1.0, 1.0])
              _lamina(
                ParteHuerto.hoja,
                [
                  Offset(x, 182 - k * 30.0),
                  Offset(x + lado * 14, 174 - k * 30.0),
                  Offset(x + lado * 28, 170 - k * 30.0),
                ],
                10.5 - k * .6,
                const Color(0xFF3DAA5F),
                perfil: _dentada(_ovada, 8, .13),
                colorVenas: const Color(0xFFA7E3B8),
                cosecha: true,
              ),
          // La espiga: corros de florecitas lilas, a pisos, cada vez más
          // pequeños.
          _Trazo(
            ParteHuerto.flor,
            _rama([Offset(x, top + 2), Offset(x, top - 34)], 2.4, 1.6),
            const Color(0xFF6E8E3A),
          ),
          for (var i = 0; i < 4; i++)
            for (var j = -2; j <= 2; j++)
              ..._flor(
                Offset(
                  x + j * (4.6 - i * .6),
                  top - 2 - i * 10.0 + (j.abs() == 2 ? 1.5 : 0),
                ),
                3.2 - i * .35,
                const Color(0xFFD8B4FE),
                n: 4,
                centro: const Color(0xFFA855F7),
                giro: .4 * j,
              ),
        ],
      ];
  }
  return null;
}
