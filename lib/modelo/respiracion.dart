import 'package:naturalmente/modelo/actividad.dart';

// Datos de «¿Cómo respira?»: sale un animal cada vez y se lleva a su forma
// de respirar. Una lupa enseña en el propio animal el órgano con el que
// respira (las branquias del pez, los agujeritos del saltamontes, la piel
// húmeda de la lombriz) sin decir el nombre de la caja.
//
// - Fácil: pulmones o branquias, con animales de agua que despistan.
// - Medio: pulmones, branquias, tráqueas o piel.
// - Difícil: seis formas, también piel y pulmones a la vez y el oxígeno
//   que entra por todo el cuerpo.

/// Lo que se ve con la lupa. Cada uno tiene su dibujo.
const organosRespiracion = {
  'pulmones',
  'espiraculo',
  'nariz',
  'branquias',
  'branquias-patas',
  'traqueas',
  'piel',
  'piel-pulmones',
  'todo-cuerpo',
  'neumostoma',
};

/// Un animal que hay que llevar a su forma de respirar.
class AnimalRespira {
  const AnimalRespira({
    required this.id,
    required this.nombre,
    required this.forma,
    required this.organo,
    required this.lupa,
    required this.bien,
    required this.mal,
  });

  /// También es el dibujo.
  final String id;
  final String nombre;

  /// La forma de respirar correcta.
  final String forma;

  /// Qué dibujo enseña la lupa (ver [organosRespiracion]).
  final String organo;

  /// Lo que se observa con la lupa, sin nombrar la caja.
  final String lupa;

  /// Por qué es así, al acertar.
  final String bien;

  /// Una pista al fallar, sin dar la respuesta.
  final String mal;

  factory AnimalRespira.desdeMapa(Map<String, dynamic> m) => AnimalRespira(
    id: m['id'] as String,
    nombre: m['nombre'] as String? ?? '',
    forma: m['forma'] as String,
    organo: m['organo'] as String,
    lupa: m['lupa'] as String? ?? '',
    bien: m['bien'] as String? ?? '',
    mal: m['mal'] as String? ?? '',
  );
}

class NivelRespira {
  const NivelRespira({
    required this.id,
    required this.nombre,
    required this.curso,
    required this.resumen,
    required this.intro,
    required this.despedida,
    required this.formas,
    required this.animales,
  });

  final String id;
  final String nombre;
  final String curso;
  final String resumen;
  final String intro;
  final String despedida;

  /// Las cajas: 2 en Fácil, 4 en Medio y 6 en Difícil.
  final List<Opcion> formas;
  final List<AnimalRespira> animales;

  factory NivelRespira.desdeMapa(Map<String, dynamic> m) => NivelRespira(
    id: m['id'] as String,
    nombre: m['nombre'] as String? ?? '',
    curso: m['curso'] as String? ?? '',
    resumen: m['resumen'] as String? ?? '',
    intro: m['intro'] as String? ?? '',
    despedida: m['despedida'] as String? ?? '',
    formas: (m['formas'] as List? ?? [])
        .cast<Map<String, dynamic>>()
        .map(Opcion.desdeMapa)
        .toList(),
    animales: (m['animales'] as List? ?? [])
        .cast<Map<String, dynamic>>()
        .map(AnimalRespira.desdeMapa)
        .toList(),
  );
}

class Respiracion {
  Respiracion({required this.niveles}) {
    _comprobar();
  }

  final List<NivelRespira> niveles;

  factory Respiracion.desdeMapa(Map<String, dynamic> m) => Respiracion(
    niveles: (m['niveles'] as List)
        .cast<Map<String, dynamic>>()
        .map(NivelRespira.desdeMapa)
        .toList(),
  );

  void _comprobar() {
    void exigir(bool condicion, String que) {
      if (!condicion) throw ArgumentError('¿Cómo respira?: $que.');
    }

    exigir(
      niveles.map((n) => n.id).join(',') == 'facil,medio,dificil',
      'hacen falta Fácil, Medio y Difícil',
    );
    const cajas = {'facil': 2, 'medio': 4, 'dificil': 6};
    for (final nivel in niveles) {
      exigir(
        nivel.nombre.isNotEmpty &&
            nivel.intro.isNotEmpty &&
            nivel.despedida.isNotEmpty,
        'al nivel ${nivel.id} le faltan textos',
      );
      exigir(
        nivel.formas.length == cajas[nivel.id],
        'el nivel ${nivel.id} necesita ${cajas[nivel.id]} formas de respirar',
      );
      exigir(nivel.animales.length >= 6, 'pocos animales en ${nivel.id}');
      final formas = {for (final f in nivel.formas) f.id};
      final ids = <String>{};
      for (final a in nivel.animales) {
        exigir(ids.add(a.id), '${a.id} está repetido en ${nivel.id}');
        exigir(formas.contains(a.forma), 'forma de ${a.id} en ${nivel.id}');
        exigir(organosRespiracion.contains(a.organo), 'órgano de ${a.id}');
        exigir(
          a.nombre.isNotEmpty &&
              a.lupa.isNotEmpty &&
              a.bien.isNotEmpty &&
              a.mal.isNotEmpty,
          'textos de ${a.id} en ${nivel.id}',
        );
      }
      exigir(
        formas.every((f) => nivel.animales.any((a) => a.forma == f)),
        'alguna forma de ${nivel.id} no tiene animal',
      );
    }
  }
}
