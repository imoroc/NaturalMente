import 'package:flutter/widgets.dart';

/// Dibujos que ya existen como ilustración webp en `assets/cromos/`.
/// Cada pieza que aparece aquí se muestra con su webp; las que no, se siguen
/// dibujando en código hasta que haya imagen. Para pasar otra pieza a webp
/// basta con añadir su nombre a esta lista.
const _conWebp = <String>{
  // Animales
  'camello', 'delfin', 'pinguino', 'oso', 'rana', 'tucan', 'pulpo',
  // Órganos
  'corazon', 'pulmones', 'estomago', 'cerebro', 'esqueleto', 'intestinos',
  // Partes de la planta
  'raiz', 'tallo', 'hoja', 'flor', 'fruto',
  // Plantas
  'encina', 'romero', 'trigo',
};

bool hayArteWebp(String id) => _conWebp.contains(id);

/// Cromos que ya tienen su ilustración en `assets/cromos/` (los que en el
/// catálogo llevan `arteCromo: true`). Las pantallas de los juegos usan esta
/// lista para enseñar el mismo dibujo que el álbum.
const _cromosConWebp = <String>{
  'abeja-polen',
  'anfibio',
  'aparato-circulatorio',
  'aparato-digestivo',
  'aparato-excretor',
  'aparato-respiratorio',
  'artropodo',
  'asi-vive-una-planta',
  'avisos',
  'bosque-clima',
  'branquias',
  'cada-parte-su-trabajo',
  'camello',
  'cerebro',
  'ciclo-de-la-planta',
  'claro-bosque',
  'como-viven-animales',
  'corazon',
  'crece-hacia-la-luz',
  'cuerpo-movimiento',
  'delfin',
  'descanso',
  'dientes',
  'emociones',
  'empatia',
  'encina',
  'especies-amenazadas',
  'esqueleto',
  'estomago',
  'etapas-vida',
  'etiqueta',
  'flor',
  'formas-de-moverse',
  'formas-hoja',
  'fruto',
  'funciones-vitales',
  'helecho-espora',
  'herbivoro',
  'higiene',
  'hoja',
  'hoja-caduca',
  'hoja-fabrica',
  'huerta-organos',
  'huesos-articulaciones',
  'huevo',
  'intestinos',
  'lombriz-galeria',
  'mariposa',
  'menos-plasticos',
  'merienda',
  'nombrar-emociones',
  'nutrientes',
  'oso',
  'partes-comestibles',
  'partes-de-la-celula',
  'partes-del-cuerpo',
  'pelo-plumas-escamas',
  'pico-garra',
  'pinguino',
  'plato-equilibrado',
  'planta-y-luz',
  'pulmones',
  'pulpo',
  'raiz',
  'rana',
  'rana-charca',
  'recursos-plantas',
  'reflejo',
  'reinos',
  'renacuajo',
  'romero',
  'savia-elaborada',
  'savia-planta',
  'semilla',
  'semilla-brote-planta',
  'semilla-viajera',
  'sentidos',
  'separar-residuos',
  'ser-vivo',
  'sistema-nervioso',
  'tallo',
  'transpiracion',
  'trigo',
  'trucha-arroyo',
  'tucan',
  'una-vida',
  'vertebrado',
  'vuela-nada-anda',
};

bool hayCromoWebp(String id) => _cromosConWebp.contains(id);

Widget arteWebp(String id, {double? ancho, double? alto}) => Image.asset(
  'assets/cromos/$id.webp',
  width: ancho,
  height: alto,
  fit: BoxFit.contain,
  filterQuality: FilterQuality.medium,
  excludeFromSemantics: true,
);
