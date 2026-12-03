// Datos del «Laboratorio de germinación» (id `germinacion`). Cada nivel es una
// investigación distinta sobre la semilla:
//
// - Fácil: abrir una judía. `remojar` (llevarla al agua para que se ablande),
//   `pelar` y `abrir` (no se evalúan: se hacen con el dedo) y `buscar` (tocar
//   la plantita dormida entre las partes de la semilla).
// - Medio: cinco botes. `esperar` (pasan los días y se ve en cuáles germina;
//   no se evalúa) y `pareja` (tocar los dos botes que demuestran si hace falta
//   un factor: los que solo se diferencian en él).
// - Difícil: `sembrar` cada semilla a una profundidad. El brote sube gastando
//   la comida de la semilla; si está muy hondo, se acaba antes de la luz.
// - `pregunta`: una pregunta para razonar, con un dibujo (`escena`).

/// Lo que puede cambiar entre los botes de Medio.
const factoresBote = ['agua', 'aire', 'calor', 'luz'];

/// Una opción: un sitio, una parte de la semilla o una respuesta.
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

/// Un bote de Medio y lo que tiene: agua, aire, calor y luz.
class BoteSemilla {
  const BoteSemilla({
    required this.id,
    required this.nombre,
    required this.factores,
  });

  final String id;
  final String nombre;
  final Map<String, bool> factores;

  /// La judía germina si tiene agua, aire y calor. La luz no hace falta.
  bool get germina =>
      factores['agua']! && factores['aire']! && factores['calor']!;

  /// En qué se diferencia de [otro].
  Set<String> diferencias(BoteSemilla otro) => {
    for (final f in factoresBote)
      if (factores[f] != otro.factores[f]) f,
  };

  factory BoteSemilla.desdeMapa(Map<String, dynamic> m) => BoteSemilla(
    id: m['id'] as String,
    nombre: m['nombre'] as String? ?? '',
    factores: {for (final f in factoresBote) f: m[f] as bool? ?? false},
  );
}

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
    this.factor = '',
    this.semilla = '',
    this.nombreSemilla = '',
    this.tamano = 1,
    this.minimo = 0,
    this.maximo = 0,
    this.somera = '',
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

  /// En `pregunta`, qué se dibuja: `abierta`, `mitad`, `botes`, `brotes` u
  /// `hojas`.
  final String escena;

  final List<OpcionSemilla> opciones;
  final String respuesta;

  /// En `pareja`, lo que hay que comprobar si hace falta.
  final String factor;

  // sembrar
  final String semilla;
  final String nombreSemilla;

  /// Lo que mide la semilla, en centímetros (para dibujarla).
  final double tamano;

  /// Entre qué profundidades (en cm) sale bien. Más arriba se seca; más
  /// abajo se le acaba la comida antes de llegar a la luz.
  final double minimo;
  final double maximo;

  /// Lo que dice Natu si queda demasiado arriba.
  final String somera;

  static const tipos = {
    'remojar',
    'pelar',
    'abrir',
    'buscar',
    'esperar',
    'pareja',
    'sembrar',
    'pregunta',
  };

  /// Los que se hacen con el dedo y no se evalúan.
  static const sinEvaluar = {'pelar', 'abrir', 'esperar'};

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
    factor: m['factor'] as String? ?? '',
    semilla: m['semilla'] as String? ?? '',
    nombreSemilla: m['nombreSemilla'] as String? ?? '',
    tamano: (m['tamano'] as num? ?? 1).toDouble(),
    minimo: (m['minimo'] as num? ?? 0).toDouble(),
    maximo: (m['maximo'] as num? ?? 0).toDouble(),
    somera: m['somera'] as String? ?? '',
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
    this.botes = const [],
  });

  final String id;
  final String nombre;
  final String curso;
  final String resumen;
  final String intro;
  final String curiosidad;
  final String despedida;
  final List<RetoSemilla> retos;

  /// Los botes del experimento de Medio.
  final List<BoteSemilla> botes;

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
    botes: (m['botes'] as List? ?? [])
        .cast<Map<String, dynamic>>()
        .map(BoteSemilla.desdeMapa)
        .toList(),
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

  /// Las parejas de botes que se diferencian solo en [factor].
  static List<(BoteSemilla, BoteSemilla)> parejasDe(
    List<BoteSemilla> botes,
    String factor,
  ) => [
    for (var i = 0; i < botes.length; i++)
      for (var j = i + 1; j < botes.length; j++)
        if (botes[i].diferencias(botes[j]).length == 1 &&
            botes[i].diferencias(botes[j]).single == factor)
          (botes[i], botes[j]),
  ];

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
        bool opcionesBien() =>
            r.opciones.length >= 2 &&
            r.opciones.map((o) => o.id).toSet().length == r.opciones.length &&
            r.opciones.any((o) => o.id == r.respuesta) &&
            r.opciones.every(
              (o) =>
                  o.nombre.isNotEmpty &&
                  (o.id == r.respuesta || frase(o.frase)),
            );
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
          case 'esperar':
            exigir(nivel.botes.length >= 3, '$donde necesita botes');
          case 'pareja':
            exigir(
              factoresBote.contains(r.factor) &&
                  frase(r.mal) &&
                  LaboratorioSemilla.parejasDe(nivel.botes, r.factor).length ==
                      1,
              '$donde necesita una sola pareja que se diferencie en ${r.factor}',
            );
          case 'sembrar':
            exigir(
              r.semilla.isNotEmpty &&
                  r.nombreSemilla.isNotEmpty &&
                  r.tamano > 0 &&
                  r.minimo > 0 &&
                  r.maximo > r.minimo &&
                  r.maximo <= profundidadMaxima &&
                  frase(r.somera) &&
                  frase(r.mal),
              'siembra de $donde',
            );
        }
      }
    }
  }
}

/// Lo más hondo que se puede enterrar una semilla en Difícil, en cm.
const profundidadMaxima = 8.0;
