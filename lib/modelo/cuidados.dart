// Datos de «¿Qué parte cuido?»: sale un hábito cada vez y se lleva a la
// parte del cuerpo que cuida, sobre un cuerpo dibujado.
//
// - Fácil: el niño por fuera (cabeza, tronco y extremidades).
// - Medio: los órganos por dentro (cerebro, corazón, pulmones, estómago e
//   intestinos).
// - Difícil: los órganos y el esqueleto, que se cambian con un botón.
//
// Los dibujos y las formas de cada parte son los de «Explora el cuerpo»
// (`lib/ui/dibujos_linterna.dart`).

/// Una parte del cuerpo donde se puede soltar un hábito.
class ZonaCuidado {
  const ZonaCuidado({
    required this.id,
    required this.nombre,
    required this.dibujo,
    required this.partes,
    this.x,
    this.y,
  });

  final String id;
  final String nombre;

  /// Dónde va su rótulo, en puntos del dibujo (300 × 400). Si no se da, en
  /// el centro de su primera forma.
  final double? x;
  final double? y;

  /// En qué vista del cuerpo está: `nino`, `por-dentro` o `esqueleto`.
  final String dibujo;

  /// Las formas de «Explora el cuerpo» que la forman (`brazos`, `manos`…).
  final List<String> partes;

  factory ZonaCuidado.desdeMapa(Map<String, dynamic> m) {
    final id = m['id'] as String;
    return ZonaCuidado(
      id: id,
      nombre: m['nombre'] as String? ?? '',
      dibujo: m['dibujo'] as String,
      partes: (m['partes'] as List? ?? [id]).cast<String>(),
      x: (m['x'] as num?)?.toDouble(),
      y: (m['y'] as num?)?.toDouble(),
    );
  }
}

/// Un hábito que hay que llevar a la parte que cuida.
class HabitoCuidado {
  const HabitoCuidado({
    required this.id,
    required this.nombre,
    required this.situacion,
    required this.zonas,
    required this.bien,
    required this.mal,
  });

  /// También es el dibujo.
  final String id;
  final String nombre;

  /// Lo que se hace, sin nombrar la parte que se cuida.
  final String situacion;

  /// Las partes en las que vale soltarlo. La primera es la principal; las
  /// demás, otras que la ciencia también acepta (correr cuida el corazón y
  /// también los pulmones).
  final List<String> zonas;

  /// Por qué cuida esa parte, al acertar.
  final String bien;

  /// Una pista para pensar, sin decir la parte.
  final String mal;

  factory HabitoCuidado.desdeMapa(Map<String, dynamic> m) => HabitoCuidado(
    id: m['id'] as String,
    nombre: m['nombre'] as String? ?? '',
    situacion: m['situacion'] as String? ?? '',
    zonas: (m['cuida'] as List).cast<String>(),
    bien: m['bien'] as String? ?? '',
    mal: m['mal'] as String? ?? '',
  );
}

class NivelCuidados {
  const NivelCuidados({
    required this.id,
    required this.nombre,
    required this.curso,
    required this.resumen,
    required this.intro,
    required this.despedida,
    required this.zonas,
    required this.habitos,
  });

  final String id;
  final String nombre;
  final String curso;
  final String resumen;
  final String intro;
  final String despedida;

  /// En orden de comprobación: las partes pequeñas que están encima de
  /// otras van antes (la columna antes que el resto de huesos).
  final List<ZonaCuidado> zonas;
  final List<HabitoCuidado> habitos;

  /// Las vistas del cuerpo de este nivel, en el orden en que aparecen.
  List<String> get vistas => [
    for (final z in zonas)
      if (!zonas.takeWhile((o) => o != z).any((o) => o.dibujo == z.dibujo))
        z.dibujo,
  ];

  ZonaCuidado zona(String id) => zonas.firstWhere((z) => z.id == id);

  factory NivelCuidados.desdeMapa(Map<String, dynamic> m) => NivelCuidados(
    id: m['id'] as String,
    nombre: m['nombre'] as String? ?? '',
    curso: m['curso'] as String? ?? '',
    resumen: m['resumen'] as String? ?? '',
    intro: m['intro'] as String? ?? '',
    despedida: m['despedida'] as String? ?? '',
    zonas: (m['zonas'] as List? ?? [])
        .cast<Map<String, dynamic>>()
        .map(ZonaCuidado.desdeMapa)
        .toList(),
    habitos: (m['habitos'] as List? ?? [])
        .cast<Map<String, dynamic>>()
        .map(HabitoCuidado.desdeMapa)
        .toList(),
  );
}

class CuidadosCuerpo {
  CuidadosCuerpo({required this.niveles}) {
    _comprobar();
  }

  final List<NivelCuidados> niveles;

  factory CuidadosCuerpo.desdeMapa(Map<String, dynamic> m) => CuidadosCuerpo(
    niveles: (m['niveles'] as List)
        .cast<Map<String, dynamic>>()
        .map(NivelCuidados.desdeMapa)
        .toList(),
  );

  void _comprobar() {
    void exigir(bool condicion, String que) {
      if (!condicion) throw ArgumentError('¿Qué parte cuido?: $que.');
    }

    exigir(
      niveles.map((n) => n.id).join(',') == 'facil,medio,dificil',
      'hacen falta Fácil, Medio y Difícil',
    );
    for (final nivel in niveles) {
      exigir(
        nivel.nombre.isNotEmpty &&
            nivel.intro.isNotEmpty &&
            nivel.despedida.isNotEmpty,
        'al nivel ${nivel.id} le faltan textos',
      );
      exigir(nivel.zonas.length >= 3, 'pocas partes en ${nivel.id}');
      exigir(nivel.habitos.length >= 6, 'pocos hábitos en ${nivel.id}');
      final zonas = {for (final z in nivel.zonas) z.id};
      exigir(zonas.length == nivel.zonas.length, 'partes repetidas');
      for (final z in nivel.zonas) {
        exigir(
          z.nombre.isNotEmpty &&
              z.partes.isNotEmpty &&
              const {'nino', 'por-dentro', 'esqueleto'}.contains(z.dibujo),
          'la parte ${z.id} de ${nivel.id}',
        );
      }
      final ids = <String>{};
      for (final h in nivel.habitos) {
        exigir(ids.add(h.id), '${h.id} está repetido en ${nivel.id}');
        exigir(
          h.zonas.isNotEmpty && h.zonas.every(zonas.contains),
          'partes de ${h.id} en ${nivel.id}',
        );
        exigir(
          h.nombre.isNotEmpty &&
              h.situacion.isNotEmpty &&
              h.bien.isNotEmpty &&
              h.mal.isNotEmpty,
          'textos de ${h.id} en ${nivel.id}',
        );
      }
    }
  }
}
