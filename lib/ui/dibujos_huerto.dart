import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

// Las plantas enteras de «Del huerto a la mesa»: raíz, tallo, hojas, flores,
// frutos y semillas, cada parte con su forma. Se toca la parte de verdad
// (la forma con la que se pinta), no un círculo aproximado.
//
// Se dibujan sobre 300 × 320 puntos; la tierra empieza en y = 200.

/// Las partes de una planta que se pueden tocar, de la más pequeña (que va
/// encima) a la más grande.
enum ParteHuerto { semilla, fruto, flor, hoja, tallo, raiz }

/// Id de la opción del catálogo de cada parte.
String idParteHuerto(ParteHuerto p) => 'huerta-${p.name}';

ParteHuerto? parteHuertoDeId(String id) {
  for (final p in ParteHuerto.values) {
    if (idParteHuerto(p) == id) return p;
  }
  return null;
}

const anchoHuerto = 300.0;
const altoHuerto = 320.0;
const _suelo = 200.0;

/// Plantas que se saben dibujar.
const plantasHuerto = {
  'zanahoria',
  'lechuga',
  'tomatera',
  'brocoli',
  'esparrago',
  'fresera',
  'pimiento',
  'patata',
  'cebolla',
  'alcachofa',
  'guisante',
  'boniato',
  'trigo',
  'olivo',
  'remolacha',
  'roble',
  'algodonero',
  'menta',
};

class _Trazo {
  const _Trazo(this.parte, this.forma, this.color, [this.borde]);

  final ParteHuerto? parte;
  final Path forma;
  final Color color;
  final Color? borde;
}

Path _ovalo(double x, double y, double w, double h, [double giro = 0]) {
  final p = Path()
    ..addOval(Rect.fromCenter(center: Offset.zero, width: w, height: h));
  return p.transform(
    (Matrix4.identity()
          ..translateByDouble(x, y, 0, 1)
          ..rotateZ(giro))
        .storage,
  );
}

Path _circulo(double x, double y, double r) =>
    Path()..addOval(Rect.fromCircle(center: Offset(x, y), radius: r));

/// Un trozo recto con grosor (tallos, raíces finas, troncos).
Path _tramo(Offset a, Offset b, double grosor) {
  final d = b - a;
  final n = Offset(-d.dy, d.dx) / d.distance * (grosor / 2);
  final cuerpo = Path()
    ..moveTo(a.dx + n.dx, a.dy + n.dy)
    ..lineTo(b.dx + n.dx, b.dy + n.dy)
    ..lineTo(b.dx - n.dx, b.dy - n.dy)
    ..lineTo(a.dx - n.dx, a.dy - n.dy)
    ..close();
  // Unidas, para que los extremos redondos no dejen un hueco al solaparse.
  final puntas = Path()
    ..addOval(Rect.fromCircle(center: b, radius: grosor / 2))
    ..addOval(Rect.fromCircle(center: a, radius: grosor / 2));
  return Path.combine(PathOperation.union, cuerpo, puntas);
}

/// Una hoja en punta de [base] a [punta], con [ancho] en el medio.
Path _hoja(Offset base, Offset punta, double ancho) {
  final d = punta - base;
  final n = Offset(-d.dy, d.dx) / d.distance * ancho;
  final medio = base + d * .5;
  return Path()
    ..moveTo(base.dx, base.dy)
    ..quadraticBezierTo(medio.dx + n.dx, medio.dy + n.dy, punta.dx, punta.dy)
    ..quadraticBezierTo(medio.dx - n.dx, medio.dy - n.dy, base.dx, base.dy)
    ..close();
}

Path _poligono(List<Offset> puntos) => Path()..addPolygon(puntos, true);

const _verde = Color(0xFF16A34A);
const _verdeOscuro = Color(0xFF15803D);
const _verdeClaro = Color(0xFF4ADE80);
const _tallo = Color(0xFF65A30D);
const _raiz = Color(0xFFE7D3A8);
const _madera = Color(0xFF78350F);

/// Raíces finas que salen de [desde].
List<_Trazo> _raicesFinas(Offset desde, {double largo = 60}) => [
  for (final (dx, dy) in [(-34.0, 1.0), (-14.0, 1.2), (8.0, 1.25), (30.0, 1.0)])
    _Trazo(
      ParteHuerto.raiz,
      _tramo(desde, desde + Offset(dx, largo * dy), 4),
      _raiz,
    ),
  _Trazo(
    ParteHuerto.raiz,
    _tramo(desde, desde + Offset(0, largo * .8), 5),
    _raiz,
  ),
];

/// Florecitas de cinco pétalos.
List<_Trazo> _flores(
  List<Offset> sitios,
  Color petalo, {
  double r = 7,
  Color centro = const Color(0xFFFACC15),
}) => [
  for (final s in sitios) ...[
    for (var i = 0; i < 5; i++)
      _Trazo(
        ParteHuerto.flor,
        _circulo(
          s.dx + r * .8 * math.cos(i * 2 * math.pi / 5),
          s.dy + r * .8 * math.sin(i * 2 * math.pi / 5),
          r * .6,
        ),
        petalo,
      ),
    _Trazo(ParteHuerto.flor, _circulo(s.dx, s.dy, r * .4), centro),
  ],
];

/// Hojas compuestas (como las de la tomatera o la patatera).
List<_Trazo> _hojasCompuestas(List<(Offset, Offset)> nervios, Color color) => [
  for (final (a, b) in nervios) ...[
    _Trazo(ParteHuerto.hoja, _tramo(a, b, 3), color),
    for (final t in [.35, .65, 1.0])
      _Trazo(
        ParteHuerto.hoja,
        _ovalo(
          a.dx + (b.dx - a.dx) * t,
          a.dy + (b.dy - a.dy) * t,
          20,
          11,
          math.atan2(b.dy - a.dy, b.dx - a.dx) + (t == 1 ? 0 : .9),
        ),
        color,
      ),
  ],
];

List<_Trazo> _trazosPlanta(String planta) {
  const base = Offset(150, _suelo);
  switch (planta) {
    case 'zanahoria':
      return [
        _Trazo(
          ParteHuerto.raiz,
          _poligono(const [
            Offset(134, 198),
            Offset(166, 198),
            Offset(150, 292),
          ]),
          const Color(0xFFEA580C),
          const Color(0xFF9A3412),
        ),
        _Trazo(
          ParteHuerto.raiz,
          _tramo(const Offset(150, 290), const Offset(150, 306), 2.5),
          _raiz,
        ),
        _Trazo(
          ParteHuerto.tallo,
          _tramo(base, const Offset(150, 64), 6),
          _tallo,
        ),
        for (final (dx, dy) in [
          (-62.0, -70.0),
          (62.0, -70.0),
          (-44.0, -104.0),
          (44.0, -104.0),
          (-70.0, -30.0),
          (70.0, -30.0),
        ])
          _Trazo(
            ParteHuerto.hoja,
            _hoja(const Offset(150, 196), Offset(150 + dx, 196 + dy), 10),
            _verde,
          ),
        // La umbela: muchas florecitas blancas en un paraguas.
        for (final dx in [-24.0, -12.0, 0.0, 12.0, 24.0])
          _Trazo(
            ParteHuerto.flor,
            _circulo(150 + dx, 56 - (24 - dx.abs()) * .25, 7),
            const Color(0xFFF8FAFC),
            const Color(0xFFCBD5E1),
          ),
      ];
    case 'lechuga':
      return [
        ..._raicesFinas(base),
        _Trazo(
          ParteHuerto.tallo,
          _tramo(base, const Offset(150, 52), 5),
          _tallo,
        ),
        for (final (x, y, w, h) in [
          (112.0, 180.0, 70.0, 44.0),
          (188.0, 180.0, 70.0, 44.0),
          (128.0, 162.0, 64.0, 48.0),
          (172.0, 162.0, 64.0, 48.0),
          (150.0, 150.0, 60.0, 52.0),
        ])
          _Trazo(
            ParteHuerto.hoja,
            _ovalo(x, y, w, h),
            _verdeClaro,
            _verdeOscuro,
          ),
        ..._flores(const [
          Offset(150, 44),
          Offset(136, 60),
          Offset(164, 62),
        ], const Color(0xFFFDE047)),
      ];
    case 'tomatera':
    case 'pimiento':
      final pimiento = planta == 'pimiento';
      return [
        ..._raicesFinas(base),
        _Trazo(
          ParteHuerto.tallo,
          _tramo(base, const Offset(150, 46), 8),
          _tallo,
        ),
        _Trazo(
          ParteHuerto.tallo,
          _tramo(const Offset(150, 130), const Offset(206, 104), 6),
          _tallo,
        ),
        _Trazo(
          ParteHuerto.tallo,
          _tramo(const Offset(150, 96), const Offset(96, 74), 6),
          _tallo,
        ),
        ..._hojasCompuestas([
          (const Offset(150, 160), const Offset(92, 140)),
          (const Offset(150, 70), const Offset(196, 52)),
          (const Offset(150, 176), const Offset(206, 166)),
        ], _verde),
        ..._flores(
          const [Offset(98, 70), Offset(150, 40)],
          pimiento ? const Color(0xFFF8FAFC) : const Color(0xFFFACC15),
          centro: pimiento ? const Color(0xFFFACC15) : const Color(0xFFCA8A04),
        ),
        if (pimiento) ...[
          _Trazo(
            ParteHuerto.fruto,
            _ovalo(204, 134, 26, 50),
            const Color(0xFFDC2626),
            const Color(0xFF7F1D1D),
          ),
          _Trazo(
            ParteHuerto.fruto,
            _ovalo(96, 106, 22, 44, .2),
            const Color(0xFF16A34A),
            const Color(0xFF14532D),
          ),
        ] else ...[
          _Trazo(
            ParteHuerto.fruto,
            _circulo(204, 128, 17),
            const Color(0xFFEF4444),
            const Color(0xFF991B1B),
          ),
          _Trazo(
            ParteHuerto.fruto,
            _circulo(186, 150, 14),
            const Color(0xFFF97316),
            const Color(0xFF9A3412),
          ),
          _Trazo(
            ParteHuerto.fruto,
            _circulo(98, 98, 15),
            const Color(0xFF84CC16),
            const Color(0xFF3F6212),
          ),
        ],
      ];
    case 'alcachofa':
      return [
        ..._raicesFinas(base),
        _Trazo(
          ParteHuerto.tallo,
          _tramo(base, const Offset(150, 70), 10),
          _tallo,
        ),
        for (final dx in [-1.0, 1.0])
          _Trazo(
            ParteHuerto.tallo,
            _tramo(const Offset(150, 140), Offset(150 + dx * 46, 104), 7),
            _tallo,
          ),
        for (final (dx, dy) in [
          (-96.0, -34.0),
          (96.0, -34.0),
          (-70.0, -74.0),
          (70.0, -74.0),
        ])
          _Trazo(
            ParteHuerto.hoja,
            _poligono([
              const Offset(150, 192),
              Offset(150 + dx * .35, 192 + dy * .2 - 14),
              Offset(150 + dx * .5, 192 + dy * .55),
              Offset(150 + dx * .7, 192 + dy * .45 - 10),
              Offset(150 + dx, 192 + dy),
              Offset(150 + dx * .75, 192 + dy * .3 + 8),
              Offset(150 + dx * .4, 196),
            ]),
            const Color(0xFF7C9A92),
            const Color(0xFF4B6B63),
          ),
        // Dos capullos cerrados (los que comemos) y uno ya abierto.
        for (final (x, y, w, h) in [
          (150.0, 58.0, 36.0, 42.0),
          (104.0, 96.0, 28.0, 32.0),
        ]) ...[
          _Trazo(
            ParteHuerto.flor,
            _ovalo(x, y, w, h),
            const Color(0xFF65A30D),
            const Color(0xFF365314),
          ),
          for (final f in [-.25, .05, .3])
            _Trazo(
              ParteHuerto.flor,
              _ovalo(x, y + h * f, w * .8, h * .22),
              const Color(0xFF84CC16),
              const Color(0xFF365314),
            ),
        ],
        _Trazo(
          ParteHuerto.flor,
          _ovalo(196, 104, 26, 22),
          const Color(0xFF65A30D),
          const Color(0xFF365314),
        ),
        for (final dx in [-9.0, -3.0, 3.0, 9.0])
          _Trazo(
            ParteHuerto.flor,
            _tramo(Offset(196 + dx * .4, 96), Offset(196 + dx, 80), 4),
            const Color(0xFF9333EA),
          ),
      ];
    case 'brocoli':
      return [
        ..._raicesFinas(base),
        _Trazo(
          ParteHuerto.tallo,
          _tramo(base, const Offset(150, 112), 22),
          const Color(0xFFA3E635),
        ),
        for (final (dx, dy) in [
          (-82.0, -30.0),
          (82.0, -30.0),
          (-70.0, -70.0),
          (70.0, -70.0),
        ])
          _Trazo(
            ParteHuerto.hoja,
            _hoja(const Offset(150, 186), Offset(150 + dx, 186 + dy), 22),
            const Color(0xFF4D7C0F),
            const Color(0xFF365314),
          ),
        for (final (dx, dy) in [
          (0.0, 0.0),
          (-22.0, 8.0),
          (22.0, 8.0),
          (-12.0, -16.0),
          (12.0, -16.0),
          (-30.0, -6.0),
          (30.0, -6.0),
        ])
          _Trazo(
            ParteHuerto.flor,
            _circulo(150 + dx, 98 + dy, 16),
            const Color(0xFF166534),
            const Color(0xFF14532D),
          ),
      ];
    case 'esparrago':
      return [
        for (final (dx, dy) in [
          (-40.0, 40.0),
          (-16.0, 60.0),
          (16.0, 58.0),
          (42.0, 38.0),
        ])
          _Trazo(
            ParteHuerto.raiz,
            _tramo(const Offset(150, 210), Offset(150 + dx, 210 + dy), 9),
            _raiz,
          ),
        // Los turiones que brotan y una mata ya crecida como un plumero.
        for (final (x, top) in [(110.0, 128.0), (146.0, 110.0), (178.0, 140.0)])
          _Trazo(
            ParteHuerto.tallo,
            _tramo(Offset(x, 206), Offset(x, top), 13),
            const Color(0xFF84CC16),
            const Color(0xFF3F6212),
          ),
        _Trazo(
          ParteHuerto.tallo,
          _tramo(const Offset(236, 206), const Offset(236, 40), 6),
          _tallo,
        ),
        for (final (y, dx) in [(60.0, -1.0), (80.0, 1.0), (100.0, -1.0)])
          for (final d in [18.0, 30.0])
            _Trazo(
              ParteHuerto.hoja,
              _hoja(Offset(236, y), Offset(236 + dx * d, y - 18), 3),
              _verdeClaro,
            ),
        ..._flores(
          const [Offset(224, 128), Offset(250, 120)],
          const Color(0xFFD9F99D),
          r: 5,
        ),
        _Trazo(
          ParteHuerto.fruto,
          _circulo(222, 150, 6),
          const Color(0xFFDC2626),
        ),
        _Trazo(
          ParteHuerto.fruto,
          _circulo(250, 146, 6),
          const Color(0xFFDC2626),
        ),
      ];
    case 'fresera':
      return [
        ..._raicesFinas(base, largo: 46),
        _Trazo(
          ParteHuerto.tallo,
          _tramo(const Offset(150, 196), const Offset(270, 196), 5),
          _tallo,
        ),
        _Trazo(
          ParteHuerto.tallo,
          _tramo(base, const Offset(150, 150), 7),
          _tallo,
        ),
        for (final (x, y) in [(104.0, 96.0), (150.0, 80.0), (196.0, 96.0)]) ...[
          _Trazo(
            ParteHuerto.hoja,
            _tramo(const Offset(150, 150), Offset(x, y + 20), 3),
            _verde,
          ),
          for (final g in [-.6, 0.0, .6])
            _Trazo(
              ParteHuerto.hoja,
              _ovalo(x + 16 * math.sin(g), y - 4 + 10 * g.abs(), 18, 28, g),
              _verde,
              _verdeOscuro,
            ),
        ],
        ..._flores(const [
          Offset(86, 150),
          Offset(214, 140),
        ], const Color(0xFFF8FAFC)),
        for (final (x, y) in [(118.0, 172.0), (184.0, 168.0)])
          _Trazo(
            ParteHuerto.fruto,
            _poligono([
              Offset(x - 12, y - 10),
              Offset(x + 12, y - 10),
              Offset(x, y + 16),
            ]),
            const Color(0xFFE11D48),
            const Color(0xFF881337),
          ),
      ];
    case 'patata':
      return [
        ..._raicesFinas(const Offset(150, 206), largo: 40),
        _Trazo(
          ParteHuerto.tallo,
          _tramo(base, const Offset(150, 70), 8),
          _tallo,
        ),
        // Tallos bajo tierra con las patatas al final (con sus ojos).
        for (final (x, y) in [
          (96.0, 240.0),
          (204.0, 246.0),
          (140.0, 276.0),
        ]) ...[
          _Trazo(
            ParteHuerto.tallo,
            _tramo(const Offset(150, 206), Offset(x, y), 4),
            const Color(0xFFD6D3D1),
          ),
          _Trazo(
            ParteHuerto.tallo,
            _ovalo(x, y, 42, 30, .3),
            const Color(0xFFD4A373),
            const Color(0xFF7C4A1E),
          ),
          for (final (ox, oy) in [(-8.0, -4.0), (9.0, 5.0)])
            _Trazo(
              ParteHuerto.tallo,
              _circulo(x + ox, y + oy, 2.2),
              const Color(0xFF7C4A1E),
            ),
        ],
        ..._hojasCompuestas([
          (const Offset(150, 170), const Offset(92, 150)),
          (const Offset(150, 150), const Offset(208, 132)),
          (const Offset(150, 110), const Offset(100, 92)),
        ], _verde),
        ..._flores(const [
          Offset(150, 58),
          Offset(178, 72),
        ], const Color(0xFFE9D5FF)),
        _Trazo(
          ParteHuerto.fruto,
          _circulo(204, 92, 9),
          const Color(0xFF84CC16),
          const Color(0xFF3F6212),
        ),
      ];
    case 'cebolla':
      return [
        ..._raicesFinas(const Offset(150, 222), largo: 50),
        _Trazo(
          ParteHuerto.tallo,
          _ovalo(150, 222, 34, 8),
          const Color(0xFFD6D3D1),
        ),
        // El bulbo: hojas gruesas en capas, pegadas a un tallo cortito.
        for (final (w, h, c) in [
          (78.0, 62.0, Color(0xFFC2410C)),
          (58.0, 48.0, Color(0xFFFDBA74)),
          (36.0, 32.0, Color(0xFFFFEDD5)),
        ])
          _Trazo(ParteHuerto.hoja, _ovalo(150, 196, w, h), c),
        for (final dx in [-30.0, -12.0, 12.0, 30.0])
          _Trazo(
            ParteHuerto.hoja,
            _tramo(Offset(150 + dx * .3, 170), Offset(150 + dx * 1.6, 70), 9),
            _verde,
          ),
        _Trazo(
          ParteHuerto.tallo,
          _tramo(const Offset(150, 168), const Offset(152, 48), 6),
          _tallo,
        ),
        for (final (dx, dy) in [
          (0.0, 0.0),
          (-10.0, 6.0),
          (10.0, 6.0),
          (-6.0, -8.0),
          (6.0, -8.0),
        ])
          _Trazo(
            ParteHuerto.flor,
            _circulo(152 + dx, 38 + dy, 7),
            const Color(0xFFF5D0FE),
            const Color(0xFFA21CAF),
          ),
      ];
    case 'guisante':
      return [
        ..._raicesFinas(base),
        _Trazo(
          ParteHuerto.tallo,
          _tramo(base, const Offset(140, 130), 5),
          _tallo,
        ),
        _Trazo(
          ParteHuerto.tallo,
          _tramo(const Offset(140, 130), const Offset(158, 50), 5),
          _tallo,
        ),
        for (final (x, y, g) in [
          (120.0, 170.0, -.4),
          (166.0, 150.0, .4),
          (120.0, 104.0, -.4),
          (170.0, 80.0, .4),
        ])
          _Trazo(
            ParteHuerto.hoja,
            _ovalo(x, y, 26, 16, g),
            _verde,
            _verdeOscuro,
          ),
        ..._flores(const [Offset(160, 44)], const Color(0xFFF8FAFC)),
        _Trazo(
          ParteHuerto.fruto,
          _ovalo(98, 140, 22, 64, .5),
          const Color(0xFF65A30D),
          const Color(0xFF365314),
        ),
        // Una vaina abierta: la vaina es el fruto y las bolitas, semillas.
        _Trazo(
          ParteHuerto.fruto,
          _ovalo(206, 124, 34, 84, -.4),
          const Color(0xFF65A30D),
          const Color(0xFF365314),
        ),
        for (final t in [-24.0, -8.0, 8.0, 24.0])
          _Trazo(
            ParteHuerto.semilla,
            _circulo(206 - t * math.sin(.4), 124 + t * math.cos(.4), 7.5),
            const Color(0xFFA3E635),
            const Color(0xFF3F6212),
          ),
      ];
    case 'boniato':
      return [
        for (final (x, y, g) in [
          (110.0, 246.0, .7),
          (190.0, 250.0, -.7),
          (150.0, 276.0, 0.0),
        ])
          _Trazo(
            ParteHuerto.raiz,
            _ovalo(x, y, 30, 66, g),
            const Color(0xFFBE185D),
            const Color(0xFF831843),
          ),
        ..._raicesFinas(const Offset(150, 206), largo: 30),
        for (final dx in [-1.0, 1.0])
          _Trazo(
            ParteHuerto.tallo,
            _tramo(base, Offset(150 + dx * 110, 186), 5),
            _tallo,
          ),
        _Trazo(
          ParteHuerto.tallo,
          _tramo(base, const Offset(150, 120), 5),
          _tallo,
        ),
        for (final (x, y) in [
          (80.0, 166.0),
          (220.0, 166.0),
          (128.0, 140.0),
          (172.0, 128.0),
        ])
          _Trazo(
            ParteHuerto.hoja,
            _poligono([
              Offset(x, y + 16),
              Offset(x - 16, y - 4),
              Offset(x - 6, y - 14),
              Offset(x, y - 6),
              Offset(x + 6, y - 14),
              Offset(x + 16, y - 4),
            ]),
            _verde,
            _verdeOscuro,
          ),
        ..._flores(
          const [Offset(150, 108), Offset(254, 176)],
          const Color(0xFFC084FC),
          r: 9,
        ),
      ];
    case 'trigo':
      return [
        ..._raicesFinas(base, largo: 70),
        for (final dx in [-26.0, 0.0, 26.0]) ...[
          _Trazo(
            ParteHuerto.tallo,
            _tramo(base, Offset(150 + dx, 66), 5),
            const Color(0xFFCA8A04),
          ),
          _Trazo(
            ParteHuerto.hoja,
            _hoja(Offset(150 + dx * .6, 150), Offset(150 + dx * 3.2, 112), 6),
            const Color(0xFF84CC16),
          ),
          // La espiga: los granos son las semillas.
          for (var i = 0; i < 5; i++)
            for (final lado in [-1.0, 1.0])
              _Trazo(
                ParteHuerto.semilla,
                _ovalo(150 + dx + lado * 5, 60 - i * 9.0, 9, 12, lado * .4),
                const Color(0xFFEAB308),
                const Color(0xFF854D0E),
              ),
        ],
      ];
    case 'olivo':
    case 'roble':
      final roble = planta == 'roble';
      return [
        for (final (dx, dy) in [
          (-60.0, 40.0),
          (-20.0, 80.0),
          (20.0, 80.0),
          (60.0, 40.0),
        ])
          _Trazo(
            ParteHuerto.raiz,
            _tramo(const Offset(150, 204), Offset(150 + dx, 204 + dy), 9),
            const Color(0xFF92400E),
          ),
        _Trazo(
          ParteHuerto.tallo,
          _tramo(base, const Offset(150, 110), 30),
          _madera,
        ),
        for (final dx in [-56.0, 56.0])
          _Trazo(
            ParteHuerto.tallo,
            _tramo(const Offset(150, 120), Offset(150 + dx, 76), 12),
            _madera,
          ),
        for (final (x, y) in [
          (92.0, 70.0),
          (122.0, 50.0),
          (150.0, 42.0),
          (178.0, 50.0),
          (208.0, 70.0),
          (110.0, 92.0),
          (190.0, 92.0),
          (150.0, 72.0),
        ])
          _Trazo(
            ParteHuerto.hoja,
            roble
                ? _ovalo(x, y, 30, 20, (x - 150) / 120)
                : _hoja(Offset(x - 14, y + 6), Offset(x + 14, y - 6), 5),
            roble ? const Color(0xFF4D7C0F) : const Color(0xFF84A98C),
            roble ? const Color(0xFF365314) : const Color(0xFF52796F),
          ),
        if (roble)
          for (final x in [104.0, 196.0])
            _Trazo(
              ParteHuerto.flor,
              _tramo(Offset(x, 100), Offset(x + 2, 124), 5),
              const Color(0xFFFDE047),
            )
        else
          ..._flores(
            const [Offset(98, 50), Offset(204, 50)],
            const Color(0xFFF8FAFC),
            r: 5,
          ),
        for (final (x, y) in [(130.0, 96.0), (172.0, 100.0), (150.0, 58.0)])
          _Trazo(
            ParteHuerto.fruto,
            roble ? _ovalo(x, y, 12, 16) : _ovalo(x, y, 10, 13),
            roble ? const Color(0xFFA16207) : const Color(0xFF3F3F46),
            roble ? const Color(0xFF713F12) : null,
          ),
      ];
    case 'remolacha':
      return [
        _Trazo(
          ParteHuerto.raiz,
          _poligono(const [
            Offset(118, 196),
            Offset(182, 196),
            Offset(172, 250),
            Offset(150, 290),
            Offset(128, 250),
          ]),
          const Color(0xFFF5F5F4),
          const Color(0xFFA8A29E),
        ),
        _Trazo(
          ParteHuerto.raiz,
          _tramo(const Offset(150, 288), const Offset(150, 306), 3),
          _raiz,
        ),
        _Trazo(
          ParteHuerto.tallo,
          _ovalo(150, 192, 40, 12),
          const Color(0xFFA3E635),
        ),
        for (final (dx, dy) in [
          (-80.0, -50.0),
          (80.0, -50.0),
          (-46.0, -100.0),
          (46.0, -100.0),
          (0.0, -120.0),
        ])
          _Trazo(
            ParteHuerto.hoja,
            _hoja(const Offset(150, 188), Offset(150 + dx, 188 + dy), 22),
            _verde,
            _verdeOscuro,
          ),
      ];
    case 'algodonero':
      return [
        _Trazo(
          ParteHuerto.raiz,
          _tramo(const Offset(150, 200), const Offset(150, 290), 9),
          _raiz,
        ),
        ..._raicesFinas(const Offset(150, 214), largo: 50),
        _Trazo(
          ParteHuerto.tallo,
          _tramo(base, const Offset(150, 60), 8),
          const Color(0xFF7C2D12),
        ),
        _Trazo(
          ParteHuerto.tallo,
          _tramo(const Offset(150, 130), const Offset(206, 104), 5),
          const Color(0xFF7C2D12),
        ),
        for (final (x, y) in [(96.0, 150.0), (204.0, 160.0), (110.0, 90.0)])
          _Trazo(
            ParteHuerto.hoja,
            _poligono([
              Offset(x, y + 18),
              Offset(x - 22, y - 2),
              Offset(x - 10, y - 4),
              Offset(x, y - 22),
              Offset(x + 10, y - 4),
              Offset(x + 22, y - 2),
            ]),
            _verde,
            _verdeOscuro,
          ),
        ..._flores(const [Offset(150, 50)], const Color(0xFFFBCFE8), r: 11),
        // La cápsula abierta (el fruto) y la fibra blanca pegada a las
        // semillas.
        for (final g in [-.9, 0.0, .9])
          _Trazo(
            ParteHuerto.fruto,
            _hoja(
              const Offset(214, 124),
              Offset(214 + 30 * math.sin(g), 124 - 30 * math.cos(g) + 50),
              10,
            ),
            const Color(0xFF92400E),
          ),
        for (final (dx, dy) in [
          (0.0, 0.0),
          (-12.0, 6.0),
          (12.0, 6.0),
          (-6.0, -10.0),
          (6.0, -10.0),
        ])
          _Trazo(
            ParteHuerto.semilla,
            _circulo(214 + dx, 140 + dy, 10),
            const Color(0xFFF8FAFC),
            const Color(0xFF78716C),
          ),
      ];
    case 'menta':
      return [
        ..._raicesFinas(base, largo: 40),
        _Trazo(
          ParteHuerto.tallo,
          _tramo(const Offset(70, 204), const Offset(230, 204), 6),
          const Color(0xFFA16207),
        ),
        _Trazo(
          ParteHuerto.tallo,
          _tramo(base, const Offset(150, 66), 6),
          const Color(0xFF65A30D),
        ),
        for (final y in [176.0, 140.0, 104.0])
          for (final lado in [-1.0, 1.0])
            _Trazo(
              ParteHuerto.hoja,
              _ovalo(150 + lado * 26, y, 42, 22, lado * -.3),
              const Color(0xFF22C55E),
              const Color(0xFF166534),
            ),
        for (var i = 0; i < 4; i++)
          _Trazo(
            ParteHuerto.flor,
            _ovalo(150, 58 - i * 9.0, 16 - i * 2.0, 10),
            const Color(0xFFD8B4FE),
            const Color(0xFF7E22CE),
          ),
      ];
  }
  return const [];
}

/// Las formas de cada parte de la [planta], para saber qué se ha tocado.
Map<ParteHuerto, Path> formasPlantaHuerto(String planta) {
  final formas = <ParteHuerto, Path>{};
  for (final t in _trazosPlanta(planta)) {
    if (t.parte == null) continue;
    formas.putIfAbsent(t.parte!, Path.new).addPath(t.forma, Offset.zero);
  }
  return formas;
}

/// Un punto que cae dentro de cada parte y donde esa parte es la de encima.
Map<ParteHuerto, Offset> anclasPlantaHuerto(String planta) {
  final formas = formasPlantaHuerto(planta);
  final anclas = <ParteHuerto, Offset>{};
  for (final t in _trazosPlanta(planta)) {
    final parte = t.parte;
    if (parte == null || anclas.containsKey(parte)) continue;
    // El centro y, si no vale (otra parte lo tapa), puntos cada vez más
    // lejos dentro de su caja.
    final caja = t.forma.getBounds();
    for (final p in [
      caja.center,
      for (var i = 1; i < 5; i++)
        for (var j = 1; j < 5; j++)
          Offset(
            caja.left + caja.width * i / 5,
            caja.top + caja.height * j / 5,
          ),
    ]) {
      if (t.forma.contains(p) && parteHuertoEn(planta, p, formas) == parte) {
        anclas[parte] = p;
        break;
      }
    }
  }
  return anclas;
}

/// La parte que hay en [punto] (en las medidas del dibujo): la más pequeña
/// primero, porque va encima.
ParteHuerto? parteHuertoEn(
  String planta,
  Offset punto, [
  Map<ParteHuerto, Path>? formas,
]) {
  final f = formas ?? formasPlantaHuerto(planta);
  for (final p in ParteHuerto.values) {
    if (f[p]?.contains(punto) ?? false) return p;
  }
  return null;
}

/// La planta entera, con la tierra cortada para ver lo de abajo.
/// [resaltada] es la parte elegida; [buena] dice si es la correcta.
class PintorPlantaHuerto extends CustomPainter {
  const PintorPlantaHuerto({
    required this.planta,
    this.resaltada,
    this.buena = false,
  });

  final String planta;
  final ParteHuerto? resaltada;
  final bool buena;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / anchoHuerto, size.height / altoHuerto);
    // Cielo y tierra cortada.
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, anchoHuerto, _suelo),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFE0F2FE), Color(0xFFF0FDF4)],
        ).createShader(const Rect.fromLTWH(0, 0, anchoHuerto, _suelo)),
    );
    canvas.drawRect(
      const Rect.fromLTWH(0, _suelo, anchoHuerto, altoHuerto - _suelo),
      Paint()..color = const Color(0xFF8B5A2B),
    );
    final grano = Paint()..color = const Color(0xFF6B4423);
    for (var i = 0; i < 26; i++) {
      canvas.drawCircle(
        Offset((i * 47) % anchoHuerto, _suelo + 12 + (i * 29) % 110),
        2,
        grano,
      );
    }
    canvas.drawLine(
      const Offset(0, _suelo),
      const Offset(anchoHuerto, _suelo),
      Paint()
        ..color = const Color(0xFF4B2E14)
        ..strokeWidth = 3,
    );
    final trazos = _trazosPlanta(planta);
    // Primero lo grande y al final lo pequeño, que va encima.
    final orden = [...trazos]
      ..sort((a, b) => (b.parte?.index ?? 99).compareTo(a.parte?.index ?? 99));
    for (final t in orden) {
      canvas.drawPath(t.forma, Paint()..color = t.color);
      if (t.borde != null) {
        canvas.drawPath(
          t.forma,
          Paint()
            ..color = t.borde!
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5,
        );
      }
    }
    if (resaltada != null) {
      final forma = formasPlantaHuerto(planta)[resaltada];
      if (forma != null) {
        canvas.drawPath(
          forma,
          Paint()
            ..color = buena ? const Color(0xFF22C55E) : const Color(0xFFF59E0B)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 4,
        );
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(PintorPlantaHuerto old) =>
      old.planta != planta || old.resaltada != resaltada || old.buena != buena;
}
