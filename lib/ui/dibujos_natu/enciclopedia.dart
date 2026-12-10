part of '../dibujos_natu.dart';

// ============================================================================
// ENCICLOPEDIA CIENTÍFICA DE CROMOS Y SANTUARIO DE BIOMAS INTERACTIVO
// ============================================================================

class DatosEnciclopedicosFicha {
  const DatosEnciclopedicosFicha({
    required this.clasificacion,
    required this.habitatOSistema,
    required this.locomocionOFuncion,
    required this.alimentacionOProceso,
    required this.datoCientifico,
    required this.tipoMovimiento,
  });

  final String clasificacion;
  final String habitatOSistema;
  final String locomocionOFuncion;
  final String alimentacionOProceso;
  final String datoCientifico;
  final String tipoMovimiento; // 'vuelo', 'nado', 'salto', 'paso', 'pulso'

  static DatosEnciclopedicosFicha de(String id) {
    return switch (id) {
      'camello' => const DatosEnciclopedicosFicha(
        clasificacion: 'Vertebrado · Mamífero terrestre',
        habitatOSistema: 'Desierto cálido y dunas de arena',
        locomocionOFuncion:
            'Camina sobre la arena con almohadillas anchas sin hundirse',
        alimentacionOProceso:
            'Herbívoro y vivíparo · Reserva grasa energética en su joroba',
        datoCientifico: 'Sus fosas nasales se cierran como ventanitas durante las tormentas de arena.',
        tipoMovimiento: 'paso',
      ),
      'pinguino' => const DatosEnciclopedicosFicha(
        clasificacion: 'Vertebrado · Ave marina no voladora',
        habitatOSistema: 'Costas heladas y aguas polares',
        locomocionOFuncion:
            'Camina erguido en el hielo y «vuela» bajo el agua con sus aletas',
        alimentacionOProceso:
            'Carnívoro piscívoro y ovíparo · Incuba su huevo sobre las patas',
        datoCientifico: 'Tiene una capa densa de plumas impermeables y grasa bajo la piel contra el frío.',
        tipoMovimiento: 'paso',
      ),
      'delfin' => const DatosEnciclopedicosFicha(
        clasificacion: 'Vertebrado · Mamífero marino',
        habitatOSistema: 'Océanos y mares abiertos',
        locomocionOFuncion: 'Nada a gran velocidad impulsándose de arriba abajo con su aleta caudal',
        alimentacionOProceso:
            'Carnívoro y vivíparo · Respira aire por su espiráculo superior',
        datoCientifico: 'Se comunica con silbidos y chasquidos usando ecolocalización bajo el agua.',
        tipoMovimiento: 'nado',
      ),
      'oso' => const DatosEnciclopedicosFicha(
        clasificacion: 'Vertebrado · Mamífero plantígrado',
        habitatOSistema: 'Bosques templados de montaña y ríos',
        locomocionOFuncion: 'Camina apoyando toda la planta de sus cuatro patas con fuertes garras',
        alimentacionOProceso:
            'Omnívoro y vivíparo · Come frutos, raíces, miel y salmones',
        datoCientifico: 'En invierno reduce su ritmo cardíaco y duerme en su osera para ahorrar energía.',
        tipoMovimiento: 'paso',
      ),
      'rana' => const DatosEnciclopedicosFicha(
        clasificacion: 'Vertebrado · Anfibio de piel húmeda',
        habitatOSistema: 'Charcas, orillas de ríos y humedales',
        locomocionOFuncion: 'Da grandes saltos con sus largas patas traseras y nada con membranas',
        alimentacionOProceso: 'Carnívoro insectívoro y ovíparo · Sufre metamorfosis desde renacuajo',
        datoCientifico: 'Respira tanto por los pulmones como a través de su piel fina y siempre húmeda.',
        tipoMovimiento: 'salto',
      ),
      'tucan' => const DatosEnciclopedicosFicha(
        clasificacion: 'Vertebrado · Ave tropical arborícola',
        habitatOSistema: 'Dosel alto de la selva húmeda tropical',
        locomocionOFuncion:
            'Vuela entre las copas y salta de rama en rama con patas prensiles',
        alimentacionOProceso: 'Frugívoro / omnívoro y ovíparo · Alcanza frutos lejanos con su pico',
        datoCientifico: 'Su enorme pico tiene por dentro una estructura de panal llena de aire, así que es rígido pero muy ligero.',
        tipoMovimiento: 'vuelo',
      ),
      'pulpo' => const DatosEnciclopedicosFicha(
        clasificacion: 'Invertebrado · Molusco cefalópodo',
        habitatOSistema: 'Fondos marinos rocosos y arrecifes',
        locomocionOFuncion: 'Se desplaza por el fondo con sus ocho brazos y también puede impulsarse expulsando agua a presión.',
        alimentacionOProceso:
            'Carnívoro marino y ovíparo · Caza cangrejos y almejas de noche',
        datoCientifico: 'Posee tres corazones, sangre azulada y células en la piel para camuflarse al instante.',
        tipoMovimiento: 'nado',
      ),
      'huevo' => const DatosEnciclopedicosFicha(
        clasificacion: 'Reproducción · Desarrollo ovíparo',
        habitatOSistema: 'Nidos en árboles, tierra o agua',
        locomocionOFuncion:
            'Protege y nutre al embrión dentro del cascarón hasta la eclosión',
        alimentacionOProceso:
            'Aves, reptiles, anfibios, peces e insectos nacen de huevos',
        datoCientifico: 'La cáscara tiene miles de poros microscópicos por los que entra oxígeno para la cría.',
        tipoMovimiento: 'pulso',
      ),
      'renacuajo' => const DatosEnciclopedicosFicha(
        clasificacion: 'Ciclo vital · Larva acuática de anfibio',
        habitatOSistema: 'Aguas dulces tranquilas de charcas y arroyos',
        locomocionOFuncion: 'Nada ondulando su larga cola antes de desarrollar las cuatro patas',
        alimentacionOProceso:
            'Respira por branquias en el agua y luego desarrolla pulmones',
        datoCientifico: 'Durante la metamorfosis, su cola no se cae, sino que el cuerpo la reabsorbe para crecer.',
        tipoMovimiento: 'nado',
      ),
      'mariposa' => const DatosEnciclopedicosFicha(
        clasificacion: 'Invertebrado · Artrópodo insecto',
        habitatOSistema: 'Praderas floridas, jardines y bosques',
        locomocionOFuncion: 'Vuela batiendo cuatro alas cubiertas de escamas microscópicas de colores',
        alimentacionOProceso: 'Nectarívora con espiritrompa · Metamorfosis: huevo, oruga, crisálida, adulta',
        datoCientifico: 'Sus sensores del gusto están en las patas, y sabe si una hoja es dulce al posarse.',
        tipoMovimiento: 'vuelo',
      ),
      'claro-bosque' => const DatosEnciclopedicosFicha(
        clasificacion: 'Ecología · Ecosistema terrestre',
        habitatOSistema: 'Bosque mediterráneo con sol, suelo, agua y aire',
        locomocionOFuncion: 'Red trófica en equilibrio entre productores, herbívoros y depredadores',
        alimentacionOProceso: 'La encina produce bellotas, el ratón las come y la culebra y el águila cazan',
        datoCientifico: 'La desaparición de una especie puede alterar la red trófica y afectar a otras especies del ecosistema.',
        tipoMovimiento: 'paso',
      ),
      'raiz' => const DatosEnciclopedicosFicha(
        clasificacion: 'Órgano vegetal subterráneo',
        habitatOSistema: 'Subsuelo rico en agua y sales minerales',
        locomocionOFuncion: 'Fija la planta al suelo e impide que el viento o la lluvia la arranquen',
        alimentacionOProceso: 'Absorbe agua y sales minerales mediante pelos radicales formando savia bruta',
        datoCientifico: 'Las raíces responden a la gravedad y crecen hacia zonas del suelo con agua y nutrientes.',
        tipoMovimiento: 'pulso',
      ),
      'tallo' => const DatosEnciclopedicosFicha(
        clasificacion: 'Órgano vegetal de sostén y transporte',
        habitatOSistema: 'Eje aéreo entre la raíz y las hojas',
        locomocionOFuncion:
            'Sostiene hojas, flores y frutos y los eleva hacia la luz del sol',
        alimentacionOProceso: 'Transporta savia bruta hacia arriba (xilema) y savia elaborada (floema)',
        datoCientifico: 'En muchas especies de climas templados, cada anillo del tronco suele representar un año de crecimiento.',
        tipoMovimiento: 'pulso',
      ),
      'hoja' => const DatosEnciclopedicosFicha(
        clasificacion: 'Órgano vegetal laminar · Fotosíntesis',
        habitatOSistema: 'Ramas iluminadas en contacto con el aire',
        locomocionOFuncion:
            'Regula el intercambio de gases y la pérdida de vapor de agua mediante poros microscópicos llamados estomas',
        alimentacionOProceso: 'Capta luz solar con la clorofila verde para fabricar el alimento de la planta',
        datoCientifico: 'Al realizar la fotosíntesis durante el día, las hojas liberan el oxígeno que respiramos.',
        tipoMovimiento: 'pulso',
      ),
      'flor' => const DatosEnciclopedicosFicha(
        clasificacion: 'Órgano reproductor de las plantas',
        habitatOSistema: 'Brotes florales en primavera y verano',
        locomocionOFuncion: 'Atrae insectos polinizadores con sus pétalos de colores y su aroma',
        alimentacionOProceso: 'Los estambres producen polen; tras la fecundación, el ovario del pistilo puede desarrollarse y formar el fruto',
        datoCientifico: 'Las abejas transportan el polen de flor en flor mientras recolectan néctar dulce.',
        tipoMovimiento: 'pulso',
      ),
      'fruto' => const DatosEnciclopedicosFicha(
        clasificacion: 'Órgano protector y dispersor de semillas',
        habitatOSistema: 'Ramas de árboles, arbustos y plantas de huerto',
        locomocionOFuncion: 'Envuelve y protege las semillas hasta que están maduras para germinar',
        alimentacionOProceso: 'Se desarrolla a partir del ovario de la flor después de la fecundación y ayuda a dispersar las semillas',
        datoCientifico: 'Cuando los animales comen frutos carnosos, llevan las semillas lejos para que nazcan nuevas plantas.',
        tipoMovimiento: 'pulso',
      ),
      'semilla' => const DatosEnciclopedicosFicha(
        clasificacion: 'Embrión vegetal en reposo',
        habitatOSistema: 'Dentro del fruto o, en algunas plantas, sobre las escamas de una piña',
        locomocionOFuncion: 'Viaja con el viento, el agua o los animales hasta encontrar suelo fértil',
        alimentacionOProceso: 'Guarda reservas nutritivas para alimentar al brote hasta que tenga hojas',
        datoCientifico: 'Una semilla puede esperar dormida meses hasta sentir la humedad y el calor adecuados.',
        tipoMovimiento: 'pulso',
      ),
      'huerto' => const DatosEnciclopedicosFicha(
        clasificacion: 'Plantas · Germinación',
        habitatOSistema: 'Bajo la tierra del huerto, a poca profundidad',
        locomocionOFuncion: 'Primero brota la raíz hacia abajo y después el tallo hacia arriba',
        alimentacionOProceso: 'Necesita agua justa, aire en la tierra y temperatura templada para germinar',
        datoCientifico: 'Las semillas germinan a oscuras, porque la luz solo les hace falta cuando ya tienen hojas.',
        tipoMovimiento: 'pulso',
      ),
      'fotosintesis' => const DatosEnciclopedicosFicha(
        clasificacion: 'Plantas · Crecimiento de la plántula',
        habitatOSistema: 'Una judía recién germinada en un germinador de cristal',
        locomocionOFuncion:
            'La raíz crece hacia abajo y el tallo hacia arriba, aunque se gire la semilla',
        alimentacionOProceso:
            'Hasta tener hojas, la plántula se alimenta de los cotiledones de la semilla',
        datoCientifico: 'La raíz nota hacia dónde tira la gravedad y se curva para crecer hacia abajo.',
        tipoMovimiento: 'pulso',
      ),
      'encina' => const DatosEnciclopedicosFicha(
        clasificacion: 'Porte botánico · Árbol leñoso',
        habitatOSistema: 'Bosque mediterráneo y dehesas',
        locomocionOFuncion: 'Un único tronco grueso y leñoso del que salen ramas en la copa alta',
        alimentacionOProceso: 'Hoja perenne dura que resiste sequías y produce bellotas nutritivas',
        datoCientifico: 'Una encina puede vivir más de quinientos años y dar sombra y alimento a decenas de especies.',
        tipoMovimiento: 'pulso',
      ),
      'romero' => const DatosEnciclopedicosFicha(
        clasificacion: 'Porte botánico · Arbusto aromático',
        habitatOSistema: 'Matorral soleado y laderas secas',
        locomocionOFuncion: 'Varios tallos leñosos y duros que se ramifican desde la base del suelo',
        alimentacionOProceso: 'Hojas pequeñas con aceites esenciales que evitan perder agua con el calor',
        datoCientifico: 'Sus flores azules o lilas alimentan a las abejas durante casi todo el año.',
        tipoMovimiento: 'pulso',
      ),
      'trigo' => const DatosEnciclopedicosFicha(
        clasificacion: 'Porte botánico · Hierba gramínea',
        habitatOSistema: 'Praderas y campos de cultivo',
        locomocionOFuncion: 'Tallo fino, verde y muy flexible que se dobla con el viento sin partirse',
        alimentacionOProceso: 'Planta anual cuyas espigas contienen los granos con los que se hace harina',
        datoCientifico: 'Las hierbas crecen muy rápido y completan su ciclo desde semilla hasta espiga en pocos meses.',
        tipoMovimiento: 'pulso',
      ),
      'cerebro' => const DatosEnciclopedicosFicha(
        clasificacion: 'Órgano vital · Sistema nervioso central',
        habitatOSistema: 'Cabeza · Protegido por los huesos del cráneo',
        locomocionOFuncion:
            'Dirige el pensamiento, la memoria, las emociones y el movimiento',
        alimentacionOProceso: 'Recibe información de los 5 sentidos y envía órdenes por los nervios',
        datoCientifico: 'Aunque duermas, tu sistema nervioso sigue activo. El tronco encefálico regula la respiración y el cerebro participa en los sueños.',
        tipoMovimiento: 'pulso',
      ),
      'pulmones' => const DatosEnciclopedicosFicha(
        clasificacion: 'Órganos vitales · Aparato respiratorio',
        habitatOSistema: 'Tórax · Protegidos por la caja torácica (costillas)',
        locomocionOFuncion:
            'Se expanden al inspirar aire fresco y se contraen al espirar',
        alimentacionOProceso: 'Pasan el oxígeno del aire a la sangre y expulsan el dióxido de carbono',
        datoCientifico: 'El pulmón izquierdo es un poquito más pequeño para dejar espacio al corazón.',
        tipoMovimiento: 'pulso',
      ),
      'corazon' => const DatosEnciclopedicosFicha(
        clasificacion: 'Órgano muscular · Aparato circulatorio',
        habitatOSistema:
            'Centro del pecho, ligeramente inclinado a la izquierda',
        locomocionOFuncion: 'Late sin descanso como una bomba impulsando la sangre por todo el cuerpo',
        alimentacionOProceso: 'Envía oxígeno y nutrientes por las arterias y recoge desechos por las venas',
        datoCientifico: 'Tu corazón tiene aproximadamente el tamaño de tu puño cerrado y late unas 100.000 veces al día.',
        tipoMovimiento: 'pulso',
      ),
      'estomago' => const DatosEnciclopedicosFicha(
        clasificacion: 'Órgano interno · Aparato digestivo',
        habitatOSistema: 'Parte superior del abdomen, bajo las costillas',
        locomocionOFuncion: 'Sus paredes musculares se mueven para batir y mezclar los alimentos',
        alimentacionOProceso: 'Segrega jugos gástricos que transforman el bolo alimenticio en una papilla',
        datoCientifico: 'Tiene una capa protectora interna para que sus propios jugos digestivos no lo dañen.',
        tipoMovimiento: 'pulso',
      ),
      'intestinos' => const DatosEnciclopedicosFicha(
        clasificacion: 'Órganos tubulares · Aparato digestivo',
        habitatOSistema:
            'Cavidad abdominal (intestino delgado e intestino grueso)',
        locomocionOFuncion: 'Impulsan los alimentos digeridos mediante movimientos suaves en onda',
        alimentacionOProceso: 'El intestino delgado absorbe la mayoría de los nutrientes; el intestino grueso recupera parte del agua y contribuye a formar las heces',
        datoCientifico: 'El intestino delgado está muy plegado, y si se estirara mediría varios metros de largo.',
        tipoMovimiento: 'pulso',
      ),
      'esqueleto' => const DatosEnciclopedicosFicha(
        clasificacion: 'Estructura ósea · Aparato locomotor',
        habitatOSistema: 'Armazón interno de todo el cuerpo humano',
        locomocionOFuncion: 'Sostiene el cuerpo, da forma y se mueve junto con los músculos y articulaciones',
        alimentacionOProceso: 'Protege órganos delicados. El cráneo cubre el cerebro y las costillas, el corazón y los pulmones',
        datoCientifico: 'El esqueleto de una persona adulta suele tener 206 huesos; el fémur es el hueso más largo y uno de los más resistentes.',
        tipoMovimiento: 'pulso',
      ),
      'vuela-nada-anda' => const DatosEnciclopedicosFicha(
        clasificacion: 'Animales · Formas de moverse',
        habitatOSistema: 'Cielo, prado y agua',
        locomocionOFuncion:
            'Las aves vuelan con alas, los peces nadan con aletas y muchos mamíferos andan o corren con patas',
        alimentacionOProceso:
            'Cada animal busca su comida moviéndose por el medio en el que vive',
        datoCientifico:
            'El pato sabe andar, nadar y volar, por eso puede vivir junto al agua y viajar lejos.',
        tipoMovimiento: 'vuelo',
      ),
      'formas-de-moverse' => const DatosEnciclopedicosFicha(
        clasificacion: 'Animales · Desplazamiento',
        habitatOSistema: 'Árboles, rocas, suelo, túneles y agua',
        locomocionOFuncion:
            'Volar, nadar, andar, trepar, saltar y reptar',
        alimentacionOProceso:
            'Moverse bien ayuda a buscar comida, huir de un peligro y encontrar refugio',
        datoCientifico:
            'La lombriz no tiene patas. Avanza estirando y encogiendo los anillos de su cuerpo.',
        tipoMovimiento: 'salto',
      ),
      'cuerpo-movimiento' => const DatosEnciclopedicosFicha(
        clasificacion: 'Vertebrados e invertebrados · Adaptaciones',
        habitatOSistema: 'Cada animal en su medio: aire, tierra o agua',
        locomocionOFuncion:
            'Alas con plumas o de piel, aletas, patas largas, uñas curvas, anillos o un pie con baba',
        alimentacionOProceso:
            'La forma del cuerpo está adaptada al movimiento que necesita cada animal para vivir',
        datoCientifico:
            'El pingüino es un ave, pero sus alas cortas y duras funcionan como aletas bajo el agua.',
        tipoMovimiento: 'nado',
      ),
      'partes-del-cuerpo' => const DatosEnciclopedicosFicha(
        clasificacion: 'Cuerpo humano · Partes del cuerpo',
        habitatOSistema: 'Cabeza, tronco y extremidades',
        locomocionOFuncion:
            'Los brazos y las piernas son las extremidades, y con ellas nos movemos, cogemos cosas y andamos',
        alimentacionOProceso:
            'El cuello une la cabeza con el tronco y deja girarla',
        datoCientifico:
            'Cada mano tiene cinco dedos y cada pie también, así que en total hay veinte dedos.',
        tipoMovimiento: 'paso',
      ),
      'huesos-articulaciones' => const DatosEnciclopedicosFicha(
        clasificacion: 'Cuerpo humano · Aparato locomotor',
        habitatOSistema: 'Esqueleto: cráneo, columna, costillas y huesos de brazos y piernas',
        locomocionOFuncion:
            'Las articulaciones, como el hombro, el codo y la rodilla, dejan doblar el cuerpo',
        alimentacionOProceso:
            'El cráneo protege el cerebro y las costillas protegen el corazón y los pulmones',
        datoCientifico:
            'Un bebé nace con unos 300 huesos; al crecer, algunos se unen y quedan 206.',
        tipoMovimiento: 'salto',
      ),
      'partes-de-la-celula' => const DatosEnciclopedicosFicha(
        clasificacion: 'Seres vivos · La célula',
        habitatOSistema: 'Célula, tejido, órgano y aparato',
        locomocionOFuncion:
            'Membrana, citoplasma y núcleo; las células vegetales tienen además pared celular, cloroplastos y una vacuola grande',
        alimentacionOProceso:
            'Muchas células iguales forman un tejido, varios tejidos forman un órgano y varios órganos forman un aparato',
        datoCientifico:
            'El microscopio permitió ver las células por primera vez hace más de 350 años, en un trozo de corcho.',
        tipoMovimiento: 'pulso',
      ),
      'semilla-brote-planta' => const DatosEnciclopedicosFicha(
        clasificacion: 'Plantas · Cómo crece una planta',
        habitatOSistema: 'La semilla en la tierra, con agua',
        locomocionOFuncion:
            'La semilla se abre y saca un brote que crece hacia la luz',
        alimentacionOProceso:
            'El brote echa hojas y se hace una planta',
        datoCientifico:
            'La semilla guarda una plantita dormida y comida para empezar a crecer.',
        tipoMovimiento: 'paso',
      ),
      'ciclo-de-la-planta' => const DatosEnciclopedicosFicha(
        clasificacion: 'Plantas · Ciclo de vida',
        habitatOSistema: 'Semilla, germinación, planta, flor y fruto',
        locomocionOFuncion:
            'Al germinar, la semilla saca primero la raíz y después el tallo',
        alimentacionOProceso:
            'La flor se convierte en fruto y el fruto guarda las semillas nuevas',
        datoCientifico:
            'Una judía tarda unos dos meses en pasar de semilla a vaina con judías nuevas.',
        tipoMovimiento: 'pulso',
      ),
      'de-semilla-a-semilla' => const DatosEnciclopedicosFicha(
        clasificacion: 'Plantas · Reproducción',
        habitatOSistema: 'Hijas que salen de un trozo de la madre',
        locomocionOFuncion:
            'Tubérculos, estolones, bulbos y esquejes',
        alimentacionOProceso:
            'La planta hija es igual que su madre',
        datoCientifico:
            'Una sola fresera puede llenar un huerto de fresas hijas con sus estolones en un verano.',
        tipoMovimiento: 'pulso',
      ),
      'planta-y-luz' => const DatosEnciclopedicosFicha(
        clasificacion: 'Plantas · Lo que necesitan',
        habitatOSistema: 'Luz, agua, aire y tierra',
        locomocionOFuncion:
            'Con luz, las hojas están verdes y la planta crece fuerte',
        alimentacionOProceso:
            'A oscuras, la planta se estira, se pone pálida y se debilita',
        datoCientifico:
            'Si una planta pálida vuelve a la luz, en pocos días se pone verde otra vez.',
        tipoMovimiento: 'pulso',
      ),
      'crece-hacia-la-luz' => const DatosEnciclopedicosFicha(
        clasificacion: 'Plantas · Respuesta a la luz',
        habitatOSistema: 'El tallo y las hojas buscan la luz',
        locomocionOFuncion:
            'El lado del tallo en sombra crece más y el tallo se dobla hacia la luz',
        alimentacionOProceso:
            'Así las hojas reciben más luz para fabricar alimento',
        datoCientifico:
            'Este movimiento hacia la luz se llama fototropismo.',
        tipoMovimiento: 'salto',
      ),
      'hoja-fabrica' => const DatosEnciclopedicosFicha(
        clasificacion: 'Plantas · Fotosíntesis',
        habitatOSistema: 'La hoja: luz, agua y dióxido de carbono',
        locomocionOFuncion:
            'La clorofila de la hoja atrapa la energía de la luz',
        alimentacionOProceso:
            'La hoja fabrica azúcar y suelta oxígeno al aire',
        datoCientifico:
            'El azúcar que fabrica la hoja viaja con la savia elaborada a toda la planta.',
        tipoMovimiento: 'pulso',
      ),
      'planta-adaptada' => const DatosEnciclopedicosFicha(
        clasificacion: 'Plantas · Adaptación al medio',
        habitatOSistema: 'Desierto, charca y alta montaña',
        locomocionOFuncion:
            'Raíz, tallo y hojas cambian de forma según el agua, el frío y el viento del sitio',
        alimentacionOProceso:
            'El cactus guarda agua en el tallo; el nenúfar flota con hojas anchas',
        datoCientifico:
            'Las espinas del cactus son hojas transformadas que casi no pierden agua.',
        tipoMovimiento: 'pulso',
      ),
      'plantas-con-truco' => const DatosEnciclopedicosFicha(
        clasificacion: 'Plantas · Adaptaciones extremas',
        habitatOSistema: 'Turberas, marismas y montes muy secos',
        locomocionOFuncion:
            'Un órgano cambia para resolver lo que le falta al sitio',
        alimentacionOProceso:
            'La drosera completa su alimento con los insectos que atrapan sus hojas',
        datoCientifico:
            'Las plantas carnívoras siguen haciendo la fotosíntesis. Los insectos solo les dan lo que no tiene el suelo.',
        tipoMovimiento: 'pulso',
      ),
      'platanera' => const DatosEnciclopedicosFicha(
        clasificacion: 'Porte botánico · Hierba gigante',
        habitatOSistema: 'Campos de cultivo cálidos, como los de Canarias',
        locomocionOFuncion:
            'Su falso tronco está hecho de las bases de las hojas, enrolladas unas sobre otras',
        alimentacionOProceso:
            'Cada tallo da un solo racimo de plátanos y después se seca',
        datoCientifico:
            'No tiene madera, por eso, aunque mida seis metros, es una hierba y no un árbol.',
        tipoMovimiento: 'pulso',
      ),
      _ => const DatosEnciclopedicosFicha(
        clasificacion: 'Ciencias de la Naturaleza · Salud y Vida',
        habitatOSistema: 'Cuerpo humano y funciones vitales',
        locomocionOFuncion: 'Nutrición, relación con el entorno, crecimiento e higiene saludable',
        alimentacionOProceso: 'Hábitos saludables, sentidos alerta y cuidado diario del organismo',
        datoCientifico: 'Dormir bien, beber agua, comer variado y hacer ejercicio mantiene todos tus sistemas al 100 %.',
        tipoMovimiento: 'pulso',
      ),
    };
  }
}

class TarjetaFichaEnciclopedica extends StatelessWidget {
  const TarjetaFichaEnciclopedica({required this.fichaId, super.key});

  final String fichaId;

  @override
  Widget build(BuildContext context) {
    final datos = DatosEnciclopedicosFicha.de(fichaId);
    final items = [
      (
        Icons.category_rounded,
        'Clasificación',
        datos.clasificacion,
        const Color(0xFF0284C7),
      ),
      (
        Icons.public_rounded,
        'Hábitat / Sistema',
        datos.habitatOSistema,
        const Color(0xFF16A34A),
      ),
      (
        Icons.directions_run_rounded,
        'Locomoción / Función',
        datos.locomocionOFuncion,
        const Color(0xFFD97706),
      ),
      (
        Icons.bolt_rounded,
        'Nutrición / Proceso',
        datos.alimentacionOProceso,
        const Color(0xFF9333EA),
      ),
    ];

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: context.coloresNaturales.superficie(const Color(0xFFF8FAFC)),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: context.coloresNaturales.borde(const Color(0xFFCBD5E1)),
          width: 1.8,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                Icons.science_rounded,
                size: 18,
                color: context.coloresNaturales.contenido(Color(0xFF0F172A)),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Texto(
                  'FICHA ENCICLOPÉDICA DE CAMPO',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.5,
                    color: context.coloresNaturales.contenido(
                      Color(0xFF0F172A),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (var i = 0; i < items.length; i++) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                color: context.coloresNaturales.superficie(Colors.white),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: context.coloresNaturales.borde(
                    items[i].$4.withValues(alpha: 0.35),
                  ),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    items[i].$1,
                    size: 17,
                    color: context.coloresNaturales.contenido(items[i].$4),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Texto(
                          items[i].$2.toUpperCase(),
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w900,
                            color: context.coloresNaturales.contenido(
                              items[i].$4,
                            ),
                            letterSpacing: 0.4,
                          ),
                        ),
                        const SizedBox(height: 1),
                        Texto(
                          items[i].$3,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: context.coloresNaturales.contenido(
                              Color(0xFF1E293B),
                            ),
                            height: 1.25,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (i < items.length - 1) const SizedBox(height: 6),
          ],
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: context.coloresNaturales.superficie(
                const Color(0xFFEFF6FF),
              ),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: context.coloresNaturales.borde(const Color(0xFF93C5FD)),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.verified_rounded,
                  size: 16,
                  color: context.coloresNaturales.contenido(Color(0xFF1D4ED8)),
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: Texto(
                    datos.datoCientifico,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: context.coloresNaturales.contenido(
                        Color(0xFF1E3A8A),
                      ),
                      height: 1.25,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Calcula el desplazamiento (dx, dy) en píxeles y el ángulo de inclinación
/// según la locomoción real de cada especie (vuelo, nado, salto o paso).
/// Las plantas y órganos del cuerpo permanecen fijos en su posición (Offset.zero).
(Offset, double, String) calcularLocomocionRealEspecie({
  required String id,
  required double fase,
  required bool activo,
  double amplitud = 1.0,
}) {
  final datos = DatosEnciclopedicosFicha.de(id);
  final anguloBase = fase * 2 * math.pi;
  if (!activo) {
    return (Offset.zero, 0.0, datos.tipoMovimiento);
  }
  return switch (datos.tipoMovimiento) {
    'vuelo' => (
      Offset(
        math.sin(anguloBase) * 14.0 * amplitud,
        math.cos(anguloBase * 2) * 6.5 * amplitud,
      ),
      math.cos(anguloBase) * 0.10 * amplitud,
      'Volando por el aire',
    ),
    'nado' => (
      Offset(
        math.cos(anguloBase) * 16.0 * amplitud,
        math.sin(anguloBase * 2) * 4.5 * amplitud,
      ),
      math.sin(anguloBase) * 0.08 * amplitud,
      'Nadando en el agua',
    ),
    'salto' => (
      Offset(
        math.sin(anguloBase) * 11.0 * amplitud,
        -math.sin(anguloBase * 2).abs() * 12.0 * amplitud,
      ),
      math.cos(anguloBase * 2) * 0.12 * amplitud,
      'Saltando en la charca',
    ),
    'paso' => (
      Offset(
        math.sin(anguloBase) * 11.0 * amplitud,
        -math.sin(anguloBase * 3).abs() * 3.5 * amplitud,
      ),
      math.sin(anguloBase * 3) * 0.05 * amplitud,
      'Caminando por su bioma',
    ),
    _ => (Offset.zero, 0.0, 'Fijo en su posición natural'),
  };
}
