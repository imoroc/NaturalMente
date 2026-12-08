import 'package:naturalmente/modelo/actividad.dart';

// Datos de «Así empieza una vida»: cada nivel es una ruta de retos.
//
// - `linea`: se colocan las etapas en la línea de la vida, de la primera a la
//   última; cada una se comprueba al colocarla.
// - `meses`: se recorren los nueve meses del embarazo y se busca en cuál pasa
//   algo. Con `descubrir`, lo que pasa cada mes no se lee hasta acertarlo:
//   se deduce con las pistas de la pregunta y las medidas.
// - `elegir`: se tocan todas las opciones buenas de un grupo de dibujos.
// - `clasificar`: cada elemento se lleva a su grupo, de uno en uno.
// - `dividir`: el cigoto se divide. Se predice la primera división, se miran
//   las siguientes, se predice la última y, si hay `preguntaFinal`, se
//   contesta una pregunta sobre lo que se ha visto.
// - `pregunta`: una pregunta tipo test con su dibujo.

const tiposRetoVida = {
  'linea',
  'meses',
  'elegir',
  'clasificar',
  'dividir',
  'pregunta',
};

/// Una etapa de un reto `linea`. Están en el orden bueno.
class EtapaVida {
  const EtapaVida({
    required this.id,
    required this.dibujo,
    required this.nombre,
    required this.cuando,
    required this.bien,
    required this.pista,
  });

  final String id;
  final String dibujo;
  final String nombre;

  /// Cuándo pasa. Solo se enseña cuando la etapa ya está en su sitio.
  final String cuando;

  /// Lo que explica Natu al colocarla.
  final String bien;

  /// Lo que dice Natu si en el hueco de esta etapa se pone otra.
  final String pista;

  factory EtapaVida.desdeMapa(Map<String, dynamic> m) => EtapaVida(
    id: m['id'] as String,
    dibujo: m['dibujo'] as String? ?? m['id'] as String,
    nombre: m['nombre'] as String? ?? '',
    cuando: m['cuando'] as String? ?? '',
    bien: m['bien'] as String? ?? '',
    pista: m['pista'] as String? ?? '',
  );
}

/// Lo que se ve en cada mes del reto `meses`.
class MesVida {
  const MesVida({
    required this.dibujo,
    required this.nombre,
    required this.medida,
    required this.dato,
  });

  /// La fruta con la que se compara su tamaño.
  final String dibujo;
  final String nombre;
  final String medida;
  final String dato;

  factory MesVida.desdeMapa(Map<String, dynamic> m) => MesVida(
    dibujo: m['dibujo'] as String,
    nombre: m['nombre'] as String? ?? '',
    medida: m['medida'] as String? ?? '',
    dato: m['dato'] as String? ?? '',
  );
}

/// Una pregunta del reto `meses`: la respuesta es un mes, de 1 a 9.
class PreguntaMes {
  const PreguntaMes({
    required this.id,
    required this.pregunta,
    required this.respuesta,
    required this.pista,
    required this.bien,
  });

  final String id;
  final String pregunta;
  final int respuesta;
  final String pista;
  final String bien;

  factory PreguntaMes.desdeMapa(Map<String, dynamic> m) => PreguntaMes(
    id: m['id'] as String,
    pregunta: m['pregunta'] as String? ?? '',
    respuesta: m['respuesta'] as int,
    pista: m['pista'] as String? ?? '',
    bien: m['bien'] as String? ?? '',
  );
}

/// Una opción de `elegir`, con lo que dice Natu al tocarla.
class OpcionVida {
  const OpcionVida({
    required this.id,
    required this.dibujo,
    required this.nombre,
    required this.correcta,
    required this.frase,
  });

  final String id;
  final String dibujo;
  final String nombre;
  final bool correcta;
  final String frase;

  factory OpcionVida.desdeMapa(Map<String, dynamic> m) => OpcionVida(
    id: m['id'] as String,
    dibujo: m['dibujo'] as String? ?? '',
    nombre: m['nombre'] as String? ?? '',
    correcta: m['correcta'] as bool? ?? false,
    frase: m['frase'] as String? ?? '',
  );
}

/// Un grupo de `clasificar`.
class GrupoVida {
  const GrupoVida({required this.id, required this.nombre, this.dibujo = ''});

  final String id;
  final String nombre;
  final String dibujo;

  factory GrupoVida.desdeMapa(Map<String, dynamic> m) => GrupoVida(
    id: m['id'] as String,
    nombre: m['nombre'] as String? ?? '',
    dibujo: m['dibujo'] as String? ?? '',
  );
}

/// Un elemento de `clasificar`. Sin [dibujo], es una frase.
class ElementoVida {
  const ElementoVida({
    required this.id,
    required this.nombre,
    required this.grupo,
    required this.bien,
    required this.pista,
    this.dibujo = '',
  });

  final String id;
  final String nombre;
  final String dibujo;
  final String grupo;
  final String bien;
  final String pista;

  factory ElementoVida.desdeMapa(Map<String, dynamic> m) => ElementoVida(
    id: m['id'] as String,
    nombre: m['nombre'] as String? ?? '',
    dibujo: m['dibujo'] as String? ?? '',
    grupo: m['grupo'] as String? ?? '',
    bien: m['bien'] as String? ?? '',
    pista: m['pista'] as String? ?? '',
  );
}

class RetoVida {
  const RetoVida({
    required this.id,
    required this.tipo,
    required this.titulo,
    required this.pregunta,
    this.dibujo = '',
    this.bien = '',
    this.pista = '',
    this.etapas = const [],
    this.preguntas = const [],
    this.opciones = const [],
    this.grupos = const [],
    this.elementos = const [],
    this.pasos = const [],
    this.respuesta = '',
    this.frases = const {},
    this.descubrir = false,
    this.preguntaFinal = '',
  });

  final String id;
  final String tipo;
  final String titulo;

  /// Lo que hay que hacer, o el enunciado de una `pregunta`.
  final String pregunta;

  /// El dibujo de una `pregunta`.
  final String dibujo;

  /// Lo que se añade al terminar el reto (`clasificar`).
  final String bien;

  /// Lo que dice Natu al fallar una predicción de `dividir`.
  final String pista;

  final List<EtapaVida> etapas;
  final List<PreguntaMes> preguntas;

  /// Las opciones de `elegir` y de `pregunta`.
  final List<OpcionVida> opciones;
  final List<GrupoVida> grupos;
  final List<ElementoVida> elementos;

  /// Lo que explica Natu tras cada división de `dividir`.
  final List<String> pasos;

  /// La opción buena de una `pregunta`.
  final String respuesta;

  /// Lo que dice Natu de cada opción de una `pregunta`.
  final Map<String, String> frases;

  /// En `meses`, lo que pasa cada mes se descubre al acertarlo.
  final bool descubrir;

  /// La pregunta que cierra `dividir`, con [opciones], [respuesta] y
  /// [frases].
  final String preguntaFinal;

  /// Cuántas jugadas buenas hacen falta para terminar el reto.
  int get aciertos => switch (tipo) {
    'linea' => etapas.length,
    'meses' => preguntas.length,
    'elegir' => opciones.where((o) => o.correcta).length,
    'clasificar' => elementos.length,
    'dividir' => preguntaFinal.isEmpty ? 2 : 3,
    _ => 1,
  };

  factory RetoVida.desdeMapa(Map<String, dynamic> m) {
    List<T> lista<T>(String clave, T Function(Map<String, dynamic>) crear) =>
        (m[clave] as List? ?? [])
            .cast<Map<String, dynamic>>()
            .map(crear)
            .toList();
    return RetoVida(
      id: m['id'] as String,
      tipo: m['tipo'] as String,
      titulo: m['titulo'] as String? ?? '',
      pregunta: m['pregunta'] as String? ?? '',
      dibujo: m['dibujo'] as String? ?? '',
      bien: m['bien'] as String? ?? '',
      pista: m['pista'] as String? ?? '',
      etapas: lista('etapas', EtapaVida.desdeMapa),
      preguntas: lista('preguntas', PreguntaMes.desdeMapa),
      opciones: lista('opciones', OpcionVida.desdeMapa),
      grupos: lista('grupos', GrupoVida.desdeMapa),
      elementos: lista('elementos', ElementoVida.desdeMapa),
      pasos: [for (final p in lista('pasos', (p) => p)) p['bien'] as String],
      respuesta: m['respuesta'] as String? ?? '',
      frases: (m['frases'] as Map? ?? {}).cast<String, String>(),
      descubrir: m['descubrir'] as bool? ?? false,
      preguntaFinal: m['preguntaFinal'] as String? ?? '',
    );
  }
}

class NivelVida {
  const NivelVida({
    required this.id,
    required this.nombre,
    required this.curso,
    required this.resumen,
    required this.intro,
    required this.curiosidad,
    required this.despedida,
    required this.retos,
  });

  final String id;
  final String nombre;
  final String curso;
  final String resumen;
  final String intro;
  final String curiosidad;
  final String despedida;
  final List<RetoVida> retos;

  factory NivelVida.desdeMapa(Map<String, dynamic> m) => NivelVida(
    id: m['id'] as String,
    nombre: m['nombre'] as String? ?? '',
    curso: m['curso'] as String? ?? '',
    resumen: m['resumen'] as String? ?? '',
    intro: m['intro'] as String? ?? '',
    curiosidad: m['curiosidad'] as String? ?? '',
    despedida: m['despedida'] as String? ?? '',
    retos: (m['retos'] as List? ?? [])
        .cast<Map<String, dynamic>>()
        .map(RetoVida.desdeMapa)
        .toList(),
  );
}

class LaboratorioVida {
  LaboratorioVida({required this.meses, required this.niveles}) {
    _comprobar();
  }

  /// Los nueve meses del embarazo, del primero al noveno.
  final List<MesVida> meses;
  final List<NivelVida> niveles;

  factory LaboratorioVida.desdeMapa(Map<String, dynamic> m) => LaboratorioVida(
    meses: (m['meses'] as List)
        .cast<Map<String, dynamic>>()
        .map(MesVida.desdeMapa)
        .toList(),
    niveles: (m['niveles'] as List)
        .cast<Map<String, dynamic>>()
        .map(NivelVida.desdeMapa)
        .toList(),
  );

  void _comprobar() {
    void exigir(bool condicion, String que) {
      if (!condicion) throw ArgumentError('Así empieza una vida: $que.');
    }

    exigir(meses.length == 9, 'hacen falta los nueve meses');
    exigir(
      meses.every((m) => m.nombre.isNotEmpty && m.medida.isNotEmpty),
      'a algún mes le faltan textos',
    );
    exigir(
      niveles.map((n) => n.id).join(',') == 'facil,medio,dificil',
      'hacen falta Fácil, Medio y Difícil',
    );
    for (final nivel in niveles) {
      final n = nivel.id;
      exigir(
        nivel.nombre.isNotEmpty &&
            nivel.intro.isNotEmpty &&
            nivel.resumen.isNotEmpty &&
            nivel.despedida.isNotEmpty,
        'al nivel $n le faltan textos',
      );
      exigir(nivel.retos.length >= 4, 'pocos retos en $n');
      final ids = <String>{};
      for (final r in nivel.retos) {
        final donde = '${r.id} en $n';
        exigir(ids.add(r.id), '${r.id} está repetido en $n');
        exigir(tiposRetoVida.contains(r.tipo), 'tipo de $donde');
        exigir(
          r.titulo.isNotEmpty && r.pregunta.isNotEmpty,
          'textos de $donde',
        );
        switch (r.tipo) {
          case 'linea':
            exigir(r.etapas.length >= 3, 'pocas etapas en $donde');
            exigir(
              r.etapas.map((e) => e.id).toSet().length == r.etapas.length,
              'etapas repetidas en $donde',
            );
            for (final (i, e) in r.etapas.indexed) {
              exigir(
                e.nombre.isNotEmpty && e.bien.isNotEmpty && e.cuando.isNotEmpty,
                'textos de la etapa ${e.id} en $donde',
              );
              // La última nunca se pone fuera de su sitio: es la única que
              // queda.
              exigir(
                i == r.etapas.length - 1 || e.pista.isNotEmpty,
                'pista de la etapa ${e.id} en $donde',
              );
            }
          case 'meses':
            exigir(r.preguntas.isNotEmpty, 'faltan preguntas en $donde');
            for (final p in r.preguntas) {
              exigir(
                p.respuesta >= 1 && p.respuesta <= 9,
                'mes de ${p.id} en $donde',
              );
              exigir(
                p.pregunta.isNotEmpty && p.bien.isNotEmpty && p.pista.isNotEmpty,
                'textos de ${p.id} en $donde',
              );
            }
          case 'elegir':
            exigir(
              r.opciones.any((o) => o.correcta) &&
                  r.opciones.any((o) => !o.correcta),
              'hacen falta opciones buenas y de las otras en $donde',
            );
            exigir(
              r.opciones.every(
                (o) =>
                    o.nombre.isNotEmpty &&
                    o.frase.isNotEmpty &&
                    o.dibujo.isNotEmpty,
              ),
              'textos de las opciones de $donde',
            );
          case 'clasificar':
            final grupos = {for (final g in r.grupos) g.id};
            exigir(grupos.length >= 2, 'pocos grupos en $donde');
            exigir(
              r.elementos.every(
                (e) =>
                    grupos.contains(e.grupo) &&
                    e.nombre.isNotEmpty &&
                    e.bien.isNotEmpty &&
                    e.pista.isNotEmpty,
              ),
              'elementos de $donde',
            );
            exigir(
              grupos.every((g) => r.elementos.any((e) => e.grupo == g)),
              'un grupo vacío en $donde',
            );
          case 'dividir':
            exigir(
              r.pasos.length >= 3 && r.pasos.every((p) => p.isNotEmpty),
              'pasos de $donde',
            );
            exigir(r.pista.isNotEmpty, 'pista de $donde');
            if (r.preguntaFinal.isNotEmpty) {
              exigir(r.opciones.length >= 3, 'pocas opciones en $donde');
              exigir(
                r.opciones.any((o) => o.id == r.respuesta),
                'respuesta de $donde',
              );
              exigir(
                r.opciones.every((o) => (r.frases[o.id] ?? '').isNotEmpty),
                'frases de $donde',
              );
            }
          case 'pregunta':
            exigir(r.dibujo.isNotEmpty, 'dibujo de $donde');
            exigir(r.opciones.length >= 3, 'pocas opciones en $donde');
            exigir(
              r.opciones.any((o) => o.id == r.respuesta),
              'respuesta de $donde',
            );
            exigir(
              r.opciones.every((o) => (r.frases[o.id] ?? '').isNotEmpty),
              'frases de $donde',
            );
        }
      }
    }
  }
}

/// Las opciones de una `pregunta`, como [Opcion].
extension OpcionesPreguntaVida on RetoVida {
  List<Opcion> get opcionesTest => [
    for (final o in opciones) Opcion(id: o.id, nombre: o.nombre),
  ];
}
