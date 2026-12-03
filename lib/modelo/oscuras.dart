// Datos de «El laboratorio de la luz» (id `oscuras`, que se conserva para no
// perder el progreso de «La planta a oscuras»).
//
// Cada nivel es una serie de retos de un experimento:
//
// - `hipotesis`: qué cree el niño que pasará. No se evalúa: se guarda para
//   compararlo con lo que pase.
// - `colocar`: dos macetas iguales; hay que ponerlas y regarlas para que lo
//   único distinto sea la luz.
// - `medir`: pasan los días y se mide cada planta con una regla.
// - `color`: comparar el color de cada planta con una carta de colores.
// - `camino`: una caja con tabiques; predecir (dibujando o tocando huecos)
//   por dónde pasará el tallo.
// - `elodea`: acercar y alejar una lámpara de una planta de agua, contar las
//   burbujas tocándolas y sacar una conclusión.
// - `fotosintesis`: llevar cada cosa al sitio por el que entra en la hoja o
//   sale de ella.
// - `pregunta`: una pregunta sobre lo que se ha visto, con un dibujo.

/// Los sitios del cuarto de Fácil.
const sitiosLuz = ['ventana', 'armario'];

/// Las dos macetas de Fácil.
const macetasLuz = ['a', 'b'];

class OpcionLuz {
  const OpcionLuz({
    required this.id,
    required this.nombre,
    this.frase = '',
    this.dibujo,
  });

  final String id;
  final String nombre;

  /// Lo que dice Natu si se elige y no es la respuesta.
  final String frase;

  /// Dibujo de la opción, si lo tiene (por ejemplo, hacia dónde se dobla).
  final String? dibujo;

  factory OpcionLuz.desdeMapa(Map<String, dynamic> m) => OpcionLuz(
    id: m['id'] as String,
    nombre: m['nombre'] as String? ?? '',
    frase: m['frase'] as String? ?? '',
    dibujo: m['dibujo'] as String?,
  );
}

/// Un sitio de la fábrica de la hoja: por dónde entra o sale algo.
class RanuraLuz {
  const RanuraLuz({
    required this.id,
    required this.nombre,
    required this.lado,
    required this.respuesta,
    required this.mal,
  });

  final String id;
  final String nombre;

  /// `entra` o `sale`.
  final String lado;

  /// El ingrediente que va aquí.
  final String respuesta;

  /// Lo que dice Natu si se pone aquí otra cosa.
  final String mal;

  factory RanuraLuz.desdeMapa(Map<String, dynamic> m) => RanuraLuz(
    id: m['id'] as String,
    nombre: m['nombre'] as String? ?? '',
    lado: m['lado'] as String? ?? 'entra',
    respuesta: m['respuesta'] as String,
    mal: m['mal'] as String? ?? '',
  );
}

/// Un color de la carta de colores.
class ColorLuz {
  const ColorLuz({required this.id, required this.nombre, required this.color});

  final String id;
  final String nombre;

  /// ARGB, por ejemplo 0xFF22A05A.
  final int color;

  factory ColorLuz.desdeMapa(Map<String, dynamic> m) => ColorLuz(
    id: m['id'] as String,
    nombre: m['nombre'] as String? ?? '',
    color: int.parse((m['color'] as String).replaceFirst('#', 'FF'), radix: 16),
  );
}

/// Un tabique de la caja laberinto: una balda encima de la fila [fila] que
/// solo deja pasar por las columnas de [huecos].
class TabiqueLuz {
  const TabiqueLuz({required this.fila, required this.huecos});

  final int fila;
  final List<int> huecos;

  factory TabiqueLuz.desdeMapa(Map<String, dynamic> m) => TabiqueLuz(
    fila: m['fila'] as int,
    huecos: (m['huecos'] as List).cast<int>(),
  );
}

/// Una caja de cartón con la maceta abajo en el centro, tabiques y un
/// agujero por el que entra la luz.
class CajaLuz {
  const CajaLuz({
    required this.filas,
    required this.tabiques,
    required this.lado,
    required this.posicion,
    this.columnas = 3,
  });

  final int columnas;
  final int filas;
  final List<TabiqueLuz> tabiques;

  /// Dónde está el agujero: `arriba`, `izquierda` o `derecha`.
  final String lado;

  /// La columna (si está arriba) o la fila (si está a un lado).
  final int posicion;

  /// La casilla por la que sale el tallo.
  (int, int) get salida => switch (lado) {
    'arriba' => (filas - 1, posicion),
    'izquierda' => (posicion, 0),
    _ => (posicion, columnas - 1),
  };

  int get columnaMaceta => columnas ~/ 2;

  factory CajaLuz.desdeMapa(Map<String, dynamic> m) => CajaLuz(
    filas: m['filas'] as int,
    columnas: m['columnas'] as int? ?? 3,
    tabiques: (m['tabiques'] as List? ?? [])
        .cast<Map<String, dynamic>>()
        .map(TabiqueLuz.desdeMapa)
        .toList(),
    lado: m['lado'] as String,
    posicion: m['posicion'] as int,
  );
}

/// Algo que se puede llevar a la fábrica de la hoja.
class IngredienteLuz {
  const IngredienteLuz({
    required this.id,
    required this.nombre,
    required this.entra,
    required this.aviso,
  });

  final String id;
  final String nombre;

  /// Si entra o sale de la hoja (si no, sobra).
  final bool entra;

  /// Lo que dice Natu si se pone donde no va y sobra.
  final String aviso;

  factory IngredienteLuz.desdeMapa(Map<String, dynamic> m) => IngredienteLuz(
    id: m['id'] as String,
    nombre: m['nombre'] as String? ?? '',
    entra: m['entra'] as bool? ?? false,
    aviso: m['aviso'] as String? ?? '',
  );
}

class RetoOscuras {
  const RetoOscuras({
    required this.id,
    required this.tipo,
    required this.pregunta,
    required this.pista,
    required this.bien,
    this.mal = '',
    this.escena = '',
    this.opciones = const [],
    this.respuesta = '',
    this.frases = const {},
    this.dias = 10,
    this.alturas = const {},
    this.colores = const [],
    this.respuestasColor = const {},
    this.caja,
    this.burbujas = const {},
    this.medibles = const [],
    this.medidasMinimas = 3,
    this.distancia = 0,
    this.ingredientes = const [],
    this.ranuras = const [],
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

  /// En `pregunta`, qué se dibuja: `macetas`, `caja`, `caja-cerrada`,
  /// `elodea`, `elodea-apagada` u `hoja`.
  final String escena;

  final List<OpcionLuz> opciones;
  final String respuesta;

  /// En `colocar`: qué dice Natu si las dos van a la `ventana` o al
  /// `armario`, si solo se riega una (`agua`) o ninguna (`seca`). En
  /// `medir`: qué dice al acabar según lo que se predijo.
  final Map<String, String> frases;

  // medir
  final int dias;

  /// Lo que mide la planta de cada sitio al final, en centímetros.
  final Map<String, int> alturas;

  // color
  final List<ColorLuz> colores;

  /// El color de las hojas de la planta de cada sitio.
  final Map<String, String> respuestasColor;

  // camino
  final CajaLuz? caja;

  // elodea: burbujas por minuto según la distancia de la lámpara (en cm).
  final Map<int, int> burbujas;

  /// Las distancias a las que se puede poner la lámpara.
  final List<int> medibles;
  final int medidasMinimas;

  /// En la pregunta de la gráfica, la distancia que se estima.
  final int distancia;

  // fotosintesis
  final List<IngredienteLuz> ingredientes;
  final List<RanuraLuz> ranuras;

  static const tipos = {
    'hipotesis',
    'colocar',
    'medir',
    'color',
    'camino',
    'elodea',
    'fotosintesis',
    'pregunta',
  };

  factory RetoOscuras.desdeMapa(Map<String, dynamic> m) => RetoOscuras(
    id: m['id'] as String,
    tipo: m['tipo'] as String? ?? '',
    pregunta: m['pregunta'] as String? ?? '',
    pista: m['pista'] as String? ?? '',
    bien: m['bien'] as String? ?? '',
    mal: m['mal'] as String? ?? '',
    escena: m['escena'] as String? ?? '',
    opciones: (m['opciones'] as List? ?? [])
        .cast<Map<String, dynamic>>()
        .map(OpcionLuz.desdeMapa)
        .toList(),
    respuesta: m['respuesta'] as String? ?? '',
    frases: ((m['frases'] as Map?) ?? const {}).cast<String, String>(),
    dias: m['dias'] as int? ?? 10,
    alturas: ((m['alturas'] as Map?) ?? const {}).cast<String, int>(),
    colores: (m['colores'] as List? ?? [])
        .cast<Map<String, dynamic>>()
        .map(ColorLuz.desdeMapa)
        .toList(),
    respuestasColor: ((m['respuestasColor'] as Map?) ?? const {})
        .cast<String, String>(),
    caja: m['caja'] == null
        ? null
        : CajaLuz.desdeMapa(m['caja'] as Map<String, dynamic>),
    burbujas: {
      for (final MapEntry(:key, :value)
          in ((m['burbujas'] as Map?) ?? const {}).entries)
        int.parse(key as String): value as int,
    },
    medibles: (m['medibles'] as List? ?? []).cast<int>(),
    medidasMinimas: m['medidasMinimas'] as int? ?? 3,
    distancia: m['distancia'] as int? ?? 0,
    ingredientes: (m['ingredientes'] as List? ?? [])
        .cast<Map<String, dynamic>>()
        .map(IngredienteLuz.desdeMapa)
        .toList(),
    ranuras: (m['ranuras'] as List? ?? [])
        .cast<Map<String, dynamic>>()
        .map(RanuraLuz.desdeMapa)
        .toList(),
  );
}

class NivelOscuras {
  const NivelOscuras({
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
  final List<RetoOscuras> retos;

  factory NivelOscuras.desdeMapa(Map<String, dynamic> m) => NivelOscuras(
    id: m['id'] as String,
    nombre: m['nombre'] as String? ?? '',
    curso: m['curso'] as String? ?? '',
    resumen: m['resumen'] as String? ?? '',
    intro: m['intro'] as String? ?? '',
    curiosidad: m['curiosidad'] as String? ?? '',
    despedida: m['despedida'] as String? ?? '',
    retos: (m['retos'] as List? ?? [])
        .cast<Map<String, dynamic>>()
        .map(RetoOscuras.desdeMapa)
        .toList(),
  );
}

/// El camino más corto del tallo desde la maceta hasta el agujero, casilla a
/// casilla (fila, columna), y cuántos caminos igual de cortos hay. El tallo
/// sube o va de lado, nunca baja, y solo cruza un tabique por sus huecos.
({List<(int, int)> camino, int iguales}) caminoDelTallo(CajaLuz caja) {
  final inicio = (0, caja.columnaMaceta);
  final destino = caja.salida;
  bool puedeSubir(int fila, int col) {
    if (fila + 1 >= caja.filas) return false;
    final tabique = caja.tabiques.where((t) => t.fila == fila).firstOrNull;
    return tabique == null || tabique.huecos.contains(col);
  }

  final distancia = <(int, int), int>{inicio: 0};
  final cuantos = <(int, int), int>{inicio: 1};
  final previo = <(int, int), (int, int)>{};
  final cola = [inicio];
  for (var i = 0; i < cola.length; i++) {
    final (f, c) = cola[i];
    final vecinos = [
      if (puedeSubir(f, c)) (f + 1, c),
      if (c > 0) (f, c - 1),
      if (c < caja.columnas - 1) (f, c + 1),
    ];
    for (final v in vecinos) {
      final d = distancia[(f, c)]! + 1;
      final antes = distancia[v];
      if (antes == null) {
        distancia[v] = d;
        cuantos[v] = cuantos[(f, c)]!;
        previo[v] = (f, c);
        cola.add(v);
      } else if (antes == d) {
        cuantos[v] = cuantos[v]! + cuantos[(f, c)]!;
      }
    }
  }
  if (!distancia.containsKey(destino)) return (camino: const [], iguales: 0);
  final camino = <(int, int)>[destino];
  while (camino.first != inicio) {
    camino.insert(0, previo[camino.first]!);
  }
  return (camino: camino, iguales: cuantos[destino]!);
}

/// Por qué hueco de cada tabique pasa el tallo (fila del tabique → columna).
Map<int, int> huecosDelTallo(CajaLuz caja) {
  final camino = caminoDelTallo(caja).camino;
  final filas = {for (final t in caja.tabiques) t.fila};
  return {
    for (var i = 0; i + 1 < camino.length; i++)
      if (camino[i + 1].$1 > camino[i].$1 && filas.contains(camino[i].$1))
        camino[i].$1: camino[i].$2,
  };
}

/// Los huecos que elige un camino dibujado con el dedo, casilla a casilla
/// (fila, columna). Devuelve `null` si el camino atraviesa el cartón de un
/// tabique.
Map<int, int>? huecosDeTrazo(CajaLuz caja, List<(int, int)> celdas) {
  final huecos = <int, int>{};
  for (var i = 0; i + 1 < celdas.length; i++) {
    final (f, c) = celdas[i];
    final (f2, c2) = celdas[i + 1];
    if (f2 == f) continue;
    final abajo = f2 > f ? f : f2;
    final tabique = caja.tabiques.where((t) => t.fila == abajo).firstOrNull;
    if (tabique == null) continue;
    final col = c2 == c ? c : null;
    if (col == null || !tabique.huecos.contains(col)) return null;
    huecos[abajo] = col;
  }
  return huecos;
}

class Oscuras {
  Oscuras({required this.niveles}) {
    _comprobar();
  }

  final List<NivelOscuras> niveles;

  factory Oscuras.desdeMapa(Map<String, dynamic> m) => Oscuras(
    niveles: (m['niveles'] as List)
        .cast<Map<String, dynamic>>()
        .map(NivelOscuras.desdeMapa)
        .toList(),
  );

  void _comprobar() {
    void exigir(bool condicion, String que) {
      if (!condicion) {
        throw ArgumentError('El laboratorio de la luz: $que.');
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
            nivel.despedida.isNotEmpty &&
            nivel.retos.length >= 3,
        'al nivel ${nivel.id} le faltan textos o retos',
      );
      final ids = <String>{};
      for (final r in nivel.retos) {
        final donde = '${r.id} de ${nivel.id}';
        exigir(ids.add(r.id), '$donde está repetido');
        exigir(RetoOscuras.tipos.contains(r.tipo), 'tipo de $donde');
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
          case 'hipotesis':
            exigir(
              r.opciones.length >= 2 && r != nivel.retos.last,
              'predicción de $donde',
            );
            final medir = nivel.retos.where((x) => x.tipo == 'medir');
            exigir(
              medir.isEmpty ||
                  r.opciones.every(
                    (o) => frase(medir.first.frases[o.id] ?? ''),
                  ),
              'lo que dice Natu de cada predicción en $donde',
            );
          case 'colocar':
            exigir(
              const [
                'ventana',
                'armario',
                'agua',
                'seca',
              ].every((k) => frase(r.frases[k] ?? '')),
              'frases de $donde',
            );
          case 'medir':
            exigir(
              sitiosLuz.every(r.alturas.containsKey) &&
                  r.alturas.values.toSet().length == 2 &&
                  r.dias > 1 &&
                  frase(r.mal),
              'alturas de $donde',
            );
          case 'color':
            final ids = r.colores.map((c) => c.id).toSet();
            exigir(
              r.colores.length >= 3 &&
                  sitiosLuz.every((s) => ids.contains(r.respuestasColor[s])) &&
                  frase(r.mal),
              'colores de $donde',
            );
          case 'camino':
            final caja = r.caja;
            exigir(caja != null && frase(r.mal), 'caja de $donde');
            final (:camino, :iguales) = caminoDelTallo(caja!);
            exigir(
              camino.isNotEmpty && iguales == 1,
              'el tallo de $donde tiene que tener un único camino',
            );
            exigir(
              caja.tabiques.every((t) => t.huecos.length >= 2),
              'cada tabique de $donde necesita dos huecos para elegir',
            );
            exigir(
              huecosDelTallo(caja).length == caja.tabiques.length,
              'el tallo de $donde tiene que cruzar todos los tabiques',
            );
          case 'elodea':
            final valores = [
              for (final d in r.burbujas.keys.toList()..sort()) r.burbujas[d]!,
            ];
            exigir(
              r.medibles.length >= r.medidasMinimas &&
                  r.medibles.every(r.burbujas.containsKey) &&
                  r.medidasMinimas >= 2 &&
                  [
                    for (var i = 1; i < valores.length; i++)
                      valores[i] < valores[i - 1],
                  ].every((b) => b) &&
                  opcionesBien(),
              'burbujas de $donde',
            );
          case 'fotosintesis':
            final ids = r.ingredientes.map((i) => i.id).toSet();
            final respuestas = r.ranuras.map((x) => x.respuesta).toList();
            exigir(
              r.ranuras.length >= 3 &&
                  respuestas.toSet().length == respuestas.length &&
                  respuestas.every(ids.contains) &&
                  r.ranuras.every((x) => x.nombre.isNotEmpty && frase(x.mal)) &&
                  r.ingredientes.any((i) => !respuestas.contains(i.id)) &&
                  r.ingredientes.every(
                    (i) => i.nombre.isNotEmpty && frase(i.aviso),
                  ),
              'fábrica de $donde',
            );
          case 'pregunta':
            exigir(opcionesBien() && r.escena.isNotEmpty, 'opciones de $donde');
            if (r.escena == 'grafica') {
              final elodea = nivel.retos.where((x) => x.tipo == 'elodea');
              exigir(
                elodea.isNotEmpty &&
                    elodea.first.burbujas.containsKey(r.distancia) &&
                    !elodea.first.medibles.contains(r.distancia),
                'la gráfica de $donde estima una distancia no medida',
              );
            }
        }
      }
    }
  }
}
