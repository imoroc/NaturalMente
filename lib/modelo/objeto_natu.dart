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

/// Algo que Natu puede llevar puesto y que se consigue en un sobre, por
/// compra directa o por un logro.
class ObjetoNatu {
  const ObjetoNatu({
    required this.id,
    required this.tipo,
    required this.rareza,
    this.porLogro = false,
  });

  /// Identificador dentro de su tipo. Un accesorio y un disfraz pueden
  /// llamarse igual (`doctor`), así que lo que identifica al objeto es [clave].
  final String id;
  final TipoObjetoNatu tipo;
  final RarezaNatu rareza;

  /// Se consigue solo con un logro: no sale en los sobres ni se compra.
  final bool porLogro;

  /// Marca con la que se guarda en el progreso. Los accesorios conservan la
  /// de siempre (`traje/<id>`) para no perder lo que ya tiene cada jugador.
  String get clave => switch (tipo) {
    TipoObjetoNatu.accesorio => 'traje/$id',
    TipoObjetoNatu.disfraz => 'disfraz/$id',
  };

  /// Puede tocar al abrir un sobre.
  bool get enSobre => !porLogro;
}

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
    rareza: RarezaNatu.epico,
  ),
  ObjetoNatu(
    id: 'pinguino',
    tipo: TipoObjetoNatu.disfraz,
    rareza: RarezaNatu.epico,
  ),
  ObjetoNatu(
    id: 'tucan',
    tipo: TipoObjetoNatu.disfraz,
    rareza: RarezaNatu.epico,
  ),
  ObjetoNatu(
    id: 'pulpo',
    tipo: TipoObjetoNatu.disfraz,
    rareza: RarezaNatu.epico,
  ),
  ObjetoNatu(
    id: 'mariposa',
    tipo: TipoObjetoNatu.disfraz,
    rareza: RarezaNatu.epico,
  ),
  ObjetoNatu(
    id: 'oso',
    tipo: TipoObjetoNatu.disfraz,
    rareza: RarezaNatu.epico,
  ),
  ObjetoNatu(
    id: 'ardilla',
    tipo: TipoObjetoNatu.disfraz,
    rareza: RarezaNatu.epico,
  ),
  // Disfraces de plantas.
  ObjetoNatu(
    id: 'encina',
    tipo: TipoObjetoNatu.disfraz,
    rareza: RarezaNatu.epico,
  ),
  ObjetoNatu(
    id: 'helecho',
    tipo: TipoObjetoNatu.disfraz,
    rareza: RarezaNatu.epico,
  ),
  ObjetoNatu(
    id: 'trigo',
    tipo: TipoObjetoNatu.disfraz,
    rareza: RarezaNatu.epico,
  ),
  ObjetoNatu(
    id: 'fresa',
    tipo: TipoObjetoNatu.disfraz,
    rareza: RarezaNatu.epico,
  ),
  ObjetoNatu(
    id: 'margarita',
    tipo: TipoObjetoNatu.disfraz,
    rareza: RarezaNatu.epico,
  ),
  ObjetoNatu(
    id: 'platano',
    tipo: TipoObjetoNatu.disfraz,
    rareza: RarezaNatu.epico,
  ),
  // Disfraces del cuerpo humano.
  ObjetoNatu(
    id: 'pulmones',
    tipo: TipoObjetoNatu.disfraz,
    rareza: RarezaNatu.epico,
  ),
  ObjetoNatu(
    id: 'esqueleto',
    tipo: TipoObjetoNatu.disfraz,
    rareza: RarezaNatu.epico,
  ),
  ObjetoNatu(
    id: 'corazon',
    tipo: TipoObjetoNatu.disfraz,
    rareza: RarezaNatu.epico,
  ),
  ObjetoNatu(
    id: 'cerebro',
    tipo: TipoObjetoNatu.disfraz,
    rareza: RarezaNatu.epico,
  ),
  ObjetoNatu(
    id: 'futbolista',
    tipo: TipoObjetoNatu.disfraz,
    rareza: RarezaNatu.epico,
  ),
  ObjetoNatu(
    id: 'doctor',
    tipo: TipoObjetoNatu.disfraz,
    rareza: RarezaNatu.epico,
  ),
  ObjetoNatu(
    id: 'profe',
    tipo: TipoObjetoNatu.disfraz,
    rareza: RarezaNatu.epico,
  ),
];

/// El objeto con esa [ObjetoNatu.clave], o `null` si no existe.
ObjetoNatu? objetoNatuDeClave(String clave) {
  for (final objeto in objetosNatu) {
    if (objeto.clave == clave) return objeto;
  }
  return null;
}
