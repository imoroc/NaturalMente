import 'package:naturalmente/modelo/actividad.dart';

// Datos de «El viaje de la sangre»: se sigue a la sangre por el cuerpo.
//
// - Fácil: encontrar el corazón con el fonendo y predecir cómo late cuando
//   Natu duerme, anda o corre.
// - Medio: llevar un glóbulo rojo por el circuito (corazón, pulmones,
//   corazón, músculo), cargar y descargar el oxígeno y respirar con el
//   diafragma.
// - Difícil: la nutrición en equipo. La sangre recoge y deja sustancias en
//   los pulmones, el intestino, el riñón y el músculo, y en cada parada se
//   dice a qué aparato pertenece el órgano.

/// Dónde se pone el fonendo en Fácil.
const zonasFonendo = ['cabeza', 'pecho', 'barriga', 'piernas'];

/// Cómo puede latir el corazón, de más despacio a más deprisa.
const latidosCorazon = ['lento', 'normal', 'rapido'];

/// Lo que hace Natu mientras se escucha su corazón.
const actividadesNatu = {
  'dormir': 'lento',
  'andar': 'normal',
  'correr': 'rapido',
};

/// Los sitios del cuerpo por los que pasa la sangre. Cada uno tiene dibujo.
const lugaresSangre = ['corazon', 'pulmones', 'musculo', 'intestino', 'rinon'];

/// Lo que puede llevar la sangre.
const sustanciasSangre = ['o2', 'co2', 'nutrientes', 'desechos'];

/// Hacia dónde se mueve el diafragma en cada fase de la respiración.
const diafragmaEn = {'inspirar': 'abajo', 'espirar': 'arriba'};

const tiposPasoSangre = {
  'buscar',
  'ritmo',
  'ruta',
  'parada',
  'diafragma',
  'aparato',
  'pregunta',
};

/// Un paso del viaje.
///
/// - `buscar`: tocar en el cuerpo de Natu dónde se oye el corazón
///   ([respuesta] es una de [zonasFonendo]).
/// - `ritmo`: Natu hace [actividad] y se elige cómo late su corazón.
/// - `ruta`: el glóbulo rojo está en [desde] y se elige adónde va
///   ([opciones] son los destinos).
/// - `parada`: en [lugar], la sangre deja ([accion] `dejar`) o recoge
///   (`recoger`) todas las [respuestas]. Al terminar, suelta [suelta] y el
///   órgano le devuelve [devuelve].
/// - `diafragma`: Natu va a [fase] y se mueve el diafragma.
/// - `aparato`: a qué aparato pertenece [lugar].
/// - `pregunta`: una pregunta para razonar.
class PasoSangre {
  const PasoSangre({
    required this.id,
    required this.tipo,
    required this.pregunta,
    required this.bien,
    required this.mal,
    required this.pista,
    this.respuesta = '',
    this.respuestas = const [],
    this.opciones = const [],
    this.frases = const {},
    this.actividad = '',
    this.desde = '',
    this.lugar = '',
    this.accion = '',
    this.devuelve = const [],
    this.suelta = const [],
    this.fase = '',
    this.parcial = '',
  });

  final String id;
  final String tipo;
  final String pregunta;

  /// La opción buena (todos los tipos menos `parada`).
  final String respuesta;

  /// Lo que se deja o se recoge en una `parada`.
  final List<String> respuestas;

  final List<Opcion> opciones;

  /// Lo que dice Natu de una opción equivocada concreta, si no basta [mal].
  final Map<String, String> frases;

  final String actividad;
  final String desde;
  final String lugar;
  final String accion;
  final List<String> devuelve;

  /// Lo que la sangre suelta sola al recoger (el CO₂ en los pulmones).
  final List<String> suelta;
  final String fase;

  /// Lo que dice Natu cuando en una `parada` falta todavía algo.
  final String parcial;

  /// Por qué es así, al acertar.
  final String bien;

  /// Lo que dice Natu al fallar, sin dar la respuesta.
  final String mal;

  /// Se añade a partir del segundo fallo.
  final String pista;

  /// Las opciones válidas de este paso (sin contar las `parada`).
  List<String> idsOpciones(NivelSangre nivel) => switch (tipo) {
    'buscar' => zonasFonendo,
    'ritmo' => latidosCorazon,
    'diafragma' => const ['arriba', 'abajo'],
    'aparato' => [for (final a in nivel.aparatos) a.id],
    _ => [for (final o in opciones) o.id],
  };

  factory PasoSangre.desdeMapa(Map<String, dynamic> m) => PasoSangre(
    id: m['id'] as String,
    tipo: m['tipo'] as String,
    pregunta: m['pregunta'] as String? ?? '',
    respuesta: m['respuesta'] as String? ?? '',
    respuestas: (m['respuestas'] as List? ?? []).cast<String>(),
    opciones: (m['opciones'] as List? ?? [])
        .cast<Map<String, dynamic>>()
        .map(Opcion.desdeMapa)
        .toList(),
    frases: (m['frases'] as Map? ?? {}).cast<String, String>(),
    actividad: m['actividad'] as String? ?? '',
    desde: m['desde'] as String? ?? '',
    lugar: m['lugar'] as String? ?? '',
    accion: m['accion'] as String? ?? '',
    devuelve: (m['devuelve'] as List? ?? []).cast<String>(),
    suelta: (m['suelta'] as List? ?? []).cast<String>(),
    fase: m['fase'] as String? ?? '',
    parcial: m['parcial'] as String? ?? '',
    bien: m['bien'] as String? ?? '',
    mal: m['mal'] as String? ?? '',
    pista: m['pista'] as String? ?? '',
  );
}

class NivelSangre {
  const NivelSangre({
    required this.id,
    required this.nombre,
    required this.curso,
    required this.resumen,
    required this.intro,
    required this.despedida,
    required this.pasos,
    this.sustancias = const [],
    this.aparatos = const [],
    this.cargaInicial = const [],
  });

  final String id;
  final String nombre;
  final String curso;
  final String resumen;
  final String intro;
  final String despedida;

  /// Las sustancias que salen en el nivel, con su nombre.
  final List<Opcion> sustancias;

  /// Los aparatos entre los que se elige en los pasos `aparato`.
  final List<Opcion> aparatos;

  /// Lo que lleva la sangre al empezar.
  final List<String> cargaInicial;

  final List<PasoSangre> pasos;

  factory NivelSangre.desdeMapa(Map<String, dynamic> m) => NivelSangre(
    id: m['id'] as String,
    nombre: m['nombre'] as String? ?? '',
    curso: m['curso'] as String? ?? '',
    resumen: m['resumen'] as String? ?? '',
    intro: m['intro'] as String? ?? '',
    despedida: m['despedida'] as String? ?? '',
    sustancias: (m['sustancias'] as List? ?? [])
        .cast<Map<String, dynamic>>()
        .map(Opcion.desdeMapa)
        .toList(),
    aparatos: (m['aparatos'] as List? ?? [])
        .cast<Map<String, dynamic>>()
        .map(Opcion.desdeMapa)
        .toList(),
    cargaInicial: (m['cargaInicial'] as List? ?? []).cast<String>(),
    pasos: (m['pasos'] as List? ?? [])
        .cast<Map<String, dynamic>>()
        .map(PasoSangre.desdeMapa)
        .toList(),
  );
}

class Circulacion {
  Circulacion({required this.niveles}) {
    _comprobar();
  }

  final List<NivelSangre> niveles;

  factory Circulacion.desdeMapa(Map<String, dynamic> m) => Circulacion(
    niveles: (m['niveles'] as List)
        .cast<Map<String, dynamic>>()
        .map(NivelSangre.desdeMapa)
        .toList(),
  );

  void _comprobar() {
    void exigir(bool condicion, String que) {
      if (!condicion) throw ArgumentError('El viaje de la sangre: $que.');
    }

    exigir(
      niveles.map((n) => n.id).join(',') == 'facil,medio,dificil',
      'hacen falta Fácil, Medio y Difícil',
    );
    for (final nivel in niveles) {
      final n = nivel.id;
      exigir(
        nivel.nombre.isNotEmpty &&
            nivel.intro.isNotEmpty &&
            nivel.despedida.isNotEmpty &&
            nivel.resumen.isNotEmpty,
        'al nivel $n le faltan textos',
      );
      exigir(nivel.pasos.length >= 4, 'pocos pasos en $n');
      final sustancias = {for (final s in nivel.sustancias) s.id};
      exigir(
        sustancias.every(sustanciasSangre.contains),
        'sustancia desconocida en $n',
      );
      // Se sigue la carga para saber qué se puede dejar o recoger.
      final carga = {...nivel.cargaInicial};
      exigir(carga.every(sustancias.contains), 'carga inicial de $n');
      final ids = <String>{};
      for (final p in nivel.pasos) {
        final donde = '${p.id} en $n';
        exigir(ids.add(p.id), '${p.id} está repetido en $n');
        exigir(tiposPasoSangre.contains(p.tipo), 'tipo de $donde');
        exigir(
          p.pregunta.isNotEmpty && p.bien.isNotEmpty && p.mal.isNotEmpty,
          'textos de $donde',
        );
        if (p.tipo == 'parada') {
          exigir(lugaresSangre.contains(p.lugar), 'lugar de $donde');
          exigir(
            p.accion == 'dejar' || p.accion == 'recoger',
            'acción de $donde',
          );
          exigir(p.respuestas.isNotEmpty, 'respuestas de $donde');
          exigir(
            p.respuestas.length == 1 || p.parcial.isNotEmpty,
            'falta lo que se dice a medias en $donde',
          );
          for (final s in p.respuestas) {
            exigir(sustancias.contains(s), '$s no sale en $n ($donde)');
            exigir(
              p.accion == 'dejar' ? carga.contains(s) : !carga.contains(s),
              'en $donde no se puede ${p.accion} $s',
            );
          }
          if (p.accion == 'dejar') {
            carga.removeAll(p.respuestas);
          } else {
            carga.addAll(p.respuestas);
          }
          exigir(
            p.suelta.every(carga.contains),
            'en $donde suelta lo que no lleva',
          );
          carga.removeAll(p.suelta);
          exigir(p.devuelve.every(sustancias.contains), 'devuelve de $donde');
          carga.addAll(p.devuelve);
          exigir(
            p.frases.keys.every(sustancias.contains),
            'frase de una sustancia que no sale en $donde',
          );
          continue;
        }
        final validas = p.idsOpciones(nivel);
        exigir(validas.contains(p.respuesta), 'respuesta de $donde');
        exigir(validas.length >= 2, 'pocas opciones en $donde');
        exigir(
          p.frases.keys.every(validas.contains),
          'frase de una opción que no existe en $donde',
        );
        switch (p.tipo) {
          case 'ritmo':
            exigir(
              actividadesNatu[p.actividad] == p.respuesta,
              'el latido de $donde no cuadra con la actividad',
            );
          case 'ruta':
            exigir(
              lugaresSangre.contains(p.desde) &&
                  validas.every(lugaresSangre.contains) &&
                  !validas.contains(p.desde),
              'destinos de $donde',
            );
          case 'diafragma':
            exigir(diafragmaEn[p.fase] == p.respuesta, 'fase de $donde');
          case 'aparato':
            exigir(lugaresSangre.contains(p.lugar), 'lugar de $donde');
          case 'pregunta':
            exigir(
              p.opciones.every((o) => o.nombre.isNotEmpty),
              'opciones sin texto en $donde',
            );
        }
      }
    }
  }
}
