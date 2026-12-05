import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

// Las plantas enteras de «Del huerto a la mesa»: raíz, tallo, hojas, flores,
// frutos y semillas, cada parte con su forma. La forma con la que se pinta
// cada parte es la misma que sirve para tocarla o para iluminarla.
//
// Se dibujan sobre 300 × 320 puntos; la tierra empieza en y = 200 y está
// cortada para ver lo que crece debajo.

/// Las partes de una planta, de la más pequeña (que va encima) a la más
/// grande.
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
  const _Trazo(
    this.parte,
    this.forma,
    this.color, {
    this.borde,
    this.nervio,
    this.cosecha = false,
    this.plano = false,
  });

  /// Sin parte: un adorno que no se toca (las barbas de la espiga…).
  final ParteHuerto? parte;
  final Path forma;
  final Color color;
  final Color? borde;

  /// El nervio central de una hoja.
  final (Offset, Offset)? nervio;

  /// Es lo que se cosecha o se usa de esta planta.
  final bool cosecha;

  /// Sin degradado ni borde (puntitos, rayas).
  final bool plano;
}

Color _aclarar(Color c, double f) => Color.lerp(c, Colors.white, f)!;
Color _oscurecer(Color c, double f) => Color.lerp(c, Colors.black, f)!;

// ---------------------------------------------------------------- Formas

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

Path _redondeado(Rect r, double radio) =>
    Path()..addRRect(RRect.fromRectAndRadius(r, Radius.circular(radio)));

Path _circulo(double x, double y, double r) =>
    Path()..addOval(Rect.fromCircle(center: Offset(x, y), radius: r));

Path _poligono(List<Offset> puntos) => Path()..addPolygon(puntos, true);

/// Una forma alargada de [base] a [punta] con el medio ancho que da
/// [ancho] en cada punto t (de 0 a 1).
Path _perfil(
  Offset base,
  Offset punta,
  double Function(double t) ancho, {
  int pasos = 28,
}) {
  final d = punta - base;
  final u = d / d.distance;
  final n = Offset(-u.dy, u.dx);
  final izq = <Offset>[];
  final der = <Offset>[];
  for (var i = 0; i <= pasos; i++) {
    final t = i / pasos;
    final p = base + d * t;
    final w = ancho(t);
    izq.add(p + n * w);
    der.add(p - n * w);
  }
  return _poligono([...izq, ...der.reversed]);
}

/// Un trozo recto con grosor y puntas redondas (tallos, raíces, troncos).
Path _tramo(Offset a, Offset b, double grosor) {
  final cuerpo = _perfil(a, b, (_) => grosor / 2, pasos: 2);
  final puntas = Path()
    ..addOval(Rect.fromCircle(center: b, radius: grosor / 2))
    ..addOval(Rect.fromCircle(center: a, radius: grosor / 2));
  return Path.combine(PathOperation.union, cuerpo, puntas);
}

/// Un tramo que adelgaza de [g0] a [g1].
Path _afilado(Offset a, Offset b, double g0, double g1) {
  final cuerpo = _perfil(a, b, (t) => (g0 + (g1 - g0) * t) / 2, pasos: 8);
  return Path.combine(
    PathOperation.union,
    cuerpo,
    Path()..addOval(Rect.fromCircle(center: a, radius: g0 / 2)),
  );
}

/// Una línea de varios tramos (una raíz que serpentea, un zarcillo).
Path _curva(List<Offset> puntos, double grosor) {
  var p = Path();
  for (var i = 0; i < puntos.length - 1; i++) {
    p = Path.combine(
      PathOperation.union,
      p,
      _tramo(puntos[i], puntos[i + 1], grosor),
    );
  }
  return p;
}

double _hojaAncho(double t) => math.sin(math.pi * math.pow(t, .75));

/// Una hoja normal, en punta.
Path _hoja(Offset base, Offset punta, double ancho) =>
    _perfil(base, punta, (t) => ancho * _hojaAncho(t));

/// Una hoja de borde ondulado o dentado.
Path _hojaRizada(Offset base, Offset punta, double ancho, {int ondas = 5}) =>
    _perfil(
      base,
      punta,
      (t) =>
          ancho *
          _hojaAncho(t) *
          (1 + .16 * math.sin(t * ondas * 2 * math.pi)).clamp(.6, 1.2),
      pasos: 48,
    );

/// Una hoja con lóbulos redondos, como la del roble.
Path _hojaLobulada(
  Offset base,
  Offset punta,
  double ancho, {
  int lobulos = 4,
}) => _perfil(
  base,
  punta,
  (t) =>
      ancho * _hojaAncho(t) * (.5 + .5 * math.sin(t * lobulos * math.pi).abs()),
  pasos: 48,
);

/// Una hoja en forma de corazón, con la punta hacia [giro] (0 = arriba).
Path _corazon(Offset c, double r, double giro) {
  final p = Path()
    ..moveTo(0, -r)
    ..cubicTo(r * .7, -r * .55, r * 1.15, r * .25, r * .55, r * .78)
    ..quadraticBezierTo(r * .2, r * .95, 0, r * .5)
    ..quadraticBezierTo(-r * .2, r * .95, -r * .55, r * .78)
    ..cubicTo(-r * 1.15, r * .25, -r * .7, -r * .55, 0, -r)
    ..close();
  return p.transform(
    (Matrix4.identity()
          ..translateByDouble(c.dx, c.dy, 0, 1)
          ..rotateZ(giro))
        .storage,
  );
}

/// Un punto a [r] de [c] en la dirección [angulo] (0 = arriba).
Offset _polar(Offset c, double angulo, double r) =>
    c + Offset(math.sin(angulo), -math.cos(angulo)) * r;

// ---------------------------------------------------------------- Piezas

const _verde = Color(0xFF22A34A);
const _verdeOscuro = Color(0xFF166534);
const _verdeClaro = Color(0xFF86D45E);
const _tallo = Color(0xFF6AA121);
const _raizClara = Color(0xFFE8D5A9);
const _madera = Color(0xFF7A4A24);

/// Raíces finas que serpentean hacia abajo desde [desde].
List<_Trazo> _raicesFinas(Offset desde, {double largo = 60, double abre = 1}) {
  final r = <_Trazo>[];
  for (final (dx, dy, g) in [
    (-36.0, 1.0, 3.5),
    (-16.0, 1.2, 3.5),
    (0.0, 1.3, 4.5),
    (14.0, 1.15, 3.5),
    (34.0, .95, 3.5),
  ]) {
    final fin = desde + Offset(dx * abre, largo * dy);
    final medio = Offset.lerp(desde, fin, .5)! + Offset(dx * .12 + 4, 0);
    r.add(_Trazo(ParteHuerto.raiz, _curva([desde, medio, fin], g), _raizClara));
  }
  return r;
}

/// Flores de cinco pétalos.
List<_Trazo> _flores(
  List<Offset> sitios,
  Color petalo, {
  double r = 8,
  Color centro = const Color(0xFFFACC15),
  bool puntiagudas = false,
}) => [
  for (final s in sitios) ...[
    for (var i = 0; i < 5; i++)
      _Trazo(
        ParteHuerto.flor,
        puntiagudas
            ? _hoja(s, _polar(s, i * 2 * math.pi / 5, r * 1.3), r * .38)
            : _ovalo(
                _polar(s, i * 2 * math.pi / 5, r * .7).dx,
                _polar(s, i * 2 * math.pi / 5, r * .7).dy,
                r * .95,
                r * .7,
                i * 2 * math.pi / 5 + math.pi / 2,
              ),
        petalo,
      ),
    _Trazo(ParteHuerto.flor, _circulo(s.dx, s.dy, r * .35), centro),
  ],
];

/// Una hoja compuesta: un nervio con hojuelas por parejas.
List<_Trazo> _hojaCompuesta(
  Offset a,
  Offset b,
  Color color, {
  double hojuela = 15,
  int pares = 2,
  bool rizada = false,
}) {
  final d = b - a;
  final u = d / d.distance;
  final n = Offset(-u.dy, u.dx);
  final r = <_Trazo>[
    _Trazo(ParteHuerto.hoja, _tramo(a, b, 2.5), _oscurecer(color, .1)),
  ];
  Path una(Offset p, Offset punta, double ancho) =>
      rizada ? _hojaRizada(p, punta, ancho, ondas: 4) : _hoja(p, punta, ancho);
  for (var i = 1; i <= pares; i++) {
    final p = a + d * (i / (pares + 1));
    for (final lado in [-1.0, 1.0]) {
      final punta = p + (n * lado + u * .5) * hojuela * 1.6;
      r.add(
        _Trazo(
          ParteHuerto.hoja,
          una(p, punta, hojuela * .45),
          color,
          nervio: (p, punta),
        ),
      );
    }
  }
  final punta = b + u * hojuela * 1.6;
  r.add(
    _Trazo(
      ParteHuerto.hoja,
      una(b, punta, hojuela * .5),
      color,
      nervio: (b, punta),
    ),
  );
  return r;
}

// ---------------------------------------------------------------- Plantas

List<_Trazo> _trazosPlanta(String planta) {
  const base = Offset(150, _suelo);
  switch (planta) {
    // ---------------------------------------------------- Fácil
    case 'zanahoria':
      return [
        ..._raicesFinas(const Offset(150, 270), largo: 30, abre: .4),
        _Trazo(
          ParteHuerto.raiz,
          _perfil(
            const Offset(150, 192),
            const Offset(150, 300),
            (t) => 1.5 + 17 * math.pow(1 - t, .8) * (t < .06 ? t / .06 : 1),
          ),
          const Color(0xFFF97316),
          borde: const Color(0xFFC2410C),
          cosecha: true,
        ),
        for (final y in [214.0, 232.0, 252.0, 272.0])
          _Trazo(
            ParteHuerto.raiz,
            _tramo(
              Offset(150 - (300 - y) * .12, y),
              Offset(150 - (300 - y) * .02, y + 2),
              1.6,
            ),
            const Color(0xFFC2410C),
            plano: true,
            cosecha: true,
          ),
        // El penacho: hojas muy recortadas sobre tallitos largos.
        for (final (ang, largo) in [
          (-.75, 90.0),
          (-.4, 112.0),
          (-.1, 124.0),
          (.2, 118.0),
          (.5, 104.0),
          (.8, 84.0),
        ])
          ..._hojaCompuesta(
            const Offset(150, 194),
            _polar(const Offset(150, 194), ang, largo),
            _verde,
            hojuela: 12,
            pares: 3,
            rizada: true,
          ),
      ];
    case 'lechuga':
      return [
        ..._raicesFinas(const Offset(150, 204), largo: 55),
        _Trazo(
          ParteHuerto.tallo,
          _ovalo(150, 200, 30, 10),
          const Color(0xFFD9F99D),
        ),
        // Un corro de hojas: las de fuera, más oscuras; las de dentro, tiernas.
        for (final (ang, largo, ancho, color) in [
          (-1.3, 84.0, 34.0, const Color(0xFF5E9E1E)),
          (1.3, 84.0, 34.0, const Color(0xFF5E9E1E)),
          (-.85, 92.0, 36.0, const Color(0xFF6DB21B)),
          (.85, 92.0, 36.0, const Color(0xFF6DB21B)),
          (-.4, 90.0, 34.0, const Color(0xFF84CC16)),
          (.4, 90.0, 34.0, const Color(0xFF84CC16)),
          (0.0, 82.0, 32.0, const Color(0xFFA3E635)),
          (-.15, 56.0, 22.0, const Color(0xFFD9F99D)),
          (.15, 56.0, 22.0, const Color(0xFFD9F99D)),
        ])
          _Trazo(
            ParteHuerto.hoja,
            _perfil(
              const Offset(150, 198),
              _polar(const Offset(150, 198), ang, largo),
              (t) =>
                  ancho *
                  math.sin(math.pi * math.pow(t, .5)) *
                  (1 + .07 * math.sin(t * 9 * 2 * math.pi)),
              pasos: 60,
            ),
            color,
            nervio: (
              const Offset(150, 198),
              _polar(const Offset(150, 198), ang, largo * .85),
            ),
            cosecha: true,
          ),
      ];
    case 'tomatera':
      return [
        ..._raicesFinas(const Offset(150, 202)),
        _Trazo(
          ParteHuerto.tallo,
          _curva(const [
            Offset(150, 200),
            Offset(146, 140),
            Offset(154, 90),
            Offset(150, 40),
          ], 8),
          _tallo,
        ),
        _Trazo(
          ParteHuerto.tallo,
          _curva(const [
            Offset(148, 130),
            Offset(186, 112),
            Offset(206, 116),
          ], 5),
          _tallo,
        ),
        _Trazo(
          ParteHuerto.tallo,
          _curva(const [Offset(152, 92), Offset(118, 78), Offset(100, 84)], 5),
          _tallo,
        ),
        ..._hojaCompuesta(
          const Offset(147, 170),
          const Offset(92, 150),
          _verde,
          rizada: true,
        ),
        ..._hojaCompuesta(
          const Offset(149, 160),
          const Offset(210, 166),
          _verde,
          rizada: true,
        ),
        ..._hojaCompuesta(
          const Offset(152, 70),
          const Offset(198, 48),
          _verde,
          rizada: true,
        ),
        ..._flores(
          const [Offset(150, 36), Offset(126, 70)],
          const Color(0xFFFACC15),
          centro: const Color(0xFFCA8A04),
          puntiagudas: true,
          r: 9,
        ),
        for (final (x, y, r, c) in [
          (206.0, 134.0, 17.0, const Color(0xFFEF4444)),
          (186.0, 148.0, 14.0, const Color(0xFFF97316)),
          (100.0, 102.0, 15.0, const Color(0xFF84CC16)),
        ]) ...[
          _Trazo(
            ParteHuerto.fruto,
            _ovalo(x, y, r * 2.1, r * 1.85),
            c,
            cosecha: true,
          ),
          for (var i = 0; i < 5; i++)
            _Trazo(
              ParteHuerto.fruto,
              _hoja(
                Offset(x, y - r * .8),
                _polar(Offset(x, y - r * .8), i * 2 * math.pi / 5, r * .55),
                2.4,
              ),
              _verdeOscuro,
              plano: true,
              cosecha: true,
            ),
        ],
      ];
    case 'brocoli':
      return [
        ..._raicesFinas(const Offset(150, 204)),
        _Trazo(
          ParteHuerto.tallo,
          _afilado(const Offset(150, 202), const Offset(150, 104), 26, 20),
          const Color(0xFFB5D96B),
        ),
        for (final (ang, largo) in [
          (-1.25, 100.0),
          (1.25, 100.0),
          (-.85, 108.0),
          (.85, 108.0),
        ])
          _Trazo(
            ParteHuerto.hoja,
            _hojaRizada(
              const Offset(150, 186),
              _polar(const Offset(150, 186), ang, largo),
              24,
              ondas: 4,
            ),
            const Color(0xFF4F7F52),
            nervio: (
              const Offset(150, 186),
              _polar(const Offset(150, 186), ang, largo * .9),
            ),
          ),
        // La cabeza: muchos ramilletes de capullos apretados.
        for (final (dx, dy, r) in [
          (-30.0, 4.0, 16.0),
          (30.0, 4.0, 16.0),
          (-16.0, -12.0, 18.0),
          (16.0, -12.0, 18.0),
          (0.0, 4.0, 18.0),
          (0.0, -24.0, 15.0),
        ]) ...[
          _Trazo(
            ParteHuerto.flor,
            _circulo(150 + dx, 92 + dy, r),
            const Color(0xFF2F7A3B),
            cosecha: true,
          ),
          for (var i = 0; i < 6; i++)
            _Trazo(
              ParteHuerto.flor,
              _circulo(
                _polar(Offset(150 + dx, 92 + dy), i * 1.05, r * .55).dx,
                _polar(Offset(150 + dx, 92 + dy), i * 1.05, r * .55).dy,
                r * .3,
              ),
              const Color(0xFF3F9A4D),
              plano: true,
              cosecha: true,
            ),
        ],
      ];
    case 'esparrago':
      return [
        // La garra: raíces gruesas que salen de lado.
        for (final (dx, dy) in [
          (-70.0, 36.0),
          (-40.0, 64.0),
          (-10.0, 76.0),
          (24.0, 72.0),
          (56.0, 54.0),
          (78.0, 30.0),
        ])
          _Trazo(
            ParteHuerto.raiz,
            _afilado(const Offset(150, 216), Offset(150 + dx, 216 + dy), 10, 6),
            _raizClara,
          ),
        _Trazo(
          ParteHuerto.tallo,
          _ovalo(150, 214, 64, 18),
          const Color(0xFFC9B48A),
        ),
        // Los espárragos que brotan, con sus escamas.
        for (final (x, top, g) in [
          (118.0, 112.0, 13.0),
          (148.0, 92.0, 14.0),
          (178.0, 126.0, 12.0),
        ]) ...[
          _Trazo(
            ParteHuerto.tallo,
            _afilado(Offset(x, 212), Offset(x, top), g, g * .8),
            const Color(0xFF8CC63F),
            cosecha: true,
          ),
          _Trazo(
            ParteHuerto.tallo,
            _hoja(Offset(x, top + 12), Offset(x, top - 9), g * .48),
            const Color(0xFF7E9F3B),
            cosecha: true,
          ),
          for (var k = 1; k <= 3; k++)
            _Trazo(
              ParteHuerto.tallo,
              _hoja(
                Offset(x - g * .4, top + 18 + k * 22),
                Offset(x + g * .15, top + 8 + k * 22),
                2.2,
              ),
              const Color(0xFF6B8E23),
              plano: true,
              cosecha: true,
            ),
        ],
        // Una mata que se dejó crecer: un plumero con bolitas rojas.
        _Trazo(
          ParteHuerto.tallo,
          _tramo(const Offset(246, 210), const Offset(246, 36), 5),
          _tallo,
        ),
        for (final (y, dx) in [
          (50.0, -1.0),
          (66.0, 1.0),
          (82.0, -1.0),
          (98.0, 1.0),
          (114.0, -1.0),
        ])
          for (final d in [14.0, 24.0, 32.0])
            _Trazo(
              ParteHuerto.hoja,
              _tramo(Offset(246, y), Offset(246 + dx * d, y - 12), 1.6),
              _verdeClaro,
              plano: true,
            ),
        for (final (x, y) in [(232.0, 132.0), (260.0, 124.0), (238.0, 150.0)])
          _Trazo(
            ParteHuerto.fruto,
            _circulo(x, y, 5.5),
            const Color(0xFFDC2626),
          ),
      ];
    case 'fresera':
      return [
        ..._raicesFinas(const Offset(150, 202), largo: 46),
        // El estolón y la plantita hija.
        _Trazo(
          ParteHuerto.tallo,
          _curva(const [
            Offset(160, 196),
            Offset(210, 186),
            Offset(262, 196),
          ], 3.5),
          const Color(0xFFB45343),
        ),
        for (final g in [-.5, 0.0, .5])
          _Trazo(
            ParteHuerto.hoja,
            _hojaRizada(
              const Offset(262, 196),
              _polar(const Offset(262, 196), g, 18),
              7,
              ondas: 4,
            ),
            _verde,
          ),
        for (final (x, y) in [(104.0, 88.0), (150.0, 66.0), (196.0, 88.0)]) ...[
          _Trazo(
            ParteHuerto.hoja,
            _curva([const Offset(150, 198), Offset(x, y + 28)], 3),
            _tallo,
          ),
          for (final g in [-.75, 0.0, .75])
            _Trazo(
              ParteHuerto.hoja,
              _hojaRizada(
                Offset(x, y + 28),
                _polar(Offset(x, y + 28), g, 36),
                13,
                ondas: 6,
              ),
              _verde,
              nervio: (Offset(x, y + 28), _polar(Offset(x, y + 28), g, 32)),
            ),
        ],
        ..._flores(const [Offset(84, 142)], Colors.white, r: 10),
        for (final (x, y) in [
          (116.0, 170.0),
          (186.0, 164.0),
          (214.0, 150.0),
        ]) ...[
          _Trazo(
            ParteHuerto.fruto,
            _perfil(
              Offset(x, y - 12),
              Offset(x, y + 18),
              (t) => 13 * math.sin(math.pi * math.pow(t, .55)),
            ),
            const Color(0xFFE11D48),
            cosecha: true,
          ),
          for (final (dx, dy) in [
            (-5.0, -2.0),
            (4.0, -3.0),
            (-2.0, 5.0),
            (5.0, 7.0),
            (0.0, 12.0),
          ])
            _Trazo(
              ParteHuerto.fruto,
              _ovalo(x + dx, y + dy, 1.8, 2.6),
              const Color(0xFFFDE68A),
              plano: true,
              cosecha: true,
            ),
          for (var i = 0; i < 5; i++)
            _Trazo(
              ParteHuerto.fruto,
              _hoja(
                Offset(x, y - 12),
                _polar(Offset(x, y - 12), i * 2 * math.pi / 5, 9),
                2.6,
              ),
              _verdeOscuro,
              plano: true,
              cosecha: true,
            ),
        ],
      ];

    // ---------------------------------------------------- Medio
    case 'pimiento':
      return [
        ..._raicesFinas(const Offset(150, 202)),
        _Trazo(
          ParteHuerto.tallo,
          _curva(const [
            Offset(150, 200),
            Offset(150, 120),
            Offset(150, 52),
          ], 8),
          _tallo,
        ),
        for (final (a, b) in [
          (const Offset(150, 130), const Offset(208, 98)),
          (const Offset(150, 104), const Offset(94, 76)),
        ])
          _Trazo(ParteHuerto.tallo, _tramo(a, b, 5), _tallo),
        for (final (a, ang) in [
          (const Offset(150, 176), -1.1),
          (const Offset(150, 160), 1.1),
          (const Offset(150, 80), -.8),
          (const Offset(150, 62), .7),
          (const Offset(190, 108), .3),
          (const Offset(110, 84), -.4),
        ])
          _Trazo(
            ParteHuerto.hoja,
            _hoja(a, _polar(a, ang, 46), 12),
            _verde,
            nervio: (a, _polar(a, ang, 42)),
          ),
        ..._flores(
          const [Offset(150, 46), Offset(94, 70)],
          Colors.white,
          r: 8,
          puntiagudas: true,
        ),
        // Los pimientos cuelgan con su rabito.
        for (final (x, y, c) in [
          (208.0, 140.0, const Color(0xFFDC2626)),
          (128.0, 150.0, const Color(0xFF22A34A)),
        ]) ...[
          _Trazo(
            ParteHuerto.fruto,
            _perfil(
              Offset(x, y - 30),
              Offset(x, y + 30),
              (t) =>
                  (t < .15 ? 15 + t * 40 : 21) *
                  (t > .8 ? 1 - (t - .8) * 2 : 1),
            ),
            c,
            cosecha: true,
          ),
          for (final dx in [-7.0, 7.0])
            _Trazo(
              ParteHuerto.fruto,
              _tramo(Offset(x + dx, y - 20), Offset(x + dx * .8, y + 24), 1.4),
              _oscurecer(c, .3),
              plano: true,
              cosecha: true,
            ),
          _Trazo(
            ParteHuerto.fruto,
            _ovalo(x, y - 31, 20, 8),
            _verdeOscuro,
            cosecha: true,
          ),
        ],
      ];
    case 'patata':
      return [
        // Bajo tierra: tallos blancos que acaban en patatas, con sus ojos.
        for (final (x, y, g) in [
          (92.0, 246.0, .3),
          (212.0, 250.0, -.4),
          (146.0, 284.0, .1),
        ]) ...[
          _Trazo(
            ParteHuerto.tallo,
            _curva([
              const Offset(150, 204),
              Offset((150 + x) / 2, (204 + y) / 2 - 6),
              Offset(x, y),
            ], 3.5),
            const Color(0xFFEDE6D6),
          ),
          _Trazo(
            ParteHuerto.tallo,
            _ovalo(x, y, 46, 32, g),
            const Color(0xFFD9A066),
            borde: const Color(0xFF8A5A2B),
            cosecha: true,
          ),
          for (final (ox, oy) in [(-10.0, -5.0), (8.0, 6.0), (13.0, -7.0)])
            _Trazo(
              ParteHuerto.tallo,
              _ovalo(x + ox, y + oy, 5, 3, g),
              const Color(0xFF8A5A2B),
              plano: true,
              cosecha: true,
            ),
        ],
        ..._raicesFinas(const Offset(150, 206), largo: 36, abre: .5),
        _Trazo(
          ParteHuerto.tallo,
          _tramo(base, const Offset(150, 70), 8),
          _tallo,
        ),
        ..._hojaCompuesta(
          const Offset(150, 178),
          const Offset(94, 150),
          _verde,
          hojuela: 17,
        ),
        ..._hojaCompuesta(
          const Offset(150, 150),
          const Offset(208, 126),
          _verde,
          hojuela: 17,
        ),
        ..._hojaCompuesta(
          const Offset(150, 110),
          const Offset(100, 88),
          _verde,
          hojuela: 15,
        ),
        ..._flores(
          const [Offset(150, 58), Offset(176, 74)],
          const Color(0xFFE9D5FF),
          puntiagudas: true,
          r: 10,
        ),
        // Frutitos verdes (que no se comen).
        for (final (x, y) in [(212.0, 92.0), (224.0, 104.0)])
          _Trazo(ParteHuerto.fruto, _circulo(x, y, 8), const Color(0xFF84CC16)),
      ];
    case 'cebolla':
      return [
        ..._raicesFinas(const Offset(150, 262), largo: 40, abre: .9),
        // El disco del fondo es el tallo, muy cortito.
        _Trazo(
          ParteHuerto.tallo,
          _ovalo(150, 260, 34, 9),
          const Color(0xFFD6CCB4),
        ),
        // El bulbo, cortado: capas que son hojas gruesas.
        for (final (k, c) in [
          (1.0, const Color(0xFFB45309)),
          (.84, const Color(0xFFF3D9B1)),
          (.68, const Color(0xFFFBE9CF)),
          (.52, const Color(0xFFF3D9B1)),
          (.36, const Color(0xFFFBE9CF)),
        ])
          _Trazo(
            ParteHuerto.hoja,
            _perfil(
              const Offset(150, 258),
              Offset(150, 258 - 92 * k),
              (t) =>
                  44 *
                  k *
                  math.sin(math.pi * math.pow(t, .7)) *
                  (t > .75 ? 1 - (t - .75) * 2.4 : 1),
            ),
            c,
            borde: const Color(0xFFC08A55),
            cosecha: true,
          ),
        // Las hojas verdes son la continuación de las capas.
        for (final (dx, top) in [
          (-30.0, 72.0),
          (-12.0, 54.0),
          (14.0, 60.0),
          (32.0, 80.0),
        ])
          _Trazo(
            ParteHuerto.hoja,
            _afilado(Offset(150 + dx * .2, 170), Offset(150 + dx, top), 9, 3),
            _verde,
          ),
        // La vara con la bola de flores.
        _Trazo(
          ParteHuerto.tallo,
          _curva(const [
            Offset(150, 170),
            Offset(156, 100),
            Offset(162, 44),
          ], 5),
          const Color(0xFF7DB346),
        ),
        for (var i = 0; i < 12; i++)
          _Trazo(
            ParteHuerto.flor,
            _circulo(
              _polar(
                const Offset(162, 34),
                i * math.pi / 6,
                i.isEven ? 12 : 7,
              ).dx,
              _polar(
                const Offset(162, 34),
                i * math.pi / 6,
                i.isEven ? 12 : 7,
              ).dy,
              4.5,
            ),
            const Color(0xFFF5D0FE),
            borde: const Color(0xFFA21CAF),
          ),
      ];
    case 'alcachofa':
      return [
        ..._raicesFinas(const Offset(150, 204), largo: 64),
        _Trazo(
          ParteHuerto.tallo,
          _tramo(base, const Offset(150, 84), 11),
          _tallo,
        ),
        for (final dx in [-1.0, 1.0])
          _Trazo(
            ParteHuerto.tallo,
            _curva([
              const Offset(150, 150),
              Offset(150 + dx * 34, 126),
              Offset(150 + dx * 48, 112),
            ], 7),
            _tallo,
          ),
        for (final (ang, largo) in [
          (-1.35, 112.0),
          (1.35, 112.0),
          (-1.0, 104.0),
          (1.0, 104.0),
        ])
          _Trazo(
            ParteHuerto.hoja,
            _hojaLobulada(
              const Offset(150, 196),
              _polar(const Offset(150, 196), ang, largo),
              24,
              lobulos: 5,
            ),
            const Color(0xFF8FA89C),
            borde: const Color(0xFF55705F),
            nervio: (
              const Offset(150, 196),
              _polar(const Offset(150, 196), ang, largo * .9),
            ),
          ),
        // Dos capullos cerrados, hechos de escamas: los que comemos.
        for (final (x, y, r) in [(150.0, 62.0, 24.0), (102.0, 96.0, 17.0)]) ...[
          _Trazo(
            ParteHuerto.flor,
            _ovalo(x, y, r * 1.8, r * 2),
            const Color(0xFF5C8A3A),
            cosecha: true,
          ),
          for (final (fila, n) in [(.55, 4), (.1, 5), (-.35, 4)])
            for (var i = 0; i < n; i++)
              _Trazo(
                ParteHuerto.flor,
                _hoja(
                  Offset(
                    x + (i - (n - 1) / 2) * r * .42,
                    y + r * fila + r * .45,
                  ),
                  Offset(
                    x + (i - (n - 1) / 2) * r * .4,
                    y + r * fila - r * .35,
                  ),
                  r * .2,
                ),
                const Color(0xFF7FA650),
                borde: const Color(0xFF3F6212),
                cosecha: true,
              ),
        ],
        // Uno ya abierto: el penacho morado.
        _Trazo(
          ParteHuerto.flor,
          _ovalo(198, 108, 26, 22),
          const Color(0xFF5C8A3A),
        ),
        for (var i = -4; i <= 4; i++)
          _Trazo(
            ParteHuerto.flor,
            _tramo(
              const Offset(198, 100),
              _polar(const Offset(198, 100), i * .16, 22),
              3,
            ),
            const Color(0xFF9333EA),
          ),
      ];
    case 'guisante':
      return [
        ..._raicesFinas(const Offset(150, 204)),
        // La caña en la que trepa.
        _Trazo(
          null,
          _tramo(const Offset(176, 206), const Offset(176, 28), 4),
          const Color(0xFFD6B98C),
        ),
        _Trazo(
          ParteHuerto.tallo,
          _curva(const [
            Offset(150, 200),
            Offset(160, 160),
            Offset(152, 120),
            Offset(164, 80),
            Offset(158, 40),
          ], 5),
          _tallo,
        ),
        for (final (a, ang) in [
          (const Offset(157, 168), -1.3),
          (const Offset(157, 168), -.6),
          (const Offset(154, 124), 1.2),
          (const Offset(154, 124), .5),
          (const Offset(162, 84), -1.1),
        ])
          _Trazo(
            ParteHuerto.hoja,
            _ovalo(_polar(a, ang, 16).dx, _polar(a, ang, 16).dy, 20, 30, ang),
            _verdeClaro,
            borde: _verdeOscuro,
          ),
        // Zarcillos que se enrollan en la caña.
        for (final y in [140.0, 98.0, 60.0])
          _Trazo(
            ParteHuerto.hoja,
            _curva([
              Offset(158, y),
              Offset(168, y - 6),
              Offset(178, y - 2),
              Offset(174, y + 6),
              Offset(168, y + 2),
            ], 1.8),
            _tallo,
            plano: true,
          ),
        ..._flores(const [Offset(158, 32)], Colors.white, r: 9),
        // Una vaina cerrada y otra abierta con los guisantes dentro.
        _Trazo(
          ParteHuerto.fruto,
          _perfil(
            const Offset(122, 96),
            const Offset(100, 168),
            (t) => 9 * math.sin(math.pi * math.pow(t, .8)),
          ),
          const Color(0xFF65A30D),
        ),
        _Trazo(
          ParteHuerto.fruto,
          _perfil(
            const Offset(200, 116),
            const Offset(222, 196),
            (t) => 16 * math.sin(math.pi * math.pow(t, .8)),
          ),
          const Color(0xFF65A30D),
          borde: const Color(0xFF365314),
        ),
        _Trazo(
          ParteHuerto.fruto,
          _perfil(
            const Offset(202, 120),
            const Offset(220, 190),
            (t) => 10 * math.sin(math.pi * math.pow(t, .8)),
          ),
          const Color(0xFFD9F99D),
          plano: true,
        ),
        for (final t in [.2, .38, .56, .74])
          _Trazo(
            ParteHuerto.semilla,
            _circulo(202 + 18 * t, 120 + 70 * t, 7),
            const Color(0xFF7CC242),
            borde: const Color(0xFF3F6212),
            cosecha: true,
          ),
      ];
    case 'boniato':
      return [
        // Raíces gordas y alargadas, con raicillas en las puntas.
        for (final (a, b) in [
          (const Offset(140, 210), const Offset(90, 276)),
          (const Offset(160, 210), const Offset(214, 282)),
          (const Offset(150, 214), const Offset(156, 302)),
        ]) ...[
          _Trazo(
            ParteHuerto.raiz,
            _tramo(b, b + (b - a) / (b - a).distance * 16, 2),
            _raizClara,
          ),
          _Trazo(
            ParteHuerto.raiz,
            _perfil(a, b, (t) => 3 + 15 * math.sin(math.pi * math.pow(t, .9))),
            const Color(0xFFB4235A),
            borde: const Color(0xFF7A1640),
            cosecha: true,
          ),
        ],
        ..._raicesFinas(const Offset(150, 206), largo: 26, abre: 1.4),
        // Tallos que se arrastran y hojas de corazón.
        for (final dx in [-1.0, 1.0])
          _Trazo(
            ParteHuerto.tallo,
            _curva([
              base,
              Offset(150 + dx * 50, 188),
              Offset(150 + dx * 118, 194),
            ], 4),
            const Color(0xFF7C9A3A),
          ),
        _Trazo(
          ParteHuerto.tallo,
          _curva(const [
            Offset(150, 200),
            Offset(144, 160),
            Offset(152, 122),
          ], 4),
          const Color(0xFF7C9A3A),
        ),
        for (final (x, y, g) in [
          (80.0, 166.0, -.3),
          (222.0, 168.0, .3),
          (122.0, 150.0, -.2),
          (176.0, 140.0, .25),
          (150.0, 100.0, 0.0),
          (264.0, 176.0, .5),
        ])
          _Trazo(
            ParteHuerto.hoja,
            _corazon(Offset(x, y), 22, g),
            _verde,
            borde: _verdeOscuro,
            nervio: (_polar(Offset(x, y), g, -10), _polar(Offset(x, y), g, 18)),
          ),
        ..._flores(
          const [Offset(42, 176)],
          const Color(0xFFD8B4FE),
          r: 10,
          centro: const Color(0xFF7E22CE),
        ),
      ];

    // ---------------------------------------------------- Difícil
    case 'trigo':
      return [
        ..._raicesFinas(const Offset(150, 204), largo: 76),
        for (final (dx, top, giro) in [
          (-34.0, 58.0, -.18),
          (0.0, 40.0, 0.0),
          (34.0, 62.0, .18),
        ]) ...[
          _Trazo(
            ParteHuerto.tallo,
            _tramo(base, Offset(150 + dx, top + 62), 5),
            const Color(0xFFD4A72C),
          ),
          for (final (y, lado) in [(170.0, -1.0), (140.0, 1.0)])
            _Trazo(
              ParteHuerto.hoja,
              _perfil(
                Offset(150 + dx * (200 - y) / 140, y),
                Offset(150 + dx * (200 - y) / 140 + lado * 58, y - 30),
                (t) => 5 * math.sin(math.pi * math.pow(t, .5)),
              ),
              const Color(0xFFA3C93A),
            ),
          // La espiga: los granos son las semillas, con sus barbas.
          for (var i = 0; i < 7; i++)
            for (final lado in [-1.0, 1.0]) ...[
              _Trazo(
                null,
                _tramo(
                  Offset(150 + dx + lado * 6, top + 52 - i * 9.0),
                  Offset(150 + dx + lado * 15, top + 20 - i * 9.0),
                  1.1,
                ),
                const Color(0xFFC79A2B),
                plano: true,
              ),
              _Trazo(
                ParteHuerto.semilla,
                _ovalo(
                  150 + dx + lado * 5.5,
                  top + 54 - i * 9.0,
                  11,
                  15,
                  lado * .4 + giro,
                ),
                const Color(0xFFEAB94C),
                borde: const Color(0xFF9A6B12),
                cosecha: true,
              ),
            ],
        ],
      ];
    case 'olivo':
      final copa = [
        for (final (x, y, r) in [
          (76.0, 82.0, 30.0),
          (224.0, 80.0, 30.0),
          (108.0, 52.0, 36.0),
          (192.0, 52.0, 36.0),
          (150.0, 36.0, 38.0),
          (150.0, 78.0, 40.0),
          (112.0, 92.0, 26.0),
          (188.0, 92.0, 26.0),
        ])
          _circulo(x, y, r),
      ].reduce((a, b) => Path.combine(PathOperation.union, a, b));
      return [
        for (final (dx, dy) in [
          (-62.0, 44.0),
          (-22.0, 82.0),
          (20.0, 80.0),
          (60.0, 46.0),
        ])
          _Trazo(
            ParteHuerto.raiz,
            _afilado(const Offset(150, 204), Offset(150 + dx, 204 + dy), 12, 5),
            const Color(0xFF8B5A2B),
          ),
        // Tronco retorcido y viejo, con la corteza rugosa.
        _Trazo(
          ParteHuerto.tallo,
          _poligono(const [
            Offset(120, 204),
            Offset(132, 166),
            Offset(122, 134),
            Offset(136, 104),
            Offset(164, 104),
            Offset(172, 136),
            Offset(160, 168),
            Offset(182, 204),
          ]),
          const Color(0xFF8D7B68),
          borde: const Color(0xFF5B4B3A),
        ),
        for (final (a, b) in [
          (const Offset(134, 182), const Offset(140, 150)),
          (const Offset(156, 186), const Offset(152, 150)),
          (const Offset(144, 136), const Offset(150, 112)),
        ])
          _Trazo(
            ParteHuerto.tallo,
            _tramo(a, b, 2),
            const Color(0xFF6B5A48),
            plano: true,
          ),
        for (final (a, b) in [
          (const Offset(138, 110), const Offset(96, 80)),
          (const Offset(160, 110), const Offset(206, 76)),
        ])
          _Trazo(
            ParteHuerto.tallo,
            _afilado(a, b, 13, 6),
            const Color(0xFF8D7B68),
          ),
        // La copa: un manto de hojas finas, verde grisáceo.
        _Trazo(
          ParteHuerto.hoja,
          copa,
          const Color(0xFF86A388),
          borde: const Color(0xFF4F6B54),
        ),
        for (var i = 0; i < 44; i++)
          if (copa.contains(Offset(65 + (i * 37) % 180, 9 + (i * 23) % 96)))
            _Trazo(
              ParteHuerto.hoja,
              _hoja(
                Offset(58 + (i * 37) % 180, 12 + (i * 23) % 96),
                Offset(58 + (i * 37) % 180 + 14, 12 + (i * 23) % 96 - 6),
                2.8,
              ),
              i.isEven ? const Color(0xFFD5E0D3) : const Color(0xFF55705A),
              plano: true,
            ),
        ..._flores(
          const [Offset(112, 40), Offset(188, 36)],
          const Color(0xFFFFFBEB),
          r: 4,
        ),
        // Racimos de aceitunas colgando de la copa.
        for (final (x, y) in [
          (74.0, 110.0),
          (88.0, 114.0),
          (80.0, 124.0),
          (212.0, 108.0),
          (226.0, 112.0),
          (218.0, 122.0),
          (140.0, 116.0),
          (154.0, 120.0),
          (124.0, 64.0),
          (178.0, 70.0),
        ])
          _Trazo(
            ParteHuerto.fruto,
            _ovalo(x, y, 12, 16, .25),
            const Color(0xFF3B1F4A),
            cosecha: true,
          ),
      ];
    case 'roble':
      return [
        for (final (dx, dy) in [
          (-66.0, 40.0),
          (-24.0, 84.0),
          (22.0, 82.0),
          (66.0, 42.0),
        ])
          _Trazo(
            ParteHuerto.raiz,
            _afilado(const Offset(150, 204), Offset(150 + dx, 204 + dy), 12, 5),
            const Color(0xFF8B5A2B),
          ),
        // El tronco, del que sale la madera.
        _Trazo(
          ParteHuerto.tallo,
          _afilado(const Offset(150, 208), const Offset(150, 100), 38, 24),
          _madera,
          cosecha: true,
        ),
        for (final (a, b) in [
          (const Offset(142, 196), const Offset(140, 160)),
          (const Offset(156, 190), const Offset(158, 150)),
          (const Offset(148, 146), const Offset(146, 118)),
        ])
          _Trazo(
            ParteHuerto.tallo,
            _tramo(a, b, 2.2),
            _oscurecer(_madera, .35),
            plano: true,
            cosecha: true,
          ),
        for (final (a, b) in [
          (const Offset(144, 116), const Offset(96, 86)),
          (const Offset(156, 116), const Offset(206, 84)),
        ])
          _Trazo(ParteHuerto.tallo, _afilado(a, b, 14, 6), _madera),
        // La copa: un manto redondeado de hojas lobuladas.
        _Trazo(
          ParteHuerto.hoja,
          [
            for (final (x, y, r) in [
              (90.0, 74.0, 30.0),
              (210.0, 74.0, 30.0),
              (120.0, 46.0, 34.0),
              (180.0, 46.0, 34.0),
              (150.0, 30.0, 30.0),
              (150.0, 70.0, 36.0),
              (114.0, 84.0, 26.0),
              (186.0, 84.0, 26.0),
            ])
              _circulo(x, y, r),
          ].reduce((a, b) => Path.combine(PathOperation.union, a, b)),
          const Color(0xFF4D7C0F),
          borde: const Color(0xFF365314),
        ),
        for (final (x, y, g) in [
          (104.0, 50.0, -.6),
          (140.0, 30.0, -.2),
          (176.0, 40.0, .4),
          (204.0, 64.0, .9),
          (124.0, 74.0, -.9),
          (168.0, 72.0, .7),
          (92.0, 84.0, -1.3),
        ])
          _Trazo(
            ParteHuerto.hoja,
            _hojaLobulada(
              _polar(Offset(x, y), g, -10),
              _polar(Offset(x, y), g, 13),
              7,
            ),
            const Color(0xFF6B9A2A),
            borde: const Color(0xFF365314),
          ),
        // Los amentos (flores) y las bellotas con su caperuza.
        for (final x in [104.0, 196.0])
          _Trazo(
            ParteHuerto.flor,
            _curva([Offset(x, 100), Offset(x + 3, 112), Offset(x, 124)], 4),
            const Color(0xFFE5C04A),
          ),
        for (final (x, y) in [
          (126.0, 108.0),
          (174.0, 108.0),
          (88.0, 104.0),
          (212.0, 102.0),
        ]) ...[
          _Trazo(
            ParteHuerto.fruto,
            _ovalo(x, y + 5, 12, 17),
            const Color(0xFFC08A2E),
          ),
          _Trazo(
            ParteHuerto.fruto,
            Path.combine(
              PathOperation.intersect,
              _ovalo(x, y - 1, 16, 14),
              Path()..addRect(Rect.fromLTWH(x - 10, y - 10, 20, 10)),
            ),
            const Color(0xFF6B4423),
          ),
        ],
      ];
    case 'remolacha':
      return [
        _Trazo(
          ParteHuerto.raiz,
          _tramo(const Offset(150, 290), const Offset(150, 308), 2.5),
          _raizClara,
        ),
        _Trazo(
          ParteHuerto.raiz,
          _perfil(
            const Offset(150, 186),
            const Offset(150, 294),
            (t) => 2 + 34 * math.sin(math.pi * math.pow(t, .45) * .92),
          ),
          const Color(0xFFF4F1E6),
          borde: const Color(0xFFB5AE98),
          cosecha: true,
        ),
        for (final y in [222.0, 244.0, 266.0])
          _Trazo(
            ParteHuerto.raiz,
            _tramo(Offset(136 + (y - 222) * .3, y), Offset(144, y + 4), 1.4),
            const Color(0xFFC9C1A8),
            plano: true,
            cosecha: true,
          ),
        _Trazo(
          ParteHuerto.tallo,
          _ovalo(150, 188, 34, 10),
          const Color(0xFFB5D96B),
        ),
        for (final (ang, largo) in [
          (-1.2, 92.0),
          (1.2, 92.0),
          (-.7, 110.0),
          (.7, 110.0),
          (-.2, 118.0),
          (.25, 112.0),
        ])
          _Trazo(
            ParteHuerto.hoja,
            _hojaRizada(
              const Offset(150, 186),
              _polar(const Offset(150, 186), ang, largo),
              22,
              ondas: 5,
            ),
            _verde,
            nervio: (
              const Offset(150, 186),
              _polar(const Offset(150, 186), ang, largo * .9),
            ),
          ),
      ];
    case 'algodonero':
      return [
        _Trazo(
          ParteHuerto.raiz,
          _afilado(const Offset(150, 200), const Offset(150, 294), 10, 2),
          _raizClara,
        ),
        ..._raicesFinas(const Offset(150, 220), largo: 46),
        _Trazo(
          ParteHuerto.tallo,
          _tramo(base, const Offset(150, 60), 7),
          const Color(0xFF8B4A2B),
        ),
        for (final (a, b) in [
          (const Offset(150, 140), const Offset(214, 112)),
          (const Offset(150, 112), const Offset(92, 86)),
        ])
          _Trazo(ParteHuerto.tallo, _tramo(a, b, 5), const Color(0xFF8B4A2B)),
        // Hojas de tres lóbulos.
        for (final (x, y, g) in [
          (96.0, 160.0, -.9),
          (204.0, 170.0, .9),
          (190.0, 82.0, .5),
          (112.0, 120.0, -.6),
        ]) ...[
          _Trazo(
            ParteHuerto.hoja,
            [
              for (final d in [-.65, 0.0, .65])
                _hoja(Offset(x, y), _polar(Offset(x, y), g + d, 30), 10),
            ].reduce((a, b) => Path.combine(PathOperation.union, a, b)),
            _verde,
            borde: _verdeOscuro,
          ),
          for (final d in [-.65, 0.0, .65])
            _Trazo(
              ParteHuerto.hoja,
              _tramo(Offset(x, y), _polar(Offset(x, y), g + d, 24), 1.2),
              _aclarar(_verde, .45),
              plano: true,
            ),
        ],
        // La flor, grande, de color crema y con el centro granate.
        for (var i = 0; i < 5; i++)
          _Trazo(
            ParteHuerto.flor,
            _ovalo(
              _polar(const Offset(150, 44), i * 2 * math.pi / 5, 11).dx,
              _polar(const Offset(150, 44), i * 2 * math.pi / 5, 11).dy,
              20,
              15,
              i * 2 * math.pi / 5 + math.pi / 2,
            ),
            const Color(0xFFFDF2C8),
            borde: const Color(0xFFD9B44A),
          ),
        _Trazo(ParteHuerto.flor, _circulo(150, 44, 5), const Color(0xFF9F1239)),
        // Una cápsula cerrada (verde) y otra abierta, con el algodón.
        _Trazo(
          ParteHuerto.fruto,
          _perfil(
            const Offset(92, 80),
            const Offset(92, 112),
            (t) => 11 * math.sin(math.pi * math.pow(t, .7)),
          ),
          const Color(0xFF6E9E3A),
        ),
        for (final g in [-2.3, -1.0, 1.0, 2.3])
          _Trazo(
            ParteHuerto.fruto,
            _hoja(
              const Offset(220, 126),
              _polar(const Offset(220, 126), g, 30),
              8,
            ),
            const Color(0xFF7A4A24),
          ),
        _Trazo(
          ParteHuerto.semilla,
          [
            for (final (dx, dy, r) in [
              (0.0, 0.0, 15.0),
              (-15.0, 5.0, 12.0),
              (15.0, 5.0, 12.0),
              (-9.0, -12.0, 12.0),
              (10.0, -12.0, 12.0),
              (0.0, 13.0, 11.0),
            ])
              _circulo(220 + dx, 112 + dy, r),
          ].reduce((a, b) => Path.combine(PathOperation.union, a, b)),
          Colors.white,
          borde: const Color(0xFF8C857B),
          cosecha: true,
        ),
      ];
    case 'menta':
      return [
        // El tallo que corre bajo tierra, con raíces.
        _Trazo(
          ParteHuerto.tallo,
          _curva(const [
            Offset(60, 216),
            Offset(150, 208),
            Offset(250, 218),
          ], 6),
          const Color(0xFFC2A27C),
        ),
        for (final x in [88.0, 150.0, 212.0])
          ..._raicesFinas(Offset(x, 216), largo: 34, abre: .5),
        for (final (x, top) in [
          (88.0, 100.0),
          (150.0, 64.0),
          (212.0, 92.0),
        ]) ...[
          _Trazo(
            ParteHuerto.tallo,
            _tramo(Offset(x, 208), Offset(x, top), 5),
            const Color(0xFF6E9E3A),
          ),
          // Hojas por parejas, anchas y dentadas.
          for (var k = 0; (180 - k * 32) > top + 22; k++)
            for (final lado in [-1.0, 1.0])
              _Trazo(
                ParteHuerto.hoja,
                _perfil(
                  Offset(x, 180 - k * 32.0),
                  Offset(x + lado * 25, 170 - k * 32.0),
                  (t) =>
                      10 *
                      math.sin(math.pi * math.pow(t, .6)) *
                      (1 + .1 * math.sin(t * 7 * 2 * math.pi)),
                  pasos: 40,
                ),
                const Color(0xFF2FAE5A),
                nervio: (
                  Offset(x, 180 - k * 32.0),
                  Offset(x + lado * 21, 171 - k * 32.0),
                ),
                cosecha: true,
              ),
          // La espiga de florecitas lilas, a pisos.
          for (var i = 0; i < 4; i++)
            _Trazo(
              ParteHuerto.flor,
              _ovalo(x, top - i * 8.0, 15 - i * 2.5, 8),
              const Color(0xFFD8B4FE),
              borde: const Color(0xFF9333EA),
            ),
        ],
      ];
  }
  return const [];
}

// ---------------------------------------------------------------- Consultas

/// Las formas de cada parte de la [planta], para saber qué se ha tocado.
///
/// Las piezas de cada parte se unen (no basta con juntarlas: donde dos
/// piezas se solapan en sentidos contrarios quedaría un hueco sin tocar).
Map<ParteHuerto, Path> formasPlantaHuerto(String planta) =>
    _formas.putIfAbsent(planta, () {
      final formas = <ParteHuerto, Path>{};
      for (final t in _trazosPlanta(planta)) {
        final parte = t.parte;
        if (parte == null) continue;
        formas[parte] = Path.combine(
          PathOperation.union,
          formas[parte] ?? Path(),
          t.forma,
        );
      }
      return formas;
    });

final _formas = <String, Map<ParteHuerto, Path>>{};

/// La forma de lo que se cosecha (o se usa) de la [planta], en una pieza.
Path formaCosechaHuerto(String planta) => _cosechas.putIfAbsent(planta, () {
  var p = Path();
  for (final t in _trazosPlanta(planta)) {
    if (t.cosecha && !t.plano) {
      p = Path.combine(PathOperation.union, p, t.forma);
    }
  }
  return p;
});

final _cosechas = <String, Path>{};

/// Un punto que cae dentro de cada parte y donde esa parte es la de encima.
Map<ParteHuerto, Offset> anclasPlantaHuerto(String planta) {
  final formas = formasPlantaHuerto(planta);
  final anclas = <ParteHuerto, Offset>{};
  for (final t in _trazosPlanta(planta)) {
    final parte = t.parte;
    if (parte == null || anclas.containsKey(parte)) continue;
    // El centro y, si no vale (otra parte lo tapa), otros puntos dentro.
    final caja = t.forma.getBounds();
    for (final p in [
      caja.center,
      for (var i = 1; i < 6; i++)
        for (var j = 1; j < 6; j++)
          Offset(
            caja.left + caja.width * i / 6,
            caja.top + caja.height * j / 6,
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

// ---------------------------------------------------------------- Pintor

/// La planta entera, con la tierra cortada para ver lo de abajo.
///
/// - [cosecha]: ilumina en amarillo lo que se cosecha.
/// - [resaltada]: una parte señalada: en verde si es la buena ([buena]) y
///   en naranja si no, para ver dónde está de verdad esa parte.
class PintorPlantaHuerto extends CustomPainter {
  const PintorPlantaHuerto({
    required this.planta,
    this.resaltada,
    this.buena = false,
    this.cosecha = false,
  });

  final String planta;
  final ParteHuerto? resaltada;
  final bool buena;
  final bool cosecha;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / anchoHuerto, size.height / altoHuerto);
    _fondo(canvas);
    final trazos = _trazosPlanta(planta);
    // Primero lo grande y al final lo pequeño, que va encima; dentro de
    // cada parte, en el orden en que se ha escrito.
    final orden = [for (var i = 0; i < trazos.length; i++) i]
      ..sort((a, b) {
        final pa = trazos[a].parte?.index ?? 99;
        final pb = trazos[b].parte?.index ?? 99;
        return pa != pb ? pb.compareTo(pa) : a.compareTo(b);
      });
    for (final i in orden) {
      _pintarTrazo(canvas, trazos[i]);
    }
    if (cosecha) {
      // Un halo amarillo alrededor de lo que se cosecha.
      final forma = formaCosechaHuerto(planta);
      canvas.drawPath(
        forma,
        Paint()
          ..color = const Color(0xE6FDE047)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 9
          ..strokeJoin = StrokeJoin.round
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
      );
      canvas.drawPath(
        forma,
        Paint()
          ..color = const Color(0xFFEAB308)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeJoin = StrokeJoin.round,
      );
    }
    if (resaltada != null) {
      final forma = buena && cosecha
          ? formaCosechaHuerto(planta)
          : formasPlantaHuerto(planta)[resaltada];
      if (forma != null) {
        canvas.drawPath(
          forma,
          Paint()
            ..color = buena ? const Color(0xFF16A34A) : const Color(0xFFEA580C)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 4.5
            ..strokeJoin = StrokeJoin.round,
        );
      }
    }
    canvas.restore();
  }

  void _fondo(Canvas canvas) {
    const cielo = Rect.fromLTWH(0, 0, anchoHuerto, _suelo);
    canvas.drawRect(
      cielo,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFDDEFFC), Color(0xFFF3FBEF)],
        ).createShader(cielo),
    );
    const tierra = Rect.fromLTWH(0, _suelo, anchoHuerto, altoHuerto - _suelo);
    canvas.drawRect(
      tierra,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF9A6A3A), Color(0xFF6E4524)],
        ).createShader(tierra),
    );
    final grano = Paint()..color = const Color(0x55000000);
    final piedra = Paint()..color = const Color(0x40FFFFFF);
    for (var i = 0; i < 34; i++) {
      final p = Offset(
        (i * 47 + 13) % anchoHuerto,
        _suelo + 10 + (i * 29) % 108,
      );
      canvas.drawCircle(p, i % 5 == 0 ? 3 : 1.6, i % 5 == 0 ? piedra : grano);
    }
    // El borde de hierba.
    final hierba = Paint()..color = const Color(0xFF6DAA3C);
    canvas.drawRect(const Rect.fromLTWH(0, _suelo - 3, anchoHuerto, 6), hierba);
    for (var x = 4.0; x < anchoHuerto; x += 11) {
      canvas.drawPath(
        _poligono([
          Offset(x - 3, _suelo),
          Offset(x + 1, _suelo - 9 - (x % 7)),
          Offset(x + 3, _suelo),
        ]),
        hierba,
      );
    }
  }

  void _pintarTrazo(Canvas canvas, _Trazo t) {
    if (t.plano) {
      canvas.drawPath(t.forma, Paint()..color = t.color);
      return;
    }
    final caja = t.forma.getBounds();
    canvas.drawPath(
      t.forma,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_aclarar(t.color, .28), t.color, _oscurecer(t.color, .12)],
          stops: const [0, .55, 1],
        ).createShader(caja.inflate(1)),
    );
    if (t.nervio case (final a, final b)) {
      canvas.drawLine(
        a,
        b,
        Paint()
          ..color = _aclarar(t.color, .45)
          ..strokeWidth = 1.4
          ..strokeCap = StrokeCap.round,
      );
    }
    canvas.drawPath(
      t.forma,
      Paint()
        ..color = t.borde ?? _oscurecer(t.color, .35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(PintorPlantaHuerto old) =>
      old.planta != planta ||
      old.resaltada != resaltada ||
      old.buena != buena ||
      old.cosecha != cosecha;
}

// ---------------------------------------------------------------- Por dentro

/// Los alimentos del Medio que se pueden abrir para mirar por dentro.
const alimentosPorDentro = {
  'pimiento',
  'patata',
  'cebolla',
  'alcachofa',
  'guisante',
  'boniato',
};

/// El alimento del Medio abierto por la mitad, sobre 160 × 100.
class PintorPorDentroHuerto extends CustomPainter {
  const PintorPorDentroHuerto(this.alimento);

  final String alimento;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 160, size.height / 100);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(4, 8, 152, 88),
        const Radius.circular(14),
      ),
      Paint()..color = const Color(0xFFF1E3C8),
    );
    void pinta(Path p, Color c, {Color? borde, double grosor = 1.4}) {
      canvas.drawPath(p, Paint()..color = c);
      canvas.drawPath(
        p,
        Paint()
          ..color = borde ?? _oscurecer(c, .35)
          ..style = PaintingStyle.stroke
          ..strokeWidth = grosor,
      );
    }

    const c = Offset(80, 52);
    switch (alimento) {
      case 'pimiento':
        // Cortado de través: la carne roja, el corazón blanco y las semillas.
        pinta(_ovalo(80, 52, 96, 72), const Color(0xFFDC2626));
        pinta(_ovalo(80, 52, 78, 56), const Color(0xFFFEE2E2));
        for (var i = 0; i < 3; i++) {
          pinta(
            _tramo(c, _polar(c, i * 2 * math.pi / 3, 28), 6),
            const Color(0xFFEF4444),
            borde: const Color(0xFFDC2626),
          );
        }
        pinta(_circulo(80, 52, 11), const Color(0xFFFFFBEB));
        for (var i = 0; i < 9; i++) {
          final p = _polar(c, i * .7, 9 + (i % 3) * 5);
          pinta(_ovalo(p.dx, p.dy, 5, 7, i * .7), const Color(0xFFFDE68A));
        }
      case 'patata':
        pinta(_ovalo(80, 54, 112, 66, .1), const Color(0xFFD9A066));
        for (final (x, y) in [(52.0, 44.0), (98.0, 68.0), (110.0, 40.0)]) {
          pinta(_ovalo(x, y, 8, 5), const Color(0xFF8A5A2B));
        }
        // Un ojo que ya brota: un tallito con sus hojitas.
        pinta(
          _curva(const [Offset(110, 40), Offset(116, 26), Offset(124, 16)], 3),
          const Color(0xFF9B6BB0),
        );
        pinta(_hoja(const Offset(124, 16), const Offset(136, 10), 4), _verde);
        pinta(_hoja(const Offset(118, 24), const Offset(106, 16), 3.5), _verde);
      case 'cebolla':
        // Cortada de arriba abajo: capas que se cierran hacia arriba.
        for (final (k, col) in [
          (1.0, const Color(0xFFB45309)),
          (.82, const Color(0xFFF3D9B1)),
          (.64, const Color(0xFFFBE9CF)),
          (.46, const Color(0xFFF3D9B1)),
          (.28, const Color(0xFFFBE9CF)),
        ]) {
          pinta(
            _perfil(
              const Offset(80, 88),
              Offset(80, 88 - 76 * k),
              (t) =>
                  40 *
                  k *
                  math.sin(math.pi * math.pow(t, .7)) *
                  (t > .75 ? 1 - (t - .75) * 2.4 : 1),
            ),
            col,
            borde: const Color(0xFFC08A55),
          );
        }
        pinta(_ovalo(80, 88, 30, 7), const Color(0xFFD6CCB4));
        // Arriba siguen las hojas verdes.
        for (final dx in [-6.0, 0.0, 6.0]) {
          pinta(
            _afilado(Offset(80 + dx * .3, 16), Offset(80 + dx * 2, 2), 5, 2),
            _verde,
          );
        }
      case 'alcachofa':
        // Cortada a lo largo: escamas por fuera, el corazón y, arriba, los
        // pelillos morados de las florecitas.
        pinta(_ovalo(80, 54, 84, 80), const Color(0xFF5C8A3A));
        pinta(_ovalo(80, 60, 56, 56), const Color(0xFFDCE8B5));
        for (var i = -6; i <= 6; i++) {
          pinta(
            _tramo(Offset(80 + i * 3.5, 44), Offset(80 + i * 4.2, 28), 2.4),
            const Color(0xFFA855F7),
            borde: const Color(0xFF7E22CE),
            grosor: .8,
          );
        }
        pinta(
          Path.combine(
            PathOperation.intersect,
            _ovalo(80, 62, 56, 44),
            Path()..addRect(const Rect.fromLTWH(40, 46, 80, 40)),
          ),
          const Color(0xFFF0F5D8),
        );
        pinta(_tramo(const Offset(80, 84), const Offset(80, 98), 12), _tallo);
      case 'guisante':
        // La vaina abierta: los guisantes, en fila, pegados a ella.
        pinta(
          _perfil(
            const Offset(12, 52),
            const Offset(148, 52),
            (t) => 26 * math.sin(math.pi * math.pow(t, .8)),
          ),
          const Color(0xFF65A30D),
        );
        pinta(
          _perfil(
            const Offset(20, 52),
            const Offset(140, 52),
            (t) => 17 * math.sin(math.pi * math.pow(t, .8)),
          ),
          const Color(0xFFE6F5C9),
        );
        for (var i = 0; i < 6; i++) {
          pinta(
            _circulo(38 + i * 17.0, 52, 8),
            const Color(0xFF7CC242),
            borde: const Color(0xFF3F6212),
          );
          pinta(
            _tramo(Offset(38 + i * 17.0, 44), Offset(38 + i * 17.0, 37), 1.5),
            const Color(0xFF84CC16),
          );
        }
      case 'boniato':
        // Por dentro, naranja y sin ojos; en la punta salen raicillas.
        pinta(
          _perfil(
            const Offset(14, 52),
            const Offset(146, 52),
            (t) => 4 + 30 * math.sin(math.pi * math.pow(t, .9)),
          ),
          const Color(0xFFB4235A),
        );
        pinta(
          _perfil(
            const Offset(24, 52),
            const Offset(136, 52),
            (t) => 2 + 24 * math.sin(math.pi * math.pow(t, .9)),
          ),
          const Color(0xFFFDBA74),
        );
        for (final (a, b) in [
          (const Offset(146, 52), const Offset(156, 44)),
          (const Offset(146, 52), const Offset(156, 60)),
          (const Offset(14, 52), const Offset(4, 46)),
        ]) {
          pinta(_tramo(a, b, 1.6), _raizClara);
        }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(PintorPorDentroHuerto old) => old.alimento != alimento;
}

// ---------------------------------------------------------------- Alimentos

/// Lo que se lleva a la mesa de cada planta, sobre 100 × 100: el alimento
/// en el Fácil y el Medio, y el producto (pan, aceite, mesa…) en el Difícil.
class PintorAlimentoHuerto extends CustomPainter {
  const PintorAlimentoHuerto(this.planta);

  final String planta;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100, size.height / 100);
    void pinta(
      Path p,
      Color c, {
      Color? borde,
      double grosor = 1.4,
      bool plano = false,
    }) {
      if (plano) {
        canvas.drawPath(p, Paint()..color = c);
        return;
      }
      canvas.drawPath(
        p,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [_aclarar(c, .3), c, _oscurecer(c, .15)],
            stops: const [0, .55, 1],
          ).createShader(p.getBounds().inflate(1)),
      );
      canvas.drawPath(
        p,
        Paint()
          ..color = borde ?? _oscurecer(c, .4)
          ..style = PaintingStyle.stroke
          ..strokeWidth = grosor
          ..strokeJoin = StrokeJoin.round,
      );
    }

    void brillo(double x, double y, double w, double h, [double giro = 0]) =>
        pinta(_ovalo(x, y, w, h, giro), const Color(0x8CFFFFFF), plano: true);

    switch (planta) {
      case 'zanahoria':
        for (final g in [-.5, 0.0, .5]) {
          pinta(
            _hojaRizada(
              const Offset(36, 30),
              _polar(const Offset(36, 30), -.8 + g, 28),
              6,
            ),
            _verde,
          );
        }
        pinta(
          _perfil(
            const Offset(34, 28),
            const Offset(80, 92),
            (t) => 13 * math.pow(1 - t, .75) + .5,
          ),
          const Color(0xFFF97316),
          borde: const Color(0xFFC2410C),
        );
        pinta(_circulo(34, 28, 12.5), const Color(0xFFFB923C), plano: true);
        for (final t in [.25, .45, .62, .78]) {
          final p = const Offset(34, 28) + const Offset(46, 64) * t;
          pinta(
            _tramo(p + const Offset(-5, 3), p + const Offset(-1, 1), 1.3),
            const Color(0xFFC2410C),
            plano: true,
          );
        }
      case 'tomatera':
        pinta(_circulo(50, 58, 33), const Color(0xFFE11D48));
        brillo(38, 44, 14, 9, -.6);
        for (var i = 0; i < 5; i++) {
          pinta(
            _hoja(
              const Offset(50, 28),
              _polar(const Offset(50, 28), -1.4 + i * .7, 15),
              4,
            ),
            _verde,
          );
        }
        pinta(_tramo(const Offset(50, 28), const Offset(52, 16), 4), _tallo);
      case 'lechuga':
        // Un cogollo: hojas rizadas que se abren desde abajo.
        for (final (g, c) in [
          (-1.15, _verdeOscuro),
          (1.15, _verdeOscuro),
          (-.6, _verde),
          (.6, _verde),
          (0.0, _verdeClaro),
        ]) {
          pinta(
            _hojaRizada(
              const Offset(50, 90),
              _polar(const Offset(50, 90), g, 52),
              17,
              ondas: 6,
            ),
            c,
          );
        }
        pinta(_circulo(50, 62, 16), const Color(0xFFD9F99D));
        for (final g in [-.55, 0.0, .55]) {
          pinta(
            _tramo(
              const Offset(50, 88),
              _polar(const Offset(50, 88), g, 36),
              1.4,
            ),
            const Color(0xCCF7FEE7),
            plano: true,
          );
        }
      case 'brocoli':
        pinta(
          _afilado(const Offset(50, 92), const Offset(50, 56), 18, 24),
          const Color(0xFF9BCB6C),
        );
        pinta(
          [
            for (final (x, y, r) in [
              (30.0, 48.0, 15.0),
              (70.0, 48.0, 15.0),
              (42.0, 34.0, 16.0),
              (60.0, 32.0, 16.0),
              (50.0, 50.0, 15.0),
            ])
              _circulo(x, y, r),
          ].reduce((a, b) => Path.combine(PathOperation.union, a, b)),
          const Color(0xFF2F7D32),
          borde: const Color(0xFF1B4D1E),
        );
        final copa = [
          for (final (x, y, r) in [
            (30.0, 48.0, 15.0),
            (70.0, 48.0, 15.0),
            (42.0, 34.0, 16.0),
            (60.0, 32.0, 16.0),
            (50.0, 50.0, 15.0),
          ])
            _circulo(x, y, r),
        ].reduce((a, b) => Path.combine(PathOperation.union, a, b));
        for (var i = 0; i < 26; i++) {
          final p = Offset(18 + (i * 23) % 64, 18 + (i * 13) % 42);
          if (!copa.contains(p)) continue;
          pinta(
            _circulo(p.dx, p.dy, 2.4),
            const Color(0xFF4CAF50),
            plano: true,
          );
        }
      case 'esparrago':
        for (final (dx, alto) in [
          (-16.0, 22.0),
          (-5.0, 12.0),
          (6.0, 16.0),
          (17.0, 26.0),
        ]) {
          final pie = Offset(50 + dx * .5, 94);
          final punta = Offset(50 + dx, alto);
          pinta(_tramo(pie, punta, 9), const Color(0xFF7CB342));
          pinta(
            _perfil(
              punta + const Offset(0, 12),
              punta,
              (t) => 5.5 * (1 - t * t),
            ),
            const Color(0xFF6D3B8C),
          );
          for (var k = 1; k <= 3; k++) {
            final p = Offset.lerp(punta, pie, k * .2)!;
            pinta(
              _hoja(p, p + Offset(dx > 0 ? 4 : -4, -6), 1.8),
              const Color(0xFF558B2F),
              plano: true,
            );
          }
        }
        pinta(
          Path()..addRect(const Rect.fromLTWH(30, 70, 40, 7)),
          const Color(0xFF8E24AA),
        );
      case 'fresera':
        pinta(
          _perfil(
            const Offset(50, 26),
            const Offset(50, 92),
            (t) => 1 + 28 * math.sin(math.pi * (.5 + .5 * math.pow(t, 1.3))),
          ),
          const Color(0xFFE11D48),
        );
        pinta(_ovalo(50, 30, 56, 16), const Color(0xFFE11D48), plano: true);
        brillo(36, 40, 10, 16, -.3);
        for (var i = 0; i < 14; i++) {
          final x = 28 + (i * 17) % 44.0;
          final y = 38 + (i * 11) % 40.0;
          if ((x - 50).abs() > 24 * (1 - (y - 26) / 70)) continue;
          pinta(_ovalo(x, y, 2.6, 4), const Color(0xFFFDE047), plano: true);
        }
        for (var i = 0; i < 6; i++) {
          pinta(
            _hoja(
              const Offset(50, 24),
              _polar(const Offset(50, 24), -2 + i * .8, 18),
              5,
            ),
            _verde,
          );
        }
        pinta(_tramo(const Offset(50, 24), const Offset(52, 10), 3.5), _tallo);
      case 'pimiento':
        pinta(
          [
            _ovalo(34, 58, 32, 64, -.1),
            _ovalo(66, 58, 32, 64, .1),
            _ovalo(50, 60, 34, 68),
          ].reduce((a, b) => Path.combine(PathOperation.union, a, b)),
          const Color(0xFFDC2626),
        );
        for (final x in [42.0, 58.0]) {
          pinta(
            _tramo(Offset(x, 34), Offset(x, 86), 1.4),
            const Color(0x66000000),
            plano: true,
          );
        }
        brillo(30, 48, 8, 22, -.1);
        pinta(_ovalo(50, 28, 30, 9), _verde);
        pinta(
          _curva(const [Offset(50, 26), Offset(50, 16), Offset(56, 10)], 6),
          _tallo,
        );
      case 'patata':
        pinta(_ovalo(50, 56, 80, 56, .2), const Color(0xFFD4A15E));
        for (final (x, y) in [
          (32.0, 48.0),
          (58.0, 40.0),
          (70.0, 62.0),
          (44.0, 68.0),
          (24.0, 62.0),
        ]) {
          pinta(_ovalo(x, y, 5, 3, .4), const Color(0xFF8A5A2B), plano: true);
        }
        for (var i = 0; i < 12; i++) {
          pinta(
            _circulo(20 + (i * 29) % 60.0, 38 + (i * 17) % 36.0, .9),
            const Color(0x668A5A2B),
            plano: true,
          );
        }
      case 'cebolla':
        pinta(
          _perfil(
            const Offset(50, 88),
            const Offset(50, 18),
            (t) =>
                30 *
                math.sin(math.pi * math.pow(t, .65)) *
                (t > .8 ? 1.2 - t / 4 : 1),
          ),
          const Color(0xFFC2733A),
          borde: const Color(0xFF8A4B1E),
        );
        // Las capas se ven como líneas que suben hacia la punta.
        for (final k in [.35, .7]) {
          canvas.drawPath(
            _perfil(
              const Offset(50, 86),
              const Offset(50, 22),
              (t) => 28 * k * math.sin(math.pi * math.pow(t, .65)),
            ),
            Paint()
              ..color = const Color(0x66FFFFFF)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.4,
          );
        }
        for (final dx in [-8.0, -3.0, 3.0, 8.0]) {
          pinta(
            _tramo(const Offset(50, 88), Offset(50 + dx, 96), 1.2),
            _raizClara,
            plano: true,
          );
        }
        pinta(
          _tramo(const Offset(50, 22), const Offset(54, 8), 3),
          const Color(0xFF8A4B1E),
        );
      case 'alcachofa':
        // Una cabezuela cerrada, con escamas en punta que se solapan.
        pinta(_tramo(const Offset(50, 78), const Offset(50, 96), 10), _tallo);
        pinta(_ovalo(50, 54, 62, 58), const Color(0xFF55782F));
        for (final (y, n, ancho, alto) in [
          (82.0, 3, 20.0, 26.0),
          (70.0, 4, 18.0, 28.0),
          (54.0, 3, 20.0, 30.0),
          (40.0, 2, 20.0, 28.0),
          (28.0, 1, 18.0, 22.0),
        ]) {
          for (var i = 0; i < n; i++) {
            final x = 50 + (i - (n - 1) / 2) * ancho * .95;
            pinta(
              _perfil(
                Offset(x, y),
                Offset(x, y - alto),
                (t) => ancho / 2 * math.sin(math.pi * math.pow(t, .45)),
              ),
              const Color(0xFF7BA05B),
              borde: const Color(0xFF3F5A1F),
            );
            pinta(
              _perfil(
                Offset(x, y - alto * .45),
                Offset(x, y - alto),
                (t) => ancho / 4 * math.sin(math.pi * math.pow(t, .45)),
              ),
              const Color(0x55A855F7),
              plano: true,
            );
          }
        }
      case 'guisante':
        pinta(
          _perfil(
            const Offset(8, 62),
            const Offset(92, 36),
            (t) => 18 * math.sin(math.pi * math.pow(t, .8)),
          ),
          const Color(0xFF65A30D),
        );
        pinta(
          _perfil(
            const Offset(16, 60),
            const Offset(86, 38),
            (t) => 11 * math.sin(math.pi * math.pow(t, .8)),
          ),
          const Color(0xFFE6F5C9),
        );
        for (var i = 0; i < 5; i++) {
          final p = Offset.lerp(
            const Offset(26, 57),
            const Offset(78, 41),
            i / 4,
          )!;
          pinta(
            _circulo(p.dx, p.dy, 7),
            const Color(0xFF7CC242),
            borde: const Color(0xFF3F6212),
          );
        }
        pinta(_tramo(const Offset(92, 36), const Offset(96, 26), 2.5), _tallo);
      case 'boniato':
        pinta(
          _perfil(
            const Offset(10, 64),
            const Offset(90, 38),
            (t) => 3 + 22 * math.sin(math.pi * math.pow(t, .9)),
          ),
          const Color(0xFFB4235A),
        );
        brillo(42, 46, 26, 6, -.3);
        for (final (a, b) in [
          (const Offset(90, 38), const Offset(98, 30)),
          (const Offset(10, 64), const Offset(2, 70)),
          (const Offset(56, 70), const Offset(60, 80)),
        ]) {
          pinta(_tramo(a, b, 1.4), _raizClara, plano: true);
        }
      case 'trigo':
        // Una hogaza de pan con sus cortes.
        pinta(
          Path.combine(
            PathOperation.intersect,
            _ovalo(50, 60, 88, 56),
            Path()..addRect(const Rect.fromLTWH(0, 0, 100, 78)),
          ),
          const Color(0xFFC7843A),
        );
        for (final x in [30.0, 48.0, 66.0]) {
          pinta(
            _hoja(Offset(x - 7, 58), Offset(x + 9, 44), 3.5),
            const Color(0xFFF2CF8B),
          );
        }
      case 'olivo':
        // Una botella de aceite con una aceituna en la etiqueta.
        final botella = Path.combine(
          PathOperation.union,
          _redondeado(const Rect.fromLTWH(30, 34, 40, 60), 8),
          Path()..addRect(const Rect.fromLTWH(42, 14, 16, 24)),
        );
        pinta(botella, const Color(0xFFB5B82A), borde: const Color(0xFF5F6114));
        pinta(
          Path()..addRect(const Rect.fromLTWH(40, 6, 20, 10)),
          const Color(0xFF6B4423),
        );
        pinta(
          _redondeado(const Rect.fromLTWH(34, 54, 32, 26), 4),
          const Color(0xFFFFFBEB),
        );
        pinta(_ovalo(50, 67, 10, 13, .3), const Color(0xFF4C1D57));
        pinta(_hoja(const Offset(53, 61), const Offset(62, 56), 3), _verde);
        brillo(36, 46, 4, 14);
      case 'remolacha':
        // Un cuenco de azúcar con dos terrones al lado.
        pinta(
          _ovalo(46, 52, 70, 26),
          Colors.white,
          borde: const Color(0xFFB8B2A7),
        );
        for (var i = 0; i < 10; i++) {
          pinta(
            _circulo(24 + (i * 9) % 44.0, 46 + (i * 5) % 10.0, 1.2),
            const Color(0xFFD6D3D1),
            plano: true,
          );
        }
        pinta(
          Path()
            ..moveTo(10, 56)
            ..quadraticBezierTo(46, 104, 82, 56)
            ..close(),
          const Color(0xFF60A5FA),
        );
        for (final (x, y) in [(76.0, 78.0), (88.0, 86.0)]) {
          pinta(
            Path()..addRect(
              Rect.fromCenter(center: Offset(x, y), width: 13, height: 13),
            ),
            Colors.white,
            borde: const Color(0xFFB8B2A7),
          );
        }
      case 'roble':
        // Una mesa de madera.
        pinta(
          _poligono(const [
            Offset(20, 38),
            Offset(80, 38),
            Offset(94, 54),
            Offset(6, 54),
          ]),
          const Color(0xFFB07A45),
        );
        pinta(Path()..addRect(const Rect.fromLTWH(6, 54, 88, 7)), _madera);
        for (final (x, y, alto) in [
          (10.0, 61.0, 32.0),
          (84.0, 61.0, 32.0),
          (22.0, 50.0, 30.0),
          (72.0, 50.0, 30.0),
        ]) {
          pinta(Path()..addRect(Rect.fromLTWH(x, y, 6, alto)), _madera);
        }
        for (final y in [43.0, 48.0]) {
          pinta(
            _tramo(Offset(24, y), Offset(76, y), .9),
            const Color(0x66000000),
            plano: true,
          );
        }
      case 'algodonero':
        // Una camiseta de algodón.
        pinta(
          _poligono(const [
            Offset(36, 16),
            Offset(44, 22),
            Offset(56, 22),
            Offset(64, 16),
            Offset(92, 30),
            Offset(84, 46),
            Offset(74, 42),
            Offset(74, 92),
            Offset(26, 92),
            Offset(26, 42),
            Offset(16, 46),
            Offset(8, 30),
          ]),
          const Color(0xFF7DD3FC),
          borde: const Color(0xFF0369A1),
        );
        pinta(
          Path()
            ..moveTo(40, 18)
            ..quadraticBezierTo(50, 32, 60, 18),
          const Color(0xFF38BDF8),
          plano: true,
        );
        // Una bolita de algodón en el pecho.
        pinta(
          [
            for (final (dx, dy) in [
              (0.0, 0.0),
              (-5.0, 2.0),
              (5.0, 2.0),
              (0.0, -4.0),
            ])
              _circulo(50 + dx, 56 + dy, 5),
          ].reduce((a, b) => Path.combine(PathOperation.union, a, b)),
          Colors.white,
          borde: const Color(0xFF8C857B),
        );
      case 'menta':
        // Una taza humeante con una hoja de menta.
        pinta(_ovalo(46, 88, 76, 12), const Color(0xFFF5F5F4));
        pinta(
          Path()
            ..moveTo(18, 46)
            ..lineTo(74, 46)
            ..quadraticBezierTo(72, 86, 46, 86)
            ..quadraticBezierTo(20, 86, 18, 46)
            ..close(),
          const Color(0xFFF5F5F4),
          borde: const Color(0xFF78716C),
        );
        pinta(
          Path.combine(
            PathOperation.difference,
            _circulo(78, 60, 11),
            _circulo(78, 60, 6),
          ),
          const Color(0xFFF5F5F4),
          borde: const Color(0xFF78716C),
        );
        pinta(_ovalo(46, 47, 54, 8), const Color(0xFF84A33A));
        for (final x in [34.0, 50.0, 64.0]) {
          pinta(
            _curva([
              Offset(x, 40),
              Offset(x - 4, 32),
              Offset(x + 2, 24),
              Offset(x - 2, 14),
            ], 2.4),
            const Color(0x99A8A29E),
            plano: true,
          );
        }
        pinta(
          _hojaRizada(const Offset(40, 66), const Offset(58, 58), 7, ondas: 6),
          const Color(0xFF2FAE5A),
        );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(PintorAlimentoHuerto old) => old.planta != planta;
}
