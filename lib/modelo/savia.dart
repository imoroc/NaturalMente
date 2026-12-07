import 'package:naturalmente/modelo/actividad.dart';

// Datos de «El viaje de la savia»: experimentos para ver cómo viaja el agua
// y el alimento por dentro de la planta.
//
// - Fácil: regar una planta mustia, seguir al agua de la raíz a las hojas y
//   predecir qué le pasa a un clavel blanco en agua con colorante.
// - Medio: ver subir el colorante por un apio y cortarlo, partir el tallo de
//   un clavel en dos colores y descubrir la transpiración con bolsas.
// - Difícil: buscar en el corte de una rama los vasos leñosos y los
//   liberianos, llevar por ellos la savia bruta y la elaborada, anillar una
//   rama y ver los gases que entran y salen de la hoja de día y de noche.

/// Dónde se puede regar la planta mustia.
const zonasRiego = ['hojas', 'tallo', 'tierra'];

/// Las partes de la planta por las que pasa el agua, de abajo arriba.
const partesPlanta = ['raiz', 'tallo', 'hojas'];

/// Los tres experimentos de las bolsas.
const plantasBolsa = ['sol', 'sombra', 'sin-hojas'];

/// Los dos tipos de vasos de la planta.
const vasosPlanta = ['xilema', 'floema'];

/// Las partes del corte de una rama, de fuera adentro.
const partesTallo = ['corteza', 'madera', 'medula'];

/// Dónde está cada tipo de vaso en el corte de una rama.
const tejidoDeVaso = {'xilema': 'madera', 'floema': 'corteza'};

/// Los sitios entre los que viaja la savia en un paso `vasos`.
const sitiosSavia = ['raiz', 'hojas', 'fruto', 'brote'];

/// Lo que puede viajar por los vasos.
const cargasSavia = ['agua', 'azucar'];

/// Los cuatro gases que pueden entrar o salir de la hoja.
const gasesHoja = ['o2-entra', 'o2-sale', 'co2-entra', 'co2-sale'];

/// Los dibujos entre los que se elige en una `prediccion`, por escena.
const resultadosPrediccion = {
  'clavel': ['sin-cambios', 'tenido', 'marchito'],
  'partido': ['separados', 'mezclado', 'uno'],
  'anillado': ['abultada', 'seca', 'igual'],
  'solo-hojas': ['seca', 'crece', 'igual'],
};

/// Los dibujos que pueden acompañar a una `pregunta`: lo que se acaba de
/// hacer, para contestar mirándolo.
const escenasPregunta = {'clavel', 'bolsa', 'tiron', 'estomas', 'dormitorio'};

const tiposPasoSavia = {
  'regar',
  'camino',
  'prediccion',
  'corte',
  'bolsas',
  'tejido',
  'vasos',
  'gases',
  'pregunta',
};

/// Un paso de un experimento.
///
/// - `regar`: la planta está mustia y se elige dónde se riega
///   ([respuesta] es una de [zonasRiego]).
/// - `camino`: se tocan, en orden, las partes por las que pasa el agua
///   ([orden] son ids de [partesPlanta]).
/// - `prediccion`: se predice cómo acabará el experimento de [escena]
///   eligiendo uno de sus dibujos ([opciones], con los ids de
///   [resultadosPrediccion]).
/// - `corte`: se mete un apio en agua con colorante, se espera a ver cómo
///   sube y, al cortarlo y verlo por dentro, se contesta una pregunta
///   ([opciones]).
/// - `bolsas`: en qué planta se empañará más la bolsa
///   ([respuesta] es una de [plantasBolsa]).
/// - `tejido`: en el corte de una rama se toca dónde están los vasos que
///   lleva [carga] ([respuesta] es una de [partesTallo]).
/// - `vasos`: por qué vasos viaja [carga] desde [desde] hasta [hacia]
///   ([respuesta] es uno de [vasosPlanta]).
/// - `gases`: de día o de noche ([momento]), se tocan los gases que entran
///   y salen de la hoja ([orden] son ids de [gasesHoja], en cualquier orden).
/// - `pregunta`: una pregunta para razonar, con el dibujo de [escena] (uno
///   de [escenasPregunta]) si lo que se acaba de hacer ayuda a contestar.
class PasoSavia {
  const PasoSavia({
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
    this.escena = '',
    this.carga = '',
    this.desde = '',
    this.hacia = '',
    this.momento = '',
    this.parcial = '',
  });

  final String id;
  final String tipo;
  final String pregunta;

  /// La opción buena (todos los tipos menos `camino` y `gases`).
  final String respuesta;

  /// Lo que hay que tocar en `camino` (en orden) y en `gases` (en cualquier
  /// orden).
  final List<String> orden;

  final List<Opcion> opciones;

  /// Lo que dice Natu de una opción equivocada concreta, si no basta [mal].
  final Map<String, String> frases;

  final String escena;
  final String carga;
  final String desde;
  final String hacia;

  /// `dia` o `noche`, en los pasos `gases`.
  final String momento;

  /// Lo que dice Natu tras un toque bueno de `camino` o `gases`, si falta
  /// otro.
  final String parcial;

  /// Por qué es así, al acertar.
  final String bien;

  /// Lo que dice Natu al fallar, sin dar la respuesta.
  final String mal;

  /// Se añade a partir del segundo fallo.
  final String pista;

  /// Si el paso se resuelve con varios toques.
  bool get porPartes => tipo == 'camino' || tipo == 'gases';

  /// Las opciones válidas de este paso.
  List<String> get idsOpciones => switch (tipo) {
    'regar' => zonasRiego,
    'camino' => partesPlanta,
    'bolsas' => plantasBolsa,
    'vasos' => vasosPlanta,
    'tejido' => partesTallo,
    'gases' => gasesHoja,
    _ => [for (final o in opciones) o.id],
  };

  factory PasoSavia.desdeMapa(Map<String, dynamic> m) => PasoSavia(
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
    escena: m['escena'] as String? ?? '',
    carga: m['carga'] as String? ?? '',
    desde: m['desde'] as String? ?? '',
    hacia: m['hacia'] as String? ?? '',
    momento: m['momento'] as String? ?? '',
    parcial: m['parcial'] as String? ?? '',
    bien: m['bien'] as String? ?? '',
    mal: m['mal'] as String? ?? '',
    pista: m['pista'] as String? ?? '',
  );
}

class NivelSavia {
  const NivelSavia({
    required this.id,
    required this.nombre,
    required this.curso,
    required this.resumen,
    required this.intro,
    required this.despedida,
    required this.pasos,
  });

  final String id;
  final String nombre;
  final String curso;
  final String resumen;
  final String intro;
  final String despedida;
  final List<PasoSavia> pasos;

  factory NivelSavia.desdeMapa(Map<String, dynamic> m) => NivelSavia(
    id: m['id'] as String,
    nombre: m['nombre'] as String? ?? '',
    curso: m['curso'] as String? ?? '',
    resumen: m['resumen'] as String? ?? '',
    intro: m['intro'] as String? ?? '',
    despedida: m['despedida'] as String? ?? '',
    pasos: (m['pasos'] as List? ?? [])
        .cast<Map<String, dynamic>>()
        .map(PasoSavia.desdeMapa)
        .toList(),
  );
}

class LaboratorioSavia {
  LaboratorioSavia({required this.niveles}) {
    _comprobar();
  }

  final List<NivelSavia> niveles;

  factory LaboratorioSavia.desdeMapa(Map<String, dynamic> m) =>
      LaboratorioSavia(
        niveles: (m['niveles'] as List)
            .cast<Map<String, dynamic>>()
            .map(NivelSavia.desdeMapa)
            .toList(),
      );

  void _comprobar() {
    void exigir(bool condicion, String que) {
      if (!condicion) throw ArgumentError('El viaje de la savia: $que.');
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
        exigir(tiposPasoSavia.contains(p.tipo), 'tipo de $donde');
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
            p.orden.isNotEmpty &&
                p.orden.every(validas.contains) &&
                p.orden.toSet().length == p.orden.length,
            'lo que hay que tocar en $donde',
          );
          exigir(
            p.orden.length == 1 || p.parcial.isNotEmpty,
            'falta lo que se dice a medias en $donde',
          );
        } else {
          exigir(validas.contains(p.respuesta), 'respuesta de $donde');
        }
        switch (p.tipo) {
          case 'camino':
            exigir(
              p.orden.join(',') == partesPlanta.join(','),
              'el agua de $donde no sube de la raíz a las hojas',
            );
          case 'prediccion':
            final dibujos = resultadosPrediccion[p.escena];
            exigir(dibujos != null, 'escena de $donde');
            exigir(
              validas.length == dibujos!.length &&
                  validas.every(dibujos.contains),
              'los dibujos de $donde no son los de su escena',
            );
          case 'tejido':
            exigir(cargasSavia.contains(p.carga), 'carga de $donde');
            exigir(
              p.respuesta ==
                  tejidoDeVaso[p.carga == 'agua' ? 'xilema' : 'floema'],
              'en $donde los vasos no están donde se toca',
            );
          case 'vasos':
            exigir(
              cargasSavia.contains(p.carga) &&
                  sitiosSavia.contains(p.desde) &&
                  sitiosSavia.contains(p.hacia) &&
                  p.desde != p.hacia,
              'viaje de $donde',
            );
            // El agua sube por el xilema; el azúcar se reparte por el floema.
            exigir(
              p.respuesta == (p.carga == 'agua' ? 'xilema' : 'floema'),
              'en $donde la savia va por vasos que no son los suyos',
            );
          case 'gases':
            exigir(
              p.momento == 'dia' || p.momento == 'noche',
              'momento de $donde',
            );
            final buenos = p.momento == 'dia'
                ? {'co2-entra', 'o2-sale'}
                : {'o2-entra', 'co2-sale'};
            exigir(
              p.orden.toSet().containsAll(buenos) && p.orden.length == 2,
              'los gases de $donde no son los de la ${p.momento}',
            );
          case 'corte' || 'pregunta':
            exigir(
              p.opciones.every((o) => o.nombre.isNotEmpty),
              'opciones sin texto en $donde',
            );
            exigir(
              p.tipo == 'corte' ||
                  p.escena.isEmpty ||
                  escenasPregunta.contains(p.escena),
              'dibujo de $donde',
            );
        }
      }
    }
  }
}
