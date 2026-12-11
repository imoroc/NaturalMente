import 'package:naturalmente/modelo/actividad.dart';

// Datos de «¿Huevo o barriga?». En Fácil se separan animales según cómo
// nacen. En Medio se empareja cada cría con su adulto (quién se parece a sus
// padres y quién cambia de forma) y se ordena un ciclo de vida. En Difícil se
// comparan los tipos de desarrollo y se clasifican ovíparos, vivíparos y
// ovovivíparos.

/// Medio: una cría y el adulto en que se convierte.
class ParejaCria {
  const ParejaCria({
    required this.id,
    required this.nombre,
    required this.adulto,
    required this.cambia,
    required this.frase,
    required this.pista,
  });

  /// La cría (también es el id de su dibujo).
  final String id;
  final String nombre;
  final Opcion adulto;

  /// Si al crecer cambia de forma (metamorfosis) o ya se parece a sus padres.
  final bool cambia;

  /// Lo que se explica al emparejarla bien.
  final String frase;

  /// Lo que se dice si se elige otro adulto.
  final String pista;

  factory ParejaCria.desdeMapa(Map<String, dynamic> mapa) => ParejaCria(
    id: mapa['id'] as String,
    nombre: mapa['nombre'] as String,
    adulto: Opcion.desdeMapa(mapa['adulto'] as Map<String, dynamic>),
    cambia: mapa['cambia'] as bool? ?? false,
    frase: mapa['frase'] as String? ?? '',
    pista: mapa['pista'] as String? ?? '',
  );
}

/// Difícil: un animal con sus fases, para decir qué desarrollo tiene.
class DesarrolloAnimal {
  const DesarrolloAnimal({
    required this.id,
    required this.nombre,
    required this.etapas,
    required this.tipo,
    required this.frases,
    required this.curiosidad,
  });

  final String id;
  final String nombre;

  /// Las fases, en orden; cada id es también el de su dibujo.
  final List<Opcion> etapas;

  /// El tipo de desarrollo: `completa`, `incompleta` o `directo`.
  final String tipo;

  /// Lo que se explica al elegir cada tipo.
  final Map<String, String> frases;
  final String curiosidad;

  factory DesarrolloAnimal.desdeMapa(Map<String, dynamic> mapa) =>
      DesarrolloAnimal(
        id: mapa['id'] as String,
        nombre: mapa['nombre'] as String,
        etapas: (mapa['etapas'] as List? ?? [])
            .cast<Map<String, dynamic>>()
            .map(Opcion.desdeMapa)
            .toList(),
        tipo: mapa['tipo'] as String? ?? '',
        frases: Map<String, String>.from(mapa['frases'] as Map? ?? const {}),
        curiosidad: mapa['curiosidad'] as String? ?? '',
      );
}

class CicloVida {
  const CicloVida({
    required this.id,
    required this.nombre,
    required this.intro,
    required this.pista,
    required this.curiosidad,
    required this.pasos,
    required this.respuesta,
    required this.frases,
    required this.pregunta,
  });

  final String id;
  final String nombre;
  final String intro;
  final String pista;
  final String curiosidad;
  final List<Opcion> pasos;
  final List<String> respuesta;
  final Map<String, String> frases;
  final PreguntaExtra pregunta;

  Opcion paso(String id) => pasos.firstWhere((paso) => paso.id == id);

  factory CicloVida.desdeMapa(Map<String, dynamic> mapa) {
    return CicloVida(
      id: mapa['id'] as String,
      nombre: mapa['nombre'] as String,
      intro: mapa['intro'] as String? ?? '',
      pista: mapa['pista'] as String? ?? '',
      curiosidad: mapa['curiosidad'] as String? ?? '',
      pasos: (mapa['pasos'] as List? ?? [])
          .cast<Map<String, dynamic>>()
          .map(Opcion.desdeMapa)
          .toList(),
      respuesta: (mapa['respuesta'] as List? ?? []).cast<String>(),
      frases: Map<String, String>.from(mapa['frases'] as Map? ?? const {}),
      pregunta: PreguntaExtra.desdeMapa(
        mapa['pregunta'] as Map<String, dynamic>,
      ),
    );
  }
}

class NivelNacimiento {
  const NivelNacimiento({
    required this.id,
    required this.nombre,
    required this.curso,
    required this.resumen,
    required this.intro,
    this.animales = const [],
    this.ciclos = const [],
    this.parejas = const [],
    this.tipos = const [],
    this.desarrollos = const [],
    this.grupos = const [],
    this.explicaciones = const {},
    this.seres = const [],
  });

  final String id;
  final String nombre;
  final String curso;
  final String resumen;
  final String intro;
  final List<String> animales;
  final List<CicloVida> ciclos;

  /// Medio: crías para emparejar con su adulto.
  final List<ParejaCria> parejas;

  /// Difícil: los tipos de desarrollo y los animales que se comparan.
  final List<Opcion> tipos;
  final List<DesarrolloAnimal> desarrollos;

  /// Difícil: cómo nace cada animal (ovíparo, vivíparo u ovovivíparo), con
  /// una explicación corta de cada grupo y los animales que se separan.
  final List<Opcion> grupos;
  final Map<String, String> explicaciones;
  final List<Reto> seres;

  bool get ordenaCiclos => ciclos.isNotEmpty;

  /// Fácil: separar animales entre el huevo y la barriga.
  bool get separaAnimales => animales.isNotEmpty;

  factory NivelNacimiento.desdeMapa(Map<String, dynamic> mapa) {
    return NivelNacimiento(
      id: mapa['id'] as String,
      nombre: mapa['nombre'] as String,
      curso: mapa['curso'] as String,
      resumen: mapa['resumen'] as String? ?? '',
      intro: mapa['intro'] as String? ?? '',
      animales: (mapa['animales'] as List? ?? []).cast<String>(),
      ciclos: (mapa['ciclos'] as List? ?? [])
          .cast<Map<String, dynamic>>()
          .map(CicloVida.desdeMapa)
          .toList(),
      parejas: (mapa['parejas'] as List? ?? [])
          .cast<Map<String, dynamic>>()
          .map(ParejaCria.desdeMapa)
          .toList(),
      tipos: (mapa['tipos'] as List? ?? [])
          .cast<Map<String, dynamic>>()
          .map(Opcion.desdeMapa)
          .toList(),
      desarrollos: (mapa['desarrollos'] as List? ?? [])
          .cast<Map<String, dynamic>>()
          .map(DesarrolloAnimal.desdeMapa)
          .toList(),
      grupos: (mapa['grupos'] as List? ?? [])
          .cast<Map<String, dynamic>>()
          .map(Opcion.desdeMapa)
          .toList(),
      explicaciones: Map<String, String>.from(
        mapa['explicaciones'] as Map? ?? const {},
      ),
      seres: (mapa['seres'] as List? ?? [])
          .cast<Map<String, dynamic>>()
          .map(Reto.desdeMapa)
          .toList(),
    );
  }
}

class Nacimiento {
  Nacimiento({
    required this.nidos,
    required this.animales,
    required this.niveles,
  }) {
    _comprobar();
  }

  final List<Opcion> nidos;
  final List<Reto> animales;
  final List<NivelNacimiento> niveles;

  Reto animal(String id) => animales.firstWhere((animal) => animal.id == id);

  Opcion nido(String id) => nidos.firstWhere((nido) => nido.id == id);

  factory Nacimiento.desdeMapa(Map<String, dynamic> mapa) {
    return Nacimiento(
      nidos: (mapa['nidos'] as List)
          .cast<Map<String, dynamic>>()
          .map(Opcion.desdeMapa)
          .toList(),
      animales: (mapa['animales'] as List)
          .cast<Map<String, dynamic>>()
          .map(Reto.desdeMapa)
          .toList(),
      niveles: (mapa['niveles'] as List)
          .cast<Map<String, dynamic>>()
          .map(NivelNacimiento.desdeMapa)
          .toList(),
    );
  }

  void _comprobar() {
    const destinos = {'huevo', 'barriga'};
    final idsNidos = nidos.map((nido) => nido.id).toSet();
    if (idsNidos.length != nidos.length ||
        !idsNidos.containsAll(destinos) ||
        idsNidos.length != destinos.length ||
        nidos.any((nido) => nido.nombre.isEmpty)) {
      throw ArgumentError(
        '¿Huevo o barriga? necesita los nidos huevo y barriga.',
      );
    }
    final idsAnimales = animales.map((animal) => animal.id).toSet();
    if (idsAnimales.length != animales.length) {
      throw ArgumentError('Hay animales repetidos en ¿Huevo o barriga?.');
    }
    for (final animal in animales) {
      if (animal.nombre.isEmpty ||
          animal.pregunta.isEmpty ||
          animal.pista.isEmpty ||
          animal.curiosidad.isEmpty ||
          !destinos.contains(animal.respuesta) ||
          !destinos.every((id) => animal.frases[id]?.isNotEmpty == true)) {
        throw ArgumentError('El animal ${animal.id} está incompleto.');
      }
    }
    const esperados = ['facil', 'medio', 'dificil'];
    if (niveles.map((nivel) => nivel.id).toList().join(',') !=
        esperados.join(',')) {
      throw ArgumentError('¿Huevo o barriga? necesita Fácil, Medio y Difícil.');
    }
    for (final nivel in niveles) {
      if (nivel.nombre.isEmpty || nivel.curso.isEmpty || nivel.intro.isEmpty) {
        throw ArgumentError('Al nivel ${nivel.id} le faltan textos.');
      }
      switch (nivel.id) {
        case 'facil':
          _comprobarClasificacion(nivel, idsAnimales);
        case 'medio':
          _comprobarParejas(nivel);
          _comprobarCiclos(nivel);
        default:
          _comprobarDesarrollos(nivel);
          _comprobarGrupos(nivel);
      }
    }
  }

  void _comprobarParejas(NivelNacimiento nivel) {
    final crias = nivel.parejas.map((p) => p.id).toSet();
    final adultos = nivel.parejas.map((p) => p.adulto.id).toSet();
    if (nivel.parejas.length < 3 ||
        crias.length != nivel.parejas.length ||
        adultos.length != nivel.parejas.length ||
        !nivel.parejas.any((p) => p.cambia) ||
        nivel.parejas.every((p) => p.cambia) ||
        nivel.parejas.any(
          (p) =>
              p.nombre.isEmpty ||
              p.adulto.nombre.isEmpty ||
              p.frase.isEmpty ||
              p.pista.isEmpty,
        )) {
      throw ArgumentError(
        'Las parejas del nivel ${nivel.id} están incompletas.',
      );
    }
  }

  void _comprobarDesarrollos(NivelNacimiento nivel) {
    final tipos = nivel.tipos.map((t) => t.id).toSet();
    if (tipos.length < 2 ||
        tipos.length != nivel.tipos.length ||
        nivel.desarrollos.length < 2 ||
        nivel.desarrollos.map((d) => d.tipo).toSet().length < 2) {
      throw ArgumentError('El nivel ${nivel.id} necesita tipos de desarrollo.');
    }
    for (final d in nivel.desarrollos) {
      if (d.nombre.isEmpty ||
          d.curiosidad.isEmpty ||
          d.etapas.length < 2 ||
          d.etapas.any((e) => e.nombre.isEmpty) ||
          !tipos.contains(d.tipo) ||
          !tipos.every((t) => d.frases[t]?.isNotEmpty == true)) {
        throw ArgumentError('El desarrollo ${d.id} está incompleto.');
      }
    }
  }

  void _comprobarGrupos(NivelNacimiento nivel) {
    final grupos = nivel.grupos.map((g) => g.id).toSet();
    if (grupos.length < 2 ||
        grupos.length != nivel.grupos.length ||
        !grupos.every((g) => nivel.explicaciones[g]?.isNotEmpty == true) ||
        nivel.seres.map((s) => s.id).toSet().length != nivel.seres.length) {
      throw ArgumentError('El nivel ${nivel.id} necesita grupos completos.');
    }
    for (final ser in nivel.seres) {
      if (ser.nombre.isEmpty ||
          ser.pista.isEmpty ||
          ser.curiosidad.isEmpty ||
          !grupos.contains(ser.respuesta) ||
          !grupos.every((g) => ser.frases[g]?.isNotEmpty == true)) {
        throw ArgumentError('El animal ${ser.id} está incompleto.');
      }
    }
    if (!grupos.every((g) => nivel.seres.any((s) => s.respuesta == g))) {
      throw ArgumentError(
        'Cada grupo del nivel ${nivel.id} necesita animales.',
      );
    }
  }

  void _comprobarClasificacion(NivelNacimiento nivel, Set<String> idsAnimales) {
    final referencias = nivel.animales.toSet();
    if (nivel.ciclos.isNotEmpty ||
        referencias.length != nivel.animales.length ||
        referencias.length < 4 ||
        !idsAnimales.containsAll(referencias)) {
      throw ArgumentError('El nivel ${nivel.id} tiene animales inválidos.');
    }
    final respuestas = referencias.map((id) => animal(id).respuesta).toSet();
    if (respuestas.length != 2) {
      throw ArgumentError(
        'El nivel ${nivel.id} necesita animales de huevo y de barriga.',
      );
    }
  }

  void _comprobarCiclos(NivelNacimiento nivel) {
    if (nivel.animales.isNotEmpty || nivel.ciclos.isEmpty) {
      throw ArgumentError('El nivel ${nivel.id} necesita ciclos de vida.');
    }
    final idsCiclos = nivel.ciclos.map((ciclo) => ciclo.id).toSet();
    if (idsCiclos.length != nivel.ciclos.length) {
      throw ArgumentError('El nivel ${nivel.id} repite un ciclo.');
    }
    for (final ciclo in nivel.ciclos) {
      final pasos = ciclo.pasos.map((paso) => paso.id).toSet();
      if (ciclo.nombre.isEmpty ||
          ciclo.intro.isEmpty ||
          ciclo.pista.isEmpty ||
          ciclo.curiosidad.isEmpty ||
          pasos.length < 3 ||
          pasos.length != ciclo.pasos.length ||
          ciclo.pasos.any((paso) => paso.nombre.isEmpty) ||
          ciclo.respuesta.length != pasos.length ||
          ciclo.respuesta.toSet().length != pasos.length ||
          !pasos.containsAll(ciclo.respuesta)) {
        throw ArgumentError('El ciclo ${ciclo.id} está incompleto.');
      }
      for (final clave in [
        'incompleto',
        'bien',
        for (var i = 0; i < ciclo.respuesta.length - 1; i++) 'mal$i',
      ]) {
        if (ciclo.frases[clave]?.isNotEmpty != true) {
          throw ArgumentError('Al ciclo ${ciclo.id} le falta la frase $clave.');
        }
      }
      ciclo.pregunta.comprobar(ciclo.id);
    }
  }
}
