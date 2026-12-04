import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/ui/ilustracion_estatica.dart';
import 'package:naturalmente/ui/tema.dart';
import 'package:naturalmente/ui/arte_webp.dart';

import 'package:naturalmente/idiomas/idioma.dart';
import 'package:naturalmente/modelo/actividad.dart';
import 'package:naturalmente/ui/componentes_juego.dart';
import 'package:naturalmente/ui/dibujos_natu.dart';
import 'package:naturalmente/ui/opciones_sin_dibujo.dart';

part 'dibujos_nuevos_juegos/pintor_iconos.dart';
part 'dibujos_nuevos_juegos/inspector_laboratorio.dart';
part 'dibujos_nuevos_juegos/pintor_laboratorio.dart';


const Set<String> idsNuevosJuegos = {
  // Cromos
  'herbivoro',
  'diente-herbivoro',
  'pico-garra',
  'branquias',
  'vertebrado',
  'anfibio',
  'artropodo',
  'abeja-polen',
  'semilla-viajera',
  'helecho-espora',
  'hoja-caduca',
  'formas-hoja',
  'bosque-clima',
  'huerta-organos',
  'partes-comestibles',
  'recursos-plantas',
  'savia-planta',

  // Opciones dieta
  'dieta-herbivoro',
  'dieta-carnivoro',
  'dieta-omnivoro',
  'adaptacion-desgarrar',
  'adaptacion-filtrar-pescar',
  'adaptacion-triturar-roer',
  'huella-pezuna',
  'huella-garra',
  'huella-palmeada',
  'resp-pulmones',
  'resp-branquias',
  'resp-piel-traqueas',

  // Retos dieta
  'ciervo-bellota',
  'conejo-prado',
  'lobo-iberico',
  'lince-cazador',
  'jabali-bosque',
  'oso-pardo',
  'aguila-real',
  'aguila-imperial',
  'buho-nocturno',
  'garza-charca',
  'pato-cuchara',
  'ardilla-pinar',
  'castor-ribera',
  'cabra-montes',
  'caballo-galope',
  'lobo-huella',
  'lince-huella',
  'nutria-huella',
  'delfin-mar',
  'trucha-arroyo',
  'renacuajo-charca',
  'saltamontes-prado',
  'lombriz-tierra',

  // Opciones grupos
  'grupo-vertebrado',
  'grupo-invertebrado',
  'vert-mamifero-ave',
  'vert-reptil-anfibio',
  'vert-mamifero',
  'vert-ave',
  'vert-reptil',
  'vert-anfibio',
  'vert-pez',
  'inv-artropodo',
  'inv-molusco',
  'inv-anelido-cnidario',
  'temp-sangre',

  // Retos grupos
  'caballo-prado',
  'ciguena-nido',
  'triton-charca',
  'sardina-banco',
  'pulpo-roca',
  'escarabajo-corteza',
  'cangrejo-rio',
  'cangrejo-playa',
  'mariposa-flor',
  'murcielago-cueva',
  'murcielago-noche',
  'gorrion-rama',
  'lagartija-sol',
  'lagartija-muro',
  'salamandra-musgo',
  'rana-charca',
  'caballito-mar',
  'atun-oceano',
  'salmon-rio',
  'abeja-colmena',
  'arana-tela',
  'caracol-huerta',
  'medusa-costa',
  'medusa-mar',
  'lombriz-humeda',
  'lombriz-galeria',

  // Opciones polinizacion
  'flor-caliz-corola',
  'flor-estambres',
  'flor-pistilo',
  'viaje-viento',
  'viaje-agua',
  'viaje-animal',
  'planta-angiosperma',
  'planta-gimnosperma',
  'planta-esporas',

  // Retos polinizacion
  'sepalo-verde',
  'sepalos-verdes',
  'petalo-color',
  'petalos-colores',
  'antena-polen',
  'filamento-antera',
  'saco-polinico',
  'granos-polen',
  'ovario-flor',
  'ovario-fruto',
  'estigma-cuello',
  'diente-leon',
  'samara-arce',
  'coco-costa',
  'coco-playa',
  'nenufar-semilla',
  'nenufar-charca',
  'cereza-pajaro',
  'cereza-ave',
  'cadillo-pelo',
  'cadillo-gancho',
  'manzano-flor',
  'manzano-fruto',
  'pino-pina',
  'pino-pinonero',
  'abeto-cono',
  'abeto-montana',
  'helecho-soros',
  'helecho-sombra',
  'musgo-capsula',
  'musgo-roca',

  // Opciones estaciones y huerta
  'arbol-caduco',
  'arbol-caduca',
  'arbol-perenne',
  'hoja-aguja',
  'hoja-lobulada-aserrada',
  'hoja-entera-dura',
  'bosque-atlantico',
  'bosque-mediterraneo',
  'bosque-montana',
  'huerta-raiz',
  'huerta-hoja',
  'huerta-fruto',
  'huerto-raiz-tallo',
  'huerto-hoja-flor',
  'huerto-fruto-semilla',
  'recurso-tuberculo-raiz',
  'recurso-bulbo-cereal',
  'recurso-fibra-aceite',
  'proceso-savia-bruta',
  'savia-bruta',
  'proceso-fotosintesis',
  'fotosintesis-hoja',
  'proceso-savia-elaborada',
  'savia-elaborada',

  // Retos estaciones y huerta
  'haya-otono',
  'haya-bosque',
  'roble-bosque',
  'roble-otono',
  'cerezo-valle',
  'cerezo-flor',
  'pino-verde',
  'encina-dehesa',
  'olivo-campo',
  'pino-acicula',
  'cedro-aguja',
  'roble-lobulada',
  'castano-aserrada',
  'encina-coriacea',
  'olivo-lanceolada',
  'hayedo-niebla',
  'robledal-humedo',
  'encinar-seco',
  'alcornocal-corcho',
  'pinar-cumbre',
  'abetal-nieve',
  'zanahoria-raiz',
  'rabano-raiz',
  'esparrago-tallo',
  'lechuga-hoja',
  'espinaca-hoja',
  'alcachofa-flor',
  'tomate-fruto',
  'fresa-fruto',
  'guisante-vaina',
  'guisante-semilla',
  'patata-tuberculo',
  'remolacha-raiz',
  'cebolla-bulbo',
  'trigo-harina',
  'algodon-fibra',
  'aceituna-aceite',
  'absorcion-raiz',
  'subida-xilema',
  'ascenso-tallo',
  'captura-luz-sol',
  'clorofila-sol',
  'entrada-co2-hoja',
  'estomas-aire',
  'reparto-floema',
  'reparto-planta',
};

bool esDibujoNuevoJuego(String id) => idsNuevosJuegos.contains(id);

String pistaRetoNuevoJuego(String id, [String? actividadId]) => switch (id) {
  'ciervo-bellota' => 'Muelas anchas para moler hojas y bellotas',
  'conejo-prado' => 'Incisivos largos que cortan hierba y tréboles',
  'lobo-iberico' => 'Colmillos largos y afilados, y muelas que cortan como tijeras',
  'lince-cazador' => 'Colmillos largos y garras retráctiles',
  'jabali-bosque' => 'Muelas resistentes: come bellotas, raíces y lombrices',
  'oso-pardo' => 'Come bayas, miel, brotes y también peces',
  'aguila-real' => 'Pico curvo en gancho y garras prensiles fuertes',
  'aguila-imperial' => 'Pico curvo en gancho y garras prensiles fuertes',
  'buho-nocturno' => 'Rapaz nocturna con pico ganchudo y garras curvas',
  'garza-charca' => 'Pico largo y recto como una pinza, y patas muy largas',
  'pato-cuchara' => 'Pico ancho y plano con laminillas como un peine',
  'ardilla-pinar' => 'Incisivos fuertes como cinceles para abrir piñas',
  'castor-ribera' => 'Grandes incisivos naranjas que no dejan de crecer',
  'cabra-montes' => 'Pie con dos dedos duros y elásticos que se abren',
  'caballo-galope' => 'Casco duro de una sola pieza para galopar',
  'lobo-huella' => '4 dedos blandos con la marca de las uñas delante',
  'lince-huella' => '4 dedos blandos y redondeados, sin marca de uñas',
  'nutria-huella' => '5 dedos unidos por una piel fina, como un abanico',
  'caballo-prado' => 'Rayos X: cráneo, espina dorsal y costillas',
  'ciguena-nido' => 'Rayos X: esqueleto interno ligero con columna y plumas',
  'triton-charca' => 'Rayos X: espina dorsal de huesos y piel húmeda',
  'sardina-banco' => 'Rayos X: espina central de huesecillos',
  'pulpo-roca' => 'Rayos X: cuerpo blando y flexible sin huesos',
  'escarabajo-corteza' => 'Coraza exterior articulada con 6 patas y sin huesos',
  'cangrejo-rio' || 'cangrejo-playa' => 'Caparazón duro por fuera, 10 patas y sin columna',
  'mariposa-flor' => 'Exoesqueleto articulado, 6 patas y sin huesos',
  'murcielago-cueva' || 'murcielago-noche' => 'Piel con pelo, orejas y crías que maman leche',
  'gorrion-rama' => 'Plumas, pico sin dientes, 2 alas y ovíparo',
  'lagartija-sol' || 'lagartija-muro' => 'Escamas secas pegadas al cuerpo y 4 patas',
  'salamandra-musgo' || 'rana-charca' => 'Piel húmeda desnuda y metamorfosis desde larva',
  'caballito-mar' => 'Nada erguido y mueve muy deprisa la aleta de la espalda',
  'atun-oceano' || 'salmon-rio' => 'Escamas brillantes, aletas y una cola fuerte para nadar',
  'abeja-colmena' => '6 patas articuladas, 2 antenas y alas',
  'arana-tela' => '8 patas articuladas y cuerpo sin antenas',
  'caracol-huerta' => 'Cuerpo blando musculoso protegido por una concha',
  'medusa-costa' || 'medusa-mar' => 'Cuerpo gelatinoso en sombrilla con tentáculos',
  'lombriz-humeda' || 'lombriz-galeria' => 'Cuerpo blando alargado dividido en anillos',
  'sepalo-verde' || 'sepalos-verdes' => 'Hojitas verdes de la base que abrigan el capullo cerrado',
  'petalo-color' || 'petalos-colores' => 'Láminas coloreadas y perfumadas que atraen a los insectos',
  'antena-polen' || 'filamento-antera' => 'Hilito flexible que sostiene dos bolsitas amarillas arriba',
  'saco-polinico' || 'granos-polen' => 'Polvillo dorado que sale de las bolsitas masculinas',
  'ovario-flor' || 'ovario-fruto' => 'Cámara abombada del fondo central con óvulos que dará el fruto',
  'estigma-cuello' => 'Cuello central con punta pegajosa donde aterriza el polen',
  'diente-leon' => 'Paracaídas de pelitos blancos muy ligero',
  'samara-arce' => 'Semilla con ala que gira como un helicóptero',
  'coco-costa' || 'coco-playa' => 'Fibra con aire dentro que flota en el mar',
  'nenufar-semilla' || 'nenufar-charca' => 'Bolsita flotante arrastrada por la corriente',
  'cereza-pajaro' || 'cereza-ave' => 'Pulpa roja y dulce que comen los pájaros',
  'cadillo-pelo' || 'cadillo-gancho' => 'Ganchitos como velcro que se pegan al pelaje',
  'manzano-flor' || 'manzano-fruto' => 'Flores rosadas en primavera y pepitas dentro de cada manzana',
  'pino-pina' || 'pino-pinonero' => 'Agujas de dos en dos y piñones escondidos entre escamas de madera',
  'abeto-cono' || 'abeto-montana' => 'Conos que apuntan al cielo con semillas con alas a la vista',
  'helecho-soros' || 'helecho-sombra' => 'Ninguna flor y muchos puntitos marrones bajo las hojas',
  'musgo-capsula' || 'musgo-roca' => 'Alfombra verde y blanda con capsulitas en lo alto de unos hilos',
  'haya-otono' || 'haya-bosque' => 'Hojas cobrizas en otoño y ramas desnudas en invierno',
  'roble-bosque' || 'roble-otono' => 'Tira sus hojas lobuladas cuando llega el frío',
  'cerezo-valle' || 'cerezo-flor' => 'Flores en primavera y sin hojas en invierno',
  'pino-verde' => 'Agujas verdes que resisten la nieve todo el año',
  'encina-dehesa' => 'Copa siempre verde en las cuatro estaciones',
  'olivo-campo' => 'Hojas verde-plateadas durante todo el año',
  'pino-acicula' => 'Hojas largas y finísimas, de dos en dos, que no caen en invierno',
  'cedro-aguja' => 'Ramilletes de hojitas cortas, finas y duras, siempre verdes',
  'roble-lobulada' => 'Hoja grande con entrantes redondeados en el borde que cae en otoño',
  'castano-aserrada' => 'Hoja grande con borde de dientes de sierra que cae en otoño',
  'encina-coriacea' => 'Hoja pequeña y rígida, de borde liso, con pelusilla blanca debajo',
  'olivo-lanceolada' => 'Hoja alargada, rígida y de borde liso, verde por arriba y plateada por abajo',
  'hayedo-niebla' => 'Mucha lluvia y niebla: hojas grandes y blandas que caen en otoño',
  'robledal-humedo' => 'Suelos frescos y lluviosos: reposo invernal sin hojas',
  'encinar-seco' => 'Veranos largos y calurosos sin apenas lluvia: hojas pequeñas y rígidas',
  'alcornocal-corcho' => 'Veranos calurosos y sin lluvia: corteza gruesa de corcho y hojas todo el año',
  'pinar-cumbre' => 'Inviernos de heladas: agujas con resina y copa en forma de cono',
  'abetal-nieve' => 'Mucha nieve en invierno: forma de pirámide para que resbale',
  'zanahoria-raiz' => 'Crece bajo tierra con pelitos absorbentes y guarda reservas',
  'rabano-raiz' => 'Bola rojiza que engorda bajo la tierra del huerto',
  'esparrago-tallo' => 'Brote tierno que sube recto desde el suelo con yema en la punta',
  'lechuga-hoja' => 'Láminas verdes y frescas abiertas al sol en roseta',
  'espinaca-hoja' => 'Láminas verdes y tiernas con nervios que hacen la fotosíntesis',
  'alcachofa-flor' => 'Capullo en lo alto del tallo formado por brácteas antes de abrirse',
  'tomate-fruto' => 'Nace de la flor fecundada y guarda pepitas en su pulpa',
  'fresa-fruto' => 'Nace de la flor blanca y madura roja y dulce con aquenios',
  'guisante-vaina' || 'guisante-semilla' => 'Bolitas verdes dentro de la vaina que germinan',
  'patata-tuberculo' => 'Crece bajo tierra, tiene «ojos» y guarda mucho almidón',
  'remolacha-raiz' => 'Pieza gruesa y morada que crece bajo tierra, muy dulce',
  'cebolla-bulbo' => 'Crece bajo tierra y está hecha de capas jugosas',
  'trigo-harina' => 'Espiga dorada cuyas semillas secas se muelen en el molino',
  'algodon-fibra' => 'Bolas blancas y esponjosas que salen de unas cápsulas',
  'aceituna-aceite' => 'Pequeña, verde o negra, y se lleva a la almazara',
  'absorcion-raiz' => 'Pelitos finísimos que crecen bajo tierra',
  'subida-xilema' || 'ascenso-tallo' => 'Tubitos finísimos, como pajitas',
  'captura-luz-sol' || 'clorofila-sol' => 'Pigmento verde que capta la energía del Sol',
  'entrada-co2-hoja' || 'estomas-aire' => 'Poros que permiten el intercambio de dióxido de carbono, oxígeno y vapor de agua',
  'reparto-floema' || 'reparto-planta' => 'Savia espesa y dulce, llena de azúcares',
  _ => 'Observa sus características en el visor interactivo',
};

String subtituloSitioNuevoJuego(String id) => switch (id) {
  'dieta-herbivoro' => 'Muelas planas · Solo plantas',
  'dieta-carnivoro' => 'Colmillos afilados · Caza presas',
  'dieta-omnivoro' => 'Come plantas y animales',
  'adaptacion-desgarrar' => 'Pico en gancho y garras curvas',
  'adaptacion-filtrar-pescar' => 'Pico largo o plano para el agua',
  'adaptacion-triturar-roer' => 'Incisivos fuertes para semillas',
  'huella-pezuna' => 'Estuche duro de 1 o 2 dedos',
  'huella-garra' => 'Cojinetes plantares y uñas',
  'huella-palmeada' => 'Membrana entre los dedos',
  'grupo-vertebrado' => 'Con columna vertebral interna',
  'grupo-invertebrado' => 'Sin huesos internos',
  'vert-mamifero-ave' => 'Pelo o plumas · Pulmones',
  'vert-reptil-anfibio' => 'Escamas secas o piel húmeda',
  'vert-mamifero' => 'Pelo · Pulmones · Vivíparos',
  'vert-ave' => 'Plumas · Pico · 2 alas',
  'vert-reptil' => 'Escamas duras · Ovíparos',
  'vert-anfibio' => 'Piel húmeda · Metamorfosis',
  'vert-pez' => 'Aletas · Escamas · Branquias',
  'inv-artropodo' => 'Patas articuladas · Exoesqueleto',
  'inv-molusco' => 'Cuerpo blando · A veces concha',
  'inv-anelido-cnidario' => 'Anillos blandos o tentáculos',
  'flor-caliz-corola' => 'Envoltura que protege y atrae',
  'flor-estambres' => 'Órgano masculino de la flor',
  'flor-pistilo' => 'Órgano femenino central',
  'viaje-viento' => 'Alas o pelitos ligeros',
  'viaje-agua' => 'Flotan en ríos o en el mar',
  'viaje-animal' => 'Fruto dulce o ganchitos',
  'planta-angiosperma' => 'Semillas dentro de un fruto',
  'planta-gimnosperma' => 'Semillas desnudas en piñas',
  'planta-esporas' => 'Musgos y helechos con esporas',
  'arbol-caduco' || 'arbol-caduca' => 'Pierde la hoja en otoño',
  'arbol-perenne' => 'Verde durante todo el año',
  'hoja-aguja' => 'Fina y dura · Coníferas',
  'hoja-lobulada-aserrada' => 'Entrantes o dientes · Caduca',
  'hoja-entera-dura' => 'Borde liso y coriácea · Perenne',
  'bosque-atlantico' => 'Lluvia abundante · Hoja caduca',
  'bosque-mediterraneo' => 'Verano seco · Hoja dura perenne',
  'bosque-montana' => 'Frío y nieve · Copa cónica',
  'huerta-raiz' => 'Crece bajo la tierra',
  'huerta-hoja' => 'Láminas verdes al sol',
  'huerta-fruto' => 'Nace de la flor · Con semillas',
  'huerto-raiz-tallo' => 'Crece bajo tierra o sostiene',
  'huerto-hoja-flor' => 'Láminas verdes o capullos',
  'huerto-fruto-semilla' => 'Nace de la flor o germina',
  'recurso-tuberculo-raiz' => 'Almidón o azúcar bajo tierra',
  'recurso-bulbo-cereal' => 'Capas subterráneas o grano',
  'recurso-fibra-aceite' => 'Tejido vegetal o aceite',
  'proceso-savia-bruta' || 'savia-bruta' => 'Agua y sales · Raíz → Hojas',
  'proceso-fotosintesis' || 'fotosintesis-hoja' => 'Sol + CO₂ → Alimento + O₂',
  'proceso-savia-elaborada' || 'savia-elaborada' => 'Alimento · Hojas → Planta',
  _ => '',
};

Color colorSitioNuevoJuego(String id) => switch (id) {
  'dieta-herbivoro' ||
  'adaptacion-triturar-roer' ||
  'vert-reptil-anfibio' ||
  'flor-caliz-corola' ||
  'planta-esporas' ||
  'arbol-perenne' ||
  'hoja-entera-dura' ||
  'bosque-atlantico' ||
  'huerta-hoja' ||
  'huerto-hoja-flor' ||
  'recurso-fibra-aceite' ||
  'proceso-fotosintesis' ||
  'fotosintesis-hoja' => const Color(0xFFDCFCE7),
  'dieta-carnivoro' ||
  'adaptacion-desgarrar' ||
  'huella-garra' ||
  'planta-angiosperma' ||
  'huerta-fruto' ||
  'huerto-fruto-semilla' ||
  'recurso-tuberculo-raiz' => const Color(0xFFFFE4E6),
  'dieta-omnivoro' ||
  'huella-pezuna' ||
  'vert-mamifero-ave' ||
  'flor-estambres' ||
  'viaje-animal' ||
  'planta-gimnosperma' ||
  'arbol-caduco' ||
  'arbol-caduca' ||
  'hoja-lobulada-aserrada' ||
  'bosque-mediterraneo' ||
  'huerta-raiz' ||
  'huerto-raiz-tallo' ||
  'recurso-bulbo-cereal' ||
  'proceso-savia-elaborada' ||
  'savia-elaborada' => const Color(0xFFFEF3C7),
  'adaptacion-filtrar-pescar' ||
  'huella-palmeada' ||
  'grupo-vertebrado' ||
  'vert-pez' ||
  'vert-ave' ||
  'viaje-viento' ||
  'viaje-agua' ||
  'hoja-aguja' ||
  'bosque-montana' ||
  'proceso-savia-bruta' ||
  'savia-bruta' => const Color(0xFFE0F2FE),
  _ => const Color(0xFFF3E8FF),
};

Color bordeSitioNuevoJuego(String id) => switch (id) {
  'dieta-herbivoro' ||
  'adaptacion-triturar-roer' ||
  'vert-reptil-anfibio' ||
  'flor-caliz-corola' ||
  'planta-esporas' ||
  'arbol-perenne' ||
  'hoja-entera-dura' ||
  'bosque-atlantico' ||
  'huerta-hoja' ||
  'huerto-hoja-flor' ||
  'recurso-fibra-aceite' ||
  'proceso-fotosintesis' ||
  'fotosintesis-hoja' => const Color(0xFF16A34A),
  'dieta-carnivoro' ||
  'adaptacion-desgarrar' ||
  'huella-garra' ||
  'planta-angiosperma' ||
  'huerta-fruto' ||
  'huerto-fruto-semilla' ||
  'recurso-tuberculo-raiz' => const Color(0xFFE11D48),
  'dieta-omnivoro' ||
  'huella-pezuna' ||
  'vert-mamifero-ave' ||
  'flor-estambres' ||
  'viaje-animal' ||
  'planta-gimnosperma' ||
  'arbol-caduco' ||
  'arbol-caduca' ||
  'hoja-lobulada-aserrada' ||
  'bosque-mediterraneo' ||
  'huerta-raiz' ||
  'huerto-raiz-tallo' ||
  'recurso-bulbo-cereal' ||
  'proceso-savia-elaborada' ||
  'savia-elaborada' => const Color(0xFFD97706),
  'adaptacion-filtrar-pescar' ||
  'huella-palmeada' ||
  'grupo-vertebrado' ||
  'vert-pez' ||
  'vert-ave' ||
  'viaje-viento' ||
  'viaje-agua' ||
  'hoja-aguja' ||
  'bosque-montana' ||
  'proceso-savia-bruta' ||
  'savia-bruta' => const Color(0xFF0284C7),
  _ => const Color(0xFF9333EA),
};

class DibujoNuevoJuego extends StatelessWidget {
  const DibujoNuevoJuego({required this.id, this.tamano = 92, super.key});

  final String id;
  final double tamano;

  @override
  Widget build(BuildContext context) {
    if (hayCromoWebp(id)) return arteWebp(id, ancho: tamano, alto: tamano);
    return SizedBox(
      width: tamano,
      height: tamano,
      child: IlustracionEstatica(
        grupo: 'retos',
        id: id,
        respaldo: CustomPaint(painter: _PintorNuevoJuego(id)),
      ),
    );
  }
}
