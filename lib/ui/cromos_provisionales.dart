import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/ui/dibujos.dart';
import 'package:naturalmente/ui/dibujos_defensas.dart';
import 'package:naturalmente/ui/dibujos_germinacion.dart';
import 'package:naturalmente/ui/dibujos_herbario.dart';
import 'package:naturalmente/ui/dibujos_linterna.dart';
import 'package:naturalmente/ui/dibujos_pelicula.dart';
import 'package:naturalmente/ui/dibujos_porte.dart';
import 'package:naturalmente/ui/dibujos_savia.dart';
import 'package:naturalmente/ui/ecosistema.dart';
import 'package:naturalmente/ui/escena_ecosistema.dart';

// Dibujos provisionales de los cromos que todavía no tienen su ilustración
// (ver «Cromos» en docs/ilustraciones-pendientes.md). Reutilizan los dibujos
// del propio juego para que el cromo enseñe lo mismo que el nivel.

/// Cromos que todavía no tienen su ilustración en `assets/cromos/`.
const cromosConArtePendiente = {
  'fruta-verdura',
  'respirar-hondo',
  'moverse-cada-dia',
  'cuidar-sentidos',
  'huerto',
  'fotosintesis',
  'vertebrados-invertebrados',
  'fotosintesis-hoja',
  'planta-adaptada',
  'plantas-con-truco',
  'platanera',
  'celula',
  'necesidades-seres-vivos',
  'especie-invasora',
  'de-semilla-a-semilla',
  'artropodo',
  'manos-y-pies',
  'higado',
  'herida-cura',
  // Enciclopedia de Natu.
  'domesticos-salvajes',
  'insectos',
  'aracnidos',
  'moluscos',
  'migracion',
  'hibernacion',
  'camuflaje',
  'vida-en-grupo',
  'anillos-arbol',
  'plantas-venenosas',
  'setas-mohos',
  'aromaticas',
  'compost',
  'trepadoras',
  'algas',
  'banco-semillas',
  'piel-pelo-unas',
  'huellas-dactilares',
  'fiebre',
  'cuerpos-distintos',
  'la-voz',
  'hormonas',
  'pubertad',
  'tabaco-alcohol',
};

/// Dibujos que ya existen y sirven, mientras tanto, a los cromos de la
/// Enciclopedia de Natu: `grupo/id` de `assets/ilustraciones/` o
/// `cromo:id` de `assets/cromos/`.
const _arteEnciclopedia = {
  'domesticos-salvajes': 'retos/caballo-prado',
  'insectos': 'vivo/vivo-mariquita',
  'aracnidos': 'retos/arana-tela',
  'moluscos': 'retos/caracol-huerta',
  'migracion': 'retos/ciguena-nido',
  'hibernacion': 'retos/oso-pardo',
  'camuflaje': 'retos/salamandra-musgo',
  'vida-en-grupo': 'retos/abeja-colmena',
  'anillos-arbol': 'retos/roble-bosque',
  'plantas-venenosas': 'vivo/vivo-seta',
  'setas-mohos': 'vivo/vivo-champinon',
  'aromaticas': 'plantas/tomillo',
  'compost': 'retos/lombriz-tierra',
  'trepadoras': 'retos/guisante-vaina',
  'banco-semillas': 'retos/guisante-semilla',
  'piel-pelo-unas': 'sentidos/piel',
  'fiebre': 'habitos/dormir-diez-horas',
  'cuerpos-distintos': 'habitos/jugar-parque',
  'la-voz': 'sentidos/nombre',
  'hormonas': 'emociones/miedo',
  'pubertad': 'cromo:etapas-vida',
  'tabaco-alcohol': 'sentidos/humo',
};

/// Dibujo provisional del cromo [id], o `null` si no tiene.
Widget? cromoProvisional(String id, double tamano) {
  Widget pintor(CustomPainter p) =>
      CustomPaint(size: Size.square(tamano), painter: p);
  return switch (id) {
    'fruta-verdura' => DibujoCelulaDefensa(tipo: 'microbio', tamano: tamano),
    'respirar-hondo' => pintor(const _PintorTelefono112()),
    'moverse-cada-dia' => pintor(PintorEscenaDefensa(escena: 'vacuna')),
    'cuidar-sentidos' => pintor(const _PintorSemana()),
    'huerto' => pintor(
      const PintorMaceta(problema: 'seca', arregla: true, t: 1),
    ),
    'fotosintesis' => pintor(const PintorGerminador(giro: 90, crecido: 1)),
    'vertebrados-invertebrados' => pintor(const _PintorClave()),
    'fotosintesis-hoja' => pintor(
      const PintorHojaGases(
        momento: 'noche',
        gases: {'o2-entra', 'co2-sale'},
        t: 1,
      ),
    ),
    'planta-adaptada' => pintor(
      const PintorEscena(
        habitat: 'desierto',
        puestas: {
          'raiz': 'raiz-ancha',
          'tallo': 'tallo-gordo',
          'hojas': 'hojas-espinas',
        },
        cambios: {},
        lugares: [],
        tiempo: 1,
        superada: true,
        flor: 'cactus',
      ),
    ),
    'plantas-con-truco' => pintor(const PintorEjemplar(planta: 'drosera')),
    'platanera' => pintor(
      const PintorPortePlanta(id: 'platanera', retrato: true),
    ),
    'celula' => DibujoPasoVida(id: 'division', tamano: tamano, sinFondo: true),
    'necesidades-seres-vivos' => SizedBox.square(
      dimension: tamano,
      child: const DibujoEcosistema(),
    ),
    'especie-invasora' => _EquilibrioClaro(tamano: tamano),
    'de-semilla-a-semilla' => MiniaturaPelicula(cromo: id, alto: tamano),
    'artropodo' => DibujoNuevoJuego(id: 'temp-sangre', tamano: tamano),
    'manos-y-pies' => MiniaturaLinterna(dibujo: 'mano', alto: tamano),
    'higado' => SizedBox.square(
      dimension: tamano,
      child: const FittedBox(child: Criatura(id: 'higado')),
    ),
    'herida-cura' => pintor(PintorEscenaDefensa(escena: 'costra')),
    'huellas-dactilares' => pintor(const _PintorHuella()),
    'algas' => pintor(const _PintorAlgas()),
    _ => switch (_arteEnciclopedia[id]) {
      null => null,
      final ruta => Image.asset(
        ruta.startsWith('cromo:')
            ? 'assets/cromos/${ruta.substring(6)}.webp'
            : 'assets/ilustraciones/$ruta.webp',
        width: tamano,
        height: tamano,
        fit: BoxFit.contain,
        excludeFromSemantics: true,
      ),
    },
  };
}

/// «El equilibrio del claro»: el conejo y el zorro en los dos platillos de
/// una balanza que se apoya en la hierba.
class _EquilibrioClaro extends StatelessWidget {
  const _EquilibrioClaro({required this.tamano});

  final double tamano;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: tamano,
    child: Stack(
      children: [
        Positioned.fill(child: CustomPaint(painter: const _PintorBalanza())),
        Positioned(
          left: tamano * .02,
          top: tamano * .1,
          child: dibujoSerClaro('animal:conejo', tamano * .42),
        ),
        Positioned(
          right: tamano * .02,
          top: tamano * .1,
          child: dibujoSerClaro('animal:zorro', tamano * .42),
        ),
      ],
    ),
  );
}

class _PintorBalanza extends CustomPainter {
  const _PintorBalanza();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    const madera = Color(0xFF8B5A2B);
    const trazo = Color(0xFF4A2E1A);
    // La hierba en la que se apoya.
    final hierba = _relleno(const Color(0xFF65A30D));
    for (var i = 0; i < 7; i++) {
      final x = w * (.3 + i * .066);
      canvas.drawPath(
        Path()
          ..moveTo(x - w * .03, h * .94)
          ..quadraticBezierTo(x, h * .72, x + w * .01, h * .66)
          ..quadraticBezierTo(x + w * .01, h * .8, x + w * .03, h * .94)
          ..close(),
        hierba,
      );
    }
    // El pie de la balanza.
    final pie = Path()
      ..moveTo(w * .5, h * .58)
      ..lineTo(w * .62, h * .92)
      ..lineTo(w * .38, h * .92)
      ..close();
    canvas.drawPath(pie, _relleno(madera));
    canvas.drawPath(pie, _trazo(trazo, w * .025));
    // El brazo, recto: el claro está en equilibrio.
    final brazo = RRect.fromLTRBR(
      w * .06,
      h * .53,
      w * .94,
      h * .6,
      Radius.circular(w * .03),
    );
    canvas.drawRRect(brazo, _relleno(madera));
    canvas.drawRRect(brazo, _trazo(trazo, w * .025));
    canvas.drawCircle(Offset(w * .5, h * .565), w * .04, _relleno(trazo));
  }

  @override
  bool shouldRepaint(_PintorBalanza oldDelegate) => false;
}

Paint _relleno(Color color) => Paint()..color = color;

Paint _trazo(Color color, double ancho) => Paint()
  ..color = color
  ..style = PaintingStyle.stroke
  ..strokeWidth = ancho
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

/// Un teléfono con el 112 en la pantalla y las ondas de la llamada.
class _PintorTelefono112 extends CustomPainter {
  const _PintorTelefono112();

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    final cuerpo = RRect.fromLTRBR(
      30 * s,
      14 * s,
      70 * s,
      88 * s,
      Radius.circular(8 * s),
    );
    canvas.drawRRect(cuerpo, _relleno(const Color(0xFF334155)));
    canvas.drawRRect(
      RRect.fromLTRBR(34 * s, 22 * s, 66 * s, 76 * s, Radius.circular(4 * s)),
      _relleno(const Color(0xFFE0F2FE)),
    );
    final texto = TextPainter(
      text: TextSpan(
        text: '112',
        style: TextStyle(
          fontSize: 13 * s,
          fontWeight: FontWeight.w900,
          color: const Color(0xFFDC2626),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    texto.paint(canvas, Offset(50 * s - texto.width / 2, 40 * s));
    canvas.drawCircle(
      Offset(50 * s, 82 * s),
      3 * s,
      _relleno(const Color(0xFF94A3B8)),
    );
    // Las ondas de la llamada.
    final onda = _trazo(const Color(0xFF16A34A), 3 * s);
    for (final r in [8.0, 15.0]) {
      final rect = Rect.fromCircle(
        center: Offset(72 * s, 18 * s),
        radius: r * s,
      );
      canvas.drawArc(rect, -math.pi / 2, math.pi / 2, false, onda);
    }
  }

  @override
  bool shouldRepaint(_PintorTelefono112 old) => false;
}

/// Una semana: la luna y siete barras de energía que no bajan de la línea.
class _PintorSemana extends CustomPainter {
  const _PintorSemana();

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    canvas.drawCircle(
      Offset(80 * s, 18 * s),
      9 * s,
      _relleno(const Color(0xFFFACC15)),
    );
    canvas.drawCircle(
      Offset(84 * s, 15 * s),
      8 * s,
      _relleno(const Color(0xFFF8FAFC)),
    );
    const alturas = [44.0, 50.0, 47.0, 54.0, 52.0, 58.0, 56.0];
    for (var i = 0; i < alturas.length; i++) {
      final x = 12 + i * 11.0;
      canvas.drawRRect(
        RRect.fromLTRBR(
          x * s,
          (88 - alturas[i]) * s,
          (x + 8) * s,
          88 * s,
          Radius.circular(2 * s),
        ),
        _relleno(const Color(0xFF22C55E)),
      );
    }
    canvas.drawLine(
      Offset(8 * s, 58 * s),
      Offset(92 * s, 58 * s),
      _trazo(const Color(0xFFF97316), 2 * s),
    );
    canvas.drawLine(
      Offset(8 * s, 89 * s),
      Offset(92 * s, 89 * s),
      _trazo(const Color(0xFF475569), 2 * s),
    );
  }

  @override
  bool shouldRepaint(_PintorSemana old) => false;
}

/// Una clave dicotómica: una pregunta que se abre en dos y otra vez en dos.
class _PintorClave extends CustomPainter {
  const _PintorClave();

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    final linea = _trazo(const Color(0xFF475569), 2.6 * s);
    void caja(double x, double y, Color color) => canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(x * s, y * s),
          width: 24 * s,
          height: 14 * s,
        ),
        Radius.circular(4 * s),
      ),
      _relleno(color),
    );
    for (final (a, b) in const [
      (Offset(50, 22), Offset(28, 50)),
      (Offset(50, 22), Offset(72, 50)),
      (Offset(28, 50), Offset(16, 80)),
      (Offset(28, 50), Offset(40, 80)),
    ]) {
      canvas.drawLine(a * s, b * s, linea);
    }
    caja(50, 20, const Color(0xFF0EA5E9));
    caja(28, 50, const Color(0xFF38BDF8));
    caja(72, 50, const Color(0xFFA7F3D0));
    caja(16, 80, const Color(0xFFFDE68A));
    caja(40, 80, const Color(0xFFFBCFE8));
  }

  @override
  bool shouldRepaint(_PintorClave old) => false;
}

/// Yema de un dedo con las líneas de su huella (cromo «Huellas únicas»).
class _PintorHuella extends CustomPainter {
  const _PintorHuella();

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height * .52);
    final yema = Rect.fromCenter(
      center: c,
      width: size.width * .62,
      height: size.height * .8,
    );
    final forma = RRect.fromRectAndRadius(
      yema,
      Radius.elliptical(yema.width / 2, yema.height * .42),
    );
    canvas.drawRRect(forma, Paint()..color = const Color(0xFFF4C7A1));
    canvas.save();
    canvas.clipRRect(forma);
    final linea = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * .022
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFFB7794D);
    // Un lazo: arcos que se cierran arriba y se abren hacia abajo.
    final centro = c.translate(0, -size.height * .06);
    for (var i = 1; i <= 9; i++) {
      final r = size.width * .045 * i;
      canvas.drawArc(
        Rect.fromCenter(center: centro, width: r * 1.5, height: r * 2.1),
        math.pi * .92,
        math.pi * 1.16,
        false,
        linea,
      );
      canvas.drawLine(
        centro + Offset(-r * .74, r * .3),
        centro + Offset(-r * .9, r * 1.4),
        linea,
      );
      canvas.drawLine(
        centro + Offset(r * .74, r * .3),
        centro + Offset(r * .9, r * 1.4),
        linea,
      );
    }
    canvas.restore();
    canvas.drawRRect(
      forma,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.width * .025
        ..color = const Color(0xFF9A5B34),
    );
  }

  @override
  bool shouldRepaint(_PintorHuella oldDelegate) => false;
}

/// Algas bajo el agua del mar, con burbujas (cromo «Las algas»).
class _PintorAlgas extends CustomPainter {
  const _PintorAlgas();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final marco = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(w * .14),
    );
    canvas.save();
    canvas.clipRRect(marco);
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF7DD3FC), Color(0xFF0E7490)],
        ).createShader(Offset.zero & size),
    );
    final arena = Path()
      ..moveTo(0, h * .86)
      ..quadraticBezierTo(w * .5, h * .78, w, h * .88)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(arena, Paint()..color = const Color(0xFFE9D3A0));
    const tallos = [
      (.2, .5, Color(0xFF15803D)),
      (.38, .3, Color(0xFF65A30D)),
      (.58, .42, Color(0xFF92400E)),
      (.78, .34, Color(0xFF16A34A)),
    ];
    for (final (x, alto, color) in tallos) {
      final tallo = Path()..moveTo(w * x, h * .86);
      var y = h * .86;
      var lado = 1.0;
      while (y > h * alto) {
        final siguiente = y - h * .12;
        tallo.quadraticBezierTo(
          w * (x + .07 * lado),
          (y + siguiente) / 2,
          w * x,
          siguiente,
        );
        y = siguiente;
        lado = -lado;
      }
      canvas.drawPath(
        tallo,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * .06
          ..strokeCap = StrokeCap.round
          ..color = color,
      );
    }
    final burbuja = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * .015
      ..color = const Color(0xCCFFFFFF);
    for (final (x, y, r) in const [
      (.44, .22, .03),
      (.48, .13, .022),
      (.66, .26, .026),
      (.25, .3, .02),
    ]) {
      canvas.drawCircle(Offset(w * x, h * y), w * r, burbuja);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_PintorAlgas oldDelegate) => false;
}
