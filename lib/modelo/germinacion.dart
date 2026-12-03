// Datos del «Laboratorio de germinación» (id `germinacion`). Cada nivel es una
// investigación distinta sobre la semilla:
//
// - Fácil: abrir una judía. `remojar` (llevarla al agua para que se ablande),
//   `pelar` y `abrir` (no se evalúan: se hacen con el dedo) y `buscar` (tocar
//   la plantita dormida entre las partes de la semilla).
// - Medio: `experimento`. Se prepara un bote igual que el testigo cambiando
//   una sola cosa (lo que hay dentro y dónde está), se predice si germinará y
//   pasan los días. Se evalúa que el experimento sea justo.
// - Difícil: `sembrar` (la judía, a la profundidad que se quiera; cada prueba
//   se apunta) y `planificar` (elegir el mes en la gráfica de temperatura de la
//   tierra y la profundidad, según la ficha de la semilla). El brote sube
//   gastando la comida de la semilla; si está muy hondo, se acaba antes de la
//   luz.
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

/// Lo que puede haber dentro de un bote de Medio y lo que le quita a la judía.
const contenidosBote = ['mojado', 'seco', 'lleno'];

/// Dónde puede estar un bote de Medio.
const sitiosBote = ['ventana', 'armario', 'balcon'];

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

  /// El bote con [contenido] (algodón mojado, seco o el bote lleno de agua)
  /// en [sitio] (la ventana, el armario o el balcón helado).
  factory BoteSemilla.preparado(String contenido, String sitio) => BoteSemilla(
    id: '$contenido-$sitio',
    nombre: '',
    factores: {
      'agua': contenido != 'seco',
      'aire': contenido != 'lleno',
      'calor': sitio != 'balcon',
      'luz': sitio != 'armario',
    },
  );

  /// El bote testigo: algodón mojado junto a la ventana.
  static final testigo = BoteSemilla.preparado('mojado', 'ventana');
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
    this.igual = '',
    this.varias = '',
    this.luz = false,
    this.temperaturaMinima = 0,
    this.temperaturaMaxima = 0,
    this.frio = '',
    this.caliente = '',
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

  /// En `pregunta`, qué se dibuja: `abierta`, `mitad`, `lleno`, `testigo`, `cuaderno` u
  /// `hojas`.
  final String escena;

  final List<OpcionSemilla> opciones;
  final String respuesta;

  /// En `experimento`, lo que hay que comprobar si hace falta.
  final String factor;

  /// En `experimento`, lo que dice Natu si el bote es igual que el testigo o
  /// si se ha cambiado más de una cosa.
  final String igual;
  final String varias;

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

  /// Si la semilla necesita luz para germinar (se siembra casi sin tapar).
  final bool luz;

  /// En `planificar`, entre qué temperaturas de la tierra germina (en °C) y lo
  /// que dice Natu si el mes es demasiado frío o caliente.
  final int temperaturaMinima;
  final int temperaturaMaxima;
  final String frio;
  final String caliente;

  static const tipos = {
    'remojar',
    'pelar',
    'abrir',
    'buscar',
    'experimento',
    'sembrar',
    'planificar',
    'pregunta',
  };

  /// Los que se hacen con el dedo y no se evalúan.
  static const sinEvaluar = {'pelar', 'abrir'};

  /// Los que se siembran en el corte de tierra.
  bool get siembra => tipo == 'sembrar' || tipo == 'planificar';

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
    igual: m['igual'] as String? ?? '',
    varias: m['varias'] as String? ?? '',
    luz: m['luz'] as bool? ?? false,
    temperaturaMinima: (m['temperaturaMinima'] as num? ?? 0).toInt(),
    temperaturaMaxima: (m['temperaturaMaxima'] as num? ?? 0).toInt(),
    frio: m['frio'] as String? ?? '',
    caliente: m['caliente'] as String? ?? '',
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
    this.prediccionBien = '',
    this.prediccionMal = '',
    this.temperaturas = const [],
  });

  final String id;
  final String nombre;
  final String curso;
  final String resumen;
  final String intro;
  final String curiosidad;
  final String despedida;
  final List<RetoSemilla> retos;

  /// Lo que añade Natu en Medio si se acertó o no la predicción.
  final String prediccionBien;
  final String prediccionMal;

  /// En Difícil, la temperatura de la tierra cada mes (de enero a diciembre).
  final List<int> temperaturas;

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
    prediccionBien: m['prediccionBien'] as String? ?? '',
    prediccionMal: m['prediccionMal'] as String? ?? '',
    temperaturas: (m['temperaturas'] as List? ?? [])
        .map((t) => (t as num).toInt())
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
          case 'experimento':
            exigir(
              factoresBote.contains(r.factor) &&
                  frase(r.mal) &&
                  frase(r.igual) &&
                  frase(r.varias) &&
                  frase(nivel.prediccionBien) &&
                  frase(nivel.prediccionMal),
              'textos del experimento $donde',
            );
          case 'sembrar' || 'planificar':
            exigir(
              r.semilla.isNotEmpty &&
                  r.nombreSemilla.isNotEmpty &&
                  r.tamano > 0 &&
                  r.minimo >= 0 &&
                  r.maximo > r.minimo &&
                  r.maximo <= profundidadMaxima &&
                  (r.luz ? r.minimo == 0 : r.minimo > 0 && frase(r.somera)) &&
                  frase(r.mal),
              'siembra de $donde',
            );
            if (r.tipo == 'planificar') {
              final buenos = nivel.temperaturas.where(
                (t) => t >= r.temperaturaMinima && t <= r.temperaturaMaxima,
              );
              exigir(
                nivel.temperaturas.length == 12 &&
                    buenos.isNotEmpty &&
                    buenos.length < 12 &&
                    frase(r.frio) &&
                    frase(r.caliente),
                '$donde necesita meses buenos y malos',
              );
            }
        }
      }
    }
  }
}

/// Lo más hondo que se puede enterrar una semilla en Difícil, en cm.
const profundidadMaxima = 8.0;
