// Datos de «Monta el ecosistema», un claro del bosque que se monta y se ve
// funcionar:
//
// - Fácil: llegan seres vivos y cada uno muestra lo que le falta.
// - Medio: se dibujan las flechas de quién se come a quién.
// - Difícil: se predice qué le pasa a cada especie tras un suceso y se ve.

/// Un ser vivo (o parte de uno, como las bellotas) del claro.
class SerClaro {
  const SerClaro({
    required this.id,
    required this.nombre,
    required this.dibujo,
    required this.come,
    required this.papel,
  });

  final String id;
  final String nombre;

  /// Su lugar en la cadena: `productor`, `primario` (consumidor primario),
  /// `secundario` (consumidor secundario), `descomponedor` o `restos`. Se
  /// descubre en la red al acertar una flecha suya. Se usa el lugar en la
  /// cadena y no la dieta porque muchos animales, como el zorro o el ratón,
  /// no son solo carnívoros ni solo herbívoros.
  final String papel;

  /// Id del dibujo: `animal:<id>`, `juego:<id>` o uno propio del claro.
  final String dibujo;

  /// Qué come, para explicar una flecha equivocada que llega a él.
  final String come;

  factory SerClaro.desdeMapa(Map<String, dynamic> m) => SerClaro(
    id: m['id'] as String,
    nombre: m['nombre'] as String? ?? '',
    dibujo: m['dibujo'] as String? ?? '',
    come: m['come'] as String? ?? '',
    papel: m['papel'] as String? ?? '',
  );
}

/// Algo que se puede llevar al claro: luz, agua, comida o refugio.
class RecursoClaro {
  const RecursoClaro({required this.id, required this.nombre, this.mal = ''});

  final String id;
  final String nombre;

  /// Si no le sirve a ningún ser vivo, por qué.
  final String mal;

  factory RecursoClaro.desdeMapa(Map<String, dynamic> m) => RecursoClaro(
    id: m['id'] as String,
    nombre: m['nombre'] as String? ?? '',
    mal: m['mal'] as String? ?? '',
  );
}

class NecesidadClaro {
  const NecesidadClaro({required this.recurso, required this.bien});

  final String recurso;
  final String bien;

  factory NecesidadClaro.desdeMapa(Map<String, dynamic> m) => NecesidadClaro(
    recurso: m['recurso'] as String,
    bien: m['bien'] as String? ?? '',
  );
}

/// Fácil: un ser vivo llega al claro con lo que le falta.
class VisitaClaro {
  const VisitaClaro({
    required this.ser,
    required this.llegada,
    required this.pista,
    required this.necesidades,
  });

  final String ser;

  /// Cómo llega: lo que se ve, sin decir lo que necesita.
  final String llegada;

  /// Ayuda cuando se le da algo que no le sirve.
  final String pista;
  final List<NecesidadClaro> necesidades;

  factory VisitaClaro.desdeMapa(Map<String, dynamic> m) => VisitaClaro(
    ser: m['ser'] as String,
    llegada: m['llegada'] as String? ?? '',
    pista: m['pista'] as String? ?? '',
    necesidades: (m['necesidades'] as List? ?? [])
        .cast<Map<String, dynamic>>()
        .map(NecesidadClaro.desdeMapa)
        .toList(),
  );
}

/// Medio: un ser vivo colocado en el claro, de 0 a 1.
class NodoClaro {
  const NodoClaro({required this.ser, required this.x, required this.y});

  final String ser;
  final double x;
  final double y;

  factory NodoClaro.desdeMapa(Map<String, dynamic> m) => NodoClaro(
    ser: m['ser'] as String,
    x: (m['x'] as num).toDouble(),
    y: (m['y'] as num).toDouble(),
  );
}

/// Medio: una flecha que va del alimento a quien se lo come.
class RelacionClaro {
  const RelacionClaro({
    required this.de,
    required this.a,
    required this.bien,
    this.necesaria = true,
  });

  final String de;
  final String a;
  final String bien;

  /// Las que no son necesarias también son ciertas y se aceptan, pero no
  /// hace falta dibujarlas para terminar: una red real tiene muchas más.
  final bool necesaria;

  factory RelacionClaro.desdeMapa(Map<String, dynamic> m) => RelacionClaro(
    de: m['de'] as String,
    a: m['a'] as String,
    bien: m['bien'] as String? ?? '',
    necesaria: m['necesaria'] as bool? ?? true,
  );
}

/// Difícil: una predicción sobre una especie después de un suceso.
class PrediccionClaro {
  const PrediccionClaro({
    required this.ser,
    required this.respuesta,
    required this.bien,
    required this.mal,
  });

  final String ser;

  /// `sube`, `igual` o `baja`.
  final String respuesta;
  final String bien;
  final String mal;

  factory PrediccionClaro.desdeMapa(Map<String, dynamic> m) => PrediccionClaro(
    ser: m['ser'] as String,
    respuesta: m['respuesta'] as String,
    bien: m['bien'] as String? ?? '',
    mal: m['mal'] as String? ?? '',
  );
}

/// Difícil: algo que cambia en el claro y que la simulación hace avanzar.
class SucesoClaro {
  const SucesoClaro({
    required this.id,
    required this.nombre,
    required this.descripcion,
    required this.predicciones,
    required this.conclusion,
    this.lluvia = 1,
    this.duracion = 8,
    this.conejos = 1,
    this.zorros = 1,
    this.invasores = 0,
  });

  final String id;
  final String nombre;
  final String descripcion;
  final List<PrediccionClaro> predicciones;
  final String conclusion;

  /// Cuánto llueve respecto a un año normal (1).
  final double lluvia;

  /// Cuántas estaciones dura ese cambio de lluvia; después llueve como
  /// siempre. «Un año de sequía» dura cuatro.
  final int duracion;

  /// Si en la estación [i] (de 0 a 7) sigue la sequía.
  bool sequiaEn(int i) => lluvia < 1 && i < duracion;

  /// Por cuánto se multiplican al empezar los conejos y los zorros.
  final double conejos;
  final double zorros;

  /// Cuántos visones americanos llegan al claro (una especie invasora que
  /// caza conejos y a la que aquí nadie caza). 0 si no llegan.
  final double invasores;

  bool get conInvasora => invasores > 0;

  /// El eslabón por el que entra el cambio en la cadena.
  String get afecta => conInvasora
      ? 'vison'
      : lluvia != 1
      ? 'hierba'
      : conejos != 1
      ? 'conejo'
      : 'zorro';

  factory SucesoClaro.desdeMapa(Map<String, dynamic> m) => SucesoClaro(
    id: m['id'] as String,
    nombre: m['nombre'] as String? ?? '',
    descripcion: m['descripcion'] as String? ?? '',
    conclusion: m['conclusion'] as String? ?? '',
    lluvia: (m['lluvia'] as num? ?? 1).toDouble(),
    duracion: (m['duracion'] as num? ?? 8).toInt(),
    conejos: (m['conejos'] as num? ?? 1).toDouble(),
    zorros: (m['zorros'] as num? ?? 1).toDouble(),
    invasores: (m['invasores'] as num? ?? 0).toDouble(),
    predicciones: (m['predicciones'] as List? ?? [])
        .cast<Map<String, dynamic>>()
        .map(PrediccionClaro.desdeMapa)
        .toList(),
  );
}

class NivelEcosistema {
  const NivelEcosistema({
    required this.id,
    required this.nombre,
    required this.curso,
    required this.resumen,
    required this.intro,
    required this.despedida,
    this.recursos = const [],
    this.visitas = const [],
    this.nodos = const [],
    this.relaciones = const [],
    this.sucesos = const [],
  });

  final String id;
  final String nombre;
  final String curso;
  final String resumen;
  final String intro;
  final String despedida;

  final List<RecursoClaro> recursos;
  final List<VisitaClaro> visitas;
  final List<NodoClaro> nodos;
  final List<RelacionClaro> relaciones;
  final List<SucesoClaro> sucesos;

  bool get esNecesidades => visitas.isNotEmpty;
  bool get esRed => relaciones.isNotEmpty;
  bool get esEquilibrio => sucesos.isNotEmpty;

  factory NivelEcosistema.desdeMapa(Map<String, dynamic> m) {
    List<T> lista<T>(String clave, T Function(Map<String, dynamic>) crear) =>
        (m[clave] as List? ?? [])
            .cast<Map<String, dynamic>>()
            .map(crear)
            .toList();
    return NivelEcosistema(
      id: m['id'] as String,
      nombre: m['nombre'] as String? ?? '',
      curso: m['curso'] as String? ?? '',
      resumen: m['resumen'] as String? ?? '',
      intro: m['intro'] as String? ?? '',
      despedida: m['despedida'] as String? ?? '',
      recursos: lista('recursos', RecursoClaro.desdeMapa),
      visitas: lista('visitas', VisitaClaro.desdeMapa),
      nodos: lista('nodos', NodoClaro.desdeMapa),
      relaciones: lista('relaciones', RelacionClaro.desdeMapa),
      sucesos: lista('sucesos', SucesoClaro.desdeMapa),
    );
  }
}

class Ecosistema {
  Ecosistema({required this.seres, required this.niveles}) {
    _comprobar();
  }

  final List<SerClaro> seres;
  final List<NivelEcosistema> niveles;

  SerClaro ser(String id) => seres.firstWhere(
    (s) => s.id == id,
    orElse: () => throw ArgumentError('El ser $id no está en el claro.'),
  );

  factory Ecosistema.desdeMapa(Map<String, dynamic> m) => Ecosistema(
    seres: (m['seres'] as List)
        .cast<Map<String, dynamic>>()
        .map(SerClaro.desdeMapa)
        .toList(),
    niveles: (m['niveles'] as List)
        .cast<Map<String, dynamic>>()
        .map(NivelEcosistema.desdeMapa)
        .toList(),
  );

  void _comprobar() {
    final ids = {for (final s in seres) s.id};
    if (ids.length != seres.length ||
        niveles.map((n) => n.id).join(',') != 'facil,medio,dificil') {
      throw ArgumentError(
        'El ecosistema necesita seres únicos y tres niveles.',
      );
    }
    void exigir(bool condicion, String que) {
      if (!condicion) throw ArgumentError('Ecosistema: $que.');
    }

    final facil = niveles[0], medio = niveles[1], dificil = niveles[2];
    exigir(facil.esNecesidades, 'Fácil necesita visitas');
    exigir(medio.esRed, 'Medio necesita relaciones');
    exigir(dificil.esEquilibrio, 'Difícil necesita sucesos');
    for (final nivel in niveles) {
      exigir(
        nivel.nombre.isNotEmpty &&
            nivel.curso.isNotEmpty &&
            nivel.intro.isNotEmpty &&
            nivel.despedida.isNotEmpty,
        'al nivel ${nivel.id} le faltan textos',
      );
    }

    final recursos = {for (final r in facil.recursos) r.id};
    final usados = <String>{};
    for (final visita in facil.visitas) {
      exigir(ids.contains(visita.ser), 'falta el ser ${visita.ser}');
      exigir(
        visita.llegada.isNotEmpty &&
            visita.pista.isNotEmpty &&
            visita.necesidades.isNotEmpty,
        'la visita de ${visita.ser} está incompleta',
      );
      for (final n in visita.necesidades) {
        exigir(recursos.contains(n.recurso), 'falta el recurso ${n.recurso}');
        exigir(n.bien.isNotEmpty, 'falta la explicación de ${n.recurso}');
        usados.add(n.recurso);
      }
    }
    // Lo que no le sirve a nadie tiene que explicar por qué.
    for (final r in facil.recursos.where((r) => !usados.contains(r.id))) {
      exigir(
        r.mal.isNotEmpty,
        'el recurso ${r.id} no explica por qué no sirve',
      );
    }
    exigir(usados.length < recursos.length, 'falta un recurso que no sirva');

    final nodos = {for (final n in medio.nodos) n.ser};
    for (final n in medio.nodos) {
      exigir(ids.contains(n.ser), 'falta el ser ${n.ser}');
      exigir(n.x >= 0 && n.x <= 1 && n.y >= 0 && n.y <= 1, 'nodo fuera');
      exigir(ser(n.ser).come.isNotEmpty, 'no se sabe qué come ${n.ser}');
      exigir(
        const {
          'productor',
          'primario',
          'secundario',
          'descomponedor',
          'restos',
        }.contains(ser(n.ser).papel),
        'falta el papel de ${n.ser}',
      );
    }
    for (final r in medio.relaciones) {
      exigir(
        nodos.contains(r.de) && nodos.contains(r.a) && r.bien.isNotEmpty,
        'la relación ${r.de}→${r.a} está incompleta',
      );
    }

    for (final s in dificil.sucesos) {
      exigir(
        !s.conInvasora || ids.contains('vison'),
        'falta el ser vison para ${s.id}',
      );
      exigir(
        s.nombre.isNotEmpty &&
            s.descripcion.isNotEmpty &&
            s.conclusion.isNotEmpty &&
            s.predicciones.isNotEmpty,
        'el suceso ${s.id} está incompleto',
      );
      for (final p in s.predicciones) {
        exigir(
          const {'hierba', 'conejo', 'zorro'}.contains(p.ser) &&
              const {'sube', 'igual', 'baja'}.contains(p.respuesta) &&
              p.bien.isNotEmpty &&
              p.mal.isNotEmpty,
          'la predicción de ${p.ser} en ${s.id} está incompleta',
        );
      }
    }
  }
}
