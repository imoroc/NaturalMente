import 'package:naturalmente/modelo/actividad.dart';

// Datos de «Cuida la reserva». Fácil es una escena del bosque y el río donde
// se recoge la basura; Medio, separar residuos en contenedores; Difícil,
// guardas de la reserva: encontrar en el mapa qué amenaza a cada especie y
// llevar a cada amenaza la medida que la soluciona.

class ObjetoEscena {
  const ObjetoEscena({
    required this.id,
    required this.nombre,
    required this.basura,
    required this.frase,
    required this.x,
    required this.y,
  });

  final String id;
  final String nombre;

  /// Si hay que recogerlo. Lo que no es basura forma parte de la reserva.
  final bool basura;

  /// Lo que dice Natu al tocarlo.
  final String frase;

  /// Posición en la escena, de 0 a 1.
  final double x;
  final double y;

  factory ObjetoEscena.desdeMapa(Map<String, dynamic> mapa) {
    return ObjetoEscena(
      id: mapa['id'] as String,
      nombre: mapa['nombre'] as String? ?? '',
      basura: mapa['basura'] as bool? ?? false,
      frase: mapa['frase'] as String? ?? '',
      x: (mapa['x'] as num? ?? 0).toDouble(),
      y: (mapa['y'] as num? ?? 0).toDouble(),
    );
  }
}

class Residuo {
  const Residuo({
    required this.id,
    required this.nombre,
    required this.contenedor,
    required this.bien,
    required this.mal,
  });

  final String id;
  final String nombre;
  final String contenedor;
  final String bien;
  final String mal;

  factory Residuo.desdeMapa(Map<String, dynamic> mapa) {
    return Residuo(
      id: mapa['id'] as String,
      nombre: mapa['nombre'] as String? ?? '',
      contenedor: mapa['contenedor'] as String? ?? '',
      bien: mapa['bien'] as String? ?? '',
      mal: mapa['mal'] as String? ?? '',
    );
  }
}

/// Algo que se ve en el mapa del hábitat: una amenaza que hay que encontrar
/// y resolver, o una parte sana del hábitat que hay que conservar.
class ElementoMapa {
  const ElementoMapa({
    required this.id,
    required this.nombre,
    required this.amenaza,
    required this.frase,
    required this.x,
    required this.y,
    this.medida = '',
    this.resuelto = '',
  });

  final String id;
  final String nombre;
  final bool amenaza;

  /// Lo que explica Natu al tocarlo en el mapa.
  final String frase;

  /// Posición en el mapa, de 0 a 1.
  final double x;
  final double y;

  /// Solo las amenazas: la medida que la soluciona y lo que pasa después.
  final String medida;
  final String resuelto;

  factory ElementoMapa.desdeMapa(Map<String, dynamic> mapa) => ElementoMapa(
    id: mapa['id'] as String,
    nombre: mapa['nombre'] as String? ?? '',
    amenaza: mapa['amenaza'] as bool? ?? false,
    frase: mapa['frase'] as String? ?? '',
    x: (mapa['x'] as num? ?? 0).toDouble(),
    y: (mapa['y'] as num? ?? 0).toDouble(),
    medida: mapa['medida'] as String? ?? '',
    resuelto: mapa['resuelto'] as String? ?? '',
  );
}

/// Una medida de protección. Si se lleva a una amenaza que no soluciona,
/// [mal] explica para qué sirve de verdad.
class Medida {
  const Medida({required this.id, required this.nombre, required this.mal});

  final String id;
  final String nombre;
  final String mal;

  factory Medida.desdeMapa(Map<String, dynamic> mapa) => Medida(
    id: mapa['id'] as String,
    nombre: mapa['nombre'] as String? ?? '',
    mal: mapa['mal'] as String? ?? '',
  );
}

class Especie {
  const Especie({
    required this.id,
    required this.nombre,
    required this.dibujo,
    required this.habitat,
    required this.presentacion,
    required this.elementos,
    required this.medidas,
  });

  final String id;
  final String nombre;
  final String dibujo;

  /// Fondo del mapa: `monte`, `bosque`, `dehesa` o `rio`.
  final String habitat;
  final String presentacion;
  final List<ElementoMapa> elementos;
  final List<Medida> medidas;

  List<ElementoMapa> get amenazas => elementos.where((e) => e.amenaza).toList();

  factory Especie.desdeMapa(Map<String, dynamic> mapa) {
    List<T> lista<T>(String clave, T Function(Map<String, dynamic>) crear) =>
        (mapa[clave] as List? ?? [])
            .cast<Map<String, dynamic>>()
            .map(crear)
            .toList();
    return Especie(
      id: mapa['id'] as String,
      nombre: mapa['nombre'] as String? ?? '',
      dibujo: mapa['dibujo'] as String? ?? '',
      habitat: mapa['habitat'] as String? ?? '',
      presentacion: mapa['presentacion'] as String? ?? '',
      elementos: lista('elementos', ElementoMapa.desdeMapa),
      medidas: lista('medidas', Medida.desdeMapa),
    );
  }
}

class NivelRescate {
  const NivelRescate({
    required this.id,
    required this.nombre,
    required this.curso,
    required this.resumen,
    required this.intro,
    required this.curiosidad,
    required this.despedida,
    this.objetos = const [],
    this.contenedores = const [],
    this.residuos = const [],
    this.especies = const [],
  });

  final String id;
  final String nombre;
  final String curso;
  final String resumen;
  final String intro;
  final String curiosidad;
  final String despedida;
  final List<ObjetoEscena> objetos;
  final List<Opcion> contenedores;
  final List<Residuo> residuos;
  final List<Especie> especies;

  bool get esEscena => objetos.isNotEmpty;
  bool get esContenedores => residuos.isNotEmpty;
  bool get esEspecies => especies.isNotEmpty;

  factory NivelRescate.desdeMapa(Map<String, dynamic> mapa) {
    List<T> lista<T>(String clave, T Function(Map<String, dynamic>) crear) =>
        (mapa[clave] as List? ?? [])
            .cast<Map<String, dynamic>>()
            .map(crear)
            .toList();
    return NivelRescate(
      id: mapa['id'] as String,
      nombre: mapa['nombre'] as String? ?? '',
      curso: mapa['curso'] as String? ?? '',
      resumen: mapa['resumen'] as String? ?? '',
      intro: mapa['intro'] as String? ?? '',
      curiosidad: mapa['curiosidad'] as String? ?? '',
      despedida: mapa['despedida'] as String? ?? '',
      objetos: lista('objetos', ObjetoEscena.desdeMapa),
      contenedores: lista('contenedores', Opcion.desdeMapa),
      residuos: lista('residuos', Residuo.desdeMapa),
      especies: lista('especies', Especie.desdeMapa),
    );
  }
}

class Rescate {
  Rescate({required this.niveles}) {
    _comprobar();
  }

  final List<NivelRescate> niveles;

  factory Rescate.desdeMapa(Map<String, dynamic> mapa) {
    return Rescate(
      niveles: (mapa['niveles'] as List)
          .cast<Map<String, dynamic>>()
          .map(NivelRescate.desdeMapa)
          .toList(),
    );
  }

  void _comprobar() {
    if (niveles.map((n) => n.id).join(',') != 'facil,medio,dificil') {
      throw ArgumentError('Cuida la reserva necesita Fácil, Medio y Difícil.');
    }
    for (final nivel in niveles) {
      final modos = [
        nivel.esEscena,
        nivel.esContenedores,
        nivel.esEspecies,
      ].where((m) => m).length;
      if (nivel.nombre.isEmpty ||
          nivel.curso.isEmpty ||
          nivel.intro.isEmpty ||
          nivel.curiosidad.isEmpty ||
          nivel.despedida.isEmpty ||
          modos != 1) {
        throw ArgumentError(
          'El nivel ${nivel.id} de la reserva está incompleto.',
        );
      }
      if (nivel.esEscena &&
          (!nivel.objetos.any((o) => o.basura) ||
              nivel.objetos.any(
                (o) =>
                    o.frase.isEmpty || o.x < 0 || o.x > 1 || o.y < 0 || o.y > 1,
              ))) {
        throw ArgumentError('La escena de ${nivel.id} está incompleta.');
      }
      if (nivel.esContenedores) {
        final ids = {for (final c in nivel.contenedores) c.id};
        if (nivel.residuos.any(
          (r) => !ids.contains(r.contenedor) || r.bien.isEmpty || r.mal.isEmpty,
        )) {
          throw ArgumentError('Los residuos de ${nivel.id} están incompletos.');
        }
      }
      for (final especie in nivel.especies) {
        final medidas = {for (final m in especie.medidas) m.id};
        final usadas = [for (final a in especie.amenazas) a.medida];
        final bien =
            especie.habitat.isNotEmpty &&
            especie.amenazas.isNotEmpty &&
            // Hay algo sano que conservar y una medida que no sirve:
            // ni vale tocar todo el mapa ni vale cualquier medida.
            especie.elementos.any((e) => !e.amenaza) &&
            medidas.length > usadas.toSet().length &&
            usadas.toSet().length == usadas.length &&
            usadas.every(medidas.contains) &&
            especie.amenazas.every((a) => a.resuelto.isNotEmpty) &&
            especie.medidas.every(
              (m) => m.nombre.isNotEmpty && m.mal.isNotEmpty,
            ) &&
            especie.elementos.every(
              (e) =>
                  e.frase.isNotEmpty &&
                  e.x >= 0 &&
                  e.x <= 1 &&
                  e.y >= 0 &&
                  e.y <= 1,
            );
        if (!bien) {
          throw ArgumentError('El mapa de ${especie.id} está incompleto.');
        }
      }
    }
  }
}
