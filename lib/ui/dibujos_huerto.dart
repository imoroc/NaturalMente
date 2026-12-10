import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/ui/ilustracion_estatica.dart';

part 'dibujos_huerto/pintores.dart';
part 'dibujos_huerto/por_dentro_y_alimentos.dart';
part 'dibujos_huerto/plantas_facil.dart';
part 'dibujos_huerto/plantas_medio.dart';
part 'dibujos_huerto/plantas_dificil.dart';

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

List<_Trazo> _trazosPlanta(String planta) =>
    _trazosPlantaFacil(planta) ??
    _trazosPlantaMedio(planta) ??
    _trazosPlantaDificil(planta) ??
    const [];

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
