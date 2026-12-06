// Datos del «Laboratorio de germinación» (id `germinacion`). Cada nivel es una
// investigación distinta sobre la semilla:
//
// - Fácil: abrir una judía. `remojar` (llevarla al agua para que se ablande),
//   `pelar` y `abrir` (no se evalúan: se hacen con el dedo) y `buscar` (tocar
//   la plantita dormida entre las partes de la semilla).
// - Medio: `detective`. Una maceta del huerto no germina por un `problema` que
//   se ve en sus pistas (y con la lupa, bajo la tierra). Se arregla con una de
//   las `herramientas` del nivel y pasan los días.
// - Difícil: el germinador de cristal. `girar` (el bote se gira y se predice
//   hacia dónde crecerá la raíz) y `cotiledones` (se predice cuánto crecerán
//   plantitas con dos, uno o ningún cotiledón).
// - `pregunta`: una pregunta para razonar, con un dibujo (`escena`).

/// Una opción: un sitio, una parte de la semilla, una herramienta o una
/// respuesta.
class OpcionSemilla {
  const OpcionSemilla({
    required this.id,
    required this.nombre,
    this.frase = '',
  });

  final String id;
  final String nombre;

  /// Lo que dice Natu si se elige y no es la respuesta.
  final String frase;

  factory OpcionSemilla.desdeMapa(Map<String, dynamic> m) => OpcionSemilla(
    id: m['id'] as String,
    nombre: m['nombre'] as String? ?? '',
    frase: m['frase'] as String? ?? '',
  );
}

/// Lo que le puede pasar a una maceta de Medio para que no germine: la tierra
/// seca, encharcada o helada, la semilla al aire (y los pájaros) o demasiado
/// honda.
const problemasHuerto = ['seca', 'charco', 'helada', 'pajaro', 'honda'];

/// Hacia dónde se puede predecir que crecerá la raíz en Difícil, en la
/// pantalla.
const direccionesRaiz = ['arriba', 'abajo', 'izquierda', 'derecha'];

/// Las plantitas del experimento de los cotiledones, por los que conservan.
const plantulasCotiledones = ['dos', 'uno', 'cero'];

class RetoSemilla {
  const RetoSemilla({
    required this.id,
    required this.tipo,
    required this.pregunta,
    required this.pista,
    required this.bien,
    this.mal = '',
    this.escena = '',
    this.opciones = const [],
    this.respuesta = '',
    this.problema = '',
    this.giro = 0,
    this.recta = '',
    this.igual = '',
  });

  final String id;
  final String tipo;

  /// Lo que dice Natu al empezar el reto.
  final String pregunta;

  /// Se añade al segundo fallo. No da la respuesta.
  final String pista;

  /// Lo que dice Natu al acertar.
  final String bien;

  /// Lo que dice Natu al fallar, si no depende de la opción.
  final String mal;

  /// En `pregunta`, qué se dibuja: `abierta`, `mitad`, `bajo-tierra`,
  /// `desierto`, `surco`, `tamanos` u `hojas`.
  final String escena;

  /// Las opciones; en `detective` son las herramientas del nivel.
  final List<OpcionSemilla> opciones;

  /// La opción correcta; en `detective`, la herramienta que lo arregla.
  final String respuesta;

  /// En `detective`, lo que le pasa a la maceta (uno de [problemasHuerto]).
  final String problema;

  /// En `girar`, cuántos grados gira Natu el germinador (en el sentido de las
  /// agujas del reloj).
  final int giro;

  /// En `girar`, lo que dice Natu si se predice que la raíz seguirá recta.
  final String recta;

  /// En `cotiledones`, lo que dice Natu si se predicen dos alturas iguales.
  final String igual;

  static const tipos = {
    'remojar',
    'pelar',
    'abrir',
    'buscar',
    'detective',
    'girar',
    'cotiledones',
    'pregunta',
  };

  /// Los que se hacen con el dedo y no se evalúan.
  static const sinEvaluar = {'pelar', 'abrir'};

  factory RetoSemilla.desdeMapa(Map<String, dynamic> m) => RetoSemilla(
    id: m['id'] as String,
    tipo: m['tipo'] as String? ?? '',
    pregunta: m['pregunta'] as String? ?? '',
    pista: m['pista'] as String? ?? '',
    bien: m['bien'] as String? ?? '',
    mal: m['mal'] as String? ?? '',
    escena: m['escena'] as String? ?? '',
    opciones: (m['opciones'] as List? ?? [])
        .cast<Map<String, dynamic>>()
        .map(OpcionSemilla.desdeMapa)
        .toList(),
    respuesta: m['respuesta'] as String? ?? '',
    problema: m['problema'] as String? ?? '',
    giro: (m['giro'] as num? ?? 0).toInt(),
    recta: m['recta'] as String? ?? '',
    igual: m['igual'] as String? ?? '',
  );
}

class NivelSemilla {
  const NivelSemilla({
    required this.id,
    required this.nombre,
    required this.curso,
    required this.resumen,
    required this.intro,
    required this.curiosidad,
    required this.despedida,
    required this.retos,
    this.herramientas = const [],
    this.barajarDesde = 0,
    this.barajarHasta = 0,
  });

  final String id;
  final String nombre;
  final String curso;
  final String resumen;
  final String intro;
  final String curiosidad;
  final String despedida;
  final List<RetoSemilla> retos;

  /// Las preguntas sueltas, de [barajarDesde] a [barajarHasta] (sin
  /// incluirla), cambian de orden en cada partida. Las demás presentan el
  /// nivel o dependen de las anteriores y mantienen su sitio.
  final int barajarDesde;
  final int barajarHasta;

  /// En Medio, las herramientas para arreglar las macetas. Su `frase` es lo
  /// que dice Natu si no arreglan la maceta.
  final List<OpcionSemilla> herramientas;

  factory NivelSemilla.desdeMapa(Map<String, dynamic> m) => NivelSemilla(
    id: m['id'] as String,
    nombre: m['nombre'] as String? ?? '',
    curso: m['curso'] as String? ?? '',
    resumen: m['resumen'] as String? ?? '',
    intro: m['intro'] as String? ?? '',
    curiosidad: m['curiosidad'] as String? ?? '',
    despedida: m['despedida'] as String? ?? '',
    retos: (m['retos'] as List? ?? [])
        .cast<Map<String, dynamic>>()
        .map(RetoSemilla.desdeMapa)
        .toList(),
    herramientas: (m['herramientas'] as List? ?? [])
        .cast<Map<String, dynamic>>()
        .map(OpcionSemilla.desdeMapa)
        .toList(),
    barajarDesde: m['barajarDesde'] as int? ?? 0,
    barajarHasta: m['barajarHasta'] as int? ?? 0,
  );
}

class LaboratorioSemilla {
  LaboratorioSemilla({required this.niveles}) {
    _comprobar();
  }

  final List<NivelSemilla> niveles;

  factory LaboratorioSemilla.desdeMapa(Map<String, dynamic> m) =>
      LaboratorioSemilla(
        niveles: (m['niveles'] as List)
            .cast<Map<String, dynamic>>()
            .map(NivelSemilla.desdeMapa)
            .toList(),
      );

  void _comprobar() {
    void exigir(bool condicion, String que) {
      if (!condicion) {
        throw ArgumentError('El laboratorio de germinación: $que.');
      }
    }

    bool frase(String t) => t.isNotEmpty && RegExp(r'[.!?]$').hasMatch(t);

    exigir(
      niveles.map((n) => n.id).join(',') == 'facil,medio,dificil',
      'hacen falta Fácil, Medio y Difícil',
    );
    for (final nivel in niveles) {
      exigir(
        nivel.nombre.isNotEmpty &&
            nivel.curso.isNotEmpty &&
            nivel.intro.isNotEmpty &&
            nivel.curiosidad.isNotEmpty &&
            frase(nivel.despedida) &&
            nivel.retos.length >= 3 &&
            !RetoSemilla.sinEvaluar.contains(nivel.retos.last.tipo),
        'al nivel ${nivel.id} le faltan textos o retos',
      );
      final ids = <String>{};
      for (final r in nivel.retos) {
        final donde = '${r.id} de ${nivel.id}';
        exigir(ids.add(r.id), '$donde está repetido');
        exigir(RetoSemilla.tipos.contains(r.tipo), 'tipo de $donde');
        exigir(
          r.pregunta.isNotEmpty && frase(r.pista) && frase(r.bien),
          'textos de $donde',
        );
        bool opcionesBien([List<OpcionSemilla>? lista]) {
          final opciones = lista ?? r.opciones;
          return opciones.length >= 2 &&
              opciones.map((o) => o.id).toSet().length == opciones.length &&
              opciones.any((o) => o.id == r.respuesta) &&
              opciones.every(
                (o) =>
                    o.nombre.isNotEmpty &&
                    (o.id == r.respuesta || frase(o.frase)),
              );
        }

        switch (r.tipo) {
          case 'remojar':
            exigir(opcionesBien(), 'sitios de $donde');
          case 'buscar':
            exigir(
              opcionesBien() && r.respuesta == 'embrion',
              'partes de $donde',
            );
          case 'pregunta':
            exigir(opcionesBien() && r.escena.isNotEmpty, 'opciones de $donde');
          case 'detective':
            exigir(
              problemasHuerto.contains(r.problema) &&
                  nivel.herramientas.length >= 3 &&
                  nivel.herramientas.every((h) => frase(h.frase)) &&
                  opcionesBien(nivel.herramientas),
              'maceta $donde',
            );
          case 'girar':
            exigir(
              {90, 180, 270}.contains(r.giro) && frase(r.mal) && frase(r.recta),
              'giro de $donde',
            );
          case 'cotiledones':
            exigir(frase(r.mal) && frase(r.igual), 'textos de $donde');
        }
      }
    }
  }
}
