/// Rarezas de los objetos con los que se viste a Natu. Son las mismas que las
/// de los cromos.
enum RarezaNatu {
  comun('Común'),
  especial('Especial'),
  epico('Épico'),
  legendario('Legendario');

  const RarezaNatu(this.etiqueta);

  /// Texto visible. Cada valor tiene su traducción en `content/en.json`.
  final String etiqueta;
}

enum TipoObjetoNatu {
  /// Piezas pequeñas (sombreros, gafas, emblemas). Se combinan por ranuras.
  accesorio,

  /// Disfraz entero de Natu. No se combina con los accesorios.
  disfraz,
}

/// Grupo de un disfraz en el armario.
enum GrupoDisfrazNatu {
  animales('Disfraces de animales'),
  plantas('Disfraces de plantas'),
  cuerpo('Disfraces del cuerpo humano');

  const GrupoDisfrazNatu(this.titulo);

  /// Título visible. Cada valor tiene su traducción en `content/en.json`.
  final String titulo;
}

const _gruposDisfraz = <String, GrupoDisfrazNatu>{
  'delfin': GrupoDisfrazNatu.animales,
  'pinguino': GrupoDisfrazNatu.animales,
  'tucan': GrupoDisfrazNatu.animales,
  'pulpo': GrupoDisfrazNatu.animales,
  'mariposa': GrupoDisfrazNatu.animales,
  'oso': GrupoDisfrazNatu.animales,
  'ardilla': GrupoDisfrazNatu.animales,
  'aguila': GrupoDisfrazNatu.animales,
  'zorro': GrupoDisfrazNatu.animales,
  'rana': GrupoDisfrazNatu.animales,
  'cangrejo': GrupoDisfrazNatu.animales,
  'encina': GrupoDisfrazNatu.plantas,
  'helecho': GrupoDisfrazNatu.plantas,
  'trigo': GrupoDisfrazNatu.plantas,
  'fresa': GrupoDisfrazNatu.plantas,
  'margarita': GrupoDisfrazNatu.plantas,
  'platano': GrupoDisfrazNatu.plantas,
  'sandia': GrupoDisfrazNatu.plantas,
  'diente_de_leon': GrupoDisfrazNatu.plantas,
  'arbusto': GrupoDisfrazNatu.plantas,
  'cactus': GrupoDisfrazNatu.plantas,
  'zanahoria': GrupoDisfrazNatu.plantas,
  'pulmones': GrupoDisfrazNatu.cuerpo,
  'esqueleto': GrupoDisfrazNatu.cuerpo,
  'corazon': GrupoDisfrazNatu.cuerpo,
  'cerebro': GrupoDisfrazNatu.cuerpo,
  'futbolista': GrupoDisfrazNatu.cuerpo,
  'doctor': GrupoDisfrazNatu.cuerpo,
  'profe': GrupoDisfrazNatu.cuerpo,
  'ojo': GrupoDisfrazNatu.cuerpo,
  'musculos': GrupoDisfrazNatu.cuerpo,
  'policia': GrupoDisfrazNatu.cuerpo,
  'oreja': GrupoDisfrazNatu.cuerpo,
};

/// Algo que Natu puede llevar puesto y que se consigue en un sobre, por
/// compra directa o por un logro.
class ObjetoNatu {
  const ObjetoNatu({
    required this.id,
    required this.tipo,
    required this.rareza,
    this.porLogro = false,
    this.nombre,
    this.disponible = true,
  });

  /// Identificador dentro de su tipo. Un accesorio y un disfraz pueden
  /// llamarse igual (`doctor`), así que lo que identifica al objeto es [clave].
  final String id;
  final TipoObjetoNatu tipo;
  final RarezaNatu rareza;

  /// Se consigue solo con un logro: no sale en los sobres ni se compra.
  final bool porLogro;

  /// Nombre de un disfraz (los accesorios lo tienen en su catálogo). Sin
  /// traducir: cada nombre está en `content/en.json`.
  final String? nombre;

  /// Si ya puede tocar en los sobres. Un disfraz sin dibujos terminados no
  /// sale todavía, para no regalar algo que no se puede llevar puesto.
  final bool disponible;

  /// Marca con la que se guarda en el progreso. Los accesorios conservan la
  /// de siempre (`traje/<id>`) para no perder lo que ya tiene cada jugador.
  String get clave => switch (tipo) {
    TipoObjetoNatu.accesorio => 'traje/$id',
    TipoObjetoNatu.disfraz => 'disfraz/$id',
  };

  /// Grupo en el que se muestra un disfraz en el armario. Los accesorios no
  /// tienen.
  GrupoDisfrazNatu? get grupo =>
      tipo == TipoObjetoNatu.disfraz ? _gruposDisfraz[id] : null;

  /// Posición en el armario: primero los accesorios; después, por grupos
  /// (animales, plantas, cuerpo humano), los épicos y debajo los legendarios,
  /// cada uno en el orden de la lista.
  int get ordenColeccion {
    final g = grupo;
    if (g == null) return 0;
    final posicion = _gruposDisfraz.keys.toList().indexOf(id);
    final legendario = rareza == RarezaNatu.legendario ? 500 : 0;
    return (g.index + 1) * 1000 + legendario + posicion;
  }

  /// Puede tocar al abrir un sobre.
  bool get enSobre => !porLogro && disponible;
}

/// Los disfraces solo salen en los sobres cuando están dibujados. Se pone a
/// `true` al terminarlos.
const disfracesDisponibles = true;

/// Todos los objetos de Natu. Los accesorios comunes y especiales son los
/// pequeños de siempre; los disfraces son épicos y, cuando se vean terminados,
/// algunos pasarán a legendarios.
const objetosNatu = <ObjetoNatu>[
  // Accesorios que se compran, de menos a más caros.
  ObjetoNatu(
    id: 'explorador',
    tipo: TipoObjetoNatu.accesorio,
    rareza: RarezaNatu.comun,
  ),
  ObjetoNatu(
    id: 'botanico',
    tipo: TipoObjetoNatu.accesorio,
    rareza: RarezaNatu.comun,
  ),
  ObjetoNatu(
    id: 'doctor',
    tipo: TipoObjetoNatu.accesorio,
    rareza: RarezaNatu.comun,
  ),
  ObjetoNatu(
    id: 'guardian',
    tipo: TipoObjetoNatu.accesorio,
    rareza: RarezaNatu.comun,
  ),
  ObjetoNatu(
    id: 'marino',
    tipo: TipoObjetoNatu.accesorio,
    rareza: RarezaNatu.comun,
  ),
  ObjetoNatu(
    id: 'brujula',
    tipo: TipoObjetoNatu.accesorio,
    rareza: RarezaNatu.comun,
  ),
  ObjetoNatu(
    id: 'aviador',
    tipo: TipoObjetoNatu.accesorio,
    rareza: RarezaNatu.especial,
  ),
  ObjetoNatu(
    id: 'nocturno',
    tipo: TipoObjetoNatu.accesorio,
    rareza: RarezaNatu.especial,
  ),
  ObjetoNatu(
    id: 'apicultor',
    tipo: TipoObjetoNatu.accesorio,
    rareza: RarezaNatu.especial,
  ),
  ObjetoNatu(
    id: 'herbarioro',
    tipo: TipoObjetoNatu.accesorio,
    rareza: RarezaNatu.especial,
  ),
  ObjetoNatu(
    id: 'lupas',
    tipo: TipoObjetoNatu.accesorio,
    rareza: RarezaNatu.especial,
  ),
  ObjetoNatu(
    id: 'polar',
    tipo: TipoObjetoNatu.accesorio,
    rareza: RarezaNatu.especial,
  ),
  // Accesorios que solo se consiguen con un logro.
  ObjetoNatu(
    id: 'racha_fuego',
    tipo: TipoObjetoNatu.accesorio,
    rareza: RarezaNatu.especial,
    porLogro: true,
  ),
  ObjetoNatu(
    id: 'maestro_reserva',
    tipo: TipoObjetoNatu.accesorio,
    rareza: RarezaNatu.especial,
    porLogro: true,
  ),
  ObjetoNatu(
    id: 'maestro_invernadero',
    tipo: TipoObjetoNatu.accesorio,
    rareza: RarezaNatu.especial,
    porLogro: true,
  ),
  ObjetoNatu(
    id: 'maestro_cuerpo',
    tipo: TipoObjetoNatu.accesorio,
    rareza: RarezaNatu.especial,
    porLogro: true,
  ),
  ObjetoNatu(
    id: 'leyenda_natu',
    tipo: TipoObjetoNatu.accesorio,
    rareza: RarezaNatu.especial,
    porLogro: true,
  ),
  ObjetoNatu(
    id: 'birrete_aula',
    tipo: TipoObjetoNatu.accesorio,
    rareza: RarezaNatu.especial,
    porLogro: true,
  ),
  ObjetoNatu(
    id: 'medalla_aula',
    tipo: TipoObjetoNatu.accesorio,
    rareza: RarezaNatu.especial,
    porLogro: true,
  ),
  // Disfraces de animales.
  ObjetoNatu(
    id: 'delfin',
    tipo: TipoObjetoNatu.disfraz,
    rareza: RarezaNatu.legendario,
    nombre: 'Disfraz de delfín',
    disponible: disfracesDisponibles,
  ),
  ObjetoNatu(
    id: 'pinguino',
    tipo: TipoObjetoNatu.disfraz,
    rareza: RarezaNatu.epico,
    nombre: 'Disfraz de pingüino',
    disponible: disfracesDisponibles,
  ),
  ObjetoNatu(
    id: 'tucan',
    tipo: TipoObjetoNatu.disfraz,
    rareza: RarezaNatu.legendario,
    nombre: 'Disfraz de tucán',
    disponible: disfracesDisponibles,
  ),
  ObjetoNatu(
    id: 'pulpo',
    tipo: TipoObjetoNatu.disfraz,
    rareza: RarezaNatu.legendario,
    nombre: 'Disfraz de pulpo',
    disponible: disfracesDisponibles,
  ),
  ObjetoNatu(
    id: 'mariposa',
    tipo: TipoObjetoNatu.disfraz,
    rareza: RarezaNatu.epico,
    nombre: 'Disfraz de mariposa',
    disponible: disfracesDisponibles,
  ),
  ObjetoNatu(
    id: 'oso',
    tipo: TipoObjetoNatu.disfraz,
    rareza: RarezaNatu.epico,
    nombre: 'Disfraz de oso',
    disponible: disfracesDisponibles,
  ),
  ObjetoNatu(
    id: 'ardilla',
    tipo: TipoObjetoNatu.disfraz,
    rareza: RarezaNatu.epico,
    nombre: 'Disfraz de ardilla',
    disponible: disfracesDisponibles,
  ),
  // Disfraces de plantas.
  ObjetoNatu(
    id: 'encina',
    tipo: TipoObjetoNatu.disfraz,
    rareza: RarezaNatu.epico,
    nombre: 'Disfraz de encina',
    disponible: disfracesDisponibles,
  ),
  ObjetoNatu(
    id: 'helecho',
    tipo: TipoObjetoNatu.disfraz,
    rareza: RarezaNatu.epico,
    nombre: 'Disfraz de helecho',
    disponible: disfracesDisponibles,
  ),
  ObjetoNatu(
    id: 'trigo',
    tipo: TipoObjetoNatu.disfraz,
    rareza: RarezaNatu.epico,
    nombre: 'Disfraz de trigo',
    disponible: disfracesDisponibles,
  ),
  ObjetoNatu(
    id: 'fresa',
    tipo: TipoObjetoNatu.disfraz,
    rareza: RarezaNatu.epico,
    nombre: 'Disfraz de fresa',
    disponible: disfracesDisponibles,
  ),
  ObjetoNatu(
    id: 'margarita',
    tipo: TipoObjetoNatu.disfraz,
    rareza: RarezaNatu.legendario,
    nombre: 'Disfraz de margarita',
    disponible: disfracesDisponibles,
  ),
  ObjetoNatu(
    id: 'platano',
    tipo: TipoObjetoNatu.disfraz,
    rareza: RarezaNatu.legendario,
    nombre: 'Disfraz de plátano',
    disponible: disfracesDisponibles,
  ),
  // Disfraces del cuerpo humano.
  ObjetoNatu(
    id: 'pulmones',
    tipo: TipoObjetoNatu.disfraz,
    rareza: RarezaNatu.epico,
    nombre: 'Disfraz de pulmones',
    disponible: disfracesDisponibles,
  ),
  ObjetoNatu(
    id: 'esqueleto',
    tipo: TipoObjetoNatu.disfraz,
    rareza: RarezaNatu.epico,
    nombre: 'Disfraz de esqueleto',
    disponible: disfracesDisponibles,
  ),
  ObjetoNatu(
    id: 'corazon',
    tipo: TipoObjetoNatu.disfraz,
    rareza: RarezaNatu.legendario,
    nombre: 'Disfraz de corazón',
    disponible: disfracesDisponibles,
  ),
  ObjetoNatu(
    id: 'cerebro',
    tipo: TipoObjetoNatu.disfraz,
    rareza: RarezaNatu.epico,
    nombre: 'Disfraz de cerebro',
    disponible: disfracesDisponibles,
  ),
  ObjetoNatu(
    id: 'futbolista',
    tipo: TipoObjetoNatu.disfraz,
    rareza: RarezaNatu.epico,
    nombre: 'Disfraz de futbolista',
    disponible: disfracesDisponibles,
  ),
  ObjetoNatu(
    id: 'doctor',
    tipo: TipoObjetoNatu.disfraz,
    rareza: RarezaNatu.epico,
    nombre: 'Disfraz de doctor',
    disponible: disfracesDisponibles,
  ),
  ObjetoNatu(
    id: 'profe',
    tipo: TipoObjetoNatu.disfraz,
    rareza: RarezaNatu.legendario,
    nombre: 'Disfraz de profe',
    disponible: disfracesDisponibles,
  ),
  ObjetoNatu(
    id: 'aguila',
    tipo: TipoObjetoNatu.disfraz,
    rareza: RarezaNatu.epico,
    nombre: 'Disfraz de águila',
    disponible: disfracesDisponibles,
  ),
  ObjetoNatu(
    id: 'zorro',
    tipo: TipoObjetoNatu.disfraz,
    rareza: RarezaNatu.epico,
    nombre: 'Disfraz de zorro',
    disponible: disfracesDisponibles,
  ),
  ObjetoNatu(
    id: 'rana',
    tipo: TipoObjetoNatu.disfraz,
    rareza: RarezaNatu.epico,
    nombre: 'Disfraz de rana',
    disponible: disfracesDisponibles,
  ),
  ObjetoNatu(
    id: 'cangrejo',
    tipo: TipoObjetoNatu.disfraz,
    rareza: RarezaNatu.legendario,
    nombre: 'Disfraz de cangrejo',
    disponible: disfracesDisponibles,
  ),
  ObjetoNatu(
    id: 'sandia',
    tipo: TipoObjetoNatu.disfraz,
    rareza: RarezaNatu.epico,
    nombre: 'Disfraz de sandía',
    disponible: disfracesDisponibles,
  ),
  ObjetoNatu(
    id: 'diente_de_leon',
    tipo: TipoObjetoNatu.disfraz,
    rareza: RarezaNatu.legendario,
    nombre: 'Disfraz de diente de león',
    disponible: disfracesDisponibles,
  ),
  ObjetoNatu(
    id: 'arbusto',
    tipo: TipoObjetoNatu.disfraz,
    rareza: RarezaNatu.legendario,
    nombre: 'Disfraz de arbusto',
    disponible: disfracesDisponibles,
  ),
  ObjetoNatu(
    id: 'cactus',
    tipo: TipoObjetoNatu.disfraz,
    rareza: RarezaNatu.epico,
    nombre: 'Disfraz de cactus',
    disponible: disfracesDisponibles,
  ),
  ObjetoNatu(
    id: 'zanahoria',
    tipo: TipoObjetoNatu.disfraz,
    rareza: RarezaNatu.epico,
    nombre: 'Disfraz de zanahoria',
    disponible: disfracesDisponibles,
  ),
  ObjetoNatu(
    id: 'ojo',
    tipo: TipoObjetoNatu.disfraz,
    rareza: RarezaNatu.epico,
    nombre: 'Disfraz de ojo',
    disponible: disfracesDisponibles,
  ),
  ObjetoNatu(
    id: 'musculos',
    tipo: TipoObjetoNatu.disfraz,
    rareza: RarezaNatu.legendario,
    nombre: 'Disfraz de músculos',
    disponible: disfracesDisponibles,
  ),
  ObjetoNatu(
    id: 'policia',
    tipo: TipoObjetoNatu.disfraz,
    rareza: RarezaNatu.epico,
    nombre: 'Disfraz de policía',
    disponible: disfracesDisponibles,
  ),
  ObjetoNatu(
    id: 'oreja',
    tipo: TipoObjetoNatu.disfraz,
    rareza: RarezaNatu.legendario,
    nombre: 'Disfraz de oreja',
    disponible: disfracesDisponibles,
  ),
];

/// El objeto con esa [ObjetoNatu.clave], o `null` si no existe.
ObjetoNatu? objetoNatuDeClave(String clave) {
  for (final objeto in objetosNatu) {
    if (objeto.clave == clave) return objeto;
  }
  return null;
}
