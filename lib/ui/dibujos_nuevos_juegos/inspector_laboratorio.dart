part of '../dibujos_nuevos_juegos.dart';

class _HerramientaLab {
  const _HerramientaLab({
    required this.icono,
    required this.etiqueta,
    required this.color,
  });

  final IconData icono;
  final String etiqueta;
  final Color color;
}

class InspectorInteractivoNuevoJuego extends StatefulWidget {
  const InspectorInteractivoNuevoJuego({
    super.key,
    required this.actividadId,
    required this.nivel,
    required this.opciones,
    required this.retos,
    required this.respuestas,
    required this.seleccionado,
    this.sitioElegido,
    required this.lugarAcertado,
    this.bloqueado = false,
    required this.alSeleccionar,
    required this.alAsignar,
  });

  final String actividadId;
  final String nivel;
  final List<Opcion> opciones;
  final List<Reto> retos;
  final Map<String, String> respuestas;
  final String seleccionado;
  final String? sitioElegido;
  final bool lugarAcertado;
  final bool bloqueado;
  final ValueChanged<String> alSeleccionar;
  final void Function(String retoId, String sitioId) alAsignar;

  @override
  State<InspectorInteractivoNuevoJuego> createState() =>
      _InspectorInteractivoNuevoJuegoState();
}

class _InspectorInteractivoNuevoJuegoState
    extends State<InspectorInteractivoNuevoJuego> {
  int _modoHerramienta = 0;

  @override
  void didUpdateWidget(covariant InspectorInteractivoNuevoJuego oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.actividadId != widget.actividadId ||
        oldWidget.nivel != widget.nivel) {
      _modoHerramienta = 0;
    }
  }

  List<_HerramientaLab> _herramientas() {
    switch (widget.actividadId) {
      case 'dieta':
        if (widget.nivel == 'dificil') {
          return const [
            _HerramientaLab(
              icono: Icons.pets_rounded,
              etiqueta: 'Molde de barro',
              color: Color(0xFFD97706),
            ),
            _HerramientaLab(
              icono: Icons.search_rounded,
              etiqueta: 'Lupa de dedos',
              color: Color(0xFF0284C7),
            ),
            _HerramientaLab(
              icono: Icons.terrain_rounded,
              etiqueta: 'Terreno y paso',
              color: Color(0xFF16A34A),
            ),
          ];
        }
        return const [
          _HerramientaLab(
            icono: Icons.visibility_rounded,
            etiqueta: 'Rayos X dentadura',
            color: Color(0xFF0284C7),
          ),
          _HerramientaLab(
            icono: Icons.restaurant_rounded,
            etiqueta: 'Probar menú',
            color: Color(0xFF16A34A),
          ),
          _HerramientaLab(
            icono: Icons.architecture_rounded,
            etiqueta: 'Forma del pico/boca',
            color: Color(0xFFD97706),
          ),
        ];

      case 'grupos':
        if (widget.nivel == 'dificil') {
          return const [
            _HerramientaLab(
              icono: Icons.nightlight_round,
              etiqueta: 'Termómetro al amanecer',
              color: Color(0xFF4F46E5),
            ),
            _HerramientaLab(
              icono: Icons.wb_sunny_rounded,
              etiqueta: 'Termómetro al mediodía',
              color: Color(0xFFEA580C),
            ),
            _HerramientaLab(
              icono: Icons.thermostat_rounded,
              etiqueta: 'Cámara térmica',
              color: Color(0xFFDC2626),
            ),
          ];
        }
        return const [
          _HerramientaLab(
            icono: Icons.flourescent_rounded,
            etiqueta: 'Rayos X esqueleto',
            color: Color(0xFF0284C7),
          ),
          _HerramientaLab(
            icono: Icons.shield_outlined,
            etiqueta: 'Lupa de piel/coraza',
            color: Color(0xFFD97706),
          ),
          _HerramientaLab(
            icono: Icons.pin_rounded,
            etiqueta: 'Contar patas y alas',
            color: Color(0xFF7C3AED),
          ),
        ];

      case 'polinizacion':
        if (widget.nivel == 'facil') {
          return const [
            _HerramientaLab(
              icono: Icons.place_rounded,
              etiqueta: 'Posición en la flor',
              color: Color(0xFF0284C7),
            ),
            _HerramientaLab(
              icono: Icons.emoji_nature_rounded,
              etiqueta: 'Capullo y abeja',
              color: Color(0xFFD97706),
            ),
            _HerramientaLab(
              icono: Icons.auto_awesome_rounded,
              etiqueta: 'De la flor al fruto',
              color: Color(0xFF16A34A),
            ),
          ];
        }
        if (widget.nivel == 'medio') {
          return const [
            _HerramientaLab(
              icono: Icons.air_rounded,
              etiqueta: 'Soplar viento',
              color: Color(0xFF0284C7),
            ),
            _HerramientaLab(
              icono: Icons.water_rounded,
              etiqueta: 'Soltar en el agua',
              color: Color(0xFF0891B2),
            ),
            _HerramientaLab(
              icono: Icons.pets_rounded,
              etiqueta: 'Probar con animal',
              color: Color(0xFFD97706),
            ),
          ];
        }
        return const [
          _HerramientaLab(
            icono: Icons.cut_rounded,
            etiqueta: 'Cortar y ver interior',
            color: Color(0xFFE11D48),
          ),
          _HerramientaLab(
            icono: Icons.zoom_in_rounded,
            etiqueta: 'Lupa de semillas/soros',
            color: Color(0xFFD97706),
          ),
          _HerramientaLab(
            icono: Icons.water_drop_rounded,
            etiqueta: 'Humedad y hábitat',
            color: Color(0xFF16A34A),
          ),
        ];

      case 'estaciones':
        if (widget.nivel == 'facil') {
          return const [
            _HerramientaLab(
              icono: Icons.local_florist_rounded,
              etiqueta: 'Primavera y verano',
              color: Color(0xFF16A34A),
            ),
            _HerramientaLab(
              icono: Icons.air_rounded,
              etiqueta: 'Otoño (viento)',
              color: Color(0xFFD97706),
            ),
            _HerramientaLab(
              icono: Icons.ac_unit_rounded,
              etiqueta: 'Invierno (frío)',
              color: Color(0xFF0284C7),
            ),
          ];
        }
        if (widget.nivel == 'medio') {
          return const [
            _HerramientaLab(
              icono: Icons.zoom_in_rounded,
              etiqueta: 'Lupa: hoja y fruto',
              color: Color(0xFF16A34A),
            ),
            _HerramientaLab(
              icono: Icons.wb_sunny_rounded,
              etiqueta: 'Calor de verano',
              color: Color(0xFFD97706),
            ),
            _HerramientaLab(
              icono: Icons.ac_unit_rounded,
              etiqueta: 'Frío de invierno',
              color: Color(0xFF0284C7),
            ),
          ];
        }
        return const [
          _HerramientaLab(
            icono: Icons.bar_chart_rounded,
            etiqueta: 'Climograma anual',
            color: Color(0xFF0284C7),
          ),
          _HerramientaLab(
            icono: Icons.eco_rounded,
            etiqueta: 'Hoja y corteza',
            color: Color(0xFF16A34A),
          ),
          _HerramientaLab(
            icono: Icons.shield_rounded,
            etiqueta: 'Estación crítica',
            color: Color(0xFFD97706),
          ),
        ];

      case 'huerta':
        if (widget.nivel == 'dificil') {
          return const [
            _HerramientaLab(
              icono: Icons.agriculture_rounded,
              etiqueta: 'Planta en campo',
              color: Color(0xFF16A34A),
            ),
            _HerramientaLab(
              icono: Icons.zoom_in_rounded,
              etiqueta: 'Interior y reserva',
              color: Color(0xFFD97706),
            ),
            _HerramientaLab(
              icono: Icons.inventory_2_rounded,
              etiqueta: 'Recurso obtenido',
              color: Color(0xFF0284C7),
            ),
          ];
        }
        return const [
          _HerramientaLab(
            icono: Icons.layers_rounded,
            etiqueta: 'Surco del huerto',
            color: Color(0xFF92400E),
          ),
          _HerramientaLab(
            icono: Icons.content_cut_rounded,
            etiqueta: 'Cuchillo de corte',
            color: Color(0xFFE11D48),
          ),
          _HerramientaLab(
            icono: Icons.wb_sunny_rounded,
            etiqueta: 'Función en la planta',
            color: Color(0xFF16A34A),
          ),
        ];

      default:
        return const [
          _HerramientaLab(
            icono: Icons.search_rounded,
            etiqueta: 'Observar',
            color: Color(0xFF0284C7),
          ),
        ];
    }
  }

  String _observacionHerramienta(Reto reto) {
    final id = reto.id;
    final resp = reto.respuesta;

    if (widget.actividadId == 'dieta') {
      if (widget.nivel == 'dificil') {
        if (_modoHerramienta == 0) {
          return resp == 'huella-pezuna'
              ? 'En el barro quedan marcados estuches córneos duros sin uñas sueltas.'
              : resp == 'huella-garra'
              ? 'En el barro aparecen 4 dedos redondos y blandos delante de uno más grande.'
              : 'En la orilla húmeda se ve el abanico de piel que une los dedos entre sí.';
        }
        if (_modoHerramienta == 1) {
          return id == 'lince-huella'
              ? '¡Detalle clave! Sus uñas son retráctiles: no aparecen en la huella.'
              : id == 'lobo-huella'
              ? 'Sus uñas no se esconden: quedan 4 puntitos marcados delante de los dedos.'
              : resp == 'huella-pezuna'
              ? 'Cubierta de queratina muy dura que protege la punta de los dedos.'
              : 'Membrana interdigital flexible estirada entre los dedos de la pata.';
        }
        return resp == 'huella-pezuna'
            ? 'Le sirve para trepar por riscos de piedra o galopar sin desgastarse los dedos.'
            : resp == 'huella-garra'
            ? 'Camina sin hacer ruido y saca las uñas para sujetar a su presa.'
            : 'Funciona como un remo natural para impulsarse dentro del agua.';
      }

      // facil & medio de dieta
      if (_modoHerramienta == 0) {
        if (resp == 'dieta-herbivoro' ||
            resp == 'boca-herbivoro' ||
            resp == 'adaptacion-triturar-roer') {
          return 'Rayos X: incisivos delanteros como cinceles o tijeras y muelas anchas y planas para moler.';
        }
        if (resp == 'dieta-carnivoro' ||
            resp == 'boca-carnivoro' ||
            resp == 'adaptacion-desgarrar') {
          return 'Rayos X: grandes colmillos puntiagudos o un pico ganchudo y muy afilado.';
        }
        if (resp == 'adaptacion-filtrar-pescar') {
          return 'Rayos X: pico largo como una pinza o ancho con laminillas como un peine.';
        }
        return 'Rayos X: dentadura mixta o pico versátil que combina corte y trituración.';
      }
      if (_modoHerramienta == 1) {
        if (resp == 'dieta-herbivoro' ||
            resp == 'boca-herbivoro' ||
            resp == 'adaptacion-triturar-roer') {
          return 'Menú en el plato: hojas tiernas, hierba, cortezas, piñones, semillas y frutos del campo.';
        }
        if (resp == 'dieta-carnivoro' ||
            resp == 'boca-carnivoro' ||
            resp == 'adaptacion-desgarrar') {
          return 'Menú en el plato: se alimenta de otros animales, como roedores, peces o insectos.';
        }
        if (resp == 'adaptacion-filtrar-pescar') {
          return 'Menú en el plato: peces escurridizos, ranas o diminutos crustáceos y algas del agua.';
        }
        return 'Menú en el plato: aprovecha tanto semillas, raíces y bellotas como insectos o lombrices.';
      }
      return pistaRetoNuevoJuego(id, widget.actividadId);
    }

    if (widget.actividadId == 'grupos') {
      if (widget.nivel == 'dificil') {
        return _observacionTermometro(id, _modoHerramienta);
      }
      if (_modoHerramienta == 0) {
        if (resp == 'grupo-vertebrado' || resp.startsWith('vert-')) {
          return 'Escáner de Rayos X: ¡brilla una espina dorsal de huesos con cráneo y costillas!';
        }
        return 'Escáner de Rayos X: no aparece ningún hueso dentro de su cuerpo.';
      }
      if (_modoHerramienta == 1) {
        if (resp == 'vert-mamifero' || resp == 'vert-mamifero-ave') {
          return 'Lupa de piel: cuerpo cubierto de pelo o de plumas ligeras que mantienen su calor.';
        }
        if (resp == 'vert-ave') {
          return 'Lupa de piel: cuerpo cubierto de plumas ligeras y pico córneo sin dientes.';
        }
        if (resp == 'vert-reptil' || resp == 'vert-reptil-anfibio') {
          return 'Lupa de piel: escamas duras e impermeables, o piel desnuda y húmeda.';
        }
        if (resp == 'vert-anfibio') {
          return 'Lupa de piel: piel desnuda, fina y siempre húmeda; sufre metamorfosis.';
        }
        if (resp == 'vert-pez') {
          return 'Lupa de piel: escamas brillantes para nadar y branquias para respirar en el agua.';
        }
        if (resp == 'inv-artropodo') {
          return 'Lupa de cubierta: exoesqueleto rígido como una armadura articulada con bisagras.';
        }
        if (resp == 'inv-molusco') {
          return 'Lupa de cubierta: cuerpo blando musculoso (con concha calcárea o tentáculos).';
        }
        if (resp == 'inv-anelido-cnidario') {
          return 'Lupa de cubierta: cuerpo blando y húmedo (dividido en anillos o gelatinoso).';
        }
        return pistaRetoNuevoJuego(id, widget.actividadId);
      }
      // Modo 2: Contar patas y alas
      if (id == 'arana-tela') {
        return 'Contador: 8 patas articuladas y ninguna antena.';
      }
      if (id == 'cangrejo-playa' || id == 'cangrejo-rio') {
        return 'Contador: 10 patas articuladas; las 2 primeras son pinzas.';
      }
      if (id == 'abeja-colmena' ||
          id == 'mariposa-flor' ||
          id == 'escarabajo-corteza') {
        return 'Contador: 6 patas articuladas y 2 antenas; muchas especies adultas también tienen alas.';
      }
      if (id == 'murcielago-noche' || id == 'murcielago-cueva') {
        return 'Contador: sus alas son dedos largos de hueso unidos por piel; tiene pelo y orejas.';
      }
      return pistaRetoNuevoJuego(id, widget.actividadId);
    }

    if (widget.actividadId == 'polinizacion') {
      if (widget.nivel == 'facil') {
        if (_modoHerramienta == 0) {
          return id == 'sepalo-verde'
              ? 'Mapa floral: estas hojitas verdes brotan en la base más externa, justo debajo del resto de la flor.'
              : id == 'petalo-color'
              ? 'Mapa floral: forman un abanico coloreado que rodea y resguarda los órganos internos.'
              : id == 'antena-polen'
              ? 'Mapa floral: son hilitos finos dispuestos en anillo alrededor del centro, con dos bolsitas arriba.'
              : id == 'saco-polinico'
              ? 'Mapa floral: estas bolsitas cargadas de polvillo amarillo se abren en la punta de los filamentos.'
              : id == 'estigma-cuello'
              ? 'Mapa floral: asoma justo en el eje central de la flor como un cuello alto con la punta húmeda.'
              : 'Mapa floral: se esconde en el fondo central de la flor y guarda diminutos óvulos en su interior.';
        }
        if (_modoHerramienta == 1) {
          return id == 'sepalo-verde'
              ? 'Función: abriga el capullo cerrado frente a la lluvia y el frío, y al abrirse sostiene la flor.'
              : id == 'petalo-color'
              ? 'Función: sus colores vivos, su aroma y sus líneas guía atraen a la abeja como una pista de aterrizaje.'
              : id == 'antena-polen'
              ? 'Función: el filamento acerca las bolsitas hacia arriba para que rocen el lomo de la abeja al entrar.'
              : id == 'saco-polinico'
              ? 'Función: al abrirse las bolsitas, los granos de polen se pegan al pelaje de la abeja para viajar.'
              : id == 'estigma-cuello'
              ? 'Función: su punta pegajosa atrapa el polen que trae la abeja y lo guía por el cuello hacia abajo.'
              : 'Función: recibe el polen que baja desde la entrada central para fecundar los óvulos de su interior.';
        }
        return id == 'sepalo-verde'
            ? 'Al formarse el fruto: tras proteger el capullo, suele quedar como la estrellita verde junto al rabillo.'
            : id == 'petalo-color'
            ? 'Al formarse el fruto: una vez atraídos los insectos, se marchita y cae dejando paso al fruto.'
            : (id == 'antena-polen' || id == 'saco-polinico')
            ? 'Al formarse el fruto: tras vaciarse todas las bolsitas de polen, se seca y acaba cayendo.'
            : id == 'estigma-cuello'
            ? 'Al formarse el fruto: cuando el polen ya ha bajado hasta la cámara inferior, su punta se seca.'
            : 'Al formarse el fruto: ¡se hincha y engorda poco a poco hasta transformarse en el fruto con semillas!';
      }
      if (widget.nivel == 'medio') {
        if (_modoHerramienta == 0) {
          return resp == 'viaje-viento'
              ? '¡Vuela! Como pesa poquísimo y tiene pelitos o alas, la brisa la lleva planeando.'
              : 'Con el viento apenas se mueve porque es demasiado pesada o necesita otro transporte.';
        }
        if (_modoHerramienta == 1) {
          return resp == 'viaje-agua'
              ? '¡Flota sin hundirse! Tiene cámaras de aire o fibras impermeables.'
              : 'Prueba de flotar: se hunde o se empapa enseguida.';
        }
        return resp == 'viaje-animal'
            ? '¡Se va de paseo! Se engancha al pelo como el velcro o es un fruto que alguien se come.'
            : pistaRetoNuevoJuego(id, widget.actividadId);
      }
      // dificil de polinizacion
      if (_modoHerramienta == 0) {
        return resp == 'planta-angiosperma'
            ? 'Al cortarlo vemos una parte jugosa que guarda las semillas protegidas dentro.'
            : resp == 'planta-gimnosperma'
            ? 'No hay fruto carnoso: las semillas (piñones) están apoyadas entre escamas de madera.'
            : 'No tiene flores ni semillas: bajo las hojas o en sus cápsulas hay un polvillo finísimo.';
      }
      return pistaRetoNuevoJuego(id, widget.actividadId);
    }

    if (widget.actividadId == 'estaciones') {
      if (widget.nivel == 'facil') {
        if (_modoHerramienta == 0) {
          return id == 'cerezo-valle'
              ? 'En primavera el cerezo se llena de flores y en verano luce su copa verde con cerezas.'
              : 'En primavera y verano el árbol mantiene su copa verde fabricando alimento con el sol.';
        }
        if (_modoHerramienta == 1) {
          return (resp == 'arbol-caduca' || resp == 'arbol-caduco')
              ? 'En otoño sus hojas pierden la clorofila verde, se vuelven doradas o cobrizas y caen.'
              : 'En otoño sus hojas resistentes continúan verdes en la copa sin desprenderse.';
        }
        return (resp == 'arbol-caduca' || resp == 'arbol-caduco')
            ? 'En invierno descansa con las ramas desnudas y las yemas cerradas para resistir el hielo.'
            : 'En invierno conserva toda su copa verde aguantando el frío sin quedarse desnudo.';
      }
      if (widget.nivel == 'medio') {
        if (_modoHerramienta == 0) {
          return id == 'roble-lobulada'
              ? 'Lupa botánica: hoja grande y blanda con entrantes redondeados junto a una bellota.'
              : id == 'castano-aserrada'
              ? 'Lupa botánica: hoja grande con el borde en dientes de sierra junto a un erizo de castaña.'
              : id == 'encina-coriacea'
              ? 'Lupa botánica: hoja pequeña, gruesa como el cuero y con pelillos blancos en el envés.'
              : id == 'olivo-lanceolada'
              ? 'Lupa botánica: hoja alargada de haz verde y envés plateado junto a las aceitunas.'
              : id == 'pino-acicula'
              ? 'Lupa botánica: hojas largas y finísimas, de dos en dos, junto a una piña leñosa.'
              : 'Lupa botánica: ramilletes de hojitas cortas y rígidas junto a una piña erguida en barril.';
        }
        if (_modoHerramienta == 1) {
          return resp == 'hoja-lobulada-aserrada'
              ? 'Calor de verano (38 °C): al ser tan grande y blanda, pierde mucha agua si el aire está seco.'
              : resp == 'hoja-entera-dura'
              ? 'Calor de verano (38 °C): su superficie brillante refleja el sol y cierra los poros para retener el agua.'
              : 'Calor de verano (38 °C): al ser tan estrecha y fina, apenas pierde humedad.';
        }
        return resp == 'hoja-lobulada-aserrada'
            ? 'Frío de invierno: tira todas sus hojas en otoño para no helarse y deja las yemas protegidas.'
            : resp == 'hoja-entera-dura'
            ? 'Frío de invierno: conserva sus hojas en la copa durante todo el año.'
            : 'Frío de invierno: sus hojas estrechas y la forma de su copa le ayudan a soportar el frío y la nieve.';
      }
      // dificil de estaciones (bosques y clima)
      if (_modoHerramienta == 0) {
        return resp == 'bosque-atlantico'
            ? 'Climograma: barras azules altas en las 4 estaciones (llueve todo el año) y temperaturas suaves.'
            : resp == 'bosque-mediterraneo'
            ? 'Climograma: pico de calor en verano con barra de lluvia casi nula (fuerte sequía estival).'
            : 'Climograma: temperaturas invernales bajo 0 °C con precipitaciones en forma de nieve.';
      }
      if (_modoHerramienta == 1) {
        return id == 'hayedo-niebla'
            ? 'Corteza lisa gris plateada y hoja ovalada muy fina y tierna que necesita sombra húmeda.'
            : id == 'robledal-humedo'
            ? 'Corteza parda fisurada y hoja ancha lobulada que se renueva cada primavera.'
            : id == 'alcornocal-corcho'
            ? 'Gruesa corteza esponjosa de corcho que aísla del calor y hoja pequeña y dura.'
            : id == 'encinar-seco'
            ? 'Corteza oscura agrietada y hoja coriácea con envés blanquecino que frena la evaporación.'
            : id == 'pinar-cumbre'
            ? 'Corteza escamosa rojiza y agujas rígidas en parejas cargadas de resina protectora.'
            : 'Corteza gris con ampollas de resina, agujas planas con dos bandas blancas y piña erguida.';
      }
      return resp == 'bosque-atlantico'
          ? 'Estación crítica (invierno): el árbol queda desnudo y sus hojas caídas forman un mantillo fértil.'
          : resp == 'bosque-mediterraneo'
          ? 'Estación crítica (verano seco): sus raíces profundas buscan agua subterránea mientras cierra sus poros.'
          : 'Estación crítica (nevadas): sus ramas elásticas en cono se inclinan para dejar resbalar la nieve.';
    }

    if (widget.actividadId == 'huerta') {
      if (widget.nivel == 'dificil') {
        if (_modoHerramienta == 0) {
          return resp == 'recurso-tuberculo-raiz'
              ? 'En el campo: el órgano engrosado crece enterrado bajo el suelo acumulando nutrientes.'
              : id == 'cebolla-bulbo'
              ? 'En el campo: una bola redonda se forma bajo tierra en la base de las hojas verdes.'
              : id == 'trigo-harina'
              ? 'En el campo: planta herbácea de tallo fino rematada en una espiga dorada al sol.'
              : id == 'algodon-fibra'
              ? 'En el campo: arbusto cuyas cápsulas maduras se abren mostrando copos blancos.'
              : 'En el campo: fruto del olivo que madura en las ramas durante el otoño.';
        }
        if (_modoHerramienta == 1) {
          return id == 'patata-tuberculo'
              ? 'Lupa interior: tiene yemas («ojos») de las que brotan tallos, y está llena de almidón.'
              : id == 'remolacha-raiz'
              ? 'Lupa interior: carne morada y jugosa, muy rica en sacarosa (azúcar).'
              : id == 'cebolla-bulbo'
              ? 'Lupa interior: formado por capas (túnicas) carnosas superpuestas que guardan reservas.'
              : id == 'trigo-harina'
              ? 'Lupa interior: semillas secas muy ricas en hidratos de carbono.'
              : id == 'algodon-fibra'
              ? 'Lupa interior: largas hebras blancas de celulosa vegetal que envuelven las semillas.'
              : 'Lupa interior: pulpa carnosa llena de gotitas grasas y un hueso en el centro.';
        }
        return resp == 'recurso-tuberculo-raiz'
            ? 'Recurso: la comemos cocinada o se saca de ella almidón o azúcar.'
            : resp == 'recurso-bulbo-cereal'
            ? 'Recurso: se usa en la cocina o se muele para hacer harina y pan.'
            : 'Recurso: se hila para fabricar ropa o se prensa para sacar un líquido dorado.';
      }
      // facil y medio de huerta
      if (_modoHerramienta == 0) {
        if (resp == 'huerta-raiz' || id == 'zanahoria-raiz' || id == 'rabano-raiz') {
          return 'Surco del huerto: crece bajo tierra con pelitos absorbentes y asoma el penacho de hojas.';
        }
        if (id == 'esparrago-tallo') {
          return 'Surco del huerto: es un brote tierno que sube recto desde la tierra.';
        }
        if (resp == 'huerta-hoja' || id == 'lechuga-hoja' || id == 'espinaca-hoja') {
          return 'Surco del huerto: son las láminas verdes abiertas a la luz del sol sobre el suelo.';
        }
        if (id == 'alcachofa-flor') {
          return 'Surco del huerto: crece en lo alto del tallo como un capullo antes de abrirse.';
        }
        return 'Surco del huerto: cuelga de las ramas aéreas tras transformarse la flor fecundada.';
      }
      if (_modoHerramienta == 1) {
        if (resp == 'huerta-fruto' || resp == 'huerto-fruto-semilla') {
          return id == 'guisante-vaina'
              ? 'Al abrir la vaina encontramos una fila de bolitas verdes listas para germinar.'
              : 'Al cortarlo por la mitad vemos la pulpa jugosa que protege las semillas (pepitas).';
        }
        if (resp == 'huerta-hoja' || resp == 'huerto-hoja-flor') {
          return id == 'alcachofa-flor'
              ? 'Al cortarla vemos las hojitas tiernas (brácteas) del capullo, sin semillas.'
              : 'Al cortarla vemos láminas verdes con nervios y sin semillas en su interior.';
        }
        return 'Al cortarlo vemos una carne maciza y crujiente, sin semillas dentro.';
      }
      return pistaRetoNuevoJuego(id, widget.actividadId);
    }

    return pistaRetoNuevoJuego(id, widget.actividadId);
  }

  /// Lo que miden los termómetros y la cámara térmica en «¿Huesos o
  /// caparazón?» (Difícil). Las temperaturas son las de
  /// [temperaturasGrupos].
  String _observacionTermometro(String id, int modo) {
    final textos = switch (id) {
      'oso-pardo' => const [
        'Amanecer: el aire está a 8 °C y el oso, a 37 °C.',
        'Mediodía: el aire está a 26 °C y el oso sigue a 37 °C.',
        'Cámara térmica al amanecer: el oso brilla en naranja sobre el monte frío.',
      ],
      'buho-nocturno' => const [
        'Amanecer: el aire está a 6 °C y el búho, a 40 °C.',
        'Mediodía: el aire está a 24 °C y el búho sigue a 40 °C.',
        'Cámara térmica al amanecer: el búho brilla en naranja en la rama fría.',
      ],
      'lagartija-sol' => const [
        'Amanecer: el aire está a 8 °C y la lagartija, a 9 °C.',
        'Mediodía, al sol: el aire está a 26 °C y la lagartija, a 34 °C.',
        'Cámara térmica al amanecer: la lagartija casi no se distingue de la piedra fría.',
      ],
      'trucha-arroyo' => const [
        'Amanecer: el agua del arroyo está a 9 °C y la trucha, a 9 °C.',
        'Mediodía: el agua está a 13 °C y la trucha, a 13 °C.',
        'Cámara térmica al amanecer: la trucha tiene el mismo color que el agua.',
      ],
      'rana-charca' => const [
        'Amanecer: el agua de la charca está a 10 °C y la rana, a 10 °C.',
        'Mediodía: el agua está a 21 °C y la rana, a 21 °C.',
        'Cámara térmica al amanecer: la rana tiene el mismo color que la charca.',
      ],
      'saltamontes-prado' => const [
        'Amanecer: el aire está a 8 °C y el saltamontes, a 9 °C.',
        'Mediodía, al sol: el aire está a 26 °C y el saltamontes, a 32 °C.',
        'Cámara térmica al amanecer: el saltamontes casi no se distingue de la hierba fría.',
      ],
      _ => null,
    };
    if (textos == null) return pistaRetoNuevoJuego(id, widget.actividadId);
    return textos[modo.clamp(0, 2)];
  }

  String _tituloLaboratorio() {
    switch (widget.actividadId) {
      case 'dieta':
        return widget.nivel == 'dificil'
            ? 'Mesa de rastreo de huellas'
            : 'Laboratorio de picos y dentaduras';
      case 'grupos':
        return widget.nivel == 'dificil'
            ? 'Termómetros de la reserva'
            : 'Escáner anatómico de animales';
      case 'polinizacion':
        return widget.nivel == 'facil'
            ? 'Mesa de disección de la flor'
            : widget.nivel == 'medio'
            ? 'Túnel de vuelo, agua y animales'
            : 'Comparador de frutos, piñas y esporas';
      case 'estaciones':
        return widget.nivel == 'facil'
            ? 'Simulador de las 4 estaciones'
            : widget.nivel == 'medio'
            ? 'Herbario interactivo de hojas'
            : 'Estación meteorológica del bosque';
      case 'huerta':
        return widget.nivel == 'dificil'
            ? 'Laboratorio de cultivos y recursos'
            : 'Mesa de corte y surco del huerto';
      default:
        return 'Laboratorio interactivo';
    }
  }

  @override
  Widget build(BuildContext context) {
    final retoActual = widget.retos.firstWhere(
      (r) => r.id == widget.seleccionado,
      orElse: () => widget.retos.first,
    );
    final herramientas = _herramientas();
    final modoSeguro = _modoHerramienta.clamp(0, herramientas.length - 1);
    final herramientaActiva = herramientas[modoSeguro];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. Selector compacto de muestras del nivel
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: context.coloresNaturales.superficie(Colors.white),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: context.coloresNaturales.borde(const Color(0xFFCBD5E1)),
              width: 1.5,
            ),
          ),
          child: Row(
            children: [
              Text(
                context.traducir('Muestras:'),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  color: context.coloresNaturales.contenido(Color(0xFF475569)),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final r in widget.retos)
                        Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: InkWell(
                            key: Key('pieza-${r.id}'),
                            borderRadius: BorderRadius.circular(99),
                            onTap: widget.bloqueado
                                ? null
                                : () => widget.alSeleccionar(r.id),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 160),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: context.coloresNaturales.superficie(
                                  r.id == retoActual.id
                                      ? const Color(0xFF0284C7)
                                      : widget.respuestas.containsKey(r.id)
                                      ? const Color(0xFFDCFCE7)
                                      : const Color(0xFFF1F5F9),
                                ),
                                borderRadius: BorderRadius.circular(99),
                                border: Border.all(
                                  color: context.coloresNaturales.borde(
                                    r.id == retoActual.id
                                        ? const Color(0xFF0369A1)
                                        : widget.respuestas.containsKey(r.id)
                                        ? const Color(0xFF16A34A)
                                        : const Color(0xFFCBD5E1),
                                  ),
                                  width: 1.5,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (widget.respuestas.containsKey(r.id)) ...[
                                    Icon(
                                      Icons.check_circle_rounded,
                                      size: 13,
                                      color: context.coloresNaturales.contenido(
                                        r.id == retoActual.id
                                            ? Colors.white
                                            : const Color(0xFF16A34A),
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                  ],
                                  Text(
                                    context.traducir(r.nombre),
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                      color: context.coloresNaturales.contenido(
                                        r.id == retoActual.id
                                            ? Colors.white
                                            : const Color(0xFF1E293B),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),

        // 2. Laboratorio visual interactivo (centro)
        Expanded(
          flex: 6,
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: ([
                  Color(0xFFF8FAFC),
                  Color(0xFFF0F9FF),
                ]).map(context.coloresNaturales.superficie).toList(),
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: context.coloresNaturales.borde(const Color(0xFFBAE6FD)),
                width: 2,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Visor gráfico interactivo a la izquierda
                Expanded(
                  flex: 6,
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        _modoHerramienta =
                            (_modoHerramienta + 1) % herramientas.length;
                      });
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: context.coloresNaturales.superficie(
                          Colors.white,
                        ),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: context.coloresNaturales.borde(
                            herramientaActiva.color.withValues(alpha: 0.55),
                          ),
                          width: 2,
                        ),
                      ),
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(10, 26, 10, 24),
                              child: CustomPaint(
                                painter: _PintorLaboratorioInteractivo(
                                  colores: context.coloresNaturales,
                                  actividadId: widget.actividadId,
                                  nivel: widget.nivel,
                                  retoId: retoActual.id,
                                  respuestaId: retoActual.respuesta,
                                  modo: modoSeguro,
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            top: 6,
                            left: 8,
                            right: 8,
                            child: Row(
                              children: [
                                Icon(
                                  herramientaActiva.icono,
                                  size: 14,
                                  color: context.coloresNaturales.contenido(
                                    herramientaActiva.color,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    context.traducir(_tituloLaboratorio()),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w900,
                                      color: context.coloresNaturales.contenido(
                                        herramientaActiva.color,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Positioned(
                            bottom: 4,
                            left: 8,
                            right: 8,
                            child: Text(
                              context.traducir(
                                'Toca el visor o las herramientas para investigar',
                              ),
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: context.coloresNaturales.contenido(
                                  Color(0xFF64748B),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),

                // Panel derecho: herramientas de prueba + observación científica
                Expanded(
                  flex: 6,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          for (int i = 0; i < herramientas.length; i++)
                            InkWell(
                              borderRadius: BorderRadius.circular(10),
                              onTap: () => setState(() => _modoHerramienta = i),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 160),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: context.coloresNaturales.superficie(
                                    modoSeguro == i
                                        ? herramientas[i].color
                                        : Colors.white,
                                  ),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: context.coloresNaturales.borde(
                                      herramientas[i].color,
                                    ),
                                    width: 1.5,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      herramientas[i].icono,
                                      size: 13,
                                      color: context.coloresNaturales.contenido(
                                        modoSeguro == i
                                            ? Colors.white
                                            : herramientas[i].color,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Flexible(
                                      child: Text(
                                        context.traducir(herramientas[i].etiqueta),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w800,
                                          color: context.coloresNaturales
                                              .contenido(
                                                modoSeguro == i
                                                    ? Colors.white
                                                    : const Color(0xFF1E293B),
                                              ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: context.coloresNaturales.superficie(
                              Colors.white,
                            ),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: context.coloresNaturales.borde(
                                const Color(0xFFE2E8F0),
                              ),
                              width: 1.5,
                            ),
                          ),
                          child: SingleChildScrollView(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.biotech_rounded,
                                      size: 16,
                                      color: context.coloresNaturales.contenido(
                                        Color(0xFF0284C7),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        context.traducir(retoActual.nombre),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w900,
                                          color: context.coloresNaturales
                                              .contenido(Color(0xFF0F172A)),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  context.traducir(
                                    _observacionHerramienta(retoActual),
                                  ),
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    height: 1.28,
                                    fontWeight: FontWeight.w700,
                                    color: context.coloresNaturales.contenido(
                                      Color(0xFF334155),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),

        // 3. Tarjetas de clasificación inferior
        Expanded(
          flex: 4,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (int i = 0; i < widget.opciones.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: _TarjetaDestinoNuevoJuego(
                    opcion: widget.opciones[i],
                    retoActualId: retoActual.id,
                    elegido: widget.sitioElegido == widget.opciones[i].id,
                    acertado:
                        widget.sitioElegido == widget.opciones[i].id &&
                        widget.lugarAcertado,
                    bloqueado: widget.bloqueado,
                    alElegir: () =>
                        widget.alAsignar(retoActual.id, widget.opciones[i].id),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _TarjetaDestinoNuevoJuego extends StatelessWidget {
  const _TarjetaDestinoNuevoJuego({
    required this.opcion,
    required this.retoActualId,
    required this.elegido,
    required this.acertado,
    required this.bloqueado,
    required this.alElegir,
  });

  final Opcion opcion;
  final String retoActualId;
  final bool elegido;
  final bool acertado;
  final bool bloqueado;
  final VoidCallback alElegir;

  @override
  Widget build(BuildContext context) {
    final fondoBase = colorSitioNuevoJuego(opcion.id);
    final bordeBase = bordeSitioNuevoJuego(opcion.id);
    // Solo el nombre del grupo: la regla no se escribe en la tarjeta.

    return DragTarget<String>(
      onWillAcceptWithDetails: (_) => !bloqueado,
      onAcceptWithDetails: (_) => alElegir(),
      builder: (context, candidatos, _) {
        final encima = candidatos.isNotEmpty;
        return TarjetaJuego(
          claveAccion: Key('sitio-${opcion.id}'),
          onTap: bloqueado ? null : alElegir,
          radio: 16,
          destacada: acertado || elegido || encima,
          fondo: context.coloresNaturales.superficie(
            acertado
                ? const Color(0xFFDCFCE7)
                : elegido
                ? const Color(0xFFFEF3C7)
                : encima
                ? const Color(0xFFE0F2FE)
                : fondoBase,
          ),
          borde: context.coloresNaturales.borde(
            acertado
                ? const Color(0xFF16A34A)
                : elegido
                ? const Color(0xFFD97706)
                : encima
                ? const Color(0xFF0284C7)
                : bordeBase,
          ),
          child: Center(
            child: SingleChildScrollView(
              physics: const NeverScrollableScrollPhysics(),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (!opcionSinDibujo(opcion.id)) ...[
                    DibujoNuevoJuego(id: opcion.id, tamano: 36),
                    const SizedBox(height: 4),
                  ],
                  Text(
                    context.traducir(opcion.nombre),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: opcionSinDibujo(opcion.id) ? 14 : 12,
                      height: 1.12,
                      fontWeight: FontWeight.w900,
                      color: context.coloresNaturales.contenido(
                        Color(0xFF0F172A),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
