// Datos de «Un día con Natu» (id `habitos`, que se conserva para no perder
// el progreso del antiguo «¿Me cuida o no?»).
//
// Cada nivel es una serie de pasos:
//
// - `momento`: un momento del día con tres opciones creíbles. Cada opción
//   mueve los medidores de Natu (energía, ánimo, descanso, higiene y
//   cuerpo). Si no es la mejor, se ve qué pasa y se vuelve a elegir.
// - `repaso`: al acabar el día, qué de lo que ha hecho le dio más de un
//   medidor.
// - `tarde`: repartir la tarde en bloques de tiempo.
// - `dormir`: elegir la hora de acostarse con un reloj.
// - `diario`: una gráfica de la semana y un diario; hay que encontrar qué
//   explica un día malo.
// - `semana`: ajustar sueño, movimiento y pantallas y ver la semana.

/// Los medidores de Natu, en el orden en que se dibujan.
const medidoresDia = ['energia', 'animo', 'descanso', 'higiene', 'cuerpo'];

Map<String, int> _efectos(Object? m) => {
  for (final MapEntry(:key, :value)
      in ((m as Map?) ?? const {}).cast<String, num>().entries)
    key: value.toInt(),
};

class OpcionDia {
  const OpcionDia({
    required this.id,
    required this.nombre,
    required this.frase,
    this.mejor = false,
    this.efectos = const {},
    this.dibujo,
  });

  final String id;
  final String nombre;

  /// Qué pasa al elegirla.
  final String frase;
  final bool mejor;

  /// Cuánto sube o baja cada medidor.
  final Map<String, int> efectos;

  /// Dibujo de hábitos que usa, si no es el id.
  final String? dibujo;

  factory OpcionDia.desdeMapa(Map<String, dynamic> m) => OpcionDia(
    id: m['id'] as String,
    nombre: m['nombre'] as String? ?? '',
    frase: m['frase'] as String? ?? '',
    mejor: m['mejor'] as bool? ?? false,
    efectos: _efectos(m['efectos']),
    dibujo: m['dibujo'] as String?,
  );
}

/// Un bloque de la tarde.
class BloqueTarde {
  const BloqueTarde({
    required this.id,
    required this.nombre,
    required this.minutos,
    required this.tipo,
    this.efectos = const {},
  });

  final String id;
  final String nombre;
  final int minutos;

  /// `deberes`, `mover`, `pantalla`, `comer` u `otro`.
  final String tipo;
  final Map<String, int> efectos;

  factory BloqueTarde.desdeMapa(Map<String, dynamic> m) => BloqueTarde(
    id: m['id'] as String,
    nombre: m['nombre'] as String? ?? '',
    minutos: m['minutos'] as int,
    tipo: m['tipo'] as String,
    efectos: _efectos(m['efectos']),
  );
}

/// Lo que tiene que cumplir la tarde. Si no se cumple, [frase] cuenta qué
/// le pasa a Natu.
class ReglaTarde {
  const ReglaTarde({
    required this.tipo,
    required this.frase,
    this.min,
    this.max,
  });

  final String tipo;
  final int? min;
  final int? max;
  final String frase;

  bool cumple(int minutos) =>
      (min == null || minutos >= min!) && (max == null || minutos <= max!);

  factory ReglaTarde.desdeMapa(Map<String, dynamic> m) => ReglaTarde(
    tipo: m['tipo'] as String,
    frase: m['frase'] as String? ?? '',
    min: m['min'] as int?,
    max: m['max'] as int?,
  );
}

/// Una línea del diario de la semana.
class EntradaDiario {
  const EntradaDiario({
    required this.id,
    required this.dia,
    required this.texto,
    required this.frase,
    this.causa = false,
  });

  final String id;

  /// 0 es lunes.
  final int dia;
  final String texto;

  /// Lo que dice Natu al tocarla.
  final String frase;

  /// Si explica lo que se pregunta.
  final bool causa;

  factory EntradaDiario.desdeMapa(Map<String, dynamic> m) => EntradaDiario(
    id: m['id'] as String,
    dia: m['dia'] as int,
    texto: m['texto'] as String? ?? '',
    frase: m['frase'] as String? ?? '',
    causa: m['causa'] as bool? ?? false,
  );
}

class PasoDia {
  const PasoDia({
    required this.id,
    required this.tipo,
    required this.intro,
    required this.bien,
    required this.mal,
    this.hora = '',
    this.momento = '',
    this.opciones = const [],
    this.medidor,
    this.bloques = const [],
    this.reglas = const [],
    this.minutos = 0,
    this.inicio = '',
    this.despertar = '7:30',
    this.desde = '20:00',
    this.hasta = '24:00',
    this.horasMin = 9,
    this.horasMax = 12,
    this.poco = '',
    this.mucho = '',
    this.grafica = '',
    this.valores = const [],
    this.entradas = const [],
    this.meta = 0,
    this.fallos = const {},
  });

  final String id;

  /// `momento`, `repaso`, `tarde`, `dormir`, `diario` o `semana`.
  final String tipo;
  final String intro;
  final String bien;

  /// Pista general, sin dar la respuesta.
  final String mal;

  /// La hora que se ve en la línea del día.
  final String hora;

  /// El dibujo del momento: `despertar`, `desayuno`, `cole`, `recreo`,
  /// `comida`, `tarde`, `cena` o `noche`.
  final String momento;

  final List<OpcionDia> opciones;

  /// En el repaso: el medidor por el que se pregunta.
  final String? medidor;

  // tarde
  final List<BloqueTarde> bloques;
  final List<ReglaTarde> reglas;
  final int minutos;
  final String inicio;

  // dormir
  final String despertar;
  final String desde;
  final String hasta;
  final double horasMin;
  final double horasMax;
  final String poco;
  final String mucho;

  // diario
  final String grafica;
  final List<int> valores;
  final List<EntradaDiario> entradas;

  // semana
  final int meta;

  /// Qué le pasa a Natu si falla cada cosa: `sueno`, `actividad`,
  /// `pantallas`.
  final Map<String, String> fallos;

  static const tipos = {
    'momento',
    'repaso',
    'tarde',
    'dormir',
    'diario',
    'semana',
  };

  factory PasoDia.desdeMapa(Map<String, dynamic> m) => PasoDia(
    id: m['id'] as String,
    tipo: m['tipo'] as String,
    intro: m['intro'] as String? ?? '',
    bien: m['bien'] as String? ?? '',
    mal: m['mal'] as String? ?? '',
    hora: m['hora'] as String? ?? '',
    momento: m['momento'] as String? ?? '',
    opciones: (m['opciones'] as List? ?? [])
        .cast<Map<String, dynamic>>()
        .map(OpcionDia.desdeMapa)
        .toList(),
    medidor: m['medidor'] as String?,
    bloques: (m['bloques'] as List? ?? [])
        .cast<Map<String, dynamic>>()
        .map(BloqueTarde.desdeMapa)
        .toList(),
    reglas: (m['reglas'] as List? ?? [])
        .cast<Map<String, dynamic>>()
        .map(ReglaTarde.desdeMapa)
        .toList(),
    minutos: m['minutos'] as int? ?? 0,
    inicio: m['inicio'] as String? ?? '',
    despertar: m['despertar'] as String? ?? '7:30',
    desde: m['desde'] as String? ?? '20:00',
    hasta: m['hasta'] as String? ?? '24:00',
    horasMin: (m['horasMin'] as num? ?? 9).toDouble(),
    horasMax: (m['horasMax'] as num? ?? 12).toDouble(),
    poco: m['poco'] as String? ?? '',
    mucho: m['mucho'] as String? ?? '',
    grafica: m['grafica'] as String? ?? '',
    valores: (m['valores'] as List? ?? [])
        .cast<num>()
        .map((v) => v.toInt())
        .toList(),
    entradas: (m['entradas'] as List? ?? [])
        .cast<Map<String, dynamic>>()
        .map(EntradaDiario.desdeMapa)
        .toList(),
    meta: m['meta'] as int? ?? 0,
    fallos: ((m['fallos'] as Map?) ?? const {}).cast<String, String>(),
  );
}

/// Pasa «7:30» a horas (7,5).
double horaDecimal(String hora) {
  final partes = hora.split(':');
  return int.parse(partes[0]) + int.parse(partes[1]) / 60;
}

class NivelDia {
  const NivelDia({
    required this.id,
    required this.nombre,
    required this.curso,
    required this.resumen,
    required this.intro,
    required this.despedida,
    required this.pasos,
    this.medidores = const {},
  });

  final String id;
  final String nombre;
  final String curso;
  final String resumen;
  final String intro;
  final String despedida;
  final List<PasoDia> pasos;

  /// Cómo empiezan los medidores (de 0 a 100).
  final Map<String, int> medidores;

  factory NivelDia.desdeMapa(Map<String, dynamic> m) => NivelDia(
    id: m['id'] as String,
    nombre: m['nombre'] as String? ?? '',
    curso: m['curso'] as String? ?? '',
    resumen: m['resumen'] as String? ?? '',
    intro: m['intro'] as String? ?? '',
    despedida: m['despedida'] as String? ?? '',
    pasos: (m['pasos'] as List? ?? [])
        .cast<Map<String, dynamic>>()
        .map(PasoDia.desdeMapa)
        .toList(),
    medidores: _efectos(m['medidores']),
  );
}

class DiaNatu {
  DiaNatu({required this.niveles}) {
    _comprobar();
  }

  final List<NivelDia> niveles;

  factory DiaNatu.desdeMapa(Map<String, dynamic> m) => DiaNatu(
    niveles: (m['niveles'] as List)
        .cast<Map<String, dynamic>>()
        .map(NivelDia.desdeMapa)
        .toList(),
  );

  void _comprobar() {
    void exigir(bool condicion, String que) {
      if (!condicion) throw ArgumentError('Un día con Natu: $que.');
    }

    exigir(
      niveles.map((n) => n.id).join(',') == 'facil,medio,dificil',
      'hacen falta Fácil, Medio y Difícil',
    );
    for (final nivel in niveles) {
      exigir(
        nivel.nombre.isNotEmpty &&
            nivel.intro.isNotEmpty &&
            nivel.despedida.isNotEmpty &&
            nivel.pasos.length >= 3,
        'al nivel ${nivel.id} le faltan textos o pasos',
      );
      final ids = <String>{};
      for (final p in nivel.pasos) {
        final donde = '${p.id} de ${nivel.id}';
        exigir(ids.add(p.id), '$donde está repetido');
        exigir(PasoDia.tipos.contains(p.tipo), 'tipo de $donde');
        exigir(
          p.intro.isNotEmpty && p.bien.isNotEmpty && p.mal.isNotEmpty,
          'textos de $donde',
        );
        final efectos = [
          for (final o in p.opciones) ...o.efectos.keys,
          for (final b in p.bloques) ...b.efectos.keys,
        ];
        exigir(efectos.every(medidoresDia.contains), 'medidores de $donde');
        switch (p.tipo) {
          case 'momento':
            exigir(
              p.opciones.length == 3 &&
                  p.opciones.where((o) => o.mejor).length == 1 &&
                  p.opciones.every((o) => o.frase.isNotEmpty),
              'opciones de $donde',
            );
          case 'repaso':
            exigir(medidoresDia.contains(p.medidor), 'medidor de $donde');
          case 'tarde':
            exigir(
              p.bloques.isNotEmpty && p.reglas.isNotEmpty && p.minutos > 0,
              'bloques de $donde',
            );
          case 'dormir':
            exigir(
              p.poco.isNotEmpty &&
                  p.mucho.isNotEmpty &&
                  p.horasMin < p.horasMax,
              'horas de $donde',
            );
          case 'diario':
            exigir(
              p.valores.length == 7 &&
                  p.entradas.any((e) => e.causa) &&
                  p.entradas.any((e) => !e.causa) &&
                  p.entradas.every((e) => e.dia >= 0 && e.dia < 7),
              'diario de $donde',
            );
          case 'semana':
            exigir(
              p.meta > 0 &&
                  const [
                    'sueno',
                    'actividad',
                    'pantallas',
                  ].every(p.fallos.containsKey),
              'semana de $donde',
            );
        }
      }
    }
  }
}
