import 'package:naturalmente/modelo/actividad.dart';

// «Herbario desmontable»: plantas que se montan pieza a pieza para descubrir
// para qué sirve cada raíz, tallo y hoja según el sitio donde vive.
//
// - Fácil prueba una parte cada vez ante un problema (el viento, una cabra,
//   la sombra) y se ve si la planta aguanta.
// - Medio diseña una planta entera para un sitio y deja pasar un año.
// - Difícil investiga plantas reales con truco: de dónde vienen y qué parte
//   les deja vivir allí.

String _texto(Map<String, dynamic> mapa, String campo) =>
    mapa[campo] as String? ?? '';

List<Map<String, dynamic>> _lista(Map<String, dynamic> mapa, String campo) =>
    (mapa[campo] as List? ?? const []).cast<Map<String, dynamic>>();

List<String> _ids(Map<String, dynamic> mapa, String campo) =>
    (mapa[campo] as List? ?? const []).cast<String>();

Map<String, String> _frases(Map<String, dynamic> mapa, String campo) =>
    (mapa[campo] as Map? ?? const {}).cast<String, String>();

/// Una pieza de planta que se puede montar: una raíz, un tallo o unas hojas.
class PiezaPlanta {
  const PiezaPlanta({
    required this.id,
    required this.lugar,
    required this.nombre,
  });

  final String id;

  /// `raiz`, `tallo` u `hojas`.
  final String lugar;

  /// Cómo es la pieza; describe su forma, no para qué sirve.
  final String nombre;

  factory PiezaPlanta.desdeMapa(Map<String, dynamic> mapa) => PiezaPlanta(
    id: _texto(mapa, 'id'),
    lugar: _texto(mapa, 'lugar'),
    nombre: _texto(mapa, 'nombre'),
  );
}

/// Un sitio donde viven plantas, con lo que lo hace difícil.
class HabitatHerbario {
  const HabitatHerbario({
    required this.id,
    required this.nombre,
    required this.descripcion,
  });

  final String id;
  final String nombre;
  final String descripcion;

  factory HabitatHerbario.desdeMapa(Map<String, dynamic> mapa) =>
      HabitatHerbario(
        id: _texto(mapa, 'id'),
        nombre: _texto(mapa, 'nombre'),
        descripcion: _texto(mapa, 'descripcion'),
      );
}

/// Una pieza entre las que se elige y lo que le pasa en ese sitio.
class OpcionPieza {
  const OpcionPieza({
    required this.id,
    required this.frase,
    required this.cambio,
  });

  /// La pieza ([PiezaPlanta.id]).
  final String id;

  /// Lo que explica Natu al probarla.
  final String frase;

  /// Cómo se estropea si no sirve aquí (`seca`, `pudre`…); vacío si aguanta.
  final String cambio;

  factory OpcionPieza.desdeMapa(Map<String, dynamic> mapa) => OpcionPieza(
    id: _texto(mapa, 'id'),
    frase: _texto(mapa, 'frase'),
    cambio: _texto(mapa, 'cambio'),
  );
}

/// La raíz, el tallo o las hojas que hay que elegir en un sitio.
class EleccionPieza {
  const EleccionPieza({
    required this.lugar,
    required this.opciones,
    required this.respuesta,
  });

  final String lugar;
  final List<OpcionPieza> opciones;
  final String respuesta;

  OpcionPieza opcion(String id) => opciones.firstWhere((o) => o.id == id);

  factory EleccionPieza.desdeMapa(Map<String, dynamic> mapa) => EleccionPieza(
    lugar: _texto(mapa, 'lugar'),
    opciones: _lista(mapa, 'opciones').map(OpcionPieza.desdeMapa).toList(),
    respuesta: _texto(mapa, 'respuesta'),
  );
}

/// La parte que es el truco de una planta de Difícil.
class PreguntaParte {
  const PreguntaParte({
    required this.enunciado,
    required this.respuesta,
    required this.frases,
  });

  final String enunciado;

  /// `raiz`, `tallo` u `hojas`.
  final String respuesta;
  final Map<String, String> frases;

  factory PreguntaParte.desdeMapa(Map<String, dynamic> mapa) => PreguntaParte(
    enunciado: _texto(mapa, 'enunciado'),
    respuesta: _texto(mapa, 'respuesta'),
    frases: _frases(mapa, 'frases'),
  );
}

sealed class RetoHerbario {
  const RetoHerbario({required this.id, required this.habitat});

  final String id;

  /// El sitio que se dibuja ([HabitatHerbario.id]).
  final String habitat;

  /// Cuántos aciertos hacen falta para terminarlo.
  int get pasos;

  factory RetoHerbario.desdeMapa(Map<String, dynamic> mapa) =>
      switch (mapa['tipo']) {
        'prueba' => RetoPrueba(
          id: _texto(mapa, 'id'),
          habitat: _texto(mapa, 'habitat'),
          boton: _texto(mapa, 'boton'),
          pista: _texto(mapa, 'pista'),
          fijas: _ids(mapa, 'partes'),
          eleccion: EleccionPieza.desdeMapa(mapa),
        ),
        'diseno' => RetoDiseno(
          id: _texto(mapa, 'id'),
          habitat: _texto(mapa, 'habitat'),
          planta: _texto(mapa, 'planta'),
          descubre: _texto(mapa, 'descubre'),
          pista: _texto(mapa, 'pista'),
          elecciones: _lista(
            mapa,
            'elige',
          ).map(EleccionPieza.desdeMapa).toList(),
        ),
        'misterio' => RetoMisterio(
          id: _texto(mapa, 'id'),
          habitat: _texto(mapa, 'respuesta'),
          planta: _texto(mapa, 'planta'),
          nombre: _texto(mapa, 'nombre'),
          observa: _frases(mapa, 'observa'),
          pista: _texto(mapa, 'pista'),
          candidatos: _ids(mapa, 'candidatos'),
          frases: _frases(mapa, 'frases'),
          truco: PreguntaParte.desdeMapa(
            mapa['truco'] as Map<String, dynamic>? ?? const {},
          ),
        ),
        final tipo => throw ArgumentError(
          'El herbario no tiene retos de tipo $tipo.',
        ),
      };
}

/// Fácil: la planta tiene todas sus partes menos una, que se elige entre dos
/// y se pone a prueba.
class RetoPrueba extends RetoHerbario {
  const RetoPrueba({
    required super.id,
    required super.habitat,
    required this.boton,
    required this.pista,
    required this.fijas,
    required this.eleccion,
  });

  /// Lo que pone el botón que lanza la prueba.
  final String boton;
  final String pista;

  /// Las otras dos partes de la planta, que no cambian.
  final List<String> fijas;
  final EleccionPieza eleccion;

  String get lugar => eleccion.lugar;

  @override
  int get pasos => 1;
}

/// Medio: se elige la raíz, el tallo y las hojas para un sitio y se deja
/// pasar un año.
class RetoDiseno extends RetoHerbario {
  const RetoDiseno({
    required super.id,
    required super.habitat,
    required this.planta,
    required this.descubre,
    required this.pista,
    required this.elecciones,
  });

  /// La planta de verdad que sale al acertar (se dibuja con su flor).
  final String planta;

  /// Lo que cuenta Natu al descubrirla.
  final String descubre;
  final String pista;
  final List<EleccionPieza> elecciones;

  EleccionPieza eleccion(String lugar) =>
      elecciones.firstWhere((e) => e.lugar == lugar);

  @override
  int get pasos => elecciones.length;
}

/// Difícil: una planta de verdad llega al herbario. Hay que decir dónde vive
/// y qué parte es su truco para vivir allí.
class RetoMisterio extends RetoHerbario {
  const RetoMisterio({
    required super.id,
    required super.habitat,
    required this.planta,
    required this.nombre,
    required this.observa,
    required this.pista,
    required this.candidatos,
    required this.frases,
    required this.truco,
  });

  /// La planta que se dibuja.
  final String planta;

  /// Su nombre, que se descubre al final.
  final String nombre;

  /// Lo que se ve al mirar de cerca cada parte (raíz, tallo y hojas). Son
  /// pruebas para razonar, no la respuesta.
  final Map<String, String> observa;
  final String pista;

  /// Los sitios entre los que se elige; [habitat] es el bueno.
  final List<String> candidatos;

  /// Lo que dice Natu de cada sitio.
  final Map<String, String> frases;
  final PreguntaParte truco;

  @override
  int get pasos => 2;
}

class NivelHerbario {
  const NivelHerbario({
    required this.id,
    required this.nombre,
    required this.curso,
    required this.titulo,
    required this.resumen,
    required this.intro,
    required this.retos,
    required this.pregunta,
  });

  final String id;
  final String nombre;
  final String curso;
  final String titulo;
  final String resumen;
  final String intro;
  final List<RetoHerbario> retos;

  /// Cierra el nivel después de todos los retos.
  final PreguntaExtra pregunta;

  /// Aciertos del nivel, con la pregunta final.
  int get pasos => retos.fold(1, (total, r) => total + r.pasos);

  factory NivelHerbario.desdeMapa(Map<String, dynamic> mapa) => NivelHerbario(
    id: _texto(mapa, 'id'),
    nombre: _texto(mapa, 'nombre'),
    curso: _texto(mapa, 'curso'),
    titulo: _texto(mapa, 'titulo'),
    resumen: _texto(mapa, 'resumen'),
    intro: _texto(mapa, 'intro'),
    retos: _lista(mapa, 'retos').map(RetoHerbario.desdeMapa).toList(),
    pregunta: PreguntaExtra.desdeMapa(
      mapa['pregunta'] as Map<String, dynamic>? ?? const {},
    ),
  );
}

class Herbario {
  Herbario({
    required this.piezas,
    required this.habitats,
    required this.niveles,
  }) {
    _comprobar();
  }

  final Map<String, PiezaPlanta> piezas;
  final Map<String, HabitatHerbario> habitats;
  final List<NivelHerbario> niveles;

  factory Herbario.desdeMapa(Map<String, dynamic> mapa) => Herbario(
    piezas: {
      for (final p in _lista(mapa, 'piezas').map(PiezaPlanta.desdeMapa))
        p.id: p,
    },
    habitats: {
      for (final h in _lista(mapa, 'habitats').map(HabitatHerbario.desdeMapa))
        h.id: h,
    },
    niveles: _lista(mapa, 'niveles').map(NivelHerbario.desdeMapa).toList(),
  );

  static const lugares = ['raiz', 'tallo', 'hojas'];

  /// Cómo puede estropearse una pieza que no sirve en un sitio.
  static const cambios = {
    'arranca',
    'come',
    'palida',
    'seca',
    'pudre',
    'hunde',
    'hiela',
    'rompe',
  };

  PiezaPlanta pieza(String id) => piezas[id]!;
  HabitatHerbario habitat(String id) => habitats[id]!;

  void _comprobar() {
    for (final p in piezas.values) {
      // El id empieza por su sitio (`raiz-…`): las reglas lo usan.
      if (!lugares.contains(p.lugar) ||
          !p.id.startsWith('${p.lugar}-') ||
          p.nombre.isEmpty) {
        throw ArgumentError('Herbario: la pieza ${p.id} no es válida.');
      }
    }
    for (final h in habitats.values) {
      if (h.nombre.isEmpty || h.descripcion.isEmpty) {
        throw ArgumentError('Herbario: al sitio ${h.id} le faltan textos.');
      }
    }
    final ids = niveles.map((n) => n.id).toList();
    if (ids.join(',') != 'facil,medio,dificil') {
      throw ArgumentError('El herbario necesita Fácil, Medio y Difícil.');
    }
    for (final nivel in niveles) {
      void falla(String que) =>
          throw ArgumentError('Herbario, nivel ${nivel.id}: $que.');
      if ([
        nivel.nombre,
        nivel.curso,
        nivel.titulo,
        nivel.resumen,
        nivel.intro,
      ].any((t) => t.isEmpty)) {
        falla('faltan textos');
      }
      if (nivel.retos.length < 2) falla('hacen falta varios retos');
      final retos = <String>{};
      for (final reto in nivel.retos) {
        if (!retos.add(reto.id)) falla('el reto ${reto.id} está repetido');
        if (!habitats.containsKey(reto.habitat)) {
          falla('el reto ${reto.id} no tiene un sitio válido');
        }
        void eleccionValida(EleccionPieza e, {required int opciones}) {
          if (!lugares.contains(e.lugar) || e.opciones.length != opciones) {
            falla('${reto.id} necesita $opciones piezas de ${e.lugar}');
          }
          final vistas = <String>{};
          for (final o in e.opciones) {
            final p = piezas[o.id];
            if (p == null || p.lugar != e.lugar || !vistas.add(o.id)) {
              falla('la pieza ${o.id} de ${reto.id} no es válida');
            }
            if (o.frase.isEmpty) {
              falla('a ${o.id} de ${reto.id} le falta frase');
            }
            final buena = o.id == e.respuesta;
            if (buena != o.cambio.isEmpty ||
                (!buena && !cambios.contains(o.cambio))) {
              falla('${o.id} de ${reto.id} necesita decir cómo se estropea');
            }
          }
          if (!vistas.contains(e.respuesta)) {
            falla('la respuesta de ${e.lugar} en ${reto.id} no es una opción');
          }
        }

        switch (reto) {
          case RetoPrueba(:final eleccion, :final fijas, :final boton):
            eleccionValida(eleccion, opciones: 2);
            final sitios = [
              eleccion.lugar,
              for (final f in fijas) piezas[f]?.lugar ?? '',
            ]..sort();
            if (sitios.join(',') != 'hojas,raiz,tallo') {
              falla('${reto.id} necesita una raíz, un tallo y unas hojas');
            }
            if (boton.isEmpty || reto.pista.isEmpty) {
              falla('a ${reto.id} le faltan textos');
            }
          case RetoDiseno(:final elecciones, :final descubre, :final planta):
            final sitios = elecciones.map((e) => e.lugar).toList()..sort();
            if (sitios.join(',') != 'hojas,raiz,tallo') {
              falla('${reto.id} necesita elegir raíz, tallo y hojas');
            }
            for (final e in elecciones) {
              eleccionValida(e, opciones: 3);
            }
            if (descubre.isEmpty || planta.isEmpty || reto.pista.isEmpty) {
              falla('a ${reto.id} le faltan textos');
            }
          case RetoMisterio(
            :final candidatos,
            :final frases,
            :final truco,
            :final nombre,
            :final observa,
          ):
            if (!candidatos.contains(reto.habitat) ||
                candidatos.length < 3 ||
                candidatos.toSet().length != candidatos.length ||
                candidatos.any((c) => !habitats.containsKey(c))) {
              falla('los sitios de ${reto.id} no son válidos');
            }
            for (final c in candidatos) {
              if ((frases[c] ?? '').isEmpty) {
                falla('a ${reto.id} le falta la frase de $c');
              }
            }
            if (truco.enunciado.isEmpty ||
                !lugares.contains(truco.respuesta) ||
                lugares.any((l) => (truco.frases[l] ?? '').isEmpty)) {
              falla('el truco de ${reto.id} está incompleto');
            }
            if (lugares.any((l) => (observa[l] ?? '').isEmpty) ||
                observa.length != lugares.length) {
              falla('a ${reto.id} le falta lo que se ve de cada parte');
            }
            if (nombre.isEmpty || reto.pista.isEmpty) {
              falla('a ${reto.id} le faltan textos');
            }
        }
      }
    }
  }
}
