import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/ui/ilustracion_estatica.dart';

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
    this.lineas = const [],
    this.colorLineas,
    this.grosorLineas = 1.1,
    this.cosecha = false,
    this.plano = false,
    this.redondo = false,
  });

  /// Sin parte: un adorno que no se toca (las barbas de la espiga…).
  final ParteHuerto? parte;
  final Path forma;
  final Color color;
  final Color? borde;

  /// Nervios, vetas o surcos, que se pintan dentro de la forma.
  final List<List<Offset>> lineas;
  final Color? colorLineas;
  final double grosorLineas;

  /// Es lo que se cosecha o se usa de esta planta.
  final bool cosecha;

  /// Sin degradado ni borde (puntitos, rayas).
  final bool plano;

  /// Con volumen y un brillo, como un fruto o un tubérculo.
  final bool redondo;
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

Path _union(Iterable<Path> partes) =>
    partes.reduce((a, b) => Path.combine(PathOperation.union, a, b));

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

/// [u] girado [a] radianes.
Offset _girar(Offset u, double a) => Offset(
  u.dx * math.cos(a) - u.dy * math.sin(a),
  u.dx * math.sin(a) + u.dy * math.cos(a),
);

/// Una curva suave que pasa por los puntos de [c] (Catmull-Rom).
List<Offset> _suave(List<Offset> c, {int pasos = 10}) {
  final r = <Offset>[];
  for (var i = 0; i < c.length - 1; i++) {
    final p0 = c[math.max(i - 1, 0)];
    final p1 = c[i];
    final p2 = c[i + 1];
    final p3 = c[math.min(i + 2, c.length - 1)];
    for (var k = 0; k < pasos; k++) {
      final t = k / pasos;
      final t2 = t * t;
      final t3 = t2 * t;
      r.add(
        (p1 * 2 +
                (p2 - p0) * t +
                (p0 * 2 - p1 * 5 + p2 * 4 - p3) * t2 +
                (p1 * 3 - p0 - p2 * 3 + p3) * t3) *
            .5,
      );
    }
  }
  r.add(c.last);
  return r;
}

/// El punto y la dirección a la fracción [t] del largo de [eje].
(Offset, Offset) _sobre(List<Offset> eje, double t) {
  var total = 0.0;
  for (var i = 1; i < eje.length; i++) {
    total += (eje[i] - eje[i - 1]).distance;
  }
  var falta = total * t.clamp(0, 1);
  for (var i = 1; i < eje.length; i++) {
    final d = eje[i] - eje[i - 1];
    final l = d.distance;
    if (l == 0) continue;
    if (falta <= l || i == eje.length - 1) {
      return (eje[i - 1] + d * (falta / l).clamp(0, 1), d / l);
    }
    falta -= l;
  }
  return (eje.last, const Offset(0, -1));
}

/// Una cinta a lo largo de [eje], con el medio ancho que da [medio] en cada
/// fracción t del largo.
Path _cinta(List<Offset> eje, double Function(double t) medio) {
  final largos = <double>[0];
  for (var i = 1; i < eje.length; i++) {
    largos.add(largos.last + (eje[i] - eje[i - 1]).distance);
  }
  final total = largos.last == 0 ? 1.0 : largos.last;
  final izq = <Offset>[];
  final der = <Offset>[];
  for (var i = 0; i < eje.length; i++) {
    var d = eje[math.min(i + 1, eje.length - 1)] - eje[math.max(i - 1, 0)];
    if (d.distance == 0) d = const Offset(0, -1);
    final u = d / d.distance;
    final n = Offset(-u.dy, u.dx);
    final w = medio(largos[i] / total);
    izq.add(eje[i] + n * w);
    der.add(eje[i] - n * w);
  }
  return _poligono([...izq, ...der.reversed]);
}

/// Un tallo, una raíz o una rama que pasa por [c], de grosor [g0] a [g1].
Path _rama(List<Offset> c, double g0, [double? g1]) {
  final fin = g1 ?? g0;
  final eje = _suave(c);
  return Path.combine(
    PathOperation.union,
    _cinta(eje, (t) => (g0 + (fin - g0) * t) / 2),
    Path()
      ..addOval(Rect.fromCircle(center: eje.first, radius: g0 / 2))
      ..addOval(Rect.fromCircle(center: eje.last, radius: fin / 2)),
  );
}

/// Un contorno alrededor de [c] con el radio que da [r] en cada ángulo
/// (0 = arriba), estirado [ancho] veces a lo ancho.
Path _radial(
  Offset c,
  double Function(double a) r, {
  double ancho = 1,
  double giro = 0,
  int pasos = 90,
}) {
  final puntos = <Offset>[];
  for (var i = 0; i < pasos; i++) {
    final a = i / pasos * 2 * math.pi;
    final v = Offset(math.sin(a) * ancho, -math.cos(a)) * r(a);
    puntos.add(c + _girar(v, giro));
  }
  return _poligono(puntos);
}

// Perfiles de hoja: el medio ancho, de 0 a 1, a lo largo de la hoja.
double _lanceolada(double t) => math.sin(math.pi * math.pow(t, .75));
double _ovada(double t) => math.sin(math.pi * math.pow(t, .55));
double _eliptica(double t) => math.sin(math.pi * t);
double _redondeada(double t) =>
    math.pow(math.sin(math.pi * math.pow(t, .5)), .6).toDouble();

/// Con dientes de sierra en el borde.
double Function(double) _dentada(
  double Function(double) f,
  int n, [
  double prof = .16,
]) =>
    (t) => f(t) * (1 - prof * ((t * n) % 1));

/// Con el borde ondulado.
double Function(double) _ondulada(
  double Function(double) f,
  int n, [
  double prof = .1,
]) =>
    (t) => f(t) * (1 + prof * math.sin(t * n * 2 * math.pi));

/// Una hoja que sigue el eje curvo [c], con su nervio central y [venas]
/// parejas de nervios laterales.
_Trazo _lamina(
  ParteHuerto? parte,
  List<Offset> c,
  double ancho,
  Color color, {
  double Function(double) perfil = _lanceolada,
  int venas = 4,
  bool cosecha = false,
  Color? borde,
  Color? colorVenas,
  double angulo = .85,
}) {
  final eje = _suave(c);
  double w(double t) => ancho * perfil(t);
  final lineas = <List<Offset>>[
    [for (final p in eje.take((eje.length * .9).round())) p],
  ];
  for (var k = 0; k < venas; k++) {
    final t = venas == 1 ? .4 : .14 + .66 * k / (venas - 1);
    final (p, u) = _sobre(eje, t);
    final largo = .85 * w(t) / math.sin(angulo);
    for (final lado in [-1.0, 1.0]) {
      final dir = _girar(u, lado * angulo);
      final medio = p + dir * largo * .55 + u * largo * .08;
      lineas.add([p, medio, p + dir * largo + u * largo * .22]);
    }
  }
  return _Trazo(
    parte,
    _cinta(eje, w),
    color,
    borde: borde,
    lineas: lineas,
    colorLineas: colorVenas ?? _aclarar(color, .45),
    cosecha: cosecha,
  );
}

// ---------------------------------------------------------------- Piezas

const _verde = Color(0xFF2E9B4A);
const _verdeOscuro = Color(0xFF166534);
const _verdeClaro = Color(0xFF86D45E);
const _tallo = Color(0xFF6AA121);
const _raizClara = Color(0xFFE8D5A9);
const _madera = Color(0xFF7A4A24);

/// Raíces finas que serpentean hacia abajo desde [desde], con raicillas.
List<_Trazo> _raices(
  Offset desde, {
  double largo = 60,
  double abre = 1,
  double grosor = 3.4,
  int n = 5,
  Color color = _raizClara,
}) {
  final r = <_Trazo>[];
  for (var i = 0; i < n; i++) {
    final f = n == 1 ? 0.0 : i / (n - 1) * 2 - 1;
    final fin = desde + Offset(f * 46 * abre, largo * (1.1 - .3 * f.abs()));
    final medio =
        Offset.lerp(desde, fin, .6)! + Offset((i.isEven ? 6 : -6) - f * 4, 0);
    final eje = [desde, desde + Offset(f * 14 * abre, largo * .25), medio, fin];
    r.add(_Trazo(ParteHuerto.raiz, _rama(eje, grosor, .9), color));
    // Dos raicillas que salen de cada raíz.
    final curva = _suave(eje);
    for (final (t, lado) in [(.45, -1.0), (.7, 1.0)]) {
      final (p, u) = _sobre(curva, t);
      final dir = _girar(u, lado * .9);
      r.add(
        _Trazo(
          ParteHuerto.raiz,
          _rama([p, p + dir * 9 + u * 3, p + dir * 14 + u * 9], 1.4, .6),
          color,
        ),
      );
    }
  }
  return r;
}

/// Una flor vista de frente, de [n] pétalos.
List<_Trazo> _flor(
  Offset c,
  double r,
  Color petalo, {
  int n = 5,
  Color centro = const Color(0xFFFACC15),
  double giro = 0,
  bool puntiaguda = false,
  ParteHuerto parte = ParteHuerto.flor,
}) {
  final petalos = <Path>[
    for (var i = 0; i < n; i++)
      puntiaguda
          ? _perfil(
              c,
              _polar(c, giro + i * 2 * math.pi / n, r * 1.25),
              (t) => r * .36 * math.sin(math.pi * math.pow(t, .6)),
            )
          : _radial(
              _polar(c, giro + i * 2 * math.pi / n, r * .55),
              (a) => r * .5 * (1 + .12 * math.cos(2 * a)),
              ancho: .8,
              giro: giro + i * 2 * math.pi / n,
              pasos: 36,
            ),
  ];
  return [
    _Trazo(
      parte,
      _union(petalos),
      petalo,
      borde: _oscurecer(petalo, .3),
      lineas: [
        for (var i = 0; i < n; i++)
          [
            _polar(c, giro + i * 2 * math.pi / n, r * .3),
            _polar(c, giro + i * 2 * math.pi / n, r * .8),
          ],
      ],
      colorLineas: _oscurecer(petalo, .12),
    ),
    _Trazo(parte, _circulo(c.dx, c.dy, r * .3), centro, redondo: true),
  ];
}

/// El cáliz en estrella que corona un fruto (tomate, fresa).
Path _caliz(Offset c, double r, {int n = 5, double giro = 0}) => _union([
  for (var i = 0; i < n; i++)
    _perfil(
      c,
      _polar(c, giro + i * 2 * math.pi / n, r),
      (t) => r * .17 * math.sin(math.pi * math.pow(t, .5)),
    ),
  _circulo(c.dx, c.dy, r * .22),
]);

/// Una hoja compuesta: un rabillo con hojuelas por parejas y una al final.
List<_Trazo> _hojaCompuesta(
  List<Offset> eje,
  Color color, {
  double hojuela = 16,
  int pares = 2,
  double Function(double) perfil = _ovada,
  int venas = 3,
  bool cosecha = false,
  double abre = 1.05,
}) {
  final curva = _suave(eje);
  final r = <_Trazo>[
    _Trazo(
      ParteHuerto.hoja,
      _rama(eje, 2.6, 1.6),
      _oscurecer(color, .08),
      cosecha: cosecha,
    ),
  ];
  for (var i = 1; i <= pares; i++) {
    final t = .2 + .62 * (i - 1) / math.max(1, pares - 1);
    final (p, u) = _sobre(curva, t);
    final tam = hojuela * (.8 + .25 * t);
    for (final lado in [-1.0, 1.0]) {
      final dir = _girar(u, lado * abre);
      r.add(
        _lamina(
          ParteHuerto.hoja,
          [
            p,
            p + dir * tam * .6 + u * tam * .12,
            p + dir * tam * 1.15 + u * tam * .3,
          ],
          tam * .36,
          color,
          perfil: perfil,
          venas: venas,
          cosecha: cosecha,
        ),
      );
    }
  }
  final (fin, u) = _sobre(curva, 1);
  r.add(
    _lamina(
      ParteHuerto.hoja,
      [fin - u * 2, fin + u * hojuela * .7, fin + u * hojuela * 1.4],
      hojuela * .44,
      color,
      perfil: perfil,
      venas: venas,
      cosecha: cosecha,
    ),
  );
  return r;
}

/// Un fruto redondo con su cáliz arriba (tomate) y el rabito que lo une a
/// la rama en [desde].
List<_Trazo> _tomate(Offset c, double r, Color color, Offset desde) {
  final arriba = c + Offset(0, -r * .82);
  return [
    _Trazo(
      ParteHuerto.fruto,
      _rama(
        [desde, Offset.lerp(desde, arriba, .5)! + const Offset(3, -2), arriba],
        2.4,
        2,
      ),
      _tallo,
    ),
    _Trazo(
      ParteHuerto.fruto,
      _radial(c, (a) => r * (1 + .045 * math.cos(5 * a)), ancho: 1.12),
      color,
      cosecha: true,
      redondo: true,
      lineas: [
        for (final dx in [-.45, .45])
          [
            arriba + Offset(dx * r * .4, r * .1),
            c + Offset(dx * r * .9, 0),
            c + Offset(dx * r * .55, r * .7),
          ],
      ],
      colorLineas: _oscurecer(color, .1),
    ),
    _Trazo(
      ParteHuerto.fruto,
      _caliz(arriba, r * .62, giro: .3),
      const Color(0xFF2F8A3A),
      cosecha: true,
    ),
  ];
}

// ---------------------------------------------------------------- Plantas

List<_Trazo> _trazosPlanta(String planta) {
  const base = Offset(150, _suelo);
  switch (planta) {
    // ---------------------------------------------------- Fácil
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
            venas: 4,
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
          perfil: _dentada(_ovada, 5, .16),
        ),
        ..._hojaCompuesta(
          const [Offset(149, 160), Offset(184, 158), Offset(220, 166)],
          _verde,
          hojuela: 17,
          perfil: _dentada(_ovada, 5, .16),
        ),
        ..._hojaCompuesta(
          const [Offset(152, 108), Offset(124, 100), Offset(96, 104)],
          const Color(0xFF36A350),
          hojuela: 14,
          perfil: _dentada(_ovada, 5, .16),
        ),
        ..._hojaCompuesta(
          const [Offset(152, 66), Offset(180, 56), Offset(204, 44)],
          const Color(0xFF36A350),
          hojuela: 14,
          perfil: _dentada(_ovada, 5, .16),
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
            perfil: _ondulada(_ovada, 5, .1),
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

    // ---------------------------------------------------- Medio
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
            venas: 4,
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

    // ---------------------------------------------------- Difícil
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
            cosecha: false,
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
                venas: 4,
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
  return const [];
}

final _cacheTrazos = <String, List<_Trazo>>{};
List<_Trazo> _trazos(String planta) =>
    _cacheTrazos.putIfAbsent(planta, () => _trazosPlanta(planta));

// ---------------------------------------------------------------- Consultas

/// Las formas de cada parte de la [planta], para saber qué se ha tocado.
///
/// Las piezas de cada parte se unen (no basta con juntarlas: donde dos
/// piezas se solapan en sentidos contrarios quedaría un hueco sin tocar).
Map<ParteHuerto, Path> formasPlantaHuerto(String planta) =>
    _formas.putIfAbsent(planta, () {
      final formas = <ParteHuerto, Path>{};
      for (final t in _trazos(planta)) {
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
  for (final t in _trazos(planta)) {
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
  for (final t in _trazos(planta)) {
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

/// Pinta un trazo con su volumen, sus nervios y su borde.
void _pintarTrazo(Canvas canvas, _Trazo t) {
  if (t.plano) {
    canvas.drawPath(t.forma, Paint()..color = t.color);
    return;
  }
  final caja = t.forma.getBounds();
  canvas.drawPath(
    t.forma,
    Paint()
      ..shader = t.redondo
          ? RadialGradient(
              center: const Alignment(-.35, -.45),
              radius: .95,
              colors: [
                _aclarar(t.color, .38),
                t.color,
                _oscurecer(t.color, .22),
              ],
              stops: const [0, .5, 1],
            ).createShader(caja.inflate(1))
          : LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                _aclarar(t.color, .2),
                t.color,
                _oscurecer(t.color, .16),
              ],
              stops: const [0, .5, 1],
            ).createShader(caja.inflate(1)),
  );
  if (t.lineas.isNotEmpty || t.redondo) {
    canvas.save();
    canvas.clipPath(t.forma);
    final linea = Paint()
      ..color = t.colorLineas ?? _aclarar(t.color, .45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = t.grosorLineas
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (final l in t.lineas) {
      if (l.length < 2) continue;
      final p = Path()..moveTo(l.first.dx, l.first.dy);
      if (l.length == 3) {
        p.quadraticBezierTo(l[1].dx, l[1].dy, l[2].dx, l[2].dy);
      } else {
        for (final q in l.skip(1)) {
          p.lineTo(q.dx, q.dy);
        }
      }
      canvas.drawPath(p, linea);
    }
    if (t.redondo) {
      // Un brillo arriba a la izquierda.
      final brillo = Rect.fromLTWH(
        caja.left + caja.width * .2,
        caja.top + caja.height * .14,
        caja.width * .26,
        caja.height * .18,
      );
      canvas.drawOval(
        brillo,
        Paint()
          ..color = const Color(0x99FFFFFF)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
      );
    }
    canvas.restore();
  }
  canvas.drawPath(
    t.forma,
    Paint()
      ..color = t.borde ?? _oscurecer(t.color, .38)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.25
      ..strokeJoin = StrokeJoin.round,
  );
}

/// Las piezas de los WebP y sus formas pulsables usan el mismo lienzo.
class DibujoPlantaHuerto extends StatelessWidget {
  const DibujoPlantaHuerto({
    required this.planta,
    this.resaltada,
    this.buena = false,
    this.cosecha = false,
    super.key,
  });

  final String planta;
  final ParteHuerto? resaltada;
  final bool buena;
  final bool cosecha;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      const IlustracionEstatica(
        grupo: 'huerto',
        id: 'suelo',
        respaldo: CustomPaint(painter: _PintorSueloHuerto()),
      ),
      for (final capa in capasPlantaHuerto(planta))
        IlustracionEstatica(
          grupo: 'huerto',
          id: '$planta-${capa?.name ?? 'base'}',
          respaldo: CustomPaint(
            painter: PintorCapaHuerto(planta: planta, parte: capa),
          ),
        ),
      if (cosecha || resaltada != null)
        CustomPaint(
          painter: _PintorMarcasHuerto(
            planta: planta,
            cosecha: cosecha,
            resaltada: resaltada,
            buena: buena,
          ),
        ),
    ],
  );
}

/// Orden de fondo a frente. Los adornos se pintan bajo las partes que se tocan.
List<ParteHuerto?> capasPlantaHuerto(String planta) {
  final partes = _trazos(planta).map((trazo) => trazo.parte).toSet();
  return [
    if (partes.contains(null)) null,
    for (final parte in ParteHuerto.values.reversed)
      if (partes.contains(parte)) parte,
  ];
}

/// Dibuja una pieza en su posición original en el lienzo de la planta.
class PintorCapaHuerto extends CustomPainter {
  const PintorCapaHuerto({required this.planta, required this.parte});

  final String planta;
  final ParteHuerto? parte;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / anchoHuerto, size.height / altoHuerto);
    canvas.clipRect(const Rect.fromLTWH(0, 0, anchoHuerto, altoHuerto));
    for (final trazo in _trazos(planta)) {
      if (trazo.parte == parte) _pintarTrazo(canvas, trazo);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(PintorCapaHuerto old) =>
      old.planta != planta || old.parte != parte;
}

class _PintorMarcasHuerto extends CustomPainter {
  const _PintorMarcasHuerto({
    required this.planta,
    required this.resaltada,
    required this.buena,
    required this.cosecha,
  });

  final String planta;
  final ParteHuerto? resaltada;
  final bool buena;
  final bool cosecha;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / anchoHuerto, size.height / altoHuerto);
    canvas.clipRect(const Rect.fromLTWH(0, 0, anchoHuerto, altoHuerto));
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

  @override
  bool shouldRepaint(_PintorMarcasHuerto old) =>
      old.planta != planta ||
      old.resaltada != resaltada ||
      old.buena != buena ||
      old.cosecha != cosecha;
}

class _PintorSueloHuerto extends CustomPainter {
  const _PintorSueloHuerto();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / anchoHuerto, size.height / altoHuerto);
    const cielo = Rect.fromLTWH(0, 0, anchoHuerto, _suelo);
    canvas.drawRect(
      cielo,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFCDE7FA), Color(0xFFEFF8EE)],
        ).createShader(cielo),
    );
    // Lomas lejanas, muy suaves.
    canvas.drawPath(
      Path()
        ..moveTo(0, _suelo)
        ..lineTo(0, 170)
        ..quadraticBezierTo(60, 150, 130, 172)
        ..quadraticBezierTo(200, 190, 300, 160)
        ..lineTo(300, _suelo)
        ..close(),
      Paint()..color = const Color(0xFFDCEFCB),
    );
    // La tierra cortada, más oscura arriba y con capas.
    const tierra = Rect.fromLTWH(0, _suelo, anchoHuerto, altoHuerto - _suelo);
    canvas.drawRect(
      tierra,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF7A4E2A), Color(0xFF9A6A3E), Color(0xFF8A5C34)],
          stops: [0, .45, 1],
        ).createShader(tierra),
    );
    canvas.drawPath(
      Path()
        ..moveTo(0, 268)
        ..quadraticBezierTo(80, 258, 150, 270)
        ..quadraticBezierTo(220, 282, 300, 266)
        ..lineTo(300, altoHuerto)
        ..lineTo(0, altoHuerto)
        ..close(),
      Paint()..color = const Color(0x22000000),
    );
    final grano = Paint()..color = const Color(0x40000000);
    for (var i = 0; i < 40; i++) {
      final p = Offset(
        (i * 47 + 13) % anchoHuerto,
        _suelo + 8 + (i * 29) % 110,
      );
      canvas.drawCircle(p, 1.3, grano);
    }
    // Unas piedrecitas junto a los bordes.
    for (final (x, y, w, h) in const [
      (16.0, 230.0, 12.0, 8.0),
      (284.0, 246.0, 14.0, 9.0),
      (30.0, 296.0, 10.0, 7.0),
      (270.0, 302.0, 12.0, 8.0),
    ]) {
      final r = Rect.fromCenter(center: Offset(x, y), width: w, height: h);
      canvas.drawOval(
        r,
        Paint()
          ..shader = const RadialGradient(
            center: Alignment(-.4, -.5),
            colors: [Color(0xFFC9BFB2), Color(0xFF857A6E)],
          ).createShader(r),
      );
    }
    // La capa de arriba, mullida, y el borde de hierba.
    canvas.drawRect(
      const Rect.fromLTWH(0, _suelo, anchoHuerto, 5),
      Paint()..color = const Color(0xFF5E3B1E),
    );
    for (var x = 2.0; x < anchoHuerto; x += 7) {
      final alto = 6 + (x * 7) % 6;
      final lado = ((x ~/ 7).isEven ? 1 : -1) * 2.5;
      canvas.drawPath(
        Path()
          ..moveTo(x - 2.2, _suelo + 1)
          ..quadraticBezierTo(
            x - .5,
            _suelo - alto * .6,
            x + lado,
            _suelo - alto,
          )
          ..quadraticBezierTo(x + .8, _suelo - alto * .5, x + 2.2, _suelo + 1)
          ..close(),
        Paint()
          ..color = (x ~/ 7) % 3 == 0
              ? const Color(0xFF5E9E34)
              : const Color(0xFF79B648),
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_PintorSueloHuerto old) => false;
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

/// El alimento del Medio abierto por la mitad, sobre 160 × 100, encima de
/// una tabla de cortar.
class PintorPorDentroHuerto extends CustomPainter {
  const PintorPorDentroHuerto(this.alimento);

  final String alimento;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 160, size.height / 100);
    const tabla = Rect.fromLTWH(4, 8, 152, 88);
    canvas.drawRRect(
      RRect.fromRectAndRadius(tabla, const Radius.circular(14)),
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFF0DDB8), Color(0xFFE2C796)],
        ).createShader(tabla),
    );
    final veta = Paint()
      ..color = const Color(0x1F7A4A24)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (final y in [24.0, 46.0, 70.0, 86.0]) {
      canvas.drawPath(
        Path()
          ..moveTo(10, y)
          ..quadraticBezierTo(80, y - 6, 150, y + 2),
        veta,
      );
    }
    void pinta(
      Path p,
      Color c, {
      Color? borde,
      double grosor = 1.3,
      bool redondo = false,
      bool plano = false,
    }) {
      if (plano) {
        canvas.drawPath(p, Paint()..color = c);
        return;
      }
      final caja = p.getBounds();
      canvas.drawPath(
        p,
        Paint()
          ..shader = redondo
              ? RadialGradient(
                  center: const Alignment(-.35, -.45),
                  colors: [_aclarar(c, .3), c, _oscurecer(c, .18)],
                  stops: const [0, .55, 1],
                ).createShader(caja.inflate(1))
              : LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [_aclarar(c, .12), c, _oscurecer(c, .08)],
                ).createShader(caja.inflate(1)),
      );
      canvas.drawPath(
        p,
        Paint()
          ..color = borde ?? _oscurecer(c, .35)
          ..style = PaintingStyle.stroke
          ..strokeWidth = grosor
          ..strokeJoin = StrokeJoin.round,
      );
    }

    void sombra(Rect r) => canvas.drawOval(
      r,
      Paint()
        ..color = const Color(0x2A3B2410)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
    );

    switch (alimento) {
      case 'pimiento':
        // Cortado de través: la pared roja con sus lóbulos, el corazón
        // blanco y las semillas pegadas a él.
        const c = Offset(80, 52);
        sombra(const Rect.fromLTWH(32, 78, 98, 12));
        pinta(
          _radial(c, (a) => 38 * (1 + .09 * math.cos(4 * a + .4)), ancho: 1.22),
          const Color(0xFFDC2626),
        );
        pinta(
          _radial(c, (a) => 31 * (1 + .1 * math.cos(4 * a + .4)), ancho: 1.22),
          const Color(0xFFFDE2DE),
          borde: const Color(0xFFF2A49A),
        );
        for (var i = 0; i < 4; i++) {
          final a = i * math.pi / 2 + .4 / 4 + math.pi / 4;
          pinta(
            _perfil(c, _polar(c, a, 32), (t) => 3.6 - t * 1.5),
            const Color(0xFFFFF1EE),
            borde: const Color(0xFFF2A49A),
            grosor: .8,
          );
        }
        pinta(
          _radial(c, (a) => 13 * (1 + .12 * math.sin(5 * a))),
          const Color(0xFFFFFBEB),
          borde: const Color(0xFFE6D9B5),
        );
        for (var i = 0; i < 14; i++) {
          final p = _polar(c, i * .9, 6 + (i % 3) * 4.5);
          pinta(
            _ovalo(p.dx, p.dy, 4.4, 6.4, i * .9),
            const Color(0xFFF6DE8A),
            borde: const Color(0xFFC9A33E),
            grosor: .7,
          );
        }
      case 'patata':
        // Una patata entera, con un ojo que ya brota, y la otra mitad cortada.
        sombra(const Rect.fromLTWH(10, 74, 72, 12));
        sombra(const Rect.fromLTWH(86, 74, 66, 12));
        pinta(
          _radial(
            const Offset(46, 56),
            (a) => 22 * (1 + .07 * math.sin(3 * a + 1)),
            ancho: 1.45,
            giro: .1,
          ),
          const Color(0xFFD9A35E),
          borde: const Color(0xFF8A5A2B),
          redondo: true,
        );
        for (final (x, y) in [(30.0, 50.0), (52.0, 66.0), (60.0, 44.0)]) {
          pinta(_ovalo(x, y, 6, 3), const Color(0xFF8A5A2B), plano: true);
        }
        pinta(
          _rama(
            const [Offset(60, 44), Offset(64, 30), Offset(70, 20)],
            3.2,
            2.4,
          ),
          const Color(0xFFE5D3EE),
          borde: const Color(0xFF9B6BB0),
        );
        pinta(_hoja(const Offset(70, 21), const Offset(82, 14), 4), _verde);
        pinta(_hoja(const Offset(65, 28), const Offset(54, 20), 3.6), _verde);
        pinta(
          _radial(
            const Offset(118, 58),
            (a) => 22 * (1 + .06 * math.sin(3 * a)),
            ancho: 1.4,
          ),
          const Color(0xFFB98446),
          borde: const Color(0xFF8A5A2B),
        );
        pinta(
          _radial(
            const Offset(118, 58),
            (a) => 19 * (1 + .06 * math.sin(3 * a)),
            ancho: 1.4,
          ),
          const Color(0xFFFBE7B0),
          borde: const Color(0xFFE9CF8A),
        );
        pinta(
          _radial(
            const Offset(118, 58),
            (a) => 14 * (1 + .06 * math.sin(3 * a)),
            ancho: 1.4,
          ),
          const Color(0xFFFFF0C4),
          borde: const Color(0xFFEBD596),
          grosor: .8,
        );
      case 'cebolla':
        // Cortada de arriba abajo: capas que se cierran hacia arriba, sobre
        // el disco del fondo, y siguen como las hojas verdes.
        sombra(const Rect.fromLTWH(38, 84, 84, 10));
        for (final (k, col) in [
          (1.0, const Color(0xFFC07A2C)),
          (.9, const Color(0xFFF7E6C8)),
          (.74, const Color(0xFFFDF2DF)),
          (.58, const Color(0xFFF7E6C8)),
          (.42, const Color(0xFFFDF2DF)),
          (.26, const Color(0xFFF2F5DA)),
        ]) {
          pinta(
            _perfil(
              const Offset(80, 86),
              Offset(80, 86 - 72 * k),
              (t) =>
                  42 *
                  k *
                  math.sin(math.pi * math.pow(t, .65)) *
                  (t > .78 ? 1 - (t - .78) * 2.6 : 1),
            ),
            col,
            borde: const Color(0xFFCFA06A),
            grosor: 1,
          );
        }
        pinta(_ovalo(80, 86, 34, 8), const Color(0xFFDCCDA8));
        for (final dx in [-12.0, -5.0, 3.0, 10.0]) {
          pinta(
            _rama([Offset(80 + dx, 89), Offset(80 + dx * 1.6, 96)], 1.4, .8),
            _raizClara,
          );
        }
        for (final dx in [-6.0, 0.0, 6.0]) {
          pinta(
            _afilado(Offset(80 + dx * .3, 18), Offset(80 + dx * 2.2, 2), 5, 2),
            const Color(0xFF3F8F55),
          );
        }
      case 'alcachofa':
        // Cortada a lo largo: escamas por fuera, el corazón tierno y,
        // encima, los pelillos que acabarían siendo flores moradas.
        sombra(const Rect.fromLTWH(40, 82, 80, 10));
        pinta(
          _tramo(const Offset(80, 80), const Offset(80, 97), 12),
          const Color(0xFF8FB06A),
        );
        // Las escamas de fuera, a los dos lados.
        for (final lado in [-1.0, 1.0]) {
          for (final (y, largo) in [
            (74.0, 26.0),
            (58.0, 28.0),
            (42.0, 24.0),
            (26.0, 18.0),
          ]) {
            final base = Offset(80 + lado * 20, y + 4);
            pinta(
              _perfil(
                base,
                base + Offset(lado * largo * .7, -largo * .8),
                (t) => 8 * math.sin(math.pi * math.pow(t, .55)),
              ),
              const Color(0xFF6E9E48),
              borde: const Color(0xFF3B5E2A),
              grosor: .9,
            );
          }
        }
        pinta(
          _perfil(
            const Offset(80, 88),
            const Offset(80, 8),
            (t) => 36 * math.sin(math.pi * math.pow(t, .62)),
          ),
          const Color(0xFF5E8A3E),
          borde: const Color(0xFF3B5E2A),
        );
        // El corte: escamas tiernas que suben hacia la punta.
        pinta(
          _perfil(
            const Offset(80, 84),
            const Offset(80, 14),
            (t) => 28 * math.sin(math.pi * math.pow(t, .62)),
          ),
          const Color(0xFFE4EDC0),
          borde: const Color(0xFFB7C98A),
        );
        for (final d in [-.7, -.35, 0.0, .35, .7]) {
          pinta(
            _tramo(Offset(80 + d * 30, 50), Offset(80 + d * 8, 18), 1),
            const Color(0xFFC3D493),
            plano: true,
          );
        }
        // Los pelillos morados y, debajo, el corazón.
        for (var i = -8; i <= 8; i++) {
          pinta(
            _tramo(Offset(80 + i * 2.8, 64), Offset(80 + i * 3.3, 48), 2),
            i.isEven ? const Color(0xFFB57CF0) : const Color(0xFF8B3FD6),
            plano: true,
          );
        }
        pinta(
          Path.combine(
            PathOperation.intersect,
            _ovalo(80, 64, 54, 36),
            Path()..addRect(const Rect.fromLTWH(40, 63, 80, 30)),
          ),
          const Color(0xFFF7F3D6),
          borde: const Color(0xFFCAD69A),
        );
      case 'guisante':
        // La vaina abierta: los guisantes, en fila, pegados a ella.
        sombra(const Rect.fromLTWH(14, 70, 134, 12));
        pinta(
          _perfil(
            const Offset(12, 50),
            const Offset(150, 50),
            (t) => 27 * math.sin(math.pi * math.pow(t, .8)),
          ),
          const Color(0xFF65A30D),
        );
        pinta(
          _perfil(
            const Offset(20, 50),
            const Offset(142, 50),
            (t) => 18 * math.sin(math.pi * math.pow(t, .8)),
          ),
          const Color(0xFFE9F7CF),
          borde: const Color(0xFFB8D98A),
        );
        pinta(
          _tramo(const Offset(150, 50), const Offset(158, 44), 2.4),
          _tallo,
        );
        for (var i = 0; i < 6; i++) {
          final x = 38 + i * 17.0;
          pinta(
            _tramo(Offset(x, 41), Offset(x, 36), 1.4),
            const Color(0xFF84CC16),
          );
          pinta(
            _circulo(x, 50, 8),
            const Color(0xFF7CC242),
            borde: const Color(0xFF3F6212),
            redondo: true,
          );
        }
      case 'boniato':
        // Entero, con raicillas en las puntas, y una rodaja: por dentro es
        // naranja y no tiene ojos.
        sombra(const Rect.fromLTWH(10, 74, 100, 12));
        for (final (a, b) in [
          (const Offset(104, 56), const Offset(116, 50)),
          (const Offset(104, 56), const Offset(114, 64)),
          (const Offset(12, 58), const Offset(4, 52)),
        ]) {
          pinta(_rama([a, b], 1.6, .7), _raizClara);
        }
        pinta(
          _cinta(
            _suave(const [Offset(12, 58), Offset(56, 46), Offset(104, 56)]),
            (t) => 3 + 20 * math.sin(math.pi * math.pow(t, .9)),
          ),
          const Color(0xFFB4235A),
          borde: const Color(0xFF6E1239),
          redondo: true,
        );
        pinta(
          _ovalo(134, 60, 40, 34),
          const Color(0xFFB4235A),
          borde: const Color(0xFF6E1239),
        );
        pinta(
          _ovalo(134, 60, 34, 28),
          const Color(0xFFFDAE5F),
          borde: const Color(0xFFE38A3A),
        );
        pinta(_ovalo(134, 60, 22, 18), const Color(0xFFFFC27E), plano: true);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(PintorPorDentroHuerto old) => old.alimento != alimento;
}

// ---------------------------------------------------------------- Alimentos

/// Lo que se lleva a la mesa de cada planta, sobre 100 × 100: el alimento
/// en el Fácil y el Medio, y el producto (pan, aceite, mesa…) en el Difícil.
class DibujoAlimentoHuerto extends StatelessWidget {
  const DibujoAlimentoHuerto(this.planta, {super.key});

  final String planta;

  @override
  Widget build(BuildContext context) {
    final (grupo, id) = switch (planta) {
      'zanahoria' => ('retos', 'zanahoria-raiz'),
      'lechuga' => ('retos', 'lechuga-hoja'),
      'tomatera' => ('retos', 'tomate-fruto'),
      'brocoli' => ('plato', 'plato-brocoli'),
      'esparrago' => ('retos', 'esparrago-tallo'),
      'fresera' => ('retos', 'fresa-fruto'),
      'patata' => ('retos', 'patata-tuberculo'),
      'cebolla' => ('retos', 'cebolla-bulbo'),
      'alcachofa' => ('retos', 'alcachofa-flor'),
      'guisante' => ('retos', 'guisante-vaina'),
      'trigo' => ('plato', 'plato-pan'),
      'olivo' => ('retos', 'aceituna-aceite'),
      _ => ('plantas', 'huerto-$planta-alimento'),
    };
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: IlustracionEstatica(
        grupo: grupo,
        id: id,
        ajuste: BoxFit.contain,
        respaldo: CustomPaint(painter: PintorAlimentoHuerto(planta)),
      ),
    );
  }
}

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
