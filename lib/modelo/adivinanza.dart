import 'package:naturalmente/modelo/actividad.dart';

// Datos de «¿Quién soy?».
//
// - Fácil y Medio: un animal da pistas de una en una y hay que adivinarlo
//   entre varios con las menos pistas posibles.
// - Difícil: el animal se clasifica con una clave dicotómica, eligiendo en
//   cada pareja de frases la que lo describe hasta llegar a su grupo.

/// Una de las dos frases de una pareja de la clave. Lleva a otra pareja
/// ([siguiente]) o a un grupo ([grupo]).
class RamaClave {
  const RamaClave({required this.texto, this.siguiente = '', this.grupo = ''});

  final String texto;
  final String siguiente;
  final String grupo;

  factory RamaClave.desdeMapa(Map<String, dynamic> mapa) => RamaClave(
    texto: mapa['texto'] as String? ?? '',
    siguiente: mapa['siguiente'] as String? ?? '',
    grupo: mapa['grupo'] as String? ?? '',
  );
}

/// Una pareja de frases de la clave dicotómica.
class ParejaClave {
  const ParejaClave({required this.id, required this.a, required this.b});

  final String id;
  final RamaClave a;
  final RamaClave b;

  RamaClave rama(String lado) => lado == 'a' ? a : b;

  factory ParejaClave.desdeMapa(Map<String, dynamic> mapa) => ParejaClave(
    id: mapa['id'] as String,
    a: RamaClave.desdeMapa(mapa['a'] as Map<String, dynamic>),
    b: RamaClave.desdeMapa(mapa['b'] as Map<String, dynamic>),
  );
}

class AnimalAdivinanza {
  const AnimalAdivinanza({
    required this.id,
    required this.nombre,
    required this.conArticulo,
    required this.dibujo,
  });

  final String id;
  final String nombre;

  /// El nombre con su artículo, para frases como «No soy el conejo».
  final String conArticulo;
  final String dibujo;

  factory AnimalAdivinanza.desdeMapa(Map<String, dynamic> mapa) {
    return AnimalAdivinanza(
      id: mapa['id'] as String,
      nombre: mapa['nombre'] as String? ?? '',
      conArticulo: mapa['conArticulo'] as String? ?? '',
      dibujo: mapa['dibujo'] as String? ?? '',
    );
  }
}

class RondaAdivinanza {
  const RondaAdivinanza({
    required this.id,
    required this.respuesta,
    required this.pistas,
    required this.opciones,
    required this.frase,
    this.grupo = '',
    this.avisos = const {},
  });

  final String id;
  final String respuesta;

  /// El grupo al que lleva la clave, en un nivel con clave.
  final String grupo;

  /// Lo que dice Natu si en una pareja (por su id) se elige la frase que no
  /// describe al animal.
  final Map<String, String> avisos;

  final List<String> pistas;
  final List<String> opciones;

  /// Lo que explica Natu al acertar.
  final String frase;

  factory RondaAdivinanza.desdeMapa(Map<String, dynamic> mapa) {
    return RondaAdivinanza(
      id: mapa['id'] as String,
      respuesta: mapa['respuesta'] as String? ?? '',
      pistas: (mapa['pistas'] as List? ?? []).cast<String>(),
      opciones: (mapa['candidatos'] as List? ?? []).cast<String>(),
      frase: mapa['frase'] as String? ?? '',
      grupo: mapa['grupo'] as String? ?? '',
      avisos: (mapa['avisos'] as Map? ?? {}).cast<String, String>(),
    );
  }
}

class NivelAdivinanza {
  const NivelAdivinanza({
    required this.id,
    required this.nombre,
    required this.curso,
    required this.resumen,
    required this.intro,
    required this.curiosidad,
    required this.despedida,
    required this.rondas,
    this.clave = const [],
    this.grupos = const [],
  });

  /// La clave dicotómica; empieza por la primera pareja.
  final List<ParejaClave> clave;

  /// Los grupos a los que lleva la clave.
  final List<Opcion> grupos;

  bool get conClave => clave.isNotEmpty;

  ParejaClave pareja(String id) => clave.firstWhere((p) => p.id == id);

  String nombreGrupo(String id) => grupos.firstWhere((g) => g.id == id).nombre;

  /// Las parejas y la frase («a» o «b») que llevan hasta [grupo], o `null`
  /// si la clave no llega.
  List<(ParejaClave, String)>? camino(String grupo) {
    List<(ParejaClave, String)>? buscar(ParejaClave p, Set<String> vistas) {
      if (!vistas.add(p.id)) return null;
      for (final lado in const ['a', 'b']) {
        final rama = p.rama(lado);
        if (rama.grupo == grupo) return [(p, lado)];
        if (rama.siguiente.isEmpty) continue;
        final siguiente = clave
            .where((q) => q.id == rama.siguiente)
            .firstOrNull;
        if (siguiente == null) continue;
        final resto = buscar(siguiente, vistas);
        if (resto != null) return [(p, lado), ...resto];
      }
      return null;
    }

    return clave.isEmpty ? null : buscar(clave.first, {});
  }

  final String id;
  final String nombre;
  final String curso;
  final String resumen;
  final String intro;
  final String curiosidad;
  final String despedida;
  final List<RondaAdivinanza> rondas;

  factory NivelAdivinanza.desdeMapa(Map<String, dynamic> mapa) {
    return NivelAdivinanza(
      id: mapa['id'] as String,
      nombre: mapa['nombre'] as String? ?? '',
      curso: mapa['curso'] as String? ?? '',
      resumen: mapa['resumen'] as String? ?? '',
      intro: mapa['intro'] as String? ?? '',
      curiosidad: mapa['curiosidad'] as String? ?? '',
      despedida: mapa['despedida'] as String? ?? '',
      rondas: (mapa['rondas'] as List? ?? [])
          .cast<Map<String, dynamic>>()
          .map(RondaAdivinanza.desdeMapa)
          .toList(),
      clave: (mapa['clave'] as List? ?? [])
          .cast<Map<String, dynamic>>()
          .map(ParejaClave.desdeMapa)
          .toList(),
      grupos: (mapa['grupos'] as List? ?? [])
          .cast<Map<String, dynamic>>()
          .map(Opcion.desdeMapa)
          .toList(),
    );
  }
}

class Adivinanza {
  Adivinanza({required this.animales, required this.niveles}) {
    _comprobar();
  }

  final List<AnimalAdivinanza> animales;
  final List<NivelAdivinanza> niveles;

  AnimalAdivinanza animal(String id) => animales.firstWhere((a) => a.id == id);

  factory Adivinanza.desdeMapa(Map<String, dynamic> mapa) {
    return Adivinanza(
      animales: (mapa['animales'] as List)
          .cast<Map<String, dynamic>>()
          .map(AnimalAdivinanza.desdeMapa)
          .toList(),
      niveles: (mapa['niveles'] as List)
          .cast<Map<String, dynamic>>()
          .map(NivelAdivinanza.desdeMapa)
          .toList(),
    );
  }

  void _comprobar() {
    if (niveles.map((n) => n.id).join(',') != 'facil,medio,dificil') {
      throw ArgumentError('¿Quién soy? necesita Fácil, Medio y Difícil.');
    }
    final ids = {for (final a in animales) a.id};
    for (final nivel in niveles) {
      if (nivel.nombre.isEmpty ||
          nivel.curso.isEmpty ||
          nivel.intro.isEmpty ||
          nivel.curiosidad.isEmpty ||
          nivel.despedida.isEmpty ||
          nivel.rondas.isEmpty) {
        throw ArgumentError(
          'El nivel ${nivel.id} de ¿Quién soy? está incompleto.',
        );
      }
      if (nivel.conClave) {
        _comprobarClave(nivel, ids);
        continue;
      }
      for (final ronda in nivel.rondas) {
        if (ronda.pistas.length < 2 ||
            ronda.frase.isEmpty ||
            !ronda.opciones.contains(ronda.respuesta) ||
            ronda.opciones.toSet().length != ronda.opciones.length ||
            !ronda.opciones.every(ids.contains)) {
          throw ArgumentError('La ronda ${ronda.id} está incompleta.');
        }
      }
    }
  }

  void _comprobarClave(NivelAdivinanza nivel, Set<String> animales) {
    void exigir(bool condicion, String que) {
      if (!condicion) throw ArgumentError('Clave de ¿Quién soy?: $que.');
    }

    final parejas = {for (final p in nivel.clave) p.id};
    final grupos = {for (final g in nivel.grupos) g.id};
    exigir(parejas.length == nivel.clave.length, 'parejas repetidas');
    exigir(grupos.length == nivel.grupos.length, 'grupos repetidos');
    final llegan = <String>[];
    final apuntadas = <String>[];
    for (final p in nivel.clave) {
      for (final rama in [p.a, p.b]) {
        exigir(rama.texto.isNotEmpty, 'frase vacía en la pareja ${p.id}');
        exigir(
          (rama.siguiente.isEmpty) != (rama.grupo.isEmpty),
          'cada frase de ${p.id} lleva a otra pareja o a un grupo',
        );
        if (rama.grupo.isNotEmpty) {
          exigir(grupos.contains(rama.grupo), 'grupo ${rama.grupo}');
          llegan.add(rama.grupo);
        } else {
          exigir(parejas.contains(rama.siguiente), 'pareja ${rama.siguiente}');
          apuntadas.add(rama.siguiente);
        }
      }
    }
    // Es un árbol: cada grupo sale una vez y cada pareja, salvo la primera,
    // tiene una sola frase que lleva a ella.
    exigir(
      llegan.length == grupos.length && llegan.toSet().length == grupos.length,
      'cada grupo tiene que salir una sola vez',
    );
    exigir(
      apuntadas.toSet().length == apuntadas.length &&
          apuntadas.toSet().containsAll(parejas.skip(1)) &&
          !apuntadas.contains(nivel.clave.first.id),
      'la clave no es un árbol que empieza en la primera pareja',
    );
    for (final g in nivel.grupos) {
      exigir(g.nombre.isNotEmpty, 'el grupo ${g.id} no tiene nombre');
      exigir(nivel.camino(g.id) != null, 'la clave no llega a ${g.id}');
    }
    final respuestas = <String>{};
    for (final ronda in nivel.rondas) {
      exigir(animales.contains(ronda.respuesta), 'animal ${ronda.respuesta}');
      exigir(respuestas.add(ronda.respuesta), '${ronda.respuesta} repetido');
      exigir(ronda.frase.isNotEmpty, 'falta la frase de ${ronda.id}');
      final camino = nivel.camino(ronda.grupo);
      exigir(camino != null, 'grupo de ${ronda.id}');
      for (final (pareja, _) in camino!) {
        exigir(
          (ronda.avisos[pareja.id] ?? '').isNotEmpty,
          'falta qué decir en la pareja ${pareja.id} de ${ronda.id}',
        );
      }
    }
  }
}
