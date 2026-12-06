import 'package:naturalmente/modelo/actividad.dart';

// Datos de «Los cinco sentidos»: un laboratorio con pruebas de verdad que
// se pueden repetir en clase.
//
// - Fácil: con un antifaz puesto, se descubren cosas con el resto de
//   sentidos, llevando cada una a la parte del cuerpo que la nota.
// - Medio: los sentidos nos avisan de peligros; la prueba de la nariz
//   tapada y la del compás en la piel.
// - Difícil: la prueba de la regla (tiempo de reacción), el camino del aviso
//   por los nervios, el atajo de los reflejos y el punto ciego.

/// Los cinco sentidos, que se eligen llevando algo a su parte del cuerpo.
const sentidosCuerpo = ['vista', 'oido', 'olfato', 'gusto', 'tacto'];

/// La parte del cuerpo de cada sentido.
const organoDeSentido = {
  'vista': 'ojos',
  'oido': 'orejas',
  'olfato': 'nariz',
  'gusto': 'boca',
  'tacto': 'mano',
};

/// Por dónde puede pasar un aviso en un paso `camino`.
const nodosNervios = ['ojo', 'piel', 'cerebro', 'medula', 'musculo'];

/// Dónde empieza un aviso: lo que nota algo.
const receptoresNervios = {'ojo', 'piel'};

/// Las pruebas de los pasos `experimento`.
const pruebasSentidos = {'nariz-tapada', 'dos-puntos', 'regla', 'punto-ciego'};

const tiposPasoSentidos = {'organo', 'experimento', 'camino', 'pregunta'};

/// Un paso del laboratorio.
///
/// - `organo`: llega algo ([estimulo], un dibujo de los sentidos) y se elige
///   el sentido que lo nota llevándolo a su parte del cuerpo ([respuesta] es
///   uno de [sentidosCuerpo]). Con [antifaz], los ojos están tapados.
/// - `experimento`: se hace la prueba [prueba] (hacerla no se evalúa) y
///   después se explica lo que ha pasado ([opciones]).
/// - `camino`: se tocan, en orden, los sitios por los que pasa el aviso
///   ([orden] son ids de [nodosNervios]). Con [reflejo], la orden sale de la
///   médula sin pasar por el cerebro.
/// - `pregunta`: una pregunta para razonar.
class PasoSentidos {
  const PasoSentidos({
    required this.id,
    required this.tipo,
    required this.pregunta,
    required this.bien,
    required this.mal,
    required this.pista,
    this.respuesta = '',
    this.orden = const [],
    this.opciones = const [],
    this.frases = const {},
    this.estimulo = '',
    this.antifaz = false,
    this.prueba = '',
    this.reflejo = false,
    this.parcial = '',
  });

  final String id;
  final String tipo;
  final String pregunta;

  /// La opción buena (todos los tipos menos `camino`).
  final String respuesta;

  /// Lo que hay que tocar, en orden, en un `camino`.
  final List<String> orden;

  final List<Opcion> opciones;

  /// Lo que dice Natu de una opción equivocada concreta, si no basta [mal].
  final Map<String, String> frases;

  /// El dibujo de lo que se nota, en `organo` y `camino`.
  final String estimulo;

  /// Si los ojos están tapados en un `organo`.
  final bool antifaz;

  final String prueba;

  /// Si el `camino` es el de un acto reflejo.
  final bool reflejo;

  /// Lo que dice Natu tras un toque bueno de `camino`, si falta otro.
  final String parcial;

  /// Por qué es así, al acertar.
  final String bien;

  /// Lo que dice Natu al fallar, sin dar la respuesta.
  final String mal;

  /// Se añade a partir del segundo fallo.
  final String pista;

  bool get porPartes => tipo == 'camino';

  /// Las opciones válidas de este paso.
  List<String> get idsOpciones => switch (tipo) {
    'organo' => sentidosCuerpo,
    'camino' => nodosNervios,
    _ => [for (final o in opciones) o.id],
  };

  factory PasoSentidos.desdeMapa(Map<String, dynamic> m) => PasoSentidos(
    id: m['id'] as String,
    tipo: m['tipo'] as String,
    pregunta: m['pregunta'] as String? ?? '',
    respuesta: m['respuesta'] as String? ?? '',
    orden: (m['orden'] as List? ?? []).cast<String>(),
    opciones: (m['opciones'] as List? ?? [])
        .cast<Map<String, dynamic>>()
        .map(Opcion.desdeMapa)
        .toList(),
    frases: (m['frases'] as Map? ?? {}).cast<String, String>(),
    estimulo: m['estimulo'] as String? ?? '',
    antifaz: m['antifaz'] as bool? ?? false,
    prueba: m['prueba'] as String? ?? '',
    reflejo: m['reflejo'] as bool? ?? false,
    parcial: m['parcial'] as String? ?? '',
    bien: m['bien'] as String? ?? '',
    mal: m['mal'] as String? ?? '',
    pista: m['pista'] as String? ?? '',
  );
}

class NivelSentidos {
  const NivelSentidos({
    required this.id,
    required this.nombre,
    required this.curso,
    required this.resumen,
    required this.intro,
    required this.despedida,
    required this.pasos,
    this.barajarDesde = 0,
    this.barajarHasta = 0,
  });

  final String id;
  final String nombre;
  final String curso;
  final String resumen;
  final String intro;
  final String despedida;
  final List<PasoSentidos> pasos;

  /// Las preguntas sueltas, de [barajarDesde] a [barajarHasta] (sin
  /// incluirla), cambian de orden en cada partida. Las demás presentan el
  /// nivel o dependen de las anteriores y mantienen su sitio.
  final int barajarDesde;
  final int barajarHasta;

  factory NivelSentidos.desdeMapa(Map<String, dynamic> m) => NivelSentidos(
    id: m['id'] as String,
    nombre: m['nombre'] as String? ?? '',
    curso: m['curso'] as String? ?? '',
    resumen: m['resumen'] as String? ?? '',
    intro: m['intro'] as String? ?? '',
    despedida: m['despedida'] as String? ?? '',
    pasos: (m['pasos'] as List? ?? [])
        .cast<Map<String, dynamic>>()
        .map(PasoSentidos.desdeMapa)
        .toList(),
    barajarDesde: m['barajarDesde'] as int? ?? 0,
    barajarHasta: m['barajarHasta'] as int? ?? 0,
  );
}

class LaboratorioSentidos {
  LaboratorioSentidos({required this.niveles}) {
    _comprobar();
  }

  final List<NivelSentidos> niveles;

  factory LaboratorioSentidos.desdeMapa(Map<String, dynamic> m) =>
      LaboratorioSentidos(
        niveles: (m['niveles'] as List)
            .cast<Map<String, dynamic>>()
            .map(NivelSentidos.desdeMapa)
            .toList(),
      );

  void _comprobar() {
    void exigir(bool condicion, String que) {
      if (!condicion) throw ArgumentError('Los cinco sentidos: $que.');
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
      final ids = <String>{};
      for (final p in nivel.pasos) {
        final donde = '${p.id} en $n';
        exigir(ids.add(p.id), '${p.id} está repetido en $n');
        exigir(tiposPasoSentidos.contains(p.tipo), 'tipo de $donde');
        exigir(
          p.pregunta.isNotEmpty && p.bien.isNotEmpty && p.mal.isNotEmpty,
          'textos de $donde',
        );
        final validas = p.idsOpciones;
        exigir(validas.length >= 2, 'pocas opciones en $donde');
        exigir(
          p.frases.keys.every(validas.contains),
          'frase de una opción que no existe en $donde',
        );
        if (p.porPartes) {
          exigir(
            p.orden.length >= 2 &&
                p.orden.every(validas.contains) &&
                p.orden.toSet().length == p.orden.length,
            'lo que hay que tocar en $donde',
          );
          exigir(p.parcial.isNotEmpty, 'falta lo que se dice a medias');
        } else {
          exigir(validas.contains(p.respuesta), 'respuesta de $donde');
        }
        switch (p.tipo) {
          case 'organo':
            exigir(p.estimulo.isNotEmpty, 'falta lo que se nota en $donde');
            exigir(
              !(p.antifaz && p.respuesta == 'vista'),
              'en $donde se ve con los ojos tapados',
            );
          case 'camino':
            // Un aviso empieza en lo que nota, pasa por la médula y acaba en
            // el músculo que se mueve. Solo los reflejos se saltan el
            // cerebro.
            exigir(
              receptoresNervios.contains(p.orden.first) &&
                  p.orden.where(receptoresNervios.contains).length == 1 &&
                  p.orden.last == 'musculo' &&
                  p.orden.contains('medula'),
              'el aviso de $donde no va de lo que nota al músculo',
            );
            exigir(
              p.reflejo
                  ? !p.orden.contains('cerebro')
                  : p.orden.indexOf('cerebro') == 1 &&
                        p.orden.indexOf('medula') == 2,
              p.reflejo
                  ? 'el reflejo de $donde pasa por el cerebro'
                  : 'el aviso de $donde no pasa por el cerebro antes que '
                        'por la médula',
            );
          case 'experimento':
            exigir(pruebasSentidos.contains(p.prueba), 'prueba de $donde');
            exigir(
              p.opciones.every((o) => o.nombre.isNotEmpty),
              'opciones sin texto en $donde',
            );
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
