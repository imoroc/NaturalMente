// Datos de «Un plato que cuida».
//
// - Fácil: se prepara la merienda llevando cada alimento a la fiambrera
//   (para cada día) o al tarro de los caprichos (de vez en cuando).
// - Medio: se llena el plato que cuida: la mitad, verduras y frutas; un
//   cuarto, proteínas; y otro cuarto, cereales.
// - Difícil: se leen etiquetas de verdad con el semáforo de grasas, azúcares
//   y sal, se comparan productos, se buscan los ingredientes y se cuentan
//   los terrones de azúcar de un refresco.

/// Dónde se guarda cada alimento de la merienda.
const destinosMerienda = ['cada-dia', 'de-vez-en-cuando'];

/// Las tres partes del plato que cuida.
const sectoresPlato = ['verduras', 'proteinas', 'cereales'];

/// Lo que dice la etiqueta, en el orden en que se lee.
const filasEtiqueta = [
  'energia',
  'grasas',
  'saturadas',
  'hidratos',
  'azucares',
  'fibra',
  'proteinas',
  'sal',
];

/// Las filas que tienen semáforo: las que conviene tomar con medida.
const filasSemaforo = ['grasas', 'saturadas', 'azucares', 'sal'];

/// Lo que se elige al no ver ninguna fila en rojo.
const ningunaEnRojo = 'ninguna';

/// Los gramos de azúcar de un terrón.
const gramosTerron = 4;

const tiposPasoPlato = {
  'merienda',
  'plato',
  'pregunta',
  'semaforo',
  'comparar',
  'ingredientes',
  'terrones',
};

/// Una opción de una pregunta, con su dibujo si lo tiene.
class OpcionPlato {
  const OpcionPlato({required this.id, required this.nombre, this.dibujo = ''});

  final String id;
  final String nombre;
  final String dibujo;

  factory OpcionPlato.desdeMapa(Map<String, dynamic> m) => OpcionPlato(
    id: m['id'] as String,
    nombre: m['nombre'] as String? ?? '',
    dibujo: m['dibujo'] as String? ?? '',
  );
}

/// Un producto envasado, con su etiqueta por cada 100 g (o 100 ml).
class ProductoPlato {
  const ProductoPlato({
    required this.id,
    required this.nombre,
    required this.dibujo,
    required this.valores,
    this.ingredientes = const [],
    this.marca = '',
  });

  final String id;
  final String nombre;
  final String dibujo;

  /// Un detalle que se pinta encima del dibujo para distinguirlo de otro
  /// producto parecido: `fresa` o `chorizo`.
  final String marca;

  /// Lo que dice la etiqueta, por cada fila de [filasEtiqueta].
  final Map<String, double> valores;

  /// La lista de ingredientes, de más a menos cantidad.
  final List<OpcionPlato> ingredientes;

  factory ProductoPlato.desdeMapa(Map<String, dynamic> m) => ProductoPlato(
    id: m['id'] as String,
    nombre: m['nombre'] as String? ?? '',
    dibujo: m['dibujo'] as String? ?? '',
    marca: m['cambio'] as String? ?? '',
    valores: {
      for (final e in (m['valor'] as Map? ?? {}).entries)
        e.key as String: (e.value as num).toDouble(),
    },
    ingredientes: (m['ingredientes'] as List? ?? [])
        .cast<Map<String, dynamic>>()
        .map(OpcionPlato.desdeMapa)
        .toList(),
  );
}

/// Un paso del juego.
///
/// - `merienda`: se lleva [alimento] a la fiambrera o al tarro ([respuesta]
///   es uno de [destinosMerienda]).
/// - `plato`: se lleva [alimento] a su parte del plato ([respuesta] es uno
///   de [sectoresPlato]).
/// - `pregunta`: una pregunta para razonar, con [escena] encima si la tiene.
/// - `semaforo`: se tocan las filas de la etiqueta de [producto] que están
///   en rojo, o [ningunaEnRojo]. La respuesta sale de los valores.
/// - `comparar`: se elige uno de los dos [productos] ([respuesta]).
/// - `ingredientes`: se toca, en la lista de [producto], lo que hay más (el
///   primero) o, si [orden] no está vacío, todos esos ingredientes.
/// - `terrones`: se cuentan los terrones de azúcar de un envase de [envase]
///   ml con [porCien] g de azúcares por cada 100 ml.
class PasoPlato {
  const PasoPlato({
    required this.id,
    required this.tipo,
    required this.pregunta,
    required this.bien,
    required this.mal,
    required this.pista,
    this.respuesta = '',
    this.alimento = '',
    this.nombre = '',
    this.escena = '',
    this.producto = '',
    this.productos = const [],
    this.orden = const [],
    this.opciones = const [],
    this.frases = const {},
    this.parcial = '',
    this.envase = 0,
    this.porCien = 0,
  });

  final String id;
  final String tipo;
  final String pregunta;
  final String respuesta;

  /// El dibujo del alimento de `merienda` y `plato`.
  final String alimento;

  /// El nombre del alimento de `merienda` y `plato`.
  final String nombre;

  /// El dibujo que acompaña a una `pregunta`: `plato-sin-verdura`,
  /// `etiqueta-100` o uno o varios dibujos de alimentos separados por comas.
  final String escena;

  final String producto;
  final List<String> productos;

  /// Los ingredientes que hay que tocar en `ingredientes`.
  final List<String> orden;

  final List<OpcionPlato> opciones;

  /// Lo que dice Natu de una opción equivocada concreta, si no basta [mal].
  final Map<String, String> frases;

  /// Lo que dice Natu tras un toque bueno, si falta otro.
  final String parcial;

  final double envase;
  final double porCien;

  /// Por qué es así, al acertar.
  final String bien;

  /// Lo que dice Natu al fallar, sin dar la respuesta.
  final String mal;

  /// Se añade a partir del segundo fallo.
  final String pista;

  factory PasoPlato.desdeMapa(Map<String, dynamic> m) => PasoPlato(
    id: m['id'] as String,
    tipo: m['tipo'] as String,
    pregunta: m['pregunta'] as String? ?? '',
    respuesta: m['respuesta'] as String? ?? '',
    alimento: m['dibujo'] as String? ?? '',
    nombre: m['nombre'] as String? ?? '',
    escena: m['escena'] as String? ?? '',
    producto: m['alimento'] as String? ?? '',
    productos: (m['candidatos'] as List? ?? []).cast<String>(),
    orden: (m['orden'] as List? ?? []).cast<String>(),
    opciones: (m['opciones'] as List? ?? [])
        .cast<Map<String, dynamic>>()
        .map(OpcionPlato.desdeMapa)
        .toList(),
    frases: (m['frases'] as Map? ?? {}).cast<String, String>(),
    parcial: m['parcial'] as String? ?? '',
    envase: (m['envase'] as num? ?? 0).toDouble(),
    porCien: (m['porCien'] as num? ?? 0).toDouble(),
    bien: m['bien'] as String? ?? '',
    mal: m['mal'] as String? ?? '',
    pista: m['pista'] as String? ?? '',
  );
}

class NivelPlato {
  const NivelPlato({
    required this.id,
    required this.nombre,
    required this.curso,
    required this.resumen,
    required this.intro,
    required this.despedida,
    required this.curiosidad,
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
  final String curiosidad;
  final List<PasoPlato> pasos;

  /// Los pasos de [barajarDesde] a [barajarHasta] (sin incluirlo) cambian
  /// de orden en cada partida; los demás mantienen su sitio.
  final int barajarDesde;
  final int barajarHasta;

  factory NivelPlato.desdeMapa(Map<String, dynamic> m) => NivelPlato(
    id: m['id'] as String,
    nombre: m['nombre'] as String? ?? '',
    curso: m['curso'] as String? ?? '',
    resumen: m['resumen'] as String? ?? '',
    intro: m['intro'] as String? ?? '',
    despedida: m['despedida'] as String? ?? '',
    curiosidad: m['curiosidad'] as String? ?? '',
    pasos: (m['pasos'] as List? ?? [])
        .cast<Map<String, dynamic>>()
        .map(PasoPlato.desdeMapa)
        .toList(),
    barajarDesde: m['barajarDesde'] as int? ?? 0,
    barajarHasta: m['barajarHasta'] as int? ?? 0,
  );
}

class JuegoPlato {
  JuegoPlato({required this.niveles, required this.productos}) {
    _comprobar();
  }

  final List<NivelPlato> niveles;
  final Map<String, ProductoPlato> productos;

  factory JuegoPlato.desdeMapa(Map<String, dynamic> m) => JuegoPlato(
    niveles: (m['niveles'] as List)
        .cast<Map<String, dynamic>>()
        .map(NivelPlato.desdeMapa)
        .toList(),
    productos: {
      for (final p
          in (m['productos'] as List? ?? []).cast<Map<String, dynamic>>().map(
            ProductoPlato.desdeMapa,
          ))
        p.id: p,
    },
  );

  ProductoPlato producto(String id) => productos[id]!;

  void _comprobar() {
    void exigir(bool condicion, String que) {
      if (!condicion) throw ArgumentError('Un plato que cuida: $que.');
    }

    exigir(
      niveles.map((n) => n.id).join(',') == 'facil,medio,dificil',
      'hacen falta Fácil, Medio y Difícil',
    );
    for (final p in productos.values) {
      exigir(
        p.nombre.isNotEmpty && p.dibujo.isNotEmpty,
        'al producto ${p.id} le falta el nombre o el dibujo',
      );
      exigir(
        filasEtiqueta.every(p.valores.containsKey),
        'a la etiqueta de ${p.id} le falta alguna fila',
      );
      exigir(
        p.valores['saturadas']! <= p.valores['grasas']! &&
            p.valores['azucares']! <= p.valores['hidratos']!,
        'en ${p.id} hay más de una parte que del total',
      );
    }
    for (final nivel in niveles) {
      final n = nivel.id;
      exigir(
        nivel.nombre.isNotEmpty &&
            nivel.intro.isNotEmpty &&
            nivel.despedida.isNotEmpty &&
            nivel.resumen.isNotEmpty &&
            nivel.curiosidad.isNotEmpty,
        'al nivel $n le faltan textos',
      );
      exigir(nivel.pasos.length >= 6, 'pocos pasos en $n');
      exigir(
        nivel.barajarDesde <= nivel.barajarHasta &&
            nivel.barajarHasta <= nivel.pasos.length,
        'lo que se baraja en $n',
      );
      final ids = <String>{};
      for (final p in nivel.pasos) {
        final donde = '${p.id} en $n';
        exigir(ids.add(p.id), '${p.id} está repetido en $n');
        exigir(tiposPasoPlato.contains(p.tipo), 'tipo de $donde');
        exigir(
          p.pregunta.isNotEmpty && p.bien.isNotEmpty && p.mal.isNotEmpty,
          'textos de $donde',
        );
        final producto = productos[p.producto];
        switch (p.tipo) {
          case 'merienda' || 'plato':
            final validas = p.tipo == 'merienda'
                ? destinosMerienda
                : sectoresPlato;
            exigir(validas.contains(p.respuesta), 'respuesta de $donde');
            exigir(
              p.alimento.isNotEmpty && p.nombre.isNotEmpty,
              'falta el alimento de $donde',
            );
            exigir(
              p.frases.keys.every(validas.contains),
              'frase de un sitio que no existe en $donde',
            );
          case 'pregunta':
            exigir(p.opciones.length >= 2, 'pocas opciones en $donde');
            exigir(
              p.opciones.every((o) => o.nombre.isNotEmpty),
              'opciones sin texto en $donde',
            );
            exigir(
              p.opciones.any((o) => o.id == p.respuesta),
              'respuesta de $donde',
            );
            exigir(
              p.frases.keys.every((k) => p.opciones.any((o) => o.id == k)),
              'frase de una opción que no existe en $donde',
            );
            // Toda pregunta lleva imagen: un dibujo encima o en cada opción.
            exigir(
              p.escena.isNotEmpty ||
                  p.opciones.every((o) => o.dibujo.isNotEmpty),
              'una pregunta sin imagen en $donde',
            );
          case 'semaforo':
            exigir(producto != null, 'producto de $donde');
          case 'comparar':
            exigir(
              p.productos.length == 2 &&
                  p.productos.every(productos.containsKey) &&
                  p.productos.contains(p.respuesta),
              'productos de $donde',
            );
          case 'ingredientes':
            exigir(
              producto != null && producto.ingredientes.length >= 3,
              'ingredientes de $donde',
            );
            final idsIngredientes = {
              for (final i in producto!.ingredientes) i.id,
            };
            exigir(
              p.orden.every(idsIngredientes.contains) &&
                  p.orden.toSet().length == p.orden.length,
              'lo que hay que tocar en $donde',
            );
            exigir(
              p.orden.length < 2 || p.parcial.isNotEmpty,
              'falta lo que se dice a medias en $donde',
            );
          case 'terrones':
            exigir(p.envase > 0 && p.porCien > 0, 'el envase de $donde');
        }
      }
    }
  }
}
