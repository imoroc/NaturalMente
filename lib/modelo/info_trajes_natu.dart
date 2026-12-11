import 'package:naturalmente/modelo/objeto_natu.dart';

/// Datos de cada accesorio de Natu que se muestran en el armario.
class InfoTrajeNatu {
  const InfoTrajeNatu({
    required this.id,
    required this.nombre,
    required this.descripcion,
    required this.slotEtiqueta,
    required this.coste,
    this.logroRequerido,
  });

  final String id;
  final String nombre;
  final String descripcion;
  final String slotEtiqueta;
  final int coste;
  final String? logroRequerido;

  bool get esPorLogro => logroRequerido != null;
}

const catalogoTrajesNatu = <InfoTrajeNatu>[
  InfoTrajeNatu(
    id: 'ninguno',
    nombre: 'Natu al natural',
    descripcion: 'Quitar todos los accesorios equipados.',
    slotEtiqueta: 'Base',
    coste: 0,
  ),
  InfoTrajeNatu(
    id: 'explorador',
    nombre: 'Sombrero Explorador',
    descripcion: 'Salacot clásico con brújula para recorrer ecosistemas.',
    slotEtiqueta: 'Cabeza',
    coste: 25,
  ),
  InfoTrajeNatu(
    id: 'botanico',
    nombre: 'Corona Botánica',
    descripcion: 'Guirnalda de hojas y flores silvestres del invernadero.',
    slotEtiqueta: 'Cabeza',
    coste: 35,
  ),
  InfoTrajeNatu(
    id: 'doctor',
    nombre: 'Gafas y Estetoscopio',
    descripcion: 'Lentes de laboratorio y fonendoscopio médico.',
    slotEtiqueta: 'Ojos y cuello',
    coste: 45,
  ),
  InfoTrajeNatu(
    id: 'guardian',
    nombre: 'Insignia Guardián',
    descripcion: 'Medallón esmeralda y diadema dorada combinable.',
    slotEtiqueta: 'Emblema',
    coste: 55,
  ),
  InfoTrajeNatu(
    id: 'marino',
    nombre: 'Visor Submarino',
    descripcion: 'Máscara panorámica de buceo y tubo para el océano.',
    slotEtiqueta: 'Ojos',
    coste: 65,
  ),
  InfoTrajeNatu(
    id: 'brujula',
    nombre: 'Brújula de Expedición',
    descripcion: 'Reloj solar y brújula dorada con rosa de los vientos.',
    slotEtiqueta: 'Emblema',
    coste: 75,
  ),
  InfoTrajeNatu(
    id: 'aviador',
    nombre: 'Gafas de Vuelo',
    descripcion: 'Gafas aerodinámicas de cuero y ámbar para volar alto.',
    slotEtiqueta: 'Ojos',
    coste: 90,
  ),
  InfoTrajeNatu(
    id: 'nocturno',
    nombre: 'Linterna Nocturna',
    descripcion: 'Foco frontal para observar fauna de noche.',
    slotEtiqueta: 'Cabeza',
    coste: 105,
  ),
  InfoTrajeNatu(
    id: 'apicultor',
    nombre: 'Sombrero Apicultor',
    descripcion: 'Sombrero de paja con abejita polinizadora y miel.',
    slotEtiqueta: 'Cabeza',
    coste: 120,
  ),
  InfoTrajeNatu(
    id: 'herbarioro',
    nombre: 'Broche de Roble Dorado',
    descripcion: 'Insignia botánica con bellota de oro y hojas de encina.',
    slotEtiqueta: 'Emblema',
    coste: 135,
  ),
  InfoTrajeNatu(
    id: 'lupas',
    nombre: 'Monóculo Botánico',
    descripcion: 'Lente de aumento de latón con cadena para ver detalles.',
    slotEtiqueta: 'Ojos',
    coste: 150,
  ),
  InfoTrajeNatu(
    id: 'polar',
    nombre: 'Gorro Ártico',
    descripcion: 'Gorro acolchado polar con orejeras para climas helados.',
    slotEtiqueta: 'Cabeza',
    coste: 170,
  ),
  InfoTrajeNatu(
    id: 'racha_fuego',
    nombre: 'Emblema Llama Solar',
    descripcion: 'Medallón ígneo que premia la constancia y precisión.',
    slotEtiqueta: 'Logro · Emblema',
    coste: 0,
    logroRequerido: 'Consigue una racha de 3 días o un combo x8 sin fallos',
  ),
  InfoTrajeNatu(
    id: 'maestro_reserva',
    nombre: 'Guardabosques de Élite',
    descripcion: 'Sombrero de guardabosques con pluma real y escudo de fauna.',
    slotEtiqueta: 'Logro · Cabeza',
    coste: 0,
    logroRequerido: 'Completa todos los juegos y niveles de la Reserva',
  ),
  InfoTrajeNatu(
    id: 'maestro_invernadero',
    nombre: 'Tiara de Loto Botánico',
    descripcion: 'Corona dorada con flor de loto imperial y hojas esmeralda.',
    slotEtiqueta: 'Logro · Cabeza',
    coste: 0,
    logroRequerido: 'Completa todos los juegos y niveles del Invernadero',
  ),
  InfoTrajeNatu(
    id: 'maestro_cuerpo',
    nombre: 'Visor Biomédico',
    descripcion: 'Lentes científicas holográficas con pulso vital ECG.',
    slotEtiqueta: 'Logro · Ojos',
    coste: 0,
    logroRequerido: 'Completa todos los juegos y niveles de Nuestro Cuerpo',
  ),
  InfoTrajeNatu(
    id: 'leyenda_natu',
    nombre: 'Manto de Leyenda',
    descripcion:
        'Capa real bordada en oro y gran medallón solar de la naturaleza.',
    slotEtiqueta: 'Logro · Emblema',
    coste: 0,
    logroRequerido: 'Completa el 100 % de los juegos y niveles de NaturalMente',
  ),
  InfoTrajeNatu(
    id: 'birrete_aula',
    nombre: 'Birrete de la Clase',
    descripcion:
        'Gorro de graduado con borla dorada para quien aprende en el aula.',
    slotEtiqueta: 'Logro · Cabeza',
    coste: 0,
    logroRequerido: 'Completa 3 juegos de Aula',
  ),
  InfoTrajeNatu(
    id: 'medalla_aula',
    nombre: 'Medalla del Aula',
    descripcion: 'Medalla dorada con estrella y cinta de colores.',
    slotEtiqueta: 'Logro · Emblema',
    coste: 0,
    logroRequerido: 'Completa 10 juegos de Aula',
  ),
];

/// La información del accesorio con ese id, o `null` si no existe.
InfoTrajeNatu? infoDeAccesorio(String id) {
  for (final info in catalogoTrajesNatu) {
    if (info.id == id) return info;
  }
  return null;
}

/// Nombre con el que se enseña un objeto de Natu (sin traducir).
String nombreDeObjetoNatu(ObjetoNatu objeto) => switch (objeto.tipo) {
  TipoObjetoNatu.accesorio => infoDeAccesorio(objeto.id)?.nombre ?? objeto.id,
  TipoObjetoNatu.disfraz => objeto.nombre ?? objeto.id,
};
