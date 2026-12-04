// Datos de «Las defensas del cuerpo» (id `cuidados`, que se conserva para no
// perder el progreso guardado).
//
// Cada nivel es una serie de retos de tipos distintos:
//
// - Fácil: buscar microbios con la lupa (`buscar`), lavarse las manos
//   (`lavar`) y decidir qué hacer al estornudar (`elegir`).
// - Medio: una herida en la rodilla. Limpiarla (`elegir`), cerrarla con
//   plaquetas (`taponar`), cazar los microbios que han entrado (`cazar`) y
//   qué hacer con la costra (`elegir`). Y una emergencia (`emergencia`):
//   proteger, avisar y socorrer en orden, marcar el 112 y qué decir.
// - Difícil: una gripe en clase. Predecir cuántos enferman (`predecir`),
//   elegir medidas (`medidas`), poner vacunas (`vacunas`) y qué hace una
//   vacuna (`elegir`).

/// Algo que se toca en la escena: un objeto con o sin microbios, una pieza
/// de la sangre o una célula.
class ObjetoDefensa {
  const ObjetoDefensa({
    required this.id,
    required this.nombre,
    required this.correcto,
    required this.frase,
    this.x = 0,
    this.y = 0,
  });

  final String id;
  final String nombre;

  /// Si es lo que se busca: tiene microbios, cierra la herida o es un
  /// microbio que hay que cazar.
  final bool correcto;

  /// Lo que dice Natu al tocarlo.
  final String frase;

  /// Posición en la escena, de 0 a 1.
  final double x;
  final double y;

  factory ObjetoDefensa.desdeMapa(Map<String, dynamic> m) => ObjetoDefensa(
    id: m['id'] as String,
    nombre: m['nombre'] as String? ?? '',
    correcto: m['correcto'] as bool? ?? false,
    frase: m['frase'] as String? ?? '',
    x: (m['x'] as num? ?? 0).toDouble(),
    y: (m['y'] as num? ?? 0).toDouble(),
  );
}

/// Una respuesta, una herramienta para lavarse o una predicción.
class OpcionDefensa {
  const OpcionDefensa({
    required this.id,
    required this.nombre,
    required this.correcta,
    required this.frase,
    this.quita = 0,
    this.aviso = '',
  });

  final String id;
  final String nombre;
  final bool correcta;

  /// Lo que pasa al elegirla.
  final String frase;

  /// En una emergencia: lo que dice Natu si se toca este paso antes de
  /// tiempo.
  final String aviso;

  /// Al lavarse, qué parte de los microbios llega a quitar (de 0 a 1).
  final double quita;

  factory OpcionDefensa.desdeMapa(Map<String, dynamic> m) => OpcionDefensa(
    id: m['id'] as String,
    nombre: m['nombre'] as String? ?? '',
    correcta: m['correcta'] as bool? ?? false,
    frase: m['frase'] as String? ?? '',
    quita: (m['quita'] as num? ?? 0).toDouble(),
    aviso: m['aviso'] as String? ?? '',
  );
}

/// Una medida contra el contagio. Las que no sirven tienen factor 1.
class MedidaContagio {
  const MedidaContagio({
    required this.id,
    required this.nombre,
    required this.frase,
    this.factor = 1,
    this.casa = false,
  });

  final String id;
  final String nombre;

  /// Por qué sirve o por qué no.
  final String frase;

  /// Cuánto queda de la fuerza del contagio con esta medida.
  final double factor;

  /// Quedarse en casa: los enfermos contagian menos días.
  final bool casa;

  bool get sirve => factor < 1 || casa;

  factory MedidaContagio.desdeMapa(Map<String, dynamic> m) => MedidaContagio(
    id: m['id'] as String,
    nombre: m['nombre'] as String? ?? '',
    frase: m['frase'] as String? ?? '',
    factor: (m['factor'] as num? ?? 1).toDouble(),
    casa: m['casa'] as bool? ?? false,
  );
}

/// Una clase con sus mesas en filas y columnas. Cada alumno aguanta más o
/// menos antes de contagiarse ([umbrales]).
class ClaseContagio {
  const ClaseContagio({
    required this.filas,
    required this.columnas,
    required this.umbrales,
    required this.cero,
    this.dias = 14,
    this.diasContagio = 5,
    this.diasContagioCasa = 2,
    this.diagonal = .5,
  });

  final int filas;
  final int columnas;
  final List<double> umbrales;

  /// La mesa por donde llega el microbio.
  final int cero;
  final int dias;

  /// Cuántos días contagia un enfermo que sigue viniendo a clase.
  final int diasContagio;

  /// Cuántos si se queda en casa en cuanto se encuentra mal.
  final int diasContagioCasa;

  /// Cuánto contagia una mesa en diagonal comparada con una de al lado.
  final double diagonal;

  int get total => filas * columnas;

  factory ClaseContagio.desdeMapa(Map<String, dynamic> m) => ClaseContagio(
    filas: m['filas'] as int,
    columnas: m['columnas'] as int,
    umbrales: (m['umbrales'] as List)
        .map((u) => (u as num).toDouble())
        .toList(),
    cero: m['cero'] as int,
    dias: m['dias'] as int? ?? 14,
    diasContagio: m['diasContagio'] as int? ?? 5,
    diasContagioCasa: m['diasContagioCasa'] as int? ?? 2,
    diagonal: (m['diagonal'] as num? ?? .5).toDouble(),
  );
}

class RetoDefensa {
  const RetoDefensa({
    required this.id,
    required this.tipo,
    required this.intro,
    required this.bien,
    required this.mal,
    this.escena,
    this.objetos = const [],
    this.opciones = const [],
    this.frotes = 5,
    this.huecos = 3,
    this.medidas = const [],
    this.maxMedidas = 3,
    this.vacunas = 0,
    this.meta = 0,
    this.pasos = const [],
    this.numero = '',
    this.numeroMal = '',
    this.numeroPista = '',
    this.pregunta = '',
  });

  final String id;

  /// `buscar`, `lavar`, `elegir`, `taponar`, `cazar`, `predecir`, `medidas`
  /// o `vacunas`.
  final String tipo;

  /// Lo que pide Natu.
  final String intro;

  /// Al completar el reto.
  final String bien;

  /// Pista general si no sale, sin dar la respuesta.
  final String mal;

  /// Dibujo que acompaña a una pregunta (`estornudo`, `herida`, `costra`,
  /// `vacuna`…).
  final String? escena;

  final List<ObjetoDefensa> objetos;
  final List<OpcionDefensa> opciones;

  /// Al lavarse: cuántas veces hay que frotar.
  final int frotes;

  /// Al taponar: cuántas piezas cierran la herida.
  final int huecos;

  final List<MedidaContagio> medidas;
  final int maxMedidas;
  final int vacunas;

  /// En el contagio: cuántos enfermos como mucho.
  final int meta;

  /// En una emergencia: lo que hay que hacer, en orden.
  final List<OpcionDefensa> pasos;

  /// El teléfono al que se llama.
  final String numero;

  /// Lo que dice Natu al marcar otro número, y la pista a la segunda.
  final String numeroMal;
  final String numeroPista;

  /// Lo que se pregunta durante la llamada (las respuestas son [opciones]).
  final String pregunta;

  static const tipos = {
    'buscar',
    'lavar',
    'elegir',
    'taponar',
    'cazar',
    'predecir',
    'medidas',
    'vacunas',
    'emergencia',
  };

  bool get esContagio =>
      const {'predecir', 'medidas', 'vacunas'}.contains(tipo);

  factory RetoDefensa.desdeMapa(Map<String, dynamic> m) => RetoDefensa(
    id: m['id'] as String,
    tipo: m['tipo'] as String,
    intro: m['intro'] as String? ?? '',
    bien: m['bien'] as String? ?? '',
    mal: m['mal'] as String? ?? '',
    escena: m['escena'] as String?,
    objetos: (m['objetos'] as List? ?? [])
        .cast<Map<String, dynamic>>()
        .map(ObjetoDefensa.desdeMapa)
        .toList(),
    opciones: (m['opciones'] as List? ?? [])
        .cast<Map<String, dynamic>>()
        .map(OpcionDefensa.desdeMapa)
        .toList(),
    frotes: m['frotes'] as int? ?? 5,
    huecos: m['huecos'] as int? ?? 3,
    medidas: (m['medidas'] as List? ?? [])
        .cast<Map<String, dynamic>>()
        .map(MedidaContagio.desdeMapa)
        .toList(),
    maxMedidas: m['maxMedidas'] as int? ?? 3,
    vacunas: m['vacunas'] as int? ?? 0,
    meta: m['meta'] as int? ?? 0,
    pasos: (m['pasos'] as List? ?? [])
        .cast<Map<String, dynamic>>()
        .map(OpcionDefensa.desdeMapa)
        .toList(),
    numero: m['numero'] as String? ?? '',
    numeroMal: m['numeroMal'] as String? ?? '',
    numeroPista: m['numeroPista'] as String? ?? '',
    pregunta: m['pregunta'] as String? ?? '',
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
    required this.retos,
    this.clase,
  });

  final String id;
  final String nombre;
  final String curso;
  final String resumen;
  final String intro;
  final String despedida;
  final List<RetoDefensa> retos;

  /// La clase de los retos de contagio.
  final ClaseContagio? clase;

  factory NivelCuidados.desdeMapa(Map<String, dynamic> m) => NivelCuidados(
    id: m['id'] as String,
    nombre: m['nombre'] as String? ?? '',
    curso: m['curso'] as String? ?? '',
    resumen: m['resumen'] as String? ?? '',
    intro: m['intro'] as String? ?? '',
    despedida: m['despedida'] as String? ?? '',
    retos: (m['retos'] as List? ?? [])
        .cast<Map<String, dynamic>>()
        .map(RetoDefensa.desdeMapa)
        .toList(),
    clase: m['clase'] == null
        ? null
        : ClaseContagio.desdeMapa(m['clase'] as Map<String, dynamic>),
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
      if (!condicion) throw ArgumentError('Las defensas del cuerpo: $que.');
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
      exigir(nivel.retos.length >= 3, 'pocos retos en ${nivel.id}');
      final ids = <String>{};
      for (final r in nivel.retos) {
        final donde = '${r.id} de ${nivel.id}';
        exigir(ids.add(r.id), '$donde está repetido');
        exigir(RetoDefensa.tipos.contains(r.tipo), 'tipo de $donde');
        exigir(
          r.intro.isNotEmpty && r.bien.isNotEmpty && r.mal.isNotEmpty,
          'textos de $donde',
        );
        switch (r.tipo) {
          case 'buscar' || 'cazar' || 'taponar':
            exigir(
              r.objetos.where((o) => o.correcto).isNotEmpty &&
                  r.objetos.where((o) => !o.correcto).isNotEmpty &&
                  r.objetos.every((o) => o.frase.isNotEmpty),
              'objetos de $donde',
            );
          case 'lavar':
            exigir(
              r.opciones.any((o) => o.quita >= 1) &&
                  r.opciones.any((o) => o.quita < 1) &&
                  r.frotes > 0,
              'herramientas de $donde',
            );
          case 'emergencia':
            exigir(
              r.pasos.length >= 2 &&
                  r.pasos.every(
                    (o) => o.frase.isNotEmpty && o.aviso.isNotEmpty,
                  ),
              'pasos de $donde',
            );
            exigir(
              RegExp(r'^[0-9]{3,}$').hasMatch(r.numero) &&
                  r.numeroMal.isNotEmpty &&
                  r.numeroPista.isNotEmpty,
              'teléfono de $donde',
            );
            exigir(
              r.pregunta.isNotEmpty &&
                  r.opciones.where((o) => o.correcta).length == 1 &&
                  r.opciones.length >= 2 &&
                  r.opciones.every((o) => o.frase.isNotEmpty),
              'llamada de $donde',
            );
          case 'elegir' || 'predecir':
            exigir(
              r.opciones.where((o) => o.correcta).length == 1 &&
                  r.opciones.length >= 2 &&
                  r.opciones.every((o) => o.frase.isNotEmpty),
              'opciones de $donde',
            );
          case 'medidas':
            exigir(
              r.medidas.where((m) => m.sirve).length >= r.maxMedidas &&
                  r.medidas.any((m) => !m.sirve),
              'medidas de $donde',
            );
        }
        if (r.esContagio) {
          final clase = nivel.clase;
          exigir(
            clase != null && clase.umbrales.length == clase.total,
            'clase de ${nivel.id}',
          );
        }
      }
    }
  }
}
