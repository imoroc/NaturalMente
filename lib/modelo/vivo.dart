import 'package:naturalmente/modelo/actividad.dart';

// Datos de «¿Vivo o no vivo?», un detective de la vida:
//
// - Fácil: un parque en el que se hace pasar el tiempo. Lo vivo cambia
//   (crece, tiene crías, brota) y se toca para encontrarlo; lo que no está
//   vivo sigue igual o cambia por otra causa (el viento, el sol).
// - Medio: casos que despistan con su ficha de funciones vitales.
// - Difícil: muestras al microscopio para clasificar en los cinco reinos o
//   como no vivas.

/// Fácil: algo del parque.
class ElementoParque {
  const ElementoParque({
    required this.id,
    required this.nombre,
    required this.vivo,
    required this.x,
    required this.y,
    required this.cambio,
    required this.frase,
  });

  final String id;
  final String nombre;
  final bool vivo;

  /// Posición en la escena, de 0 a 1.
  final double x;
  final double y;

  /// Qué le pasa al avanzar el tiempo: `crece`, `crias`, `huevos`, `brota`,
  /// `mas` (salen más), `evapora`, `viento` o `nada`.
  final String cambio;

  /// Lo que explica Natu al tocarlo: por qué está vivo o por qué no.
  final String frase;

  factory ElementoParque.desdeMapa(Map<String, dynamic> m) {
    final vivo = m['vivo'] as bool;
    return ElementoParque(
      id: m['id'] as String,
      nombre: m['nombre'] as String? ?? '',
      vivo: vivo,
      x: (m['x'] as num).toDouble(),
      y: (m['y'] as num).toDouble(),
      cambio: m['cambio'] as String? ?? 'nada',
      frase: (vivo ? m['bien'] : m['mal']) as String? ?? '',
    );
  }
}

/// Medio: una de las cuatro filas de la ficha.
class FuncionVital {
  const FuncionVital({required this.id, required this.nombre});

  final String id;
  final String nombre;

  factory FuncionVital.desdeMapa(Map<String, dynamic> m) =>
      FuncionVital(id: m['id'] as String, nombre: m['nombre'] as String? ?? '');
}

/// Medio: un caso que despista. Un ser vivo cumple todas las funciones
/// vitales y tiene células; lo que no está vivo no cumple ninguna, aunque
/// parezca que sí.
class CasoVivo {
  const CasoVivo({
    required this.id,
    required this.nombre,
    required this.vivo,
    required this.observacion,
    required this.bien,
    required this.mal,
    required this.funciones,
  });

  final String id;
  final String nombre;
  final bool vivo;

  /// Lo que se observa, sin decir si está vivo.
  final String observacion;
  final String bien;
  final String mal;

  /// Por qué cumple (o no) cada función.
  final Map<String, String> funciones;

  factory CasoVivo.desdeMapa(Map<String, dynamic> m) => CasoVivo(
    id: m['id'] as String,
    nombre: m['nombre'] as String? ?? '',
    vivo: m['vivo'] as bool,
    observacion: m['observacion'] as String? ?? '',
    bien: m['bien'] as String? ?? '',
    mal: m['mal'] as String? ?? '',
    funciones: (m['funciones'] as Map<String, dynamic>).cast<String, String>(),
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

  /// Dónde queda nítida, para que cada muestra haya que enfocarla.
  double get enfoque => .25 + (id.codeUnits.fold(0, (a, b) => a + b) % 50) / 100;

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
    this.elementos = const [],
    this.funciones = const [],
    this.casos = const [],
    this.reinos = const [],
    this.muestras = const [],
  });

  final String id;
  final String nombre;
  final String curso;
  final String resumen;
  final String intro;
  final String despedida;
  final List<ElementoParque> elementos;
  final List<FuncionVital> funciones;
  final List<CasoVivo> casos;
  final List<Opcion> reinos;
  final List<MuestraVivo> muestras;

  bool get esParque => elementos.isNotEmpty;
  bool get esFicha => casos.isNotEmpty;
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
      elementos: lista('elementos', ElementoParque.desdeMapa),
      funciones: lista('funciones', FuncionVital.desdeMapa),
      casos: lista('casos', CasoVivo.desdeMapa),
      reinos: lista('reinos', Opcion.desdeMapa),
      muestras: lista('muestras', MuestraVivo.desdeMapa),
    );
  }
}

class Vivo {
  Vivo({required this.niveles}) {
    _comprobar();
  }

  final List<NivelVivo> niveles;

  factory Vivo.desdeMapa(Map<String, dynamic> m) => Vivo(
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
    for (final nivel in niveles) {
      exigir(
        nivel.nombre.isNotEmpty &&
            nivel.intro.isNotEmpty &&
            nivel.despedida.isNotEmpty,
        'al nivel ${nivel.id} le faltan textos',
      );
    }
    final parque = niveles[0], ficha = niveles[1], reinos = niveles[2];
    exigir(parque.esParque && ficha.esFicha && reinos.esReinos, 'tipos de nivel');

    exigir(parque.elementos.any((e) => e.vivo), 'el parque necesita algo vivo');
    exigir(parque.elementos.any((e) => !e.vivo), 'y algo que no lo esté');
    for (final e in parque.elementos) {
      exigir(
        e.frase.isNotEmpty &&
            e.x >= 0 &&
            e.x <= 1 &&
            e.y >= 0 &&
            e.y <= 1 &&
            const {
              'crece',
              'crias',
              'huevos',
              'brota',
              'mas',
              'evapora',
              'viento',
              'nada',
            }.contains(e.cambio),
        'el elemento ${e.id}',
      );
      // Lo vivo cambia con el tiempo; lo que no está vivo puede cambiar,
      // pero no como un ser vivo.
      exigir(
        e.vivo == const {'crece', 'crias', 'huevos', 'brota', 'mas'}.contains(e.cambio),
        'el cambio de ${e.id}',
      );
    }

    final funciones = {for (final f in ficha.funciones) f.id};
    exigir(
      funciones.containsAll(const ['nutricion', 'relacion', 'reproduccion', 'celulas']),
      'la ficha necesita las cuatro filas',
    );
    for (final c in ficha.casos) {
      exigir(
        c.observacion.isNotEmpty &&
            c.bien.isNotEmpty &&
            c.mal.isNotEmpty &&
            funciones.every((f) => (c.funciones[f] ?? '').isNotEmpty),
        'el caso ${c.id}',
      );
    }

    final ids = {for (final r in reinos.reinos) r.id};
    exigir(ids.length == 6, 'Difícil necesita seis opciones');
    for (final m in reinos.muestras) {
      exigir(ids.contains(m.reino), 'reino de ${m.id}');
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
    exigir(
      ids.every((r) => reinos.muestras.any((m) => m.reino == r)),
      'algún reino no tiene muestra',
    );
  }
}
