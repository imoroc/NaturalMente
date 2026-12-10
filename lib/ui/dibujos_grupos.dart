import 'dart:math' as math;
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

// Los animales de «Grupos de animales» (Fácil y Medio) vistos con las tres
// herramientas del escáner:
//
// - Rayos X: el cuerpo se ve transparente y brillan los huesos (cráneo,
//   columna, costillas y huesos de las patas o las alas). Los invertebrados no
//   tienen huesos dentro: el escarabajo y el cangrejo brillan por fuera (su
//   armadura) y el pulpo no brilla nada.
// - Piel: un trozo de piel muy de cerca (pelo, plumas, escamas, piel húmeda,
//   coraza...).
// - Contar: el animal entero con las patas, alas, aletas, brazos o pinzas
//   resaltadas, para contarlas. No se escriben los números: se cuentan.
//
// Todo se dibuja sobre un cuadrado de 1 × 1 (x a la derecha, y hacia abajo).
// Las listas de coordenadas van en pares (x, y) en una sola línea.
// dart format off

enum _Tipo { cuerpo, pata, ala, aleta, brazo, pinza, otro }

enum _Medio { aire, agua, suelo }

class _Parte {
  const _Parte(this.path, this.tipo, this.color, {this.lejos = false});

  final Path path;
  final _Tipo tipo;
  final Color color;

  /// Está detrás del cuerpo (la pata o el ala del otro lado).
  final bool lejos;
}

class _Animal {
  const _Animal({
    required this.partes,
    required this.medio,
    this.huesos,
    this.exo = false,
    this.ojos = const [],
    this.rOjo = .016,
    this.marcas,
  });

  final List<_Parte> partes;
  final _Medio medio;

  /// Pinta los huesos. Null si no tiene esqueleto dentro.
  final void Function(_Rx rx)? huesos;

  /// Tiene una armadura por fuera que brilla con los rayos X.
  final bool exo;
  final List<Offset> ojos;
  final double rOjo;

  /// Manchas, rayas y detalles que se pintan encima del color.
  final void Function(Canvas c)? marcas;
}

/// Pinta en un cuadrado de [lado] la vista [modo] (0 rayos X, 1 piel,
/// 2 contar) del animal [id].
void pintarLupaGrupos(Canvas c, double lado, String id, int modo) {
  c.save();
  c.scale(lado);
  final a = _animal(id);
  switch (modo) {
    case 0:
      _rayosX(c, a);
    case 1:
      _piel(c, id);
    default:
      _contar(c, a);
  }
  c.restore();
}

// ---------------------------------------------------------------------------
// Utilidades
// ---------------------------------------------------------------------------

Paint _f(Color c) => Paint()..color = c;

Paint _s(Color c, double g) => Paint()
  ..color = c
  ..style = PaintingStyle.stroke
  ..strokeWidth = g
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

List<Offset> _pts(List<double> xy) => [
  for (var i = 0; i + 1 < xy.length; i += 2) Offset(xy[i], xy[i + 1]),
];

Offset _cr(Offset p0, Offset p1, Offset p2, Offset p3, double t) {
  final t2 = t * t;
  final t3 = t2 * t;
  return (p1 * 2 +
          (p2 - p0) * t +
          (p0 * 2 - p1 * 5 + p2 * 4 - p3) * t2 +
          (p1 * 3 - p0 - p2 * 3 + p3) * t3) *
      .5;
}

List<Offset> _curva(List<Offset> p, {int pasos = 8}) {
  if (p.length < 3) return p;
  final out = <Offset>[];
  for (var i = 0; i < p.length - 1; i++) {
    final p0 = i == 0 ? p[0] : p[i - 1];
    final p3 = i + 2 < p.length ? p[i + 2] : p[i + 1];
    for (var s = 0; s < pasos; s++) {
      out.add(_cr(p0, p[i], p[i + 1], p3, s / pasos));
    }
  }
  out.add(p.last);
  return out;
}

/// Contorno suave y cerrado que pasa por los puntos.
Path _cerrada(List<double> xy) {
  final p = _pts(xy);
  final n = p.length;
  final path = Path();
  for (var i = 0; i < n; i++) {
    for (var s = 0; s < 8; s++) {
      final q = _cr(
        p[(i - 1 + n) % n],
        p[i],
        p[(i + 1) % n],
        p[(i + 2) % n],
        s / 8,
      );
      i == 0 && s == 0 ? path.moveTo(q.dx, q.dy) : path.lineTo(q.dx, q.dy);
    }
  }
  return path..close();
}

/// Polígono de lados rectos.
Path _poli(List<double> xy) {
  final p = _pts(xy);
  final path = Path()..moveTo(p.first.dx, p.first.dy);
  for (final q in p.skip(1)) {
    path.lineTo(q.dx, q.dy);
  }
  return path..close();
}

/// Cinta con las puntas redondas que sigue la curva y pasa de [g0] a [g1].
Path _cinta(List<double> xy, double g0, double g1) {
  final s = _curva(_pts(xy));
  final izq = <Offset>[];
  final der = <Offset>[];
  final dirs = <Offset>[];
  for (var i = 0; i < s.length; i++) {
    var d = s[math.min(s.length - 1, i + 1)] - s[math.max(0, i - 1)];
    final l = d.distance;
    d = l == 0 ? const Offset(0, 1) : d / l;
    dirs.add(d);
    final n = Offset(-d.dy, d.dx);
    final g = (g0 + (g1 - g0) * i / (s.length - 1)) / 2;
    izq.add(s[i] + n * g);
    der.add(s[i] - n * g);
  }
  final path = Path()..moveTo(izq.first.dx, izq.first.dy);
  for (final q in izq.skip(1)) {
    path.lineTo(q.dx, q.dy);
  }
  // Punta redonda al final.
  final fin = s.last;
  final rf = g1 / 2;
  final af = math.atan2(dirs.last.dy, dirs.last.dx);
  for (var k = 1; k < 8; k++) {
    final a = af + math.pi / 2 - math.pi * k / 8;
    path.lineTo(fin.dx + math.cos(a) * rf, fin.dy + math.sin(a) * rf);
  }
  for (final q in der.reversed) {
    path.lineTo(q.dx, q.dy);
  }
  final ini = s.first;
  final ri = g0 / 2;
  final ai = math.atan2(dirs.first.dy, dirs.first.dx);
  for (var k = 1; k < 8; k++) {
    final a = ai - math.pi / 2 - math.pi * k / 8;
    path.lineTo(ini.dx + math.cos(a) * ri, ini.dy + math.sin(a) * ri);
  }
  return path..close();
}

Path _ovalo(double x, double y, double w, double h) =>
    Path()..addOval(Rect.fromCenter(center: Offset(x, y), width: w, height: h));

/// El mismo camino visto en un espejo (de izquierda a derecha).
Path _espejo(Path p) => p.transform(
  Float64List.fromList([-1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 1, 0, 0, 1]),
);

List<double> _espejoXY(List<double> xy) => [
  for (var i = 0; i < xy.length; i++) i.isEven ? 1 - xy[i] : xy[i],
];

Color _oscuro(Color c, [double t = .35]) => Color.lerp(c, Colors.black, t)!;

// ---------------------------------------------------------------------------
// Rayos X
// ---------------------------------------------------------------------------

/// Pinta huesos dos veces: primero el resplandor y luego el hueso nítido.
class _Rx {
  _Rx(this.c, this.color, this.ensanche, {this.relleno = false});

  final Canvas c;
  final Color color;
  final double ensanche;
  final bool relleno;

  Paint _trazo(double g) {
    final p = _s(color, g * ensanche);
    if (ensanche > 1) {
      p.maskFilter = const MaskFilter.blur(BlurStyle.normal, .012);
    }
    return p;
  }

  /// Hueso largo con sus dos cabezas.
  void hueso(Offset a, Offset b, double g) {
    c.drawLine(a, b, _trazo(g));
    final d = b - a;
    final l = d.distance;
    if (l == 0) return;
    final n = Offset(-d.dy, d.dx) / l * g * .38;
    final p = _f(color);
    if (ensanche > 1) {
      p.maskFilter = const MaskFilter.blur(BlurStyle.normal, .012);
    }
    for (final e in [a, b]) {
      c.drawCircle(e + n, g * .62 * ensanche, p);
      c.drawCircle(e - n, g * .62 * ensanche, p);
    }
  }

  /// Hueso de una pata o un ala: una cadena de huesos por los puntos.
  void cadena(List<double> xy, double g) {
    final p = _pts(xy);
    for (var i = 0; i < p.length - 1; i++) {
      hueso(p[i], p[i + 1], g * (1 - i * .15));
    }
  }

  /// Columna: vértebras una detrás de otra a lo largo de la curva.
  void columna(List<double> xy, int n, double g, {double fin = 1}) {
    final s = _curva(_pts(xy), pasos: 12);
    final largos = <double>[0];
    for (var i = 1; i < s.length; i++) {
      largos.add(largos.last + (s[i] - s[i - 1]).distance);
    }
    final total = largos.last;
    final paso = total / n;
    var j = 0;
    for (var k = 0; k < n; k++) {
      final objetivo = paso * (k + .5);
      while (j < largos.length - 2 && largos[j + 1] < objetivo) {
        j++;
      }
      final t =
          (objetivo - largos[j]) / math.max(1e-6, largos[j + 1] - largos[j]);
      final o = Offset.lerp(s[j], s[j + 1], t)!;
      final d = s[j + 1] - s[j];
      final grueso = g * (1 - (1 - fin) * k / n);
      c.save();
      c.translate(o.dx, o.dy);
      c.rotate(math.atan2(d.dy, d.dx));
      final r = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset.zero,
          width: paso * .74 * (ensanche > 1 ? 1.4 : 1),
          height: grueso * (ensanche > 1 ? 1.8 : 1),
        ),
        Radius.circular(grueso * .3),
      );
      final p = _f(color);
      if (ensanche > 1) {
        p.maskFilter = const MaskFilter.blur(BlurStyle.normal, .012);
      }
      c.drawRRect(r, p);
      c.restore();
    }
  }

  /// Costilla curva.
  void costilla(Offset a, Offset ctrl, Offset b, double g) {
    c.drawPath(
      Path()
        ..moveTo(a.dx, a.dy)
        ..quadraticBezierTo(ctrl.dx, ctrl.dy, b.dx, b.dy),
      _trazo(g),
    );
  }

  /// Una fila de costillas que salen de la columna.
  void costillas(
    List<Offset> raices,
    Offset caida, {
    double g = .009,
    double curva = .35,
  }) {
    for (final r in raices) {
      final b = r + caida;
      final ctrl = Offset.lerp(r, b, .5)! + Offset(-caida.dy, caida.dx) * curva;
      costilla(r, ctrl, b, g);
    }
  }

  /// Cráneo: el contorno del hueso y el hueco del ojo.
  void craneo(Path forma, Offset ojo, double rOjo) {
    if (relleno) {
      c.drawPath(forma, _f(color.withValues(alpha: .3)));
    }
    c.drawPath(forma, _trazo(.012));
    c.drawCircle(ojo, rOjo, _trazo(.008));
  }
}

void _fondoRayos(Canvas c) {
  c.drawRect(
    const Rect.fromLTWH(0, 0, 1, 1),
    Paint()
      ..shader = const RadialGradient(
        colors: [Color(0xFF12355B), Color(0xFF061427)],
      ).createShader(const Rect.fromLTWH(0, 0, 1, 1)),
  );
  final rejilla = _s(const Color(0x1A81D4FA), .002);
  for (var i = 1; i < 10; i++) {
    c.drawLine(Offset(i / 10, 0), Offset(i / 10, 1), rejilla);
    c.drawLine(Offset(0, i / 10), Offset(1, i / 10), rejilla);
  }
}

void _rayosX(Canvas c, _Animal a) {
  _fondoRayos(c);
  // El cuerpo, transparente.
  var silueta = Path();
  for (final p in a.partes) {
    silueta = Path.combine(PathOperation.union, silueta, p.path);
  }
  c.save();
  _margen(c);
  c.drawPath(silueta, _f(const Color(0x2E4FC3F7)));
  final huesos = a.huesos;
  if (a.exo) {
    // Sin huesos dentro: brilla la armadura de fuera, pieza a pieza.
    for (final p in a.partes) {
      c.drawPath(
        p.path,
        _s(const Color(0xAA4DD0E1), .02)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, .012),
      );
    }
    for (final p in a.partes) {
      c.drawPath(p.path, _s(const Color(0xFFB2EBF2), .007));
    }
  } else {
    c.drawPath(silueta, _s(const Color(0x664FC3F7), .006));
    if (huesos != null) {
      huesos(_Rx(c, const Color(0x8890CAF9), 2.2));
      huesos(_Rx(c, const Color(0xFFE3F2FD), 1, relleno: true));
    }
  }
  c.restore();
}

/// Deja un poco de margen para que el animal quepa entero en el círculo.
void _margen(Canvas c) {
  c.translate(.08, .08);
  c.scale(.84);
}

// ---------------------------------------------------------------------------
// Contar patas, alas y aletas
// ---------------------------------------------------------------------------

Color? _resalte(_Tipo t) => switch (t) {
  _Tipo.pata => const Color(0xFFF97316),
  _Tipo.ala => const Color(0xFF8B5CF6),
  _Tipo.aleta => const Color(0xFF0D9488),
  _Tipo.brazo => const Color(0xFFDB2777),
  _Tipo.pinza => const Color(0xFFDC2626),
  _ => null,
};

void _fondoMedio(Canvas c, _Medio m) {
  final colores = switch (m) {
    _Medio.agua => const [Color(0xFFB3E5FC), Color(0xFF4FC3F7)],
    _Medio.aire => const [Color(0xFFE0F2FE), Color(0xFFBAE6FD)],
    _Medio.suelo => const [Color(0xFFF1F8E9), Color(0xFFDCEDC8)],
  };
  c.drawRect(
    const Rect.fromLTWH(0, 0, 1, 1),
    Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: colores,
      ).createShader(const Rect.fromLTWH(0, 0, 1, 1)),
  );
  if (m == _Medio.agua) {
    final burbuja = _s(const Color(0x99FFFFFF), .004);
    for (final (x, y, r) in const [
      (.12, .2, .02),
      (.16, .12, .012),
      (.88, .7, .018),
      (.84, .62, .01),
    ]) {
      c.drawCircle(Offset(x, y), r, burbuja);
    }
  }
}

void _pintarAnimal(Canvas c, _Animal a) {
  for (final p in a.partes) {
    final color = p.lejos ? _oscuro(p.color, .25) : p.color;
    c.drawPath(p.path, _f(color));
    c.drawPath(p.path, _s(_oscuro(p.color, .55), .006));
  }
  a.marcas?.call(c);
  for (final o in a.ojos) {
    c.drawCircle(o, a.rOjo, _f(Colors.white));
    c.drawCircle(o, a.rOjo * .7, _f(const Color(0xFF111827)));
    c.drawCircle(
      o - Offset(a.rOjo * .3, a.rOjo * .3),
      a.rOjo * .25,
      _f(Colors.white),
    );
  }
}

void _contar(Canvas c, _Animal a) {
  _fondoMedio(c, a.medio);
  c.save();
  _margen(c);
  _pintarAnimal(c, a);
  // Lo demás se apaga un poco y lo que se cuenta se enciende.
  c.drawRect(
    const Rect.fromLTWH(-.1, -.1, 1.2, 1.2),
    _f(Colors.white.withValues(alpha: .4)),
  );
  for (final p in a.partes) {
    final r = _resalte(p.tipo);
    if (r == null) continue;
    c.drawPath(
      p.path,
      _s(r.withValues(alpha: .7), .03)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, .01),
    );
  }
  for (final p in a.partes) {
    final r = _resalte(p.tipo);
    if (r == null) continue;
    c.drawPath(p.path, _f(Color.lerp(p.color, r, .55)!));
    c.drawPath(p.path, _s(_oscuro(r, .3), .008));
  }
  c.restore();
}

// ---------------------------------------------------------------------------
// Los animales
// ---------------------------------------------------------------------------

final _cache = <String, _Animal>{};

_Animal _animal(String id) => _cache.putIfAbsent(
  id,
  () => switch (id) {
    'caballo-prado' => _caballo(),
    'gorrion-rama' => _gorrion(),
    'ciguena-nido' => _ciguena(),
    'murcielago-cueva' => _murcielago(),
    'escarabajo-corteza' => _escarabajo(),
    'pulpo-roca' => _pulpo(),
    'triton-charca' => _triton(),
    'cangrejo-rio' => _cangrejo(),
    'lagartija-sol' => _lagartija(),
    'salamandra-musgo' => _salamandra(),
    'caballito-mar' => _caballito(),
    'atun-oceano' => _atun(),
    _ => _caballo(),
  },
);

_Animal _caballo() {
  const piel = Color(0xFFA0522D);
  const crin = Color(0xFF3E2723);
  final pataLejosT = [.4, .55, .4, .66, .42, .76, .41, .86];
  final pataLejosD = [.6, .56, .59, .67, .57, .77, .58, .86];
  final pataCercaT = [.31, .52, .29, .64, .32, .75, .3, .86];
  final pataCercaD = [.68, .54, .68, .66, .67, .76, .68, .86];
  return _Animal(
    medio: _Medio.suelo,
    partes: [
      _Parte(
        _cinta([.27, .42, .21, .48, .17, .58, .18, .7], .06, .03),
        _Tipo.otro,
        crin,
      ),
      _Parte(_cinta(pataLejosT, .06, .036), _Tipo.pata, piel, lejos: true),
      _Parte(_cinta(pataLejosD, .055, .036), _Tipo.pata, piel, lejos: true),
      _Parte(
        _cerrada([.26, .45, .3, .37, .42, .35, .56, .36, .66, .35, .73, .4, .74, .5, .69, .58, .56, .6, .42, .6, .31, .58, .26, .52]),
        _Tipo.cuerpo,
        piel,
      ),
      _Parte(
        _cerrada([.66, .38, .7, .29, .75, .2, .8, .15, .85, .15, .88, .19, .94, .29, .94, .34, .9, .35, .84, .3, .79, .27, .76, .36, .73, .45]),
        _Tipo.cuerpo,
        piel,
      ),
      _Parte(_poli([.8, .17, .815, .085, .845, .155]), _Tipo.otro, piel),
      _Parte(
        _cinta([.67, .36, .71, .27, .76, .19, .8, .14], .045, .03),
        _Tipo.otro,
        crin,
      ),
      _Parte(_cinta(pataCercaT, .065, .038), _Tipo.pata, piel),
      _Parte(_cinta(pataCercaD, .058, .038), _Tipo.pata, piel),
    ],
    ojos: const [Offset(.865, .215)],
    rOjo: .014,
    marcas: (c) {
      final casco = _f(const Color(0xFF263238));
      for (final x in [.41, .58, .3, .68]) {
        c.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset(x, .865), width: .05, height: .03),
            const Radius.circular(.008),
          ),
          casco,
        );
      }
      c.drawCircle(const Offset(.925, .315), .006, _f(const Color(0xFF3E2723)));
      c.drawPath(
        _cerrada([.4, .56, .55, .57, .66, .54, .6, .59, .45, .6]),
        _f(Colors.black.withValues(alpha: .08)),
      );
    },
    huesos: (rx) {
      rx.craneo(
        _cerrada([.79, .16, .85, .15, .89, .2, .94, .3, .93, .33, .88, .32, .83, .26, .79, .22]),
        const Offset(.85, .205),
        .018,
      );
      rx.hueso(const Offset(.84, .28), const Offset(.92, .33), .008);
      rx.columna([.8, .2, .76, .26, .72, .33, .69, .39], 7, .022);
      rx.columna([.69, .39, .58, .385, .46, .39, .36, .41, .3, .43], 14, .02);
      rx.columna([.3, .43, .24, .48, .2, .56, .19, .65], 9, .013, fin: .5);
      rx.costillas(
        [for (var x = .45; x < .66; x += .03) Offset(x, .395)],
        const Offset(-.03, .16),
        curva: .25,
      );
      rx.hueso(const Offset(.67, .4), const Offset(.64, .5), .022);
      rx.hueso(const Offset(.37, .42), const Offset(.3, .5), .024);
      for (final p in [pataLejosT, pataLejosD, pataCercaT, pataCercaD]) {
        rx.cadena(p, .018);
      }
    },
  );
}

/// Ala de ave: un borde de ataque curvo y las plumas largas al final.
Path _alaAve(List<double> borde, List<double> plumas) {
  final b = _curva(_pts(borde));
  final todos = [...b, ..._pts(plumas)];
  var centro = Offset.zero;
  for (final q in todos) {
    centro += q;
  }
  centro /= todos.length.toDouble();
  final path = Path()..moveTo(b.first.dx, b.first.dy);
  for (final q in b.skip(1)) {
    path.lineTo(q.dx, q.dy);
  }
  // Cada pluma larga acaba en una punta redondeada hacia fuera.
  var antes = b.last;
  for (final q in _pts(plumas)) {
    final medio = Offset.lerp(antes, q, .5)!;
    final fuera = medio + (medio - centro) * .22;
    path.quadraticBezierTo(fuera.dx, fuera.dy, q.dx, q.dy);
    antes = q;
  }
  return path..close();
}

_Animal _gorrion() {
  const marron = Color(0xFF8D6E63);
  const oscuro = Color(0xFF5D4037);
  const tripa = Color(0xFFD7CCC8);
  return _Animal(
    medio: _Medio.aire,
    partes: [
      _Parte(
        _alaAve(
          [.57, .45, .61, .32, .6, .18, .56, .05],
          [.5, .06, .48, .14, .47, .23, .47, .32, .49, .42],
        ),
        _Tipo.ala,
        oscuro,
        lejos: true,
      ),
      _Parte(
        _poli([.33, .5, .13, .45, .12, .52, .14, .6, .33, .57]),
        _Tipo.otro,
        oscuro,
      ),
      _Parte(
        _cerrada([.3, .52, .38, .44, .52, .42, .64, .44, .7, .5, .64, .57, .5, .6, .38, .58]),
        _Tipo.cuerpo,
        marron,
      ),
      _Parte(_ovalo(.72, .43, .16, .15), _Tipo.cuerpo, marron),
      _Parte(
        _poli([.785, .41, .87, .44, .785, .465]),
        _Tipo.otro,
        const Color(0xFF4E342E),
      ),
      _Parte(
        _cinta([.48, .58, .47, .66, .51, .7], .016, .012),
        _Tipo.pata,
        const Color(0xFFBCAAA4),
      ),
      _Parte(
        _cinta([.53, .58, .53, .66, .57, .7], .016, .012),
        _Tipo.pata,
        const Color(0xFFBCAAA4),
      ),
      _Parte(
        _alaAve(
          [.52, .47, .46, .33, .37, .2, .24, .08],
          [.17, .12, .18, .2, .22, .27, .27, .33, .32, .39, .38, .45, .44, .5],
        ),
        _Tipo.ala,
        marron,
      ),
    ],
    ojos: const [Offset(.745, .41)],
    rOjo: .014,
    marcas: (c) {
      c.drawPath(
        _cerrada([.4, .56, .52, .58, .63, .55, .6, .5, .48, .52]),
        _f(tripa),
      );
      c.drawPath(
        _cerrada([.68, .36, .74, .355, .78, .39, .72, .4]),
        _f(const Color(0xFF6D4C41)),
      );
      c.drawPath(
        _cerrada([.7, .44, .76, .45, .74, .48, .69, .47]),
        _f(const Color(0xFF212121)),
      );
      final raya = _s(const Color(0xFF3E2723), .006);
      for (var i = 0; i < 5; i++) {
        final t = i / 4;
        c.drawLine(
          Offset(.42 - t * .17, .42 - t * .26),
          Offset(.36 - t * .14, .45 - t * .27),
          raya,
        );
      }
      c.drawLine(
        const Offset(.44, .38),
        const Offset(.34, .3),
        _s(Colors.white70, .008),
      );
    },
    huesos: (rx) {
      rx.craneo(_ovalo(.725, .425, .11, .1), const Offset(.745, .41), .016);
      rx.craneo(
        _poli([.78, .415, .86, .44, .78, .46]),
        const Offset(.8, .44),
        0,
      );
      rx.columna([.7, .44, .66, .47], 3, .014);
      rx.columna([.66, .47, .56, .48, .44, .5, .35, .53], 9, .015, fin: .6);
      rx.costilla(
        const Offset(.46, .56),
        const Offset(.54, .62),
        const Offset(.63, .53),
        .012,
      );
      rx.costillas([
        for (var x = .5; x < .62; x += .03) Offset(x, .48),
      ], const Offset(-.02, .09));
      rx.cadena([.52, .47, .43, .34, .32, .2, .22, .11], .014);
      rx.cadena([.56, .46, .57, .33, .54, .19, .5, .08], .012);
      rx.cadena([.48, .58, .47, .66, .51, .7], .01);
      rx.cadena([.53, .58, .53, .66, .57, .7], .01);
    },
  );
}

_Animal _ciguena() {
  const blanco = Color(0xFFF5F5F5);
  const negro = Color(0xFF263238);
  const rojo = Color(0xFFE53935);
  return _Animal(
    medio: _Medio.aire,
    partes: [
      _Parte(
        _alaAve(
          [.55, .45, .58, .3, .55, .15, .48, .03],
          [.41, .04, .4, .12, .41, .21, .43, .31, .47, .43],
        ),
        _Tipo.ala,
        negro,
        lejos: true,
      ),
      _Parte(
        _cinta([.38, .54, .26, .56, .11, .58], .016, .013),
        _Tipo.pata,
        rojo,
        lejos: true,
      ),
      _Parte(
        _cinta([.4, .55, .28, .585, .13, .615], .016, .013),
        _Tipo.pata,
        rojo,
      ),
      _Parte(
        _poli([.34, .49, .25, .48, .25, .54, .35, .55]),
        _Tipo.otro,
        blanco,
      ),
      _Parte(
        _cerrada([.32, .5, .42, .44, .56, .43, .64, .46, .62, .52, .5, .56, .38, .55]),
        _Tipo.cuerpo,
        blanco,
      ),
      _Parte(
        _cinta([.61, .47, .7, .46, .77, .445], .055, .04),
        _Tipo.cuerpo,
        blanco,
      ),
      _Parte(_ovalo(.79, .445, .075, .055), _Tipo.cuerpo, blanco),
      _Parte(_poli([.815, .43, .97, .47, .815, .462]), _Tipo.otro, rojo),
      _Parte(
        _alaAve(
          [.5, .47, .41, .33, .28, .19, .12, .08],
          [.07, .12, .1, .2, .15, .27, .21, .33, .28, .39, .35, .45, .42, .5],
        ),
        _Tipo.ala,
        blanco,
      ),
    ],
    ojos: const [Offset(.795, .44)],
    rOjo: .011,
    marcas: (c) {
      // Las plumas largas de las alas son negras.
      final ala = _alaAve(
        [.5, .47, .41, .33, .28, .19, .12, .08],
        [.07, .12, .1, .2, .15, .27, .21, .33, .28, .39, .35, .45, .42, .5],
      );
      c.save();
      c.clipPath(ala);
      c.drawPath(
        _cerrada([.06, .05, .3, .14, .4, .32, .44, .52, .2, .4]),
        _f(negro),
      );
      c.restore();
      final pluma = _s(const Color(0xFF90A4AE), .004);
      for (var i = 0; i < 6; i++) {
        final t = i / 5;
        c.drawLine(
          Offset(.38 - t * .2, .46 - t * .3),
          Offset(.3 - t * .17, .48 - t * .32),
          pluma,
        );
      }
    },
    huesos: (rx) {
      rx.craneo(_ovalo(.79, .445, .06, .045), const Offset(.795, .44), .012);
      rx.craneo(
        _poli([.815, .432, .97, .47, .815, .46]),
        const Offset(.83, .45),
        0,
      );
      rx.columna([.62, .47, .7, .46, .77, .445], 8, .013);
      rx.columna([.62, .47, .52, .47, .4, .49, .33, .51], 9, .015, fin: .6);
      rx.costilla(
        const Offset(.44, .54),
        const Offset(.52, .6),
        const Offset(.6, .5),
        .012,
      );
      rx.costillas([
        for (var x = .46; x < .6; x += .03) Offset(x, .475),
      ], const Offset(-.02, .08));
      rx.cadena([.5, .47, .41, .33, .29, .2, .15, .1], .014);
      rx.cadena([.54, .45, .56, .31, .52, .15, .45, .05], .012);
      rx.cadena([.38, .54, .26, .56, .11, .58], .009);
      rx.cadena([.4, .55, .28, .585, .13, .615], .009);
    },
  );
}

_Animal _murcielago() {
  const pelo = Color(0xFF6D4C41);
  const membrana = Color(0xFF8D6E63);
  Path ala(bool derecha) {
    final p = Path()
      ..moveTo(.46, .42)
      ..lineTo(.3, .33)
      ..lineTo(.08, .28)
      ..quadraticBezierTo(.15, .36, .1, .46)
      ..quadraticBezierTo(.18, .5, .18, .6)
      ..quadraticBezierTo(.24, .6, .28, .67)
      ..quadraticBezierTo(.38, .64, .46, .66)
      ..close();
    return derecha ? _espejo(p) : p;
  }

  return _Animal(
    medio: _Medio.aire,
    partes: [
      _Parte(ala(false), _Tipo.ala, membrana),
      _Parte(ala(true), _Tipo.ala, membrana),
      _Parte(_cinta([.47, .62, .44, .71], .025, .018), _Tipo.pata, pelo),
      _Parte(_cinta([.53, .62, .56, .71], .025, .018), _Tipo.pata, pelo),
      _Parte(_ovalo(.5, .52, .15, .25), _Tipo.cuerpo, pelo),
      _Parte(_poli([.45, .31, .42, .2, .49, .29]), _Tipo.otro, pelo),
      _Parte(_poli([.55, .31, .58, .2, .51, .29]), _Tipo.otro, pelo),
      _Parte(_ovalo(.5, .34, .13, .12), _Tipo.cuerpo, pelo),
    ],
    ojos: const [Offset(.475, .33), Offset(.525, .33)],
    rOjo: .011,
    marcas: (c) {
      final dedo = _s(const Color(0xFF4E342E), .007);
      for (final lado in [false, true]) {
        List<Offset> q(List<double> xy) => _pts(lado ? _espejoXY(xy) : xy);
        final m = q([.3, .33, .08, .28, .3, .33, .1, .46, .3, .33, .18, .6, .3, .33, .28, .67, .46, .42, .3, .33]);
        for (var i = 0; i < m.length; i += 2) {
          c.drawLine(m[i], m[i + 1], dedo);
        }
        final una = q([.3, .33, .29, .29]);
        c.drawLine(una[0], una[1], _s(const Color(0xFF3E2723), .01));
      }
      c.drawPath(_ovalo(.5, .37, .04, .025), _f(const Color(0xFF4E342E)));
    },
    huesos: (rx) {
      rx.craneo(_ovalo(.5, .345, .1, .1), const Offset(.475, .33), .013);
      rx.columna([.5, .4, .5, .52, .5, .64], 9, .016, fin: .6);
      rx.costillas(
        [for (var y = .43; y < .52; y += .03) Offset(.5, y)],
        const Offset(-.05, .03),
        g: .007,
      );
      rx.costillas(
        [for (var y = .43; y < .52; y += .03) Offset(.5, y)],
        const Offset(.05, .03),
        g: .007,
      );
      for (final lado in [false, true]) {
        List<double> q(List<double> xy) => lado ? _espejoXY(xy) : xy;
        rx.cadena(q([.47, .43, .38, .38, .3, .33]), .014);
        for (final punta in [
          [.3, .33, .19, .3, .08, .28],
          [.3, .33, .2, .4, .1, .46],
          [.3, .33, .24, .47, .18, .6],
          [.3, .33, .29, .5, .28, .67],
        ]) {
          rx.cadena(q(punta), .008);
        }
        rx.cadena(q([.47, .62, .44, .71]), .01);
      }
    },
  );
}

_Animal _escarabajo() {
  const caparazon = Color(0xFF2E5E2B);
  const patas = Color(0xFF3E2723);
  final partes = <_Parte>[];
  for (final lado in [false, true]) {
    List<double> q(List<double> xy) => lado ? _espejoXY(xy) : xy;
    for (final p in [
      [.41, .32, .32, .27, .27, .18, .23, .14],
      [.4, .44, .29, .44, .21, .5, .18, .55],
      [.41, .56, .31, .62, .27, .73, .23, .8],
    ]) {
      partes.add(_Parte(_cinta(q(p), .026, .014), _Tipo.pata, patas));
    }
    partes.add(
      _Parte(
        _cinta(q([.47, .19, .42, .11, .37, .05]), .012, .01),
        _Tipo.otro,
        patas,
      ),
    );
  }
  partes.addAll([
    _Parte(_ovalo(.5, .22, .14, .1), _Tipo.cuerpo, const Color(0xFF1B3A1A)),
    _Parte(
      _cerrada([.38, .27, .5, .25, .62, .27, .64, .34, .6, .4, .4, .4, .36, .34]),
      _Tipo.cuerpo,
      caparazon,
    ),
    _Parte(
      _cerrada([.497, .41, .39, .42, .35, .54, .37, .7, .43, .8, .497, .83]),
      _Tipo.ala,
      caparazon,
    ),
    _Parte(
      _espejo(
        _cerrada([.497, .41, .39, .42, .35, .54, .37, .7, .43, .8, .497, .83]),
      ),
      _Tipo.ala,
      caparazon,
    ),
  ]);
  return _Animal(
    medio: _Medio.suelo,
    exo: true,
    partes: partes,
    ojos: const [Offset(.455, .2), Offset(.545, .2)],
    rOjo: .012,
    marcas: (c) {
      final brillo = _f(Colors.white.withValues(alpha: .28));
      c.drawPath(_cerrada([.42, .46, .45, .45, .44, .62, .41, .62]), brillo);
      c.drawPath(_cerrada([.55, .46, .58, .45, .59, .62, .56, .62]), brillo);
      final punto = _f(const Color(0xFF173016));
      for (var f = 0; f < 6; f++) {
        for (final x in [.41, .45, .55, .59]) {
          c.drawCircle(Offset(x, .5 + f * .05), .005, punto);
        }
      }
      c.drawPath(_poli([.46, .17, .43, .12, .48, .16]), _f(patas));
      c.drawPath(_poli([.54, .17, .57, .12, .52, .16]), _f(patas));
    },
  );
}

_Animal _pulpo() {
  const rojo = Color(0xFFE57373);
  final brazos = <_Parte>[];
  for (var i = 0; i < 8; i++) {
    final d = (i - 3.5) / 3.5;
    final sube = d.abs() > .6 ? -.08 : 0.0;
    brazos.add(
      _Parte(
        _cinta(
          [
            .5 + d * .07, .43,
            .5 + d * .24, .53 + sube,
            .5 + d * .4, .64 + sube,
            .5 + d * .46, .78 + sube * .5,
            .5 + d * .4 + (d > 0 ? -.02 : .02), .86 + sube * .4,
            .5 + d * .36, .82 + sube * .4,
          ],
          .06,
          .012,
        ),
        _Tipo.brazo,
        i.isEven ? rojo : _oscuro(rojo, .1),
        lejos: i == 1 || i == 6,
      ),
    );
  }
  return _Animal(
    medio: _Medio.agua,
    partes: [
      ...brazos,
      _Parte(
        _cerrada([.5, .08, .62, .12, .67, .24, .64, .36, .57, .44, .43, .44, .36, .36, .33, .24, .38, .12]),
        _Tipo.cuerpo,
        rojo,
      ),
    ],
    ojos: const [Offset(.44, .39), Offset(.56, .39)],
    rOjo: .022,
    marcas: (c) {
      final ventosa = _f(const Color(0xFFFFCDD2));
      final borde = _s(const Color(0xFFC62828), .003);
      for (var i = 0; i < 8; i++) {
        final d = (i - 3.5) / 3.5;
        final sube = d.abs() > .6 ? -.08 : 0.0;
        for (var k = 1; k < 5; k++) {
          final t = k / 5;
          final o = Offset(
            .5 + d * (.07 + .33 * t),
            .43 + (.21 + sube) * t + .02,
          );
          c.drawCircle(o, .012 * (1 - t * .5), ventosa);
          c.drawCircle(o, .012 * (1 - t * .5), borde);
        }
      }
      final manchita = _f(const Color(0x33B71C1C));
      for (final (x, y) in const [
        (.44, .18),
        (.55, .22),
        (.5, .3),
        (.6, .3),
        (.41, .28),
      ]) {
        c.drawCircle(Offset(x, y), .018, manchita);
      }
    },
  );
}

_Animal _triton() {
  const verde = Color(0xFF7CB342);
  const tripa = Color(0xFFFF8F00);
  final dD = [.64, .54, .62, .61, .6, .66];
  final dC = [.68, .55, .7, .62, .74, .66];
  final tD = [.31, .55, .28, .61, .26, .66];
  final tC = [.35, .56, .33, .63, .37, .67];
  return _Animal(
    medio: _Medio.suelo,
    partes: [
      _Parte(_cinta(dD, .03, .02), _Tipo.pata, verde, lejos: true),
      _Parte(_cinta(tD, .032, .02), _Tipo.pata, verde, lejos: true),
      _Parte(
        _cerrada([.24, .5, .14, .45, .05, .44, .02, .48, .08, .53, .2, .56, .27, .55]),
        _Tipo.otro,
        verde,
      ),
      _Parte(
        _cerrada([.2, .52, .3, .47, .45, .45, .6, .46, .7, .45, .79, .47, .84, .5, .79, .54, .68, .56, .55, .57, .4, .57, .28, .56]),
        _Tipo.cuerpo,
        verde,
      ),
      _Parte(_cinta(dC, .032, .02), _Tipo.pata, verde),
      _Parte(_cinta(tC, .034, .02), _Tipo.pata, verde),
    ],
    ojos: const [Offset(.775, .48)],
    rOjo: .012,
    marcas: (c) {
      c.drawPath(
        _cerrada([.3, .55, .5, .56, .7, .55, .6, .57, .4, .575]),
        _f(tripa),
      );
      final mancha = _f(const Color(0xFF1B2E10));
      for (final (x, y, w) in const [
        (.35, .49, .05),
        (.46, .5, .06),
        (.57, .49, .05),
        (.67, .5, .04),
        (.2, .5, .04),
        (.11, .48, .03),
      ]) {
        c.drawOval(
          Rect.fromCenter(center: Offset(x, y), width: w, height: .025),
          mancha,
        );
      }
      c.drawLine(
        const Offset(.06, .46),
        const Offset(.3, .465),
        _s(const Color(0xFFF57F17), .006),
      );
      final dedo = _s(verde, .007);
      for (final p in [dD, dC, tD, tC]) {
        final f = Offset(p[4], p[5]);
        for (final a in [-.5, 0.0, .5]) {
          c.drawLine(f, f + Offset(math.sin(a) * .02, .015), dedo);
        }
      }
    },
    huesos: (rx) {
      rx.craneo(
        _cerrada([.72, .46, .8, .465, .84, .5, .8, .53, .72, .53]),
        const Offset(.775, .48),
        .012,
      );
      rx.columna([.72, .49, .55, .495, .4, .5, .28, .51], 14, .014);
      rx.columna([.28, .51, .16, .5, .05, .48], 12, .009, fin: .4);
      rx.costillas(
        [for (var x = .42; x < .68; x += .035) Offset(x, .495)],
        const Offset(-.01, .04),
        g: .006,
      );
      for (final p in [dD, dC, tD, tC]) {
        rx.cadena(p, .011);
      }
    },
  );
}

_Animal _cangrejo() {
  const color = Color(0xFF7A4A33);
  final partes = <_Parte>[];
  for (final lado in [false, true]) {
    List<double> q(List<double> xy) => lado ? _espejoXY(xy) : xy;
    for (var i = 0; i < 4; i++) {
      final y = .3 + i * .045;
      partes.add(
        _Parte(
          _cinta(
            q([.42, y, .32, y - .02 + i * .01, .25, y + .05 + i * .03]),
            .018,
            .01,
          ),
          _Tipo.pata,
          color,
        ),
      );
    }
    partes.add(
      _Parte(
        _cinta(q([.47, .19, .38, .1, .22, .04, .1, .06]), .008, .006),
        _Tipo.otro,
        color,
      ),
    );
    partes.add(
      _Parte(
        _cinta(q([.43, .27, .36, .22, .32, .15]), .045, .035),
        _Tipo.pinza,
        color,
      ),
    );
    partes.add(
      _Parte(
        _cerrada(
          q([.29, .17, .25, .1, .26, .03, .29, .01, .31, .07, .33, .03, .36, .06, .35, .15]),
        ),
        _Tipo.pinza,
        color,
      ),
    );
  }
  partes.addAll([
    for (var i = 0; i < 5; i++)
      _Parte(
        Path()..addRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset(.5, .51 + i * .055),
              width: .15 - i * .012,
              height: .055,
            ),
            const Radius.circular(.02),
          ),
        ),
        _Tipo.cuerpo,
        color,
      ),
    _Parte(
      _cerrada([.5, .78, .42, .86, .45, .9, .5, .87, .55, .9, .58, .86]),
      _Tipo.cuerpo,
      color,
    ),
    _Parte(
      _cerrada([.5, .14, .56, .21, .6, .32, .58, .44, .5, .48, .42, .44, .4, .32, .44, .21]),
      _Tipo.cuerpo,
      color,
    ),
  ]);
  return _Animal(
    medio: _Medio.agua,
    exo: true,
    partes: partes,
    ojos: const [Offset(.47, .2), Offset(.53, .2)],
    rOjo: .01,
    marcas: (c) {
      final grano = _f(const Color(0xFF5D3424));
      final rnd = math.Random(3);
      for (var i = 0; i < 30; i++) {
        c.drawCircle(
          Offset(.44 + rnd.nextDouble() * .12, .24 + rnd.nextDouble() * .2),
          .004,
          grano,
        );
      }
      c.drawPath(
        Path()
          ..moveTo(.43, .33)
          ..quadraticBezierTo(.5, .37, .57, .33),
        _s(const Color(0xFF4E2A1C), .005),
      );
    },
  );
}

_Animal _lagartoArriba({
  required Color color,
  required List<double> cuerpo,
  required List<double> cabeza,
  required List<double> cola,
  required double gCola,
  required List<List<double>> patas,
  required double gPata,
  required _Medio medio,
  void Function(Canvas c)? marcas,
}) {
  return _Animal(
    medio: medio,
    partes: [
      _Parte(_cinta(cola, gCola, .008), _Tipo.otro, color),
      for (final p in patas)
        _Parte(_cinta(p, gPata, gPata * .6), _Tipo.pata, color),
      _Parte(_cerrada(cuerpo), _Tipo.cuerpo, color),
      _Parte(_cerrada(cabeza), _Tipo.cuerpo, color),
    ],
    ojos: [Offset(.47, cabeza[1] + .06), Offset(.53, cabeza[1] + .06)],
    rOjo: .012,
    marcas: (c) {
      marcas?.call(c);
      final dedo = _s(_oscuro(color, .15), .007);
      for (final p in patas) {
        final f = Offset(p[p.length - 2], p[p.length - 1]);
        final antes = Offset(p[p.length - 4], p[p.length - 3]);
        final d = f - antes;
        final a0 = math.atan2(d.dy, d.dx);
        for (var k = -2; k <= 2; k++) {
          final a = a0 + k * .45;
          c.drawLine(f, f + Offset(math.cos(a), math.sin(a)) * .035, dedo);
        }
      }
    },
    huesos: (rx) {
      rx.craneo(_cerrada(cabeza), Offset(.47, cabeza[1] + .06), .014);
      final colaPts = _pts(cola);
      final inicio = colaPts.first;
      rx.columna(
        [
          .5,
          cabeza[1] + .14,
          .5,
          (cabeza[1] + .14 + inicio.dy) / 2,
          inicio.dx,
          inicio.dy,
        ],
        14,
        .016,
      );
      rx.columna(cola, 18, .012, fin: .3);
      final y0 = cabeza[1] + .2;
      for (var y = y0; y < inicio.dy - .08; y += .035) {
        rx.costilla(
          Offset(.5, y),
          Offset(.44, y + .01),
          Offset(.45, y + .04),
          .006,
        );
        rx.costilla(
          Offset(.5, y),
          Offset(.56, y + .01),
          Offset(.55, y + .04),
          .006,
        );
      }
      for (final p in patas) {
        rx.cadena(p, gPata * .45);
      }
    },
  );
}

_Animal _lagartija() => _lagartoArriba(
  medio: _Medio.suelo,
  color: const Color(0xFF8D9440),
  cabeza: [.5, .1, .54, .13, .555, .2, .535, .26, .465, .26, .445, .2, .46, .13],
  cuerpo: [.5, .24, .55, .3, .56, .42, .55, .56, .52, .64, .48, .64, .45, .56, .44, .42, .45, .3],
  cola: [.5, .62, .53, .74, .49, .84, .4, .9, .31, .92],
  gCola: .05,
  gPata: .028,
  patas: [
    [.45, .33, .37, .31, .33, .24],
    [.55, .33, .63, .31, .67, .24],
    [.46, .56, .38, .6, .35, .68],
    [.54, .56, .62, .6, .65, .68],
  ],
  marcas: (c) {
    c.drawPath(
      _cerrada([.47, .27, .5, .26, .53, .27, .53, .6, .47, .6]),
      _f(const Color(0xFF6B5B2E)),
    );
    final punto = _f(const Color(0xFF33691E));
    for (var y = .3; y < .6; y += .04) {
      c.drawCircle(Offset(.455, y), .008, punto);
      c.drawCircle(Offset(.545, y + .02), .008, punto);
    }
    final rnd = math.Random(5);
    final escama = _f(const Color(0x33FFFFFF));
    for (var i = 0; i < 40; i++) {
      c.drawCircle(
        Offset(.46 + rnd.nextDouble() * .08, .28 + rnd.nextDouble() * .32),
        .004,
        escama,
      );
    }
  },
);

_Animal _salamandra() => _lagartoArriba(
  medio: _Medio.suelo,
  color: const Color(0xFF212121),
  cabeza: [.5, .1, .56, .13, .58, .2, .55, .27, .45, .27, .42, .2, .44, .13],
  cuerpo: [.5, .25, .57, .3, .58, .44, .56, .58, .52, .66, .48, .66, .44, .58, .42, .44, .43, .3],
  cola: [.5, .64, .52, .74, .5, .82, .45, .88],
  gCola: .07,
  gPata: .04,
  patas: [
    [.44, .34, .36, .33, .32, .27],
    [.56, .34, .64, .33, .68, .27],
    [.45, .58, .37, .62, .34, .69],
    [.55, .58, .63, .62, .66, .69],
  ],
  marcas: (c) {
    final amarillo = _f(const Color(0xFFFFC107));
    for (final (x, y, w, h) in const [
      (.46, .16, .04, .05),
      (.54, .16, .04, .05),
      (.45, .35, .05, .07),
      (.55, .42, .05, .08),
      (.46, .52, .04, .06),
      (.54, .6, .035, .05),
      (.5, .74, .04, .05),
      (.48, .84, .03, .04),
      (.36, .32, .03, .025),
      (.64, .32, .03, .025),
    ]) {
      c.drawOval(
        Rect.fromCenter(center: Offset(x, y), width: w, height: h),
        amarillo,
      );
    }
    final gota = _f(Colors.white.withValues(alpha: .5));
    for (final (x, y) in const [(.53, .3), (.47, .46), (.52, .55), (.5, .2)]) {
      c.drawCircle(Offset(x, y), .006, gota);
    }
  },
);

_Animal _caballito() {
  const naranja = Color(0xFFFFB300);
  const aleta = Color(0xCCFFF59D);
  return _Animal(
    medio: _Medio.agua,
    partes: [
      _Parte(
        _cerrada([.475, .38, .38, .4, .36, .47, .45, .52]),
        _Tipo.aleta,
        aleta,
      ),
      _Parte(
        _cinta(
          [.52, .6, .5, .7, .46, .78, .42, .82, .38, .8, .39, .75, .43, .74],
          .075,
          .016,
        ),
        _Tipo.otro,
        naranja,
      ),
      _Parte(
        _cerrada([.5, .2, .56, .24, .58, .32, .62, .42, .6, .54, .54, .62, .48, .6, .46, .5, .46, .4, .48, .3]),
        _Tipo.cuerpo,
        naranja,
      ),
      _Parte(
        _cerrada([.48, .18, .53, .12, .58, .13, .6, .2, .72, .235, .735, .275, .6, .27, .55, .28, .5, .26]),
        _Tipo.cuerpo,
        naranja,
      ),
      _Parte(_cerrada([.53, .3, .49, .33, .53, .355]), _Tipo.aleta, aleta),
      _Parte(
        _poli([.52, .13, .53, .07, .55, .12, .565, .08, .57, .135]),
        _Tipo.otro,
        naranja,
      ),
    ],
    ojos: const [Offset(.565, .195)],
    rOjo: .013,
    marcas: (c) {
      final anillo = _s(const Color(0xFFE65100), .006);
      for (var i = 0; i < 9; i++) {
        final y = .3 + i * .035;
        final ancho = .06 + math.sin(math.pi * i / 9) * .05;
        c.drawLine(
          Offset(.53 - ancho * .2, y),
          Offset(.53 + ancho, y - .01),
          anillo,
        );
      }
      for (final (x, y) in const [
        (.49, .68),
        (.47, .73),
        (.44, .77),
        (.41, .79),
      ]) {
        c.drawCircle(Offset(x, y), .006, _f(const Color(0xFFE65100)));
      }
      final radio = _s(const Color(0x88F57F17), .003);
      for (var k = 0; k < 6; k++) {
        c.drawLine(
          const Offset(.46, .45),
          Offset(.38 + k * .012, .4 + k * .02),
          radio,
        );
      }
    },
    huesos: (rx) {
      rx.craneo(
        _cerrada([.49, .18, .53, .13, .58, .14, .6, .2, .72, .24, .73, .27, .6, .265, .55, .27, .5, .25]),
        const Offset(.565, .195),
        .013,
      );
      rx.columna(
        [.5, .24, .5, .34, .49, .46, .5, .58, .49, .7, .45, .78, .41, .8],
        22,
        .012,
        fin: .5,
      );
      for (var i = 0; i < 9; i++) {
        final y = .3 + i * .035;
        final ancho = .06 + math.sin(math.pi * i / 9) * .05;
        rx.costilla(
          Offset(.49, y),
          Offset(.53, y - .03),
          Offset(.53 + ancho, y - .01),
          .006,
        );
      }
    },
  );
}

_Animal _atun() {
  const lomo = Color(0xFF1A3A6B);
  const amarillo = Color(0xFFFBC02D);
  final cuerpo = _cerrada([.12, .5, .25, .42, .45, .36, .65, .37, .8, .42, .9, .49, .8, .55, .65, .6, .45, .62, .25, .58]);
  return _Animal(
    medio: _Medio.agua,
    partes: [
      _Parte(_poli([.61, .375, .53, .26, .47, .37]), _Tipo.aleta, lomo),
      _Parte(_poli([.4, .37, .36, .27, .33, .39]), _Tipo.aleta, amarillo),
      _Parte(_poli([.38, .605, .34, .7, .31, .6]), _Tipo.aleta, amarillo),
      _Parte(
        _cerrada([.1, .5, .02, .35, .05, .355, .11, .47, .11, .53, .05, .645, .02, .65]),
        _Tipo.aleta,
        lomo,
      ),
      _Parte(cuerpo, _Tipo.cuerpo, const Color(0xFFB0BEC5)),
      _Parte(
        _cerrada([.69, .49, .56, .45, .5, .45, .62, .5]),
        _Tipo.aleta,
        lomo,
      ),
    ],
    ojos: const [Offset(.82, .47)],
    rOjo: .02,
    marcas: (c) {
      c.save();
      c.clipPath(cuerpo);
      c.drawPath(
        _cerrada([.1, .47, .3, .38, .5, .34, .7, .35, .9, .45, .7, .47, .5, .47, .3, .48]),
        _f(lomo),
      );
      c.drawLine(
        const Offset(.15, .5),
        const Offset(.8, .46),
        _s(const Color(0x66FFFFFF), .004),
      );
      c.restore();
      final pinula = _f(amarillo);
      for (var i = 0; i < 6; i++) {
        final x = .3 - i * .03;
        c.drawPath(
          _poli([
            x,
            .415 + i * .012,
            x - .02,
            .4 + i * .012,
            x - .015,
            .425 + i * .012,
          ]),
          pinula,
        );
        c.drawPath(
          _poli([
            x,
            .585 - i * .012,
            x - .02,
            .6 - i * .012,
            x - .015,
            .575 - i * .012,
          ]),
          pinula,
        );
      }
      c.drawPath(
        Path()
          ..moveTo(.79, .43)
          ..quadraticBezierTo(.76, .5, .79, .56),
        _s(const Color(0xFF37474F), .005),
      );
    },
    huesos: (rx) {
      rx.craneo(
        _cerrada([.78, .43, .84, .42, .9, .49, .84, .55, .78, .55]),
        const Offset(.82, .47),
        .02,
      );
      rx.columna(
        [.78, .48, .6, .485, .4, .49, .2, .5, .11, .5],
        24,
        .014,
        fin: .6,
      );
      for (var x = .2; x < .74; x += .03) {
        final arriba = (x - .1) / .7;
        rx.costilla(
          Offset(x, .487),
          Offset(x + .01, .44),
          Offset(x + .03, .41 - arriba * .02),
          .005,
        );
        if (x > .48) {
          rx.costilla(
            Offset(x, .49),
            Offset(x - .01, .54),
            Offset(x - .02, .58),
            .006,
          );
        } else {
          rx.costilla(
            Offset(x, .49),
            Offset(x + .01, .53),
            Offset(x + .02, .56),
            .005,
          );
        }
      }
      for (final (a, b) in const [
        (Offset(.1, .5), Offset(.03, .36)),
        (Offset(.1, .5), Offset(.04, .64)),
        (Offset(.57, .37), Offset(.53, .28)),
        (Offset(.37, .37), Offset(.36, .29)),
        (Offset(.66, .49), Offset(.56, .46)),
      ]) {
        rx.hueso(a, b, .006);
      }
    },
  );
}

// ---------------------------------------------------------------------------
// La piel muy de cerca
// ---------------------------------------------------------------------------

void _piel(Canvas c, String id) {
  final rnd = math.Random(id.length * 7 + 3);
  switch (id) {
    case 'caballo-prado' || 'murcielago-cueva':
      final caballo = id == 'caballo-prado';
      final base = caballo ? const Color(0xFF8B4A24) : const Color(0xFF5D4037);
      c.drawRect(const Rect.fromLTWH(0, 0, 1, 1), _f(base));
      // Pelos en la misma dirección, con brillo.
      for (var i = 0; i < 900; i++) {
        final x = rnd.nextDouble() * 1.1 - .05;
        final y = rnd.nextDouble() * 1.1 - .05;
        final l = caballo ? .06 : .035;
        final color = switch (i % 4) {
          0 => _oscuro(base, .35),
          1 => Color.lerp(base, Colors.white, .2)!,
          2 => Color.lerp(base, const Color(0xFFFFCC80), .25)!,
          _ => base,
        };
        final ondula = caballo ? .015 : .03;
        c.drawPath(
          Path()
            ..moveTo(x, y)
            ..quadraticBezierTo(
              x + l * .5 + ondula,
              y + l * .3,
              x + l,
              y + l * .55,
            ),
          _s(color, caballo ? .006 : .008),
        );
      }
      c.drawRect(
        const Rect.fromLTWH(0, 0, 1, 1),
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0x33FFFFFF), Color(0x00FFFFFF), Color(0x22000000)],
          ).createShader(const Rect.fromLTWH(0, 0, 1, 1)),
      );
      if (!caballo) {
        // El borde del ala: piel fina, sin pelo, con venitas.
        final ala = Path()
          ..moveTo(.55, 1)
          ..quadraticBezierTo(.62, .55, 1, .35)
          ..lineTo(1, 1)
          ..close();
        c.drawPath(ala, _f(const Color(0xDD8D6E63)));
        final vena = _s(const Color(0xFF6D4C41), .005);
        for (var k = 0; k < 5; k++) {
          c.drawPath(
            Path()
              ..moveTo(.7 + k * .06, 1)
              ..quadraticBezierTo(
                .75 + k * .05,
                .7,
                .8 + k * .05,
                .45 + k * .02,
              ),
            vena,
          );
        }
        c.drawPath(ala, _s(const Color(0xFF3E2723), .008));
      }
    case 'gorrion-rama' || 'ciguena-nido':
      final gorrion = id == 'gorrion-rama';
      c.drawRect(
        const Rect.fromLTWH(0, 0, 1, 1),
        _f(gorrion ? const Color(0xFF5D4037) : const Color(0xFFB0BEC5)),
      );
      for (var fila = 0; fila < 7; fila++) {
        for (var col = 0; col < 6; col++) {
          final x = col * .2 - .05 + (fila.isEven ? 0 : .1);
          final y = fila * .16 - .1;
          final negra = !gorrion && fila >= 5;
          final color = gorrion
              ? (fila.isEven
                    ? const Color(0xFF8D6E63)
                    : const Color(0xFFA1887F))
              : (negra ? const Color(0xFF263238) : const Color(0xFFFAFAFA));
          final pluma = _cerrada([
            x + .1,
            y,
            x + .2,
            y + .08,
            x + .2,
            y + .2,
            x + .1,
            y + .26,
            x,
            y + .2,
            x,
            y + .08,
          ]);
          c.drawPath(pluma, _f(color));
          if (gorrion) {
            c.drawPath(
              _cerrada([x + .1, y + .04, x + .14, y + .12, x + .1, y + .2, x + .06, y + .12]),
              _f(const Color(0xFF3E2723)),
            );
          }
          // Raquis y barbas.
          final raquis = _s(
            gorrion ? const Color(0xFFD7CCC8) : const Color(0xFFCFD8DC),
            .006,
          );
          c.drawLine(Offset(x + .1, y + .02), Offset(x + .1, y + .25), raquis);
          final barba = _s(
            (gorrion ? Colors.white : Colors.black).withValues(alpha: .18),
            .003,
          );
          for (var k = 0; k < 6; k++) {
            final yy = y + .05 + k * .033;
            c.drawLine(Offset(x + .1, yy), Offset(x + .03, yy + .04), barba);
            c.drawLine(Offset(x + .1, yy), Offset(x + .17, yy + .04), barba);
          }
          c.drawPath(pluma, _s(Colors.black.withValues(alpha: .25), .004));
        }
      }
    case 'lagartija-sol':
      c.drawRect(const Rect.fromLTWH(0, 0, 1, 1), _f(const Color(0xFF4E5A1E)));
      for (var fila = 0; fila < 18; fila++) {
        for (var col = 0; col < 16; col++) {
          final x = col * .066 + (fila.isEven ? 0 : .033);
          final y = fila * .058;
          final mancha =
              (math.sin(col * .9 + fila * .5) + math.cos(fila * .7)) > 1.1;
          final verde = (col + fila) % 5 == 0;
          final color = mancha
              ? const Color(0xFF263010)
              : verde
              ? const Color(0xFF7CB342)
              : const Color(0xFF9E9D5A);
          final r = RRect.fromRectAndRadius(
            Rect.fromLTWH(x, y, .058, .05),
            const Radius.circular(.018),
          );
          c.drawRRect(r, _f(color));
          c.drawLine(
            Offset(x + .012, y + .012),
            Offset(x + .04, y + .012),
            _s(const Color(0x44FFFFFF), .006),
          );
        }
      }
    case 'triton-charca' || 'salamandra-musgo':
      final salamandra = id == 'salamandra-musgo';
      c.drawRect(
        const Rect.fromLTWH(0, 0, 1, 1),
        _f(salamandra ? const Color(0xFF1A1A1A) : const Color(0xFF6E8B2E)),
      );
      for (var i = 0; i < (salamandra ? 7 : 16); i++) {
        final o = Offset(rnd.nextDouble(), rnd.nextDouble());
        c.drawPath(
          _cerrada([
            o.dx,
            o.dy - .08,
            o.dx + .1,
            o.dy - .02,
            o.dx + .07,
            o.dy + .08,
            o.dx - .04,
            o.dy + .07,
            o.dx - .08,
            o.dy,
          ]),
          _f(salamandra ? const Color(0xFFFFC107) : const Color(0xFF1B2E10)),
        );
      }
      if (!salamandra) {
        // Verruguitas.
        for (var i = 0; i < 60; i++) {
          c.drawCircle(
            Offset(rnd.nextDouble(), rnd.nextDouble()),
            .01,
            _f(const Color(0x339CCC65)),
          );
        }
      }
      // Poros y gotitas: la piel está siempre húmeda.
      for (var i = 0; i < 26; i++) {
        final p = Offset(rnd.nextDouble(), rnd.nextDouble());
        final r = .012 + rnd.nextDouble() * .025;
        c.drawCircle(p, r, _f(const Color(0x55E1F5FE)));
        c.drawCircle(p, r, _s(const Color(0x88FFFFFF), .003));
        c.drawCircle(p - Offset(r * .35, r * .35), r * .3, _f(Colors.white));
      }
      c.drawRect(
        const Rect.fromLTWH(0, 0, 1, 1),
        Paint()
          ..shader = const RadialGradient(
            center: Alignment(-.4, -.5),
            radius: .7,
            colors: [Color(0x55FFFFFF), Color(0x00FFFFFF)],
          ).createShader(const Rect.fromLTWH(0, 0, 1, 1)),
      );
    case 'atun-oceano':
      c.drawRect(
        const Rect.fromLTWH(0, 0, 1, 1),
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1A3A6B), Color(0xFF607D8B), Color(0xFFECEFF1)],
          ).createShader(const Rect.fromLTWH(0, 0, 1, 1)),
      );
      for (var fila = 0; fila < 14; fila++) {
        for (var col = 0; col < 13; col++) {
          final x = col * .085 - .04 + (fila.isEven ? 0 : .042);
          final y = fila * .075 - .03;
          c.drawArc(
            Rect.fromLTWH(x, y, .1, .1),
            -math.pi / 2,
            math.pi,
            false,
            _s(const Color(0x66FFFFFF), .005),
          );
          c.drawArc(
            Rect.fromLTWH(x + .01, y + .02, .06, .06),
            -math.pi / 3,
            math.pi * .66,
            false,
            _s(
              Color.lerp(
                const Color(0x4400E5FF),
                const Color(0x44E040FB),
                (col % 3) / 2,
              )!,
              .006,
            ),
          );
        }
      }
      c.drawLine(
        const Offset(0, .52),
        const Offset(1, .48),
        _s(const Color(0xAA263238), .01),
      );
    case 'caballito-mar':
      c.drawRect(const Rect.fromLTWH(0, 0, 1, 1), _f(const Color(0xFFE65100)));
      for (var fila = 0; fila < 6; fila++) {
        final y = fila * .18 - .02;
        final anillo = RRect.fromRectAndRadius(
          Rect.fromLTWH(-.05, y, 1.1, .15),
          const Radius.circular(.05),
        );
        c.drawRRect(anillo, _f(const Color(0xFFFFB300)));
        for (var col = 0; col < 5; col++) {
          final x = col * .22 + (fila.isEven ? .04 : .14);
          final placa = RRect.fromRectAndRadius(
            Rect.fromLTWH(x, y + .015, .18, .12),
            const Radius.circular(.025),
          );
          c.drawRRect(placa, _f(const Color(0xFFFFCA28)));
          c.drawRRect(placa, _s(const Color(0xFFBF360C), .006));
          c.drawCircle(
            Offset(x + .09, y + .03),
            .016,
            _f(const Color(0xFFFFE082)),
          );
          c.drawCircle(
            Offset(x + .09, y + .03),
            .016,
            _s(const Color(0xFFBF360C), .004),
          );
        }
      }
    case 'escarabajo-corteza':
      c.drawRect(
        const Rect.fromLTWH(0, 0, 1, 1),
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF558B2F), Color(0xFF1B3A1A), Color(0xFF4A148C)],
          ).createShader(const Rect.fromLTWH(0, 0, 1, 1)),
      );
      // Las dos tapas de las alas se juntan en la raya del medio.
      c.drawLine(
        const Offset(.5, 0),
        const Offset(.5, 1),
        _s(const Color(0xFF0B1A0B), .02),
      );
      final hoyo = _f(const Color(0xFF0E1F0D));
      for (var fila = 0; fila < 14; fila++) {
        for (final x in [.08, .16, .24, .32, .4, .6, .68, .76, .84, .92]) {
          c.drawCircle(Offset(x, .04 + fila * .07), .011, hoyo);
        }
      }
      c.drawPath(
        _cerrada([.12, .1, .3, .06, .38, .2, .3, .5, .16, .42]),
        _f(const Color(0x40FFFFFF)),
      );
      c.drawPath(
        _cerrada([.64, .14, .76, .1, .8, .22, .72, .38]),
        _f(const Color(0x30FFFFFF)),
      );
    case 'cangrejo-rio':
      c.drawRect(const Rect.fromLTWH(0, 0, 1, 1), _f(const Color(0xFF7A4A33)));
      for (var i = 0; i < 70; i++) {
        final p = Offset(rnd.nextDouble(), rnd.nextDouble());
        final r = .015 + rnd.nextDouble() * .025;
        c.drawCircle(
          p + Offset(r * .2, r * .25),
          r,
          _f(const Color(0xFF4E2A1C)),
        );
        c.drawCircle(p, r, _f(const Color(0xFF9C6648)));
        c.drawCircle(
          p - Offset(r * .3, r * .3),
          r * .35,
          _f(const Color(0x55FFFFFF)),
        );
      }
      c.drawPath(
        Path()
          ..moveTo(0, .62)
          ..quadraticBezierTo(.5, .48, 1, .62),
        _s(const Color(0xFF3E1F14), .025),
      );
    default:
      // Pulpo: piel blanda con bultitos y un brazo con ventosas.
      c.drawRect(const Rect.fromLTWH(0, 0, 1, 1), _f(const Color(0xFFE57373)));
      for (var i = 0; i < 80; i++) {
        c.drawCircle(
          Offset(rnd.nextDouble(), rnd.nextDouble()),
          .006 + rnd.nextDouble() * .012,
          _f(i.isEven ? const Color(0xFFC62828) : const Color(0xFFFFAB91)),
        );
      }
      final brazo = _cinta(
        [-.05, .95, .3, .7, .55, .62, .8, .4, 1.05, .3],
        .3,
        .18,
      );
      c.drawPath(brazo, _f(const Color(0xFFEF9A9A)));
      c.drawPath(brazo, _s(const Color(0xFFB71C1C), .006));
      for (var k = 0; k < 9; k++) {
        final t = k / 8;
        final o = _curva(
          _pts([-.05, .95, .3, .7, .55, .62, .8, .4, 1.05, .3]),
        )[(t * 32).round().clamp(0, 32)];
        for (final lado in [-1, 1]) {
          final q = o + Offset(lado * .03, lado * .04);
          c.drawCircle(q, .035 - t * .012, _f(const Color(0xFFFFE0E0)));
          c.drawCircle(q, .035 - t * .012, _s(const Color(0xFFC62828), .005));
          c.drawCircle(q, .014 - t * .005, _f(const Color(0xFFE57373)));
        }
      }
  }
}
