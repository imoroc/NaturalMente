import 'package:naturalmente/modelo/actividad.dart';

// Datos de «La película de la planta». Cada rollo es la vida de una planta
// contada en fotogramas.
//
// - En los rollos de tira, los fotogramas se llenan en orden, de izquierda a
//   derecha, con las cartas de la bandeja. La bandeja no se mueve: cada carta
//   tiene su sitio fijo, y el sitio de la carta que toca cambia en cada rollo.
//   Algunos fotogramas pueden venir ya puestos, para que la película empiece
//   o acabe en otro momento, y la bandeja puede traer cartas de otras plantas.
// - En los rollos de vivero, la planta madre tiene hijas sin semillas: se
//   lleva a la maceta el trozo que puede crecer y la película enseña cómo se
//   hace una planta igual que su madre.

/// Plantas que sabe dibujar `lib/ui/dibujos_pelicula.dart`.
const plantasPelicula = {'judia', 'girasol', 'tomatera', 'encina'};

/// Momentos de la vida de la planta que se pueden dibujar.
const fasesPelicula = {
  'semilla',
  'germina',
  'brote',
  'planta',
  'flor',
  'poliniza',
  'fruto',
};

/// Plantas con hijas sin semillas y los trozos de cada una que sabe dibujar
/// `lib/ui/dibujos_vivero.dart`.
const trozosVivero = {
  'patata': {'trozo-ojo', 'trozo-liso', 'hoja'},
  'fresa': {'estolon', 'fresa', 'flor'},
  'tulipan': {'bulbo', 'petalo', 'hoja'},
  'geranio': {'esqueje', 'flor', 'hoja'},
};

/// La película de un rollo de vivero: del trozo plantado a la planta hija.
const fasesVivero = ['trozo', 'raices', 'brote', 'hija'];

/// Una carta de la bandeja.
class CartaPelicula {
  const CartaPelicula({
    required this.id,
    required this.nombre,
    required this.fase,
    required this.aviso,
    this.planta = '',
  });

  final String id;
  final String nombre;

  /// Qué momento se dibuja, de [fasesPelicula].
  final String fase;

  /// De qué planta es, si no es la del rollo.
  final String planta;

  /// Lo que dice Natu si se pone donde no toca.
  final String aviso;

  factory CartaPelicula.desdeMapa(Map<String, dynamic> mapa) {
    return CartaPelicula(
      id: mapa['id'] as String,
      nombre: mapa['nombre'] as String? ?? '',
      fase: mapa['fase'] as String? ?? '',
      aviso: mapa['aviso'] as String? ?? '',
      planta: mapa['planta'] as String? ?? '',
    );
  }
}

/// Un fotograma de la tira. Su carta es la de la bandeja con el mismo id,
/// salvo si viene ya puesto: entonces se dibuja con su [fase] y su [planta].
class FotogramaPelicula {
  const FotogramaPelicula({
    required this.id,
    required this.como,
    required this.pista,
    this.dado = false,
    this.fase = '',
    this.planta = '',
  });

  final String id;

  /// El fotograma ya viene puesto en la tira: no hay que llenarlo.
  final bool dado;

  /// Qué se dibuja en un fotograma dado, de [fasesPelicula].
  final String fase;

  /// De qué planta es un fotograma dado, si no es la del rollo.
  final String planta;

  /// Lo que dice Natu al poner la carta buena.
  final String como;

  /// Ayuda a partir del segundo intento.
  final String pista;

  factory FotogramaPelicula.desdeMapa(Map<String, dynamic> mapa) {
    return FotogramaPelicula(
      id: mapa['id'] as String,
      como: mapa['como'] as String? ?? '',
      pista: mapa['pista'] as String? ?? '',
      dado: mapa['dado'] as bool? ?? false,
      fase: mapa['fase'] as String? ?? '',
      planta: mapa['planta'] as String? ?? '',
    );
  }
}

/// Un trozo de la planta madre que se puede llevar a la maceta.
class TrozoVivero {
  const TrozoVivero({
    required this.id,
    required this.nombre,
    required this.aviso,
  });

  final String id;
  final String nombre;

  /// Lo que dice Natu cuando ese trozo plantado no crece.
  final String aviso;

  factory TrozoVivero.desdeMapa(Map<String, dynamic> mapa) => TrozoVivero(
    id: mapa['id'] as String,
    nombre: mapa['nombre'] as String? ?? '',
    aviso: mapa['aviso'] as String? ?? '',
  );
}

class RolloPelicula {
  const RolloPelicula({
    required this.id,
    required this.planta,
    required this.titulo,
    required this.bien,
    required this.fotogramas,
    required this.bandeja,
    this.tipo = 'tira',
    this.pregunta = '',
    this.trozos = const [],
    this.respuesta = '',
    this.como = '',
    this.pista = '',
  });

  /// `tira` (se ordenan los fotogramas) o `vivero` (se planta un trozo).
  final String tipo;

  /// Lo que se pregunta en un rollo de vivero.
  final String pregunta;

  /// Los trozos de la madre, en su sitio fijo, en un rollo de vivero.
  final List<TrozoVivero> trozos;

  /// El trozo que crece, en un rollo de vivero.
  final String respuesta;

  /// Lo que dice Natu al plantar el trozo bueno, antes de la película.
  final String como;

  /// Ayuda a partir del segundo intento, en un rollo de vivero.
  final String pista;

  bool get vivero => tipo == 'vivero';

  /// Cuántos pasos cuenta el rollo para el progreso.
  int get pasos => vivero ? 1 : porLlenar.length;

  /// Los fotogramas que hay que llenar, en orden.
  List<FotogramaPelicula> get porLlenar =>
      fotogramas.where((f) => !f.dado).toList();

  /// La planta que se dibuja en [carta].
  String plantaDe(CartaPelicula carta) =>
      carta.planta.isEmpty ? planta : carta.planta;

  /// Qué se dibuja en el fotograma [indice] cuando está lleno.
  ({String planta, String fase}) dibujo(int indice) {
    final fotograma = fotogramas[indice];
    if (fotograma.dado) {
      return (
        planta: fotograma.planta.isEmpty ? planta : fotograma.planta,
        fase: fotograma.fase,
      );
    }
    final carta = this.carta(fotograma.id)!;
    return (planta: plantaDe(carta), fase: carta.fase);
  }

  TrozoVivero? trozo(String id) {
    for (final trozo in trozos) {
      if (trozo.id == id) return trozo;
    }
    return null;
  }

  final String id;

  /// Qué planta sale en la película, de [plantasPelicula].
  final String planta;

  final String titulo;

  /// Lo que dice Natu cuando se proyecta la película entera.
  final String bien;

  final List<FotogramaPelicula> fotogramas;

  /// Las cartas en su sitio fijo. Puede haber cartas que no van en la tira.
  final List<CartaPelicula> bandeja;

  CartaPelicula? carta(String id) {
    for (final carta in bandeja) {
      if (carta.id == id) return carta;
    }
    return null;
  }

  factory RolloPelicula.desdeMapa(Map<String, dynamic> mapa) {
    return RolloPelicula(
      id: mapa['id'] as String,
      planta: mapa['planta'] as String? ?? '',
      titulo: mapa['titulo'] as String? ?? '',
      bien: mapa['bien'] as String? ?? '',
      tipo: mapa['tipo'] as String? ?? 'tira',
      pregunta: mapa['pregunta'] as String? ?? '',
      respuesta: mapa['respuesta'] as String? ?? '',
      como: mapa['como'] as String? ?? '',
      pista: mapa['pista'] as String? ?? '',
      trozos: (mapa['trozos'] as List? ?? [])
          .cast<Map<String, dynamic>>()
          .map(TrozoVivero.desdeMapa)
          .toList(),
      fotogramas: (mapa['fotogramas'] as List? ?? [])
          .cast<Map<String, dynamic>>()
          .map(FotogramaPelicula.desdeMapa)
          .toList(),
      bandeja: (mapa['bandeja'] as List? ?? [])
          .cast<Map<String, dynamic>>()
          .map(CartaPelicula.desdeMapa)
          .toList(),
    );
  }
}

class NivelPelicula {
  const NivelPelicula({
    required this.id,
    required this.nombre,
    required this.curso,
    required this.resumen,
    required this.intro,
    required this.curiosidad,
    required this.despedida,
    required this.rollos,
    this.preguntaFinal,
  });

  final String id;
  final String nombre;
  final String curso;
  final String resumen;
  final String intro;
  final String curiosidad;
  final String despedida;
  final List<RolloPelicula> rollos;

  /// Una pregunta para pensar después del último rollo.
  final PreguntaExtra? preguntaFinal;

  factory NivelPelicula.desdeMapa(Map<String, dynamic> mapa) {
    return NivelPelicula(
      id: mapa['id'] as String,
      nombre: mapa['nombre'] as String? ?? '',
      curso: mapa['curso'] as String? ?? '',
      resumen: mapa['resumen'] as String? ?? '',
      intro: mapa['intro'] as String? ?? '',
      curiosidad: mapa['curiosidad'] as String? ?? '',
      despedida: mapa['despedida'] as String? ?? '',
      rollos: (mapa['rollos'] as List? ?? [])
          .cast<Map<String, dynamic>>()
          .map(RolloPelicula.desdeMapa)
          .toList(),
      preguntaFinal: mapa['preguntaFinal'] == null
          ? null
          : PreguntaExtra.desdeMapa(
              mapa['preguntaFinal'] as Map<String, dynamic>,
            ),
    );
  }
}

class Pelicula {
  Pelicula({required this.niveles}) {
    _comprobar();
  }

  final List<NivelPelicula> niveles;

  factory Pelicula.desdeMapa(Map<String, dynamic> mapa) {
    return Pelicula(
      niveles: (mapa['niveles'] as List)
          .cast<Map<String, dynamic>>()
          .map(NivelPelicula.desdeMapa)
          .toList(),
    );
  }

  void _comprobar() {
    if (niveles.map((n) => n.id).join(',') != 'facil,medio,dificil') {
      throw ArgumentError('La película necesita Fácil, Medio y Difícil.');
    }
    bool frase(String texto) => texto.isNotEmpty && texto.endsWith('.');
    for (final nivel in niveles) {
      if (nivel.nombre.isEmpty ||
          nivel.curso.isEmpty ||
          nivel.intro.isEmpty ||
          nivel.curiosidad.isEmpty ||
          nivel.despedida.isEmpty ||
          nivel.rollos.isEmpty) {
        throw ArgumentError(
          'El nivel ${nivel.id} de la película está incompleto.',
        );
      }
      for (final rollo in nivel.rollos) {
        if (rollo.vivero) {
          _comprobarVivero(rollo, frase);
          continue;
        }
        final cartas = rollo.bandeja.map((c) => c.id).toList();
        final tira = rollo.fotogramas.map((f) => f.id).toList();
        final porLlenar = rollo.porLlenar.map((f) => f.id).toList();
        if (!plantasPelicula.contains(rollo.planta) ||
            rollo.titulo.isEmpty ||
            !frase(rollo.bien) ||
            tira.length < 3 ||
            porLlenar.length < 2 ||
            tira.toSet().length != tira.length ||
            cartas.toSet().length != cartas.length ||
            !porLlenar.every(cartas.contains)) {
          throw ArgumentError('El rollo ${rollo.id} está incompleto.');
        }
        for (final fotograma in rollo.fotogramas) {
          if (fotograma.dado) {
            if (!fasesPelicula.contains(fotograma.fase) ||
                (fotograma.planta.isNotEmpty &&
                    !plantasPelicula.contains(fotograma.planta))) {
              throw ArgumentError(
                'El fotograma ${fotograma.id} de ${rollo.id} no se sabe '
                'dibujar.',
              );
            }
            continue;
          }
          if (!frase(fotograma.como) || !frase(fotograma.pista)) {
            throw ArgumentError(
              'El fotograma ${fotograma.id} de ${rollo.id} está incompleto.',
            );
          }
        }
        for (final carta in rollo.bandeja) {
          if (carta.nombre.isEmpty ||
              !fasesPelicula.contains(carta.fase) ||
              (carta.planta.isNotEmpty &&
                  !plantasPelicula.contains(carta.planta)) ||
              !frase(carta.aviso)) {
            throw ArgumentError(
              'La carta ${carta.id} de ${rollo.id} está incompleta.',
            );
          }
        }
      }
    }
  }

  void _comprobarVivero(RolloPelicula rollo, bool Function(String) frase) {
    final dibujables = trozosVivero[rollo.planta];
    final ids = rollo.trozos.map((t) => t.id).toList();
    if (dibujables == null ||
        rollo.titulo.isEmpty ||
        rollo.pregunta.isEmpty ||
        !frase(rollo.bien) ||
        !frase(rollo.como) ||
        !frase(rollo.pista) ||
        rollo.fotogramas.isNotEmpty ||
        rollo.bandeja.isNotEmpty ||
        ids.length < 3 ||
        ids.toSet().length != ids.length ||
        !ids.every(dibujables.contains) ||
        !ids.contains(rollo.respuesta)) {
      throw ArgumentError('El rollo de vivero ${rollo.id} está incompleto.');
    }
    for (final trozo in rollo.trozos) {
      if (trozo.nombre.isEmpty ||
          (trozo.id != rollo.respuesta && !frase(trozo.aviso))) {
        throw ArgumentError(
          'El trozo ${trozo.id} de ${rollo.id} está incompleto.',
        );
      }
    }
  }
}
