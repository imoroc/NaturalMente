import 'package:naturalmente/modelo/actividad.dart';

// «Herbario desmontable»: cada nivel es una sucesión de fases y una pregunta
// final. Fácil monta plantas distintas pieza a pieza, Medio compara sus partes
// y Difícil prepara un pliego de herbario como los científicos.

String _texto(Map<String, dynamic> mapa, String campo) =>
    mapa[campo] as String? ?? '';

List<Map<String, dynamic>> _lista(Map<String, dynamic> mapa, String campo) =>
    (mapa[campo] as List? ?? const []).cast<Map<String, dynamic>>();

/// Una pieza de una planta del nivel Fácil: su raíz, su tallo o su hoja.
class PiezaHerbario {
  const PiezaHerbario({
    required this.id,
    required this.lugar,
    required this.nombre,
    required this.frase,
  });

  final String id;

  /// `raiz`, `tallo` u `hoja`.
  final String lugar;

  /// Cómo es la pieza, sin decir de qué planta es.
  final String nombre;

  /// Lo que explica Natu al colocarla.
  final String frase;

  factory PiezaHerbario.desdeMapa(Map<String, dynamic> mapa) => PiezaHerbario(
    id: _texto(mapa, 'id'),
    lugar: _texto(mapa, 'lugar'),
    nombre: _texto(mapa, 'nombre'),
    frase: _texto(mapa, 'frase'),
  );
}

class PlantaMontar {
  const PlantaMontar({
    required this.id,
    required this.nombre,
    required this.dato,
    required this.piezas,
  });

  final String id;
  final String nombre;
  final String dato;
  final List<PiezaHerbario> piezas;

  PiezaHerbario pieza(String lugar) =>
      piezas.firstWhere((p) => p.lugar == lugar);

  factory PlantaMontar.desdeMapa(Map<String, dynamic> mapa) => PlantaMontar(
    id: _texto(mapa, 'id'),
    nombre: _texto(mapa, 'nombre'),
    dato: _texto(mapa, 'dato'),
    piezas: _lista(mapa, 'piezas').map(PiezaHerbario.desdeMapa).toList(),
  );
}

class MuestraComparar {
  const MuestraComparar({
    required this.id,
    required this.nombre,
    required this.grupo,
    required this.frase,
  });

  /// La planta de la que es la muestra.
  final String id;
  final String nombre;
  final String grupo;
  final String frase;

  factory MuestraComparar.desdeMapa(Map<String, dynamic> mapa) =>
      MuestraComparar(
        id: _texto(mapa, 'id'),
        nombre: _texto(mapa, 'nombre'),
        grupo: _texto(mapa, 'grupo'),
        frase: _texto(mapa, 'frase'),
      );
}

/// Una ronda de Medio: la misma parte de varias plantas, en dos grupos.
class RondaComparar {
  const RondaComparar({
    required this.id,
    required this.nombre,
    required this.enunciado,
    required this.pista,
    required this.grupos,
    required this.muestras,
  });

  /// `raiz`, `nervios` o `flor`: decide qué se dibuja de cada planta.
  final String id;
  final String nombre;
  final String enunciado;
  final String pista;
  final List<Opcion> grupos;
  final List<MuestraComparar> muestras;

  factory RondaComparar.desdeMapa(Map<String, dynamic> mapa) => RondaComparar(
    id: _texto(mapa, 'id'),
    nombre: _texto(mapa, 'nombre'),
    enunciado: _texto(mapa, 'enunciado'),
    pista: _texto(mapa, 'pista'),
    grupos: _lista(mapa, 'grupos').map(Opcion.desdeMapa).toList(),
    muestras: _lista(mapa, 'muestras').map(MuestraComparar.desdeMapa).toList(),
  );
}

class PlantaCampo {
  const PlantaCampo({
    required this.id,
    required this.nombre,
    required this.cartel,
    required this.recoger,
    required this.frase,
  });

  final String id;
  final String nombre;

  /// Lo que se ve junto a la planta: cuántas hay o si está protegida.
  final String cartel;
  final bool recoger;
  final String frase;

  factory PlantaCampo.desdeMapa(Map<String, dynamic> mapa) => PlantaCampo(
    id: _texto(mapa, 'id'),
    nombre: _texto(mapa, 'nombre'),
    cartel: _texto(mapa, 'cartel'),
    recoger: mapa['recoger'] as bool? ?? false,
    frase: _texto(mapa, 'frase'),
  );
}

class PasoPrensa {
  const PasoPrensa({
    required this.id,
    required this.nombre,
    required this.frase,
    required this.mal,
  });

  final String id;
  final String nombre;
  final String frase;

  /// Por qué no se puede hacer todavía, si se elige antes de tiempo.
  final String mal;

  factory PasoPrensa.desdeMapa(Map<String, dynamic> mapa) => PasoPrensa(
    id: _texto(mapa, 'id'),
    nombre: _texto(mapa, 'nombre'),
    frase: _texto(mapa, 'frase'),
    mal: _texto(mapa, 'mal'),
  );
}

class CampoEtiqueta {
  const CampoEtiqueta({
    required this.id,
    required this.nombre,
    required this.pista,
  });

  final String id;
  final String nombre;
  final String pista;

  factory CampoEtiqueta.desdeMapa(Map<String, dynamic> mapa) => CampoEtiqueta(
    id: _texto(mapa, 'id'),
    nombre: _texto(mapa, 'nombre'),
    pista: _texto(mapa, 'pista'),
  );
}

class DatoEtiqueta {
  const DatoEtiqueta({
    required this.id,
    required this.texto,
    required this.lugar,
    required this.frase,
  });

  final String id;
  final String texto;

  /// El campo de la etiqueta en el que va; vacío si no va en ninguno.
  final String lugar;
  final String frase;

  factory DatoEtiqueta.desdeMapa(Map<String, dynamic> mapa) => DatoEtiqueta(
    id: _texto(mapa, 'id'),
    texto: _texto(mapa, 'texto'),
    lugar: _texto(mapa, 'lugar'),
    frase: _texto(mapa, 'frase'),
  );
}

sealed class FaseHerbario {
  const FaseHerbario();

  /// Cuántos aciertos hacen falta para terminar la fase.
  int get pasos;

  factory FaseHerbario.desdeMapa(Map<String, dynamic> mapa) =>
      switch (mapa['tipo']) {
        'montar' => FaseMontar(
          _lista(mapa, 'plantas').map(PlantaMontar.desdeMapa).toList(),
        ),
        'comparar' => FaseComparar(
          _lista(mapa, 'rondas').map(RondaComparar.desdeMapa).toList(),
        ),
        'recoger' => FaseRecoger(
          enunciado: _texto(mapa, 'enunciado'),
          plantas: _lista(mapa, 'plantas').map(PlantaCampo.desdeMapa).toList(),
        ),
        'prensar' => FasePrensar(
          enunciado: _texto(mapa, 'enunciado'),
          pasosPrensa: _lista(mapa, 'pasos').map(PasoPrensa.desdeMapa).toList(),
        ),
        'etiquetar' => FaseEtiquetar(
          enunciado: _texto(mapa, 'enunciado'),
          campos: _lista(mapa, 'campos').map(CampoEtiqueta.desdeMapa).toList(),
          datos: _lista(mapa, 'datos').map(DatoEtiqueta.desdeMapa).toList(),
        ),
        final tipo => throw ArgumentError(
          'El herbario no tiene fases de tipo $tipo.',
        ),
      };
}

class FaseMontar extends FaseHerbario {
  const FaseMontar(this.plantas);

  final List<PlantaMontar> plantas;

  @override
  int get pasos => plantas.fold(0, (total, p) => total + p.piezas.length);
}

class FaseComparar extends FaseHerbario {
  const FaseComparar(this.rondas);

  final List<RondaComparar> rondas;

  /// Las plantas de la tabla, en el orden de la primera ronda.
  List<MuestraComparar> get plantas => rondas.first.muestras;

  @override
  int get pasos => rondas.fold(0, (total, r) => total + r.muestras.length);
}

class FaseRecoger extends FaseHerbario {
  const FaseRecoger({required this.enunciado, required this.plantas});

  final String enunciado;
  final List<PlantaCampo> plantas;

  @override
  int get pasos => plantas.where((p) => p.recoger).length;
}

class FasePrensar extends FaseHerbario {
  const FasePrensar({required this.enunciado, required this.pasosPrensa});

  final String enunciado;

  /// En el orden en que se hacen.
  final List<PasoPrensa> pasosPrensa;

  @override
  int get pasos => pasosPrensa.length;
}

class FaseEtiquetar extends FaseHerbario {
  const FaseEtiquetar({
    required this.enunciado,
    required this.campos,
    required this.datos,
  });

  final String enunciado;

  /// En el orden en que se rellenan.
  final List<CampoEtiqueta> campos;
  final List<DatoEtiqueta> datos;

  @override
  int get pasos => campos.length;
}

class NivelHerbario {
  const NivelHerbario({
    required this.id,
    required this.nombre,
    required this.curso,
    required this.titulo,
    required this.resumen,
    required this.intro,
    required this.fases,
    required this.pregunta,
  });

  final String id;
  final String nombre;
  final String curso;
  final String titulo;
  final String resumen;
  final String intro;
  final List<FaseHerbario> fases;

  /// Cierra el nivel después de todas las fases.
  final PreguntaExtra pregunta;

  /// Aciertos del nivel, con la pregunta final.
  int get pasos => fases.fold(1, (total, f) => total + f.pasos);

  factory NivelHerbario.desdeMapa(Map<String, dynamic> mapa) => NivelHerbario(
    id: _texto(mapa, 'id'),
    nombre: _texto(mapa, 'nombre'),
    curso: _texto(mapa, 'curso'),
    titulo: _texto(mapa, 'titulo'),
    resumen: _texto(mapa, 'resumen'),
    intro: _texto(mapa, 'intro'),
    fases: _lista(mapa, 'fases').map(FaseHerbario.desdeMapa).toList(),
    pregunta: PreguntaExtra.desdeMapa(
      mapa['pregunta'] as Map<String, dynamic>? ?? const {},
    ),
  );
}

class Herbario {
  Herbario({required this.niveles}) {
    _comprobar();
  }

  final List<NivelHerbario> niveles;

  factory Herbario.desdeMapa(Map<String, dynamic> mapa) => Herbario(
    niveles: _lista(mapa, 'niveles').map(NivelHerbario.desdeMapa).toList(),
  );

  static const lugares = ['raiz', 'tallo', 'hoja'];

  void _comprobar() {
    final ids = niveles.map((n) => n.id).toList();
    if (ids.join(',') != 'facil,medio,dificil') {
      throw ArgumentError('El herbario necesita Fácil, Medio y Difícil.');
    }
    for (final nivel in niveles) {
      void falla(String que) =>
          throw ArgumentError('Herbario, nivel ${nivel.id}: $que.');
      if ([
        nivel.nombre,
        nivel.curso,
        nivel.titulo,
        nivel.resumen,
        nivel.intro,
      ].any((t) => t.isEmpty)) {
        falla('faltan textos');
      }
      if (nivel.fases.isEmpty) falla('no tiene fases');
      for (final fase in nivel.fases) {
        if (fase.pasos == 0) falla('una fase no tiene nada que hacer');
        switch (fase) {
          case FaseMontar(:final plantas):
            final piezas = <String>{};
            for (final planta in plantas) {
              if (planta.nombre.isEmpty || planta.dato.isEmpty) {
                falla('a ${planta.id} le faltan textos');
              }
              final sitios = planta.piezas.map((p) => p.lugar).toList()..sort();
              if (sitios.join(',') != 'hoja,raiz,tallo') {
                falla('${planta.id} necesita una raíz, un tallo y una hoja');
              }
              for (final pieza in planta.piezas) {
                if (!piezas.add(pieza.id) ||
                    pieza.nombre.isEmpty ||
                    pieza.frase.isEmpty) {
                  falla('la pieza ${pieza.id} está repetida o incompleta');
                }
              }
            }
            if (plantas.length < 2) falla('hacen falta varias plantas');
          case FaseComparar(:final rondas):
            final plantas = rondas.first.muestras.map((m) => m.id).toSet();
            for (final ronda in rondas) {
              final grupos = ronda.grupos.map((g) => g.id).toSet();
              if (grupos.length != 2 ||
                  ronda.enunciado.isEmpty ||
                  ronda.nombre.isEmpty ||
                  ronda.pista.isEmpty) {
                falla('la ronda ${ronda.id} está incompleta');
              }
              final muestras = ronda.muestras.map((m) => m.id).toSet();
              if (muestras.length != ronda.muestras.length ||
                  !muestras.containsAll(plantas) ||
                  muestras.length != plantas.length) {
                falla('la ronda ${ronda.id} no compara las mismas plantas');
              }
              for (final muestra in ronda.muestras) {
                if (!grupos.contains(muestra.grupo) || muestra.frase.isEmpty) {
                  falla('la muestra ${muestra.id} de ${ronda.id} no es válida');
                }
              }
              for (final grupo in grupos) {
                if (!ronda.muestras.any((m) => m.grupo == grupo)) {
                  falla('el grupo $grupo de ${ronda.id} está vacío');
                }
              }
            }
          case FaseRecoger(:final enunciado, :final plantas):
            if (enunciado.isEmpty ||
                !plantas.any((p) => !p.recoger) ||
                plantas.any((p) => p.cartel.isEmpty || p.frase.isEmpty)) {
              falla('la fase de recoger está incompleta');
            }
          case FasePrensar(:final enunciado, :final pasosPrensa):
            if (enunciado.isEmpty ||
                pasosPrensa.length < 2 ||
                pasosPrensa.any(
                  (p) => p.nombre.isEmpty || p.frase.isEmpty || p.mal.isEmpty,
                )) {
              falla('la fase de prensar está incompleta');
            }
          case FaseEtiquetar(:final enunciado, :final campos, :final datos):
            final ids = campos.map((c) => c.id).toSet();
            if (enunciado.isEmpty ||
                campos.any((c) => c.nombre.isEmpty || c.pista.isEmpty) ||
                datos.any((d) => d.texto.isEmpty || d.frase.isEmpty) ||
                !datos.any((d) => d.lugar.isEmpty)) {
              falla('la etiqueta está incompleta');
            }
            for (final campo in ids) {
              if (datos.where((d) => d.lugar == campo).length != 1) {
                falla('el campo $campo necesita un solo dato');
              }
            }
            if (datos.any(
              (d) => d.lugar.isNotEmpty && !ids.contains(d.lugar),
            )) {
              falla('hay un dato para un campo que no existe');
            }
        }
      }
    }
  }
}
