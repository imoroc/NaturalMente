part of '../dibujos_huerto.dart';

/// Trazos de las plantas del nivel medio, o `null` si [planta] es de otro.
List<_Trazo>? _trazosPlantaMedio(String planta) {
  switch (planta) {
    case 'pimiento':
      Path cuerpo(Offset tope, double ancho, double alto) {
        final x = tope.dx;
        final y = tope.dy;
        final w = ancho / 2;
        return Path()
          ..moveTo(x - w * .55, y)
          ..cubicTo(
            x - w * 1.05,
            y - 2,
            x - w * 1.12,
            y + alto * .25,
            x - w,
            y + alto * .55,
          )
          ..cubicTo(
            x - w * .95,
            y + alto * .86,
            x - w * .75,
            y + alto * 1.03,
            x - w * .45,
            y + alto * .97,
          )
          ..quadraticBezierTo(x - w * .2, y + alto * .9, x, y + alto)
          ..quadraticBezierTo(
            x + w * .2,
            y + alto * .9,
            x + w * .45,
            y + alto * .97,
          )
          ..cubicTo(
            x + w * .75,
            y + alto * 1.03,
            x + w * .95,
            y + alto * .86,
            x + w,
            y + alto * .55,
          )
          ..cubicTo(
            x + w * 1.12,
            y + alto * .25,
            x + w * 1.05,
            y - 2,
            x + w * .55,
            y,
          )
          ..quadraticBezierTo(x, y + 7, x - w * .55, y)
          ..close();
      }
      List<_Trazo> pimiento(
        Offset tope,
        double ancho,
        double alto,
        Color color,
        Offset desde,
      ) => [
        _Trazo(
          ParteHuerto.fruto,
          _rama(
            [
              desde,
              Offset.lerp(desde, tope, .5)! + const Offset(4, -4),
              tope + const Offset(0, -3),
            ],
            4,
            4.5,
          ),
          const Color(0xFF3E8E3A),
        ),
        _Trazo(
          ParteHuerto.fruto,
          cuerpo(tope, ancho, alto),
          color,
          cosecha: true,
          redondo: true,
          lineas: [
            for (final f in [-.32, .32])
              [
                tope + Offset(f * ancho * .5, 6),
                tope + Offset(f * ancho * .62, alto * .5),
                tope + Offset(f * ancho * .5, alto * .94),
              ],
          ],
          colorLineas: _oscurecer(color, .22),
          grosorLineas: 1.6,
        ),
        _Trazo(
          ParteHuerto.fruto,
          _radial(
            tope + const Offset(0, 1),
            (a) => 6 * (1 + .25 * math.cos(5 * a)),
            ancho: 1.7,
          ),
          const Color(0xFF2F7A32),
          cosecha: true,
        ),
      ];
      return [
        ..._raices(const Offset(150, 204)),
        _Trazo(
          ParteHuerto.tallo,
          _rama(
            const [Offset(150, 200), Offset(149, 156), Offset(150, 122)],
            8,
            6.5,
          ),
          _tallo,
        ),
        _Trazo(
          ParteHuerto.tallo,
          _rama(
            const [Offset(150, 124), Offset(128, 96), Offset(112, 62)],
            5.5,
            3.5,
          ),
          _tallo,
        ),
        _Trazo(
          ParteHuerto.tallo,
          _rama(
            const [Offset(150, 124), Offset(174, 96), Offset(190, 62)],
            5.5,
            3.5,
          ),
          _tallo,
        ),
        for (final (a, ang, largo) in [
          (const Offset(150, 182), -1.2, 44.0),
          (const Offset(150, 168), 1.25, 44.0),
          (const Offset(150, 146), -1.35, 40.0),
          (const Offset(150, 140), 1.4, 38.0),
          (const Offset(126, 94), -1.15, 42.0),
          (const Offset(176, 94), 1.15, 42.0),
          (const Offset(116, 72), -.55, 38.0),
          (const Offset(186, 72), .55, 38.0),
          (const Offset(112, 62), .1, 30.0),
          (const Offset(190, 62), -.1, 30.0),
        ])
          _lamina(
            ParteHuerto.hoja,
            [
              a,
              _polar(a, ang * .9, largo * .5) + const Offset(0, -3),
              _polar(a, ang, largo),
            ],
            largo * .27,
            _verde,
          ),
        for (final (desde, c) in [
          (const Offset(112, 64), const Offset(100, 50)),
          (const Offset(190, 64), const Offset(204, 52)),
        ]) ...[
          _Trazo(ParteHuerto.flor, _rama([desde, c], 1.6, 1.2), _tallo),
          ..._flor(
            c,
            8,
            Colors.white,
            centro: const Color(0xFFE5C619),
            puntiaguda: true,
          ),
        ],
        // Los pimientos cuelgan con su rabito: uno rojo y otro verde.
        ...pimiento(
          const Offset(200, 116),
          40,
          52,
          const Color(0xFFDC2626),
          const Offset(176, 96),
        ),
        ...pimiento(
          const Offset(104, 112),
          34,
          46,
          const Color(0xFF22A34A),
          const Offset(126, 94),
        ),
      ];
    case 'patata':
      return [
        // Bajo tierra: tallos blancos que acaban en patatas, con sus ojos.
        for (final (ctrl, c, r, g) in [
          (
            const [Offset(148, 208), Offset(118, 216), Offset(96, 236)],
            const Offset(86, 250),
            20.0,
            .3,
          ),
          (
            const [Offset(152, 208), Offset(186, 220), Offset(204, 242)],
            const Offset(214, 254),
            22.0,
            -.4,
          ),
          (
            const [Offset(150, 210), Offset(146, 250), Offset(150, 268)],
            const Offset(150, 284),
            18.0,
            .1,
          ),
        ]) ...[
          _Trazo(
            ParteHuerto.tallo,
            _rama(ctrl, 3.6, 3),
            const Color(0xFFEDE3CF),
          ),
          _Trazo(
            ParteHuerto.tallo,
            _radial(
              c,
              (a) =>
                  r * (1 + .07 * math.sin(3 * a + 1) + .04 * math.cos(5 * a)),
              ancho: 1.35,
              giro: g,
            ),
            const Color(0xFFD9A35E),
            borde: const Color(0xFF8A5A2B),
            cosecha: true,
            redondo: true,
          ),
          for (final (ox, oy) in [
            (-11.0, -6.0),
            (9.0, 6.0),
            (14.0, -8.0),
            (-3.0, 9.0),
          ])
            _Trazo(
              ParteHuerto.tallo,
              _ovalo(c.dx + ox, c.dy + oy, 5, 2.6, g),
              const Color(0xFF8A5A2B),
              plano: true,
              cosecha: true,
            ),
        ],
        ..._raices(
          const Offset(150, 208),
          largo: 34,
          abre: .45,
          n: 4,
          grosor: 2.6,
        ),
        _Trazo(
          ParteHuerto.tallo,
          _rama(
            const [
              Offset(150, 200),
              Offset(147, 150),
              Offset(152, 100),
              Offset(150, 64),
            ],
            8,
            5,
          ),
          _tallo,
        ),
        ..._hojaCompuesta(
          const [Offset(149, 182), Offset(118, 176), Offset(84, 160)],
          _verde,
          hojuela: 19,
        ),
        ..._hojaCompuesta(
          const [Offset(149, 164), Offset(184, 156), Offset(216, 140)],
          _verde,
          hojuela: 19,
        ),
        ..._hojaCompuesta(
          const [Offset(151, 126), Offset(124, 112), Offset(100, 96)],
          const Color(0xFF36A350),
          hojuela: 16,
        ),
        ..._hojaCompuesta(
          const [Offset(151, 110), Offset(178, 98), Offset(200, 82)],
          const Color(0xFF36A350),
          hojuela: 16,
        ),
        // El ramillete de flores, con su centro amarillo en punta.
        for (final c in const [
          Offset(134, 46),
          Offset(156, 34),
          Offset(174, 52),
        ]) ...[
          _Trazo(
            ParteHuerto.flor,
            _rama([const Offset(150, 66), c], 1.8, 1.4),
            _tallo,
          ),
          ..._flor(
            c,
            10,
            const Color(0xFFEBDDFB),
            centro: const Color(0xFFF2C21B),
            puntiaguda: true,
            giro: c.dx,
          ),
        ],
        // Frutitos verdes, como tomatitos, que no se comen.
        for (final c in const [Offset(208, 64), Offset(222, 76)]) ...[
          _Trazo(
            ParteHuerto.fruto,
            _rama([const Offset(186, 58), c], 1.4),
            _tallo,
          ),
          _Trazo(
            ParteHuerto.fruto,
            _circulo(c.dx, c.dy, 7.5),
            const Color(0xFF8CC43F),
            redondo: true,
          ),
        ],
      ];
    case 'cebolla':
      double ancho(double t) =>
          46 *
              math.sin(math.pi * math.pow(t, .62)) *
              (t > .78 ? 1 - (t - .78) * 3 : 1) +
          (t > .78 ? 4 : 0);
      const fondo = Offset(150, 234);
      const tope = Offset(150, 160);
      return [
        ..._raices(
          const Offset(150, 238),
          largo: 46,
          abre: .95,
          n: 7,
          grosor: 2,
        ),
        // El disco del fondo es el tallo, muy cortito.
        _Trazo(
          ParteHuerto.tallo,
          _ovalo(150, 235, 30, 9),
          const Color(0xFFD9CDB0),
        ),
        // Las hojas verdes, huecas, salen del cuello.
        for (final (fin, g) in [
          (const Offset(80, 118), -1.0),
          (const Offset(96, 66), -.55),
          (const Offset(128, 40), -.2),
          (const Offset(178, 48), .2),
          (const Offset(212, 84), .55),
        ])
          _Trazo(
            ParteHuerto.hoja,
            _cinta(
              _suave([const Offset(150, 168), Offset(150 + g * 18, 120), fin]),
              (t) => 4.6 * (1 - math.pow(t, 3)) + .4,
            ),
            const Color(0xFF3F8F55),
            lineas: [
              _suave([const Offset(150, 168), Offset(150 + g * 18, 120), fin])
                  .take(26)
                  .toList(),
            ],
            colorLineas: const Color(0xFF8BC79A),
          ),
        // El bulbo: capas gruesas que son hojas, con su piel dorada.
        _Trazo(
          ParteHuerto.hoja,
          _perfil(fondo, tope, ancho),
          const Color(0xFFD08F3E),
          borde: const Color(0xFF8A4B12),
          cosecha: true,
          redondo: true,
          lineas: [
            for (final f in [-.66, -.33, 0.0, .33, .66])
              [
                for (var i = 1; i <= 9; i++)
                  Offset(150 + f * ancho(i / 10), fondo.dy - 74 * i / 10),
              ],
          ],
          colorLineas: const Color(0xFFA9661E),
        ),
        // La vara con la bola de flores.
        _Trazo(
          ParteHuerto.tallo,
          _rama(
            const [Offset(150, 164), Offset(156, 100), Offset(160, 44)],
            5,
            4,
          ),
          const Color(0xFF6FA84A),
        ),
        // La bola de flores: muchas florecitas blancas sobre una esfera.
        _Trazo(
          ParteHuerto.flor,
          _circulo(160, 32, 20),
          const Color(0xFFE9DDF3),
          borde: const Color(0xFFB9A6CF),
          redondo: true,
        ),
        for (final (r, n, giro) in const [(15.0, 10, 0.0), (7.0, 5, .5)])
          for (var i = 0; i < n; i++)
            ..._flor(
              _polar(const Offset(160, 32), giro + i * 2 * math.pi / n, r),
              5,
              const Color(0xFFFCF8FF),
              n: 6,
              centro: const Color(0xFFB7CF86),
              giro: i * .7,
            ),
        ..._flor(
          const Offset(160, 32),
          5,
          const Color(0xFFFCF8FF),
          n: 6,
          centro: const Color(0xFFB7CF86),
        ),
      ];
    case 'alcachofa':
      List<_Trazo> cabeza(Offset c, double r, {bool cosecha = true}) => [
        _Trazo(
          ParteHuerto.flor,
          _ovalo(c.dx, c.dy, r * 1.7, r * 1.9),
          const Color(0xFF4F7F38),
          cosecha: cosecha,
        ),
        // Las escamas: las de abajo tapan a las de arriba.
        for (final (fila, n) in [(-.62, 3), (-.22, 4), (.18, 5), (.56, 4)])
          for (var i = 0; i < n; i++)
            _Trazo(
              ParteHuerto.flor,
              _perfil(
                Offset(
                  c.dx + (i - (n - 1) / 2) * r * .4,
                  c.dy + r * fila + r * .5,
                ),
                Offset(
                  c.dx + (i - (n - 1) / 2) * r * .43,
                  c.dy + r * fila - r * .42,
                ),
                (t) => r * .23 * math.sin(math.pi * math.pow(t, .5)),
              ),
              Color.lerp(
                const Color(0xFF7FAE55),
                const Color(0xFF8C6A9E),
                (fila + .62) * .35,
              )!,
              borde: const Color(0xFF3B5E2A),
              cosecha: cosecha,
            ),
      ];
      return [
        ..._raices(const Offset(150, 206), largo: 66),
        // Hojas grandes, plateadas y muy recortadas.
        for (final (y, ang, largo) in [
          (194.0, -1.42, 118.0),
          (194.0, 1.42, 118.0),
          (186.0, -1.05, 112.0),
          (186.0, 1.05, 112.0),
        ])
          _lamina(
            ParteHuerto.hoja,
            [
              Offset(150, y),
              _polar(Offset(150, y), ang * .85, largo * .5) +
                  const Offset(0, -12),
              _polar(Offset(150, y), ang, largo),
            ],
            26,
            const Color(0xFF85AA8E),
            perfil: (t) =>
                _lanceolada(t) * (.42 + .58 * math.sin(t * 6 * math.pi).abs()),
            venas: 0,
            borde: const Color(0xFF4E6E58),
            colorVenas: const Color(0xFFE9F1EA),
          ),
        _Trazo(
          ParteHuerto.tallo,
          _rama(
            const [Offset(150, 198), Offset(150, 140), Offset(150, 84)],
            12,
            10,
          ),
          const Color(0xFF8FB06A),
          lineas: const [
            [Offset(147, 196), Offset(147, 88)],
            [Offset(153, 196), Offset(153, 88)],
          ],
          colorLineas: const Color(0xFF6F9050),
        ),
        _Trazo(
          ParteHuerto.tallo,
          _rama(
            const [Offset(150, 152), Offset(120, 130), Offset(104, 112)],
            7,
            6,
          ),
          const Color(0xFF8FB06A),
        ),
        _Trazo(
          ParteHuerto.tallo,
          _rama(
            const [Offset(150, 146), Offset(184, 126), Offset(200, 116)],
            7,
            6,
          ),
          const Color(0xFF8FB06A),
        ),
        // Dos capullos cerrados, hechos de escamas: los que comemos.
        ...cabeza(const Offset(150, 60), 25),
        ...cabeza(const Offset(102, 96), 17),
        // Uno que se dejó abrir: el penacho morado.
        ...cabeza(const Offset(202, 110), 13, cosecha: false),
        for (var i = -5; i <= 5; i++)
          _Trazo(
            ParteHuerto.flor,
            _rama(
              [
                const Offset(202, 100),
                _polar(const Offset(202, 100), i * .14, 24 - i.abs() * 1.2),
              ],
              3,
              1.6,
            ),
            i.isEven ? const Color(0xFF8B3FD6) : const Color(0xFFB57CF0),
          ),
      ];
    case 'guisante':
      List<_Trazo> florGuisante(Offset c) => [
        _Trazo(
          ParteHuerto.flor,
          _radial(
            c + const Offset(0, -5),
            (a) => 9 * (1 - .12 * math.cos(2 * a)),
            ancho: 1.1,
          ),
          Colors.white,
          borde: const Color(0xFFB9A6D9),
          lineas: [
            for (final d in [-.5, 0.0, .5])
              [c + Offset(d * 3, 0), c + Offset(d * 12, -12)],
          ],
          colorLineas: const Color(0xFFD8CBEF),
        ),
        _Trazo(
          ParteHuerto.flor,
          _union([
            _ovalo(c.dx - 5, c.dy + 4, 9, 7, -.5),
            _ovalo(c.dx + 5, c.dy + 4, 9, 7, .5),
          ]),
          const Color(0xFFF7F0FF),
          borde: const Color(0xFFB9A6D9),
        ),
      ];
      return [
        ..._raices(const Offset(150, 206)),
        // La caña en la que trepa.
        _Trazo(
          null,
          _tramo(const Offset(184, 212), const Offset(184, 24), 5),
          const Color(0xFFD6B98C),
          lineas: const [
            [Offset(181, 150), Offset(187, 150)],
            [Offset(181, 90), Offset(187, 90)],
          ],
          colorLineas: const Color(0xFFA9895C),
        ),
        _Trazo(
          ParteHuerto.tallo,
          _rama(
            const [
              Offset(150, 200),
              Offset(160, 168),
              Offset(154, 138),
              Offset(166, 108),
              Offset(160, 80),
              Offset(170, 52),
              Offset(166, 36),
            ],
            5,
            3.4,
          ),
          const Color(0xFF7DB346),
        ),
        // Hojuelas ovaladas por parejas.
        for (final (n, lado) in [
          (const Offset(159, 168), -1.0),
          (const Offset(159, 168), 1.0),
          (const Offset(155, 138), -1.0),
          (const Offset(164, 108), -1.0),
          (const Offset(161, 80), -1.0),
          (const Offset(161, 80), 1.0),
          (const Offset(169, 54), -1.0),
        ])
          _lamina(
            ParteHuerto.hoja,
            [n, n + Offset(lado * 14, -4), n + Offset(lado * 28, 2)],
            10,
            const Color(0xFF8CC867),
            perfil: _eliptica,
            venas: 3,
            borde: const Color(0xFF4D7C2A),
          ),
        // Zarcillos que se enroscan en la caña.
        for (final y in [146.0, 116.0, 88.0, 60.0])
          _Trazo(
            ParteHuerto.hoja,
            _rama(
              [
                Offset(162, y),
                Offset(172, y - 6),
                Offset(181, y - 8),
                Offset(188, y - 4),
                Offset(186, y + 2),
                Offset(181, y),
              ],
              1.6,
              1.1,
            ),
            const Color(0xFF7DB346),
          ),
        ...florGuisante(const Offset(166, 26)),
        ...florGuisante(const Offset(136, 112)),
        _Trazo(
          ParteHuerto.flor,
          _rama(const [Offset(156, 128), Offset(140, 118)], 1.4),
          _tallo,
        ),
        // Una vaina cerrada, que deja ver los bultitos de los guisantes.
        _Trazo(
          ParteHuerto.fruto,
          _rama(const [
            Offset(158, 150),
            Offset(130, 146),
            Offset(116, 154),
          ], 1.6),
          _tallo,
        ),
        _Trazo(
          ParteHuerto.fruto,
          _cinta(
            _suave(const [
              Offset(116, 152),
              Offset(108, 172),
              Offset(108, 196),
            ]),
            (t) =>
                9 *
                math.sin(math.pi * math.pow(t, .8)) *
                (1 + .14 * math.sin(t * 5 * math.pi).abs()),
          ),
          const Color(0xFF6FAE2E),
          redondo: true,
        ),
        // Otra, abierta, con los guisantes en fila.
        _Trazo(
          ParteHuerto.fruto,
          _rama(const [
            Offset(162, 104),
            Offset(196, 108),
            Offset(206, 116),
          ], 1.6),
          _tallo,
        ),
        _Trazo(
          ParteHuerto.fruto,
          _perfil(
            const Offset(204, 114),
            const Offset(226, 194),
            (t) => 17 * math.sin(math.pi * math.pow(t, .8)),
          ),
          const Color(0xFF6FAE2E),
          borde: const Color(0xFF3F6212),
        ),
        _Trazo(
          ParteHuerto.fruto,
          _perfil(
            const Offset(206, 120),
            const Offset(224, 188),
            (t) => 11 * math.sin(math.pi * math.pow(t, .8)),
          ),
          const Color(0xFFE4F5C4),
          plano: true,
        ),
        for (final t in [.2, .37, .54, .71])
          _Trazo(
            ParteHuerto.semilla,
            _circulo(205.5 + 18 * t, 120 + 68 * t, 7),
            const Color(0xFF7CC242),
            borde: const Color(0xFF3F6212),
            cosecha: true,
            redondo: true,
          ),
      ];
    case 'boniato':
      return [
        // Raíces gordas y alargadas, con raicillas en las puntas.
        for (final ctrl in const [
          [Offset(140, 210), Offset(110, 236), Offset(86, 278)],
          [Offset(160, 210), Offset(194, 238), Offset(218, 282)],
          [Offset(150, 214), Offset(156, 258), Offset(152, 302)],
        ]) ...[
          _Trazo(
            ParteHuerto.raiz,
            _rama([ctrl.last, ctrl.last + (ctrl.last - ctrl[1]) * .3], 1.8, .8),
            _raizClara,
          ),
          _Trazo(
            ParteHuerto.raiz,
            _cinta(
              _suave(ctrl),
              (t) => 2.5 + 15 * math.sin(math.pi * math.pow(t, .85)),
            ),
            const Color(0xFFB4235A),
            borde: const Color(0xFF6E1239),
            cosecha: true,
            redondo: true,
            lineas: [
              [
                ctrl[0] + const Offset(-3, 8),
                ctrl[1] + const Offset(-4, 0),
                ctrl[2] + const Offset(-2, -10),
              ],
            ],
            colorLineas: const Color(0xFFD45A87),
          ),
        ],
        ..._raices(
          const Offset(150, 206),
          largo: 24,
          abre: 1.2,
          n: 4,
          grosor: 2,
        ),
        // Tallos que se arrastran por el suelo y hojas en forma de corazón.
        for (final ctrl in const [
          [Offset(150, 199), Offset(100, 190), Offset(36, 197)],
          [Offset(150, 199), Offset(210, 190), Offset(272, 197)],
          [Offset(150, 199), Offset(146, 160), Offset(152, 116)],
        ])
          _Trazo(ParteHuerto.tallo, _rama(ctrl, 4, 3), const Color(0xFF7C8F3A)),
        for (final (desde, x, y, g, r) in [
          (const Offset(96, 191), 90.0, 166.0, -.3, 20.0),
          (const Offset(206, 191), 216.0, 166.0, .3, 20.0),
          (const Offset(147, 156), 122.0, 140.0, -.5, 21.0),
          (const Offset(150, 134), 178.0, 126.0, .5, 21.0),
          (const Offset(152, 118), 152.0, 94.0, 0.0, 23.0),
          (const Offset(256, 195), 262.0, 174.0, .35, 15.0),
          (const Offset(46, 196), 40.0, 176.0, -.35, 15.0),
        ]) ...[
          _Trazo(
            ParteHuerto.hoja,
            _rama([desde, _polar(Offset(x, y), g, -r * .45)], 2),
            const Color(0xFF7C8F3A),
          ),
          _Trazo(
            ParteHuerto.hoja,
            _corazon(Offset(x, y), r, g),
            _verde,
            borde: _verdeOscuro,
            lineas: [
              for (final d in [-.9, -.45, 0.0, .45, .9])
                [
                  _polar(Offset(x, y), g, -r * .45),
                  _polar(
                    _polar(Offset(x, y), g, -r * .45),
                    g + d,
                    r * (1.1 - d.abs() * .35),
                  ),
                ],
            ],
            colorLineas: const Color(0xFF9EDCAF),
          ),
        ],
        // La flor, una trompeta lila.
        _Trazo(
          ParteHuerto.flor,
          _rama(const [Offset(70, 193), Offset(66, 170), Offset(72, 154)], 2),
          const Color(0xFF7C8F3A),
        ),
        _Trazo(
          ParteHuerto.flor,
          _union([
            _perfil(
              const Offset(72, 156),
              const Offset(78, 128),
              (t) => 2.5 + 11 * math.pow(t, 2.2),
            ),
            _ovalo(78, 127, 28, 10, .2),
          ]),
          const Color(0xFFC9A6F2),
          borde: const Color(0xFF8B5CC9),
        ),
        _Trazo(
          ParteHuerto.flor,
          _ovalo(78, 127, 10, 4, .2),
          const Color(0xFF6D28D9),
          plano: true,
        ),
      ];
  }
  return null;
}
