import 'package:naturalmente/modelo/actividad.dart';

// Datos de «¿Vivo o no vivo?», un detective de la vida:
//
// - Fácil y Medio: a cada cosa se le hacen pruebas (darle comida, tocarla,
//   esperar, mirar al microscopio) y después se decide si está viva. En
//   Medio se explica además por qué.
// - Difícil: cada muestra se mira al microscopio, se observa cómo se
//   alimenta y se clasifica en uno de los cinco reinos, o como no viva.

/// Una prueba que se le puede hacer a una cosa.
class PruebaVivo {
  const PruebaVivo({required this.id, required this.nombre});

  final String id;
  final String nombre;

  factory PruebaVivo.desdeMapa(Map<String, dynamic> m) =>
      PruebaVivo(id: m['id'] as String, nombre: m['nombre'] as String? ?? '');
}

/// Lo que se ve al hacer una prueba: `si`, `no` o `parece` (parece que sí,
/// pero no es lo mismo que en un ser vivo).
class ResultadoPrueba {
  const ResultadoPrueba({required this.valor, required this.frase});

  final String valor;
  final String frase;

  factory ResultadoPrueba.desdeMapa(Map<String, dynamic> m) => ResultadoPrueba(
    valor: m['valor'] as String,
    frase: m['frase'] as String? ?? '',
  );
}

class CosaVivo {
  const CosaVivo({
    required this.id,
    required this.nombre,
    required this.vivo,
    required this.bien,
    required this.mal,
    required this.curiosidad,
    required this.resultados,
    this.porque,
  });

  final String id;
  final String nombre;
  final bool vivo;
  final String bien;
  final String mal;
  final String curiosidad;
  final Map<String, ResultadoPrueba> resultados;

  /// Medio: después de decidir, por qué está (o no está) vivo.
  final PreguntaExtra? porque;

  factory CosaVivo.desdeMapa(Map<String, dynamic> m) => CosaVivo(
    id: m['id'] as String,
    nombre: m['nombre'] as String? ?? '',
    vivo: m['vivo'] as bool,
    bien: m['bien'] as String? ?? '',
    mal: m['mal'] as String? ?? '',
    curiosidad: m['curiosidad'] as String? ?? '',
    resultados: {
      for (final MapEntry(:key, :value)
          in (m['resultados'] as Map<String, dynamic>).entries)
        key: ResultadoPrueba.desdeMapa(value as Map<String, dynamic>),
    },
    porque: m['porque'] == null
        ? null
        : PreguntaExtra.desdeMapa(m['porque'] as Map<String, dynamic>),
  );
}

/// Difícil: una muestra para mirar al microscopio.
class MuestraVivo {
  const MuestraVivo({
    required this.id,
    required this.nombre,
    required this.celulas,
    required this.nucleo,
    required this.cloroplastos,
    required this.alimento,
    required this.reino,
    required this.bien,
    required this.mal,
    required this.curiosidad,
  });

  final String id;
  final String nombre;

  /// `ninguna`, `una` o `muchas`.
  final String celulas;
  final bool nucleo;
  final bool cloroplastos;

  /// `fabrica`, `come`, `absorbe` o vacío si no se alimenta.
  final String alimento;
  final String reino;
  final String bien;
  final String mal;
  final String curiosidad;

  factory MuestraVivo.desdeMapa(Map<String, dynamic> m) => MuestraVivo(
    id: m['id'] as String,
    nombre: m['nombre'] as String? ?? '',
    celulas: m['celulas'] as String,
    nucleo: m['nucleo'] as bool? ?? false,
    cloroplastos: m['cloroplastos'] as bool? ?? false,
    alimento: m['alimento'] as String? ?? '',
    reino: m['reino'] as String,
    bien: m['bien'] as String? ?? '',
    mal: m['mal'] as String? ?? '',
    curiosidad: m['curiosidad'] as String? ?? '',
  );
}

class NivelVivo {
  const NivelVivo({
    required this.id,
    required this.nombre,
    required this.curso,
    required this.resumen,
    required this.intro,
    required this.despedida,
    this.pruebas = const [],
    this.cosas = const [],
    this.reinos = const [],
    this.muestras = const [],
  });

  final String id;
  final String nombre;
  final String curso;
  final String resumen;
  final String intro;
  final String despedida;
  final List<String> pruebas;
  final List<CosaVivo> cosas;
  final List<Opcion> reinos;
  final List<MuestraVivo> muestras;

  bool get esReinos => muestras.isNotEmpty;

  factory NivelVivo.desdeMapa(Map<String, dynamic> m) {
    List<T> lista<T>(String clave, T Function(Map<String, dynamic>) crear) =>
        (m[clave] as List? ?? [])
            .cast<Map<String, dynamic>>()
            .map(crear)
            .toList();
    return NivelVivo(
      id: m['id'] as String,
      nombre: m['nombre'] as String? ?? '',
      curso: m['curso'] as String? ?? '',
      resumen: m['resumen'] as String? ?? '',
      intro: m['intro'] as String? ?? '',
      despedida: m['despedida'] as String? ?? '',
      pruebas: (m['pruebas'] as List? ?? []).cast<String>(),
      cosas: lista('cosas', CosaVivo.desdeMapa),
      reinos: lista('reinos', Opcion.desdeMapa),
      muestras: lista('muestras', MuestraVivo.desdeMapa),
    );
  }
}

class Vivo {
  Vivo({required this.pruebas, required this.niveles}) {
    _comprobar();
  }

  final List<PruebaVivo> pruebas;
  final List<NivelVivo> niveles;

  PruebaVivo prueba(String id) => pruebas.firstWhere((p) => p.id == id);

  factory Vivo.desdeMapa(Map<String, dynamic> m) => Vivo(
    pruebas: (m['pruebas'] as List)
        .cast<Map<String, dynamic>>()
        .map(PruebaVivo.desdeMapa)
        .toList(),
    niveles: (m['niveles'] as List)
        .cast<Map<String, dynamic>>()
        .map(NivelVivo.desdeMapa)
        .toList(),
  );

  void _comprobar() {
    void exigir(bool condicion, String que) {
      if (!condicion) throw ArgumentError('¿Vivo o no vivo?: $que.');
    }

    exigir(
      niveles.map((n) => n.id).join(',') == 'facil,medio,dificil',
      'hacen falta Fácil, Medio y Difícil',
    );
    final idsPruebas = {for (final p in pruebas) p.id};
    for (final nivel in niveles) {
      exigir(
        nivel.nombre.isNotEmpty &&
            nivel.intro.isNotEmpty &&
            nivel.despedida.isNotEmpty,
        'al nivel ${nivel.id} le faltan textos',
      );
      if (nivel.esReinos) {
        final reinos = {for (final r in nivel.reinos) r.id};
        exigir(reinos.length == 6, 'Difícil necesita seis opciones');
        for (final m in nivel.muestras) {
          exigir(reinos.contains(m.reino), 'reino de ${m.id}');
          exigir(m.bien.isNotEmpty && m.mal.isNotEmpty, 'frases de ${m.id}');
          exigir(
            const {'ninguna', 'una', 'muchas'}.contains(m.celulas) &&
                const {'fabrica', 'come', 'absorbe', ''}.contains(m.alimento),
            'observaciones de ${m.id}',
          );
          // Sin células no hay ser vivo, y al revés.
          exigir(
            (m.celulas == 'ninguna') == (m.reino == 'no-vivo'),
            'células de ${m.id}',
          );
        }
        // Cada reino sale en alguna muestra.
        exigir(
          reinos.every((r) => nivel.muestras.any((m) => m.reino == r)),
          'algún reino no tiene muestra',
        );
        continue;
      }
      exigir(nivel.pruebas.every(idsPruebas.contains), 'pruebas de ${nivel.id}');
      exigir(nivel.cosas.any((c) => c.vivo), 'falta algo vivo');
      exigir(nivel.cosas.any((c) => !c.vivo), 'falta algo no vivo');
      for (final c in nivel.cosas) {
        exigir(c.bien.isNotEmpty && c.mal.isNotEmpty, 'frases de ${c.id}');
        exigir(
          nivel.pruebas.every(
            (p) =>
                const {'si', 'no', 'parece'}.contains(c.resultados[p]?.valor) &&
                c.resultados[p]!.frase.isNotEmpty,
          ),
          'resultados de ${c.id}',
        );
        final porque = c.porque;
        if (porque != null) {
          exigir(
            porque.opciones.any((o) => o.id == porque.respuesta) &&
                porque.opciones.every(
                  (o) => (porque.frases[o.id] ?? '').isNotEmpty,
                ),
            'el porqué de ${c.id}',
          );
        }
      }
    }
  }
}
