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
        if (widget.nivel == 'medio') {
          return const [
            _HerramientaLab(
              icono: Icons.search_rounded,
              etiqueta: 'Pico o dientes',
              color: Color(0xFF0284C7),
            ),
            _HerramientaLab(
              icono: Icons.pets_rounded,
              etiqueta: 'Patas',
              color: Color(0xFFD97706),
            ),
            _HerramientaLab(
              icono: Icons.restaurant_rounded,
              etiqueta: 'Qué come',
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
            icono: Icons.swap_horiz_rounded,
            etiqueta: 'Cómo mastica',
            color: Color(0xFFD97706),
          ),
        ];

      case 'grupos':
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
              etiqueta: 'Soltar en el río',
              color: Color(0xFF0891B2),
            ),
            _HerramientaLab(
              icono: Icons.pets_rounded,
              etiqueta: 'Pasa un animal',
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
            etiqueta: 'Lupa de cerca',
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
              etiqueta: 'Otoño',
              color: Color(0xFFD97706),
            ),
            _HerramientaLab(
              icono: Icons.ac_unit_rounded,
              etiqueta: 'Invierno',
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
              ? '¡Detalle clave! Sus uñas son retráctiles y no aparecen en la huella.'
              : id == 'lobo-huella'
              ? 'Sus uñas no se esconden, así que quedan 4 puntitos marcados delante de los dedos.'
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

      if (widget.nivel == 'medio') {
        return switch ((_modoHerramienta, id)) {
          (0, 'aguila-real') =>
            'Pico corto y curvado en gancho, con la punta muy afilada.',
          (0, 'buho-nocturno') =>
            'Pico pequeño y curvo, escondido entre las plumas de la cara.',
          (0, 'garza-charca') =>
            'Pico largo, recto y puntiagudo, como una lanza.',
          (0, 'pato-cuchara') =>
            'Pico ancho y aplanado, con un peine de laminillas en el borde.',
          (0, 'ardilla-pinar') =>
            'Dos dientes delanteros largos y naranjas que no paran de crecer.',
          (0, _) =>
            'Dientes delanteros enormes y naranjas, fuertes como un cincel.',
          (1, 'aguila-real') =>
            'Dedos con uñas largas y curvas que aprietan con mucha fuerza.',
          (1, 'buho-nocturno') =>
            'Patas con plumas hasta los dedos y uñas curvas y afiladas.',
          (1, 'garza-charca') => 'Patas muy largas y finas para andar por el agua sin mojarse el cuerpo.',
          (1, 'pato-cuchara') =>
            'Dedos unidos por una membrana, como unas aletas.',
          (1, 'ardilla-pinar') =>
            'Manos con dedos ágiles que sujetan las piñas mientras come.',
          (1, _) => 'Manos que sujetan las ramas y patas de atrás palmeadas para nadar.',
          (_, 'aguila-real') =>
            'Conejos, perdices y otros animales que caza desde el aire.',
          (_, 'buho-nocturno') =>
            'Ratones y otros animales pequeños que caza de noche.',
          (_, 'garza-charca') => 'Peces y ranas que atrapa de un golpe rápido.',
          (_, 'pato-cuchara') =>
            'Bichitos y semillas diminutas que cuela del agua.',
          (_, 'ardilla-pinar') => 'Piñones, nueces, bellotas y setas.',
          (_, _) => 'Cortezas, ramas tiernas y plantas de la orilla.',
        };
      }
      if (_modoHerramienta == 0) {
        return resp == 'dieta-herbivoro'
            ? 'Dientes delanteros pequeños, un hueco y muchas muelas anchas y planas.'
            : resp == 'dieta-carnivoro'
            ? 'Colmillos largos y muelas con picos que cortan como tijeras.'
            : 'Colmillos y, detrás, muelas con bultos redondeados.';
      }
      if (_modoHerramienta == 1) {
        return resp == 'dieta-herbivoro'
            ? 'En el plato: hierba, hojas y bellotas.'
            : resp == 'dieta-carnivoro'
            ? 'En el plato: carne de otros animales que caza.'
            : 'En el plato: bayas, bellotas, setas y también peces o carne.';
      }
      return resp == 'dieta-herbivoro'
          ? 'Mueve la mandíbula de lado a lado para moler, como una piedra de molino.'
          : resp == 'dieta-carnivoro'
          ? 'Cierra la boca de arriba abajo y corta como unas tijeras.'
          : 'A veces corta de arriba abajo y a veces muele de lado a lado.';
    }

    if (widget.actividadId == 'grupos') {
      if (_modoHerramienta == 0) {
        return switch (id) {
          'escarabajo-corteza' || 'cangrejo-rio' => 'Dentro no hay ni un hueso. Lo que brilla es su exoesqueleto, la armadura de fuera.',
          'pulpo-roca' => 'El escáner no encuentra ningún hueso, porque todo su cuerpo es blando.',
          'caballito-mar' =>
            'Brilla una columna de huesos que se enrolla hasta la cola.',
          _ => 'Brilla una columna de huesos que va de la cabeza a la cola, con costillas.',
        };
      }
      if (_modoHerramienta == 1) {
        return switch (id) {
          'caballo-prado' => 'Pelo corto por todo el cuerpo.',
          'murcielago-cueva' =>
            'Pelo suave en el cuerpo. Sus alas son de piel fina, sin plumas.',
          'gorrion-rama' || 'ciguena-nido' =>
            'Plumas por todo el cuerpo y un pico duro sin dientes.',
          'lagartija-sol' => 'Escamas secas y duras, pegadas unas a otras.',
          'triton-charca' ||
          'salamandra-musgo' => 'Piel desnuda, fina y siempre húmeda.',
          'atun-oceano' => 'Escamas lisas y brillantes, mojadas por el agua.',
          'caballito-mar' =>
            'Placas duras en anillos, y aletas pequeñas para nadar.',
          'escarabajo-corteza' =>
            'Una armadura dura y brillante, con piezas unidas.',
          'cangrejo-rio' => 'Un caparazón duro que cubre todo el cuerpo.',
          'pulpo-roca' => 'Piel blanda y húmeda, con ventosas en los brazos.',
          _ => pistaRetoNuevoJuego(id, widget.actividadId),
        };
      }
      return switch (id) {
        'caballo-prado' => '4 patas.',
        'escarabajo-corteza' =>
          '6 patas articuladas y 2 alas bajo una tapa dura.',
        'gorrion-rama' || 'ciguena-nido' => '2 patas y 2 alas con plumas.',
        'murcielago-cueva' =>
          '2 patas y 2 alas de piel sobre dedos muy largos.',
        'pulpo-roca' => '8 brazos con ventosas y ninguna pata.',
        'cangrejo-rio' => '10 patas articuladas; las 2 primeras son pinzas.',
        'atun-oceano' ||
        'caballito-mar' => 'Ninguna pata, porque tiene aletas para nadar.',
        _ => '4 patas cortas a los lados del cuerpo.',
      };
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
      // Solo lo que se ve: la conclusión la saca quien juega.
      final vistas = widget.nivel == 'medio'
          ? _observacionesSemillas[id]
          : _observacionesPlantas[id];
      if (vistas != null) return vistas[_modoHerramienta.clamp(0, 2)];
      return pistaRetoNuevoJuego(id, widget.actividadId);
    }

    if (widget.actividadId == 'estaciones') {
      // Solo lo que se ve: la conclusión la saca quien juega.
      final vistas = _observacionesEstaciones[id];
      if (vistas != null) return vistas[_modoHerramienta.clamp(0, 2)];
    }

    return pistaRetoNuevoJuego(id, widget.actividadId);
  }

  String _tituloLaboratorio() {
    switch (widget.actividadId) {
      case 'dieta':
        return widget.nivel == 'dificil'
            ? 'Mesa de rastreo de huellas'
            : 'Laboratorio de picos y dentaduras';
      case 'grupos':
        return 'Escáner anatómico de animales';
      case 'polinizacion':
        return widget.nivel == 'facil'
            ? 'Mesa de disección de la flor'
            : widget.nivel == 'medio'
            ? 'Mesa de semillas viajeras'
            : 'Comparador de frutos, piñas y esporas';
      case 'estaciones':
        return widget.nivel == 'facil'
            ? 'Simulador de las 4 estaciones'
            : widget.nivel == 'medio'
            ? 'Herbario interactivo de hojas'
            : 'Estación meteorológica del bosque';
      default:
        return 'Laboratorio interactivo';
    }
  }

  /// Un botón de herramienta del laboratorio.
  Widget _botonHerramienta(
    BuildContext context,
    List<_HerramientaLab> herramientas,
    int i,
    int modoSeguro, {
    bool grande = false,
  }) {
    final h = herramientas[i];
    final activa = modoSeguro == i;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => setState(() => _modoHerramienta = i),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: EdgeInsets.symmetric(
          horizontal: grande ? 10 : 8,
          vertical: grande ? 9 : 5,
        ),
        decoration: BoxDecoration(
          color: context.coloresNaturales.superficie(
            activa ? h.color : Colors.white,
          ),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: context.coloresNaturales.borde(h.color),
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              h.icono,
              size: grande ? 18 : 13,
              color: context.coloresNaturales.contenido(
                activa ? Colors.white : h.color,
              ),
            ),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                context.traducir(h.etiqueta),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: grande ? 13 : 11,
                  fontWeight: FontWeight.w800,
                  color: context.coloresNaturales.contenido(
                    activa ? Colors.white : const Color(0xFF1E293B),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Botón de herramienta solo con icono, para el móvil. El nombre se lee
  /// en la observación y lo anuncia el lector de pantalla.
  Widget _iconoHerramienta(
    BuildContext context,
    List<_HerramientaLab> herramientas,
    int i,
    int modoSeguro,
  ) {
    final h = herramientas[i];
    final activa = modoSeguro == i;
    final nombre = context.traducir(h.etiqueta);
    return Tooltip(
      message: nombre,
      child: Semantics(
        button: true,
        selected: activa,
        label: nombre,
        excludeSemantics: true,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => setState(() => _modoHerramienta = i),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: context.coloresNaturales.superficie(
                activa ? h.color : Colors.white,
              ),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: context.coloresNaturales.borde(h.color),
                width: 2,
              ),
            ),
            child: Icon(
              h.icono,
              size: 22,
              color: context.coloresNaturales.contenido(
                activa ? Colors.white : h.color,
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Laboratorio de los juegos con lupa: la lupa ocupa casi todo el panel y
  /// el ejemplar se ve en pequeño en una esquina. En pantallas anchas, las
  /// herramientas y lo que se observa van a la derecha; en las estrechas,
  /// encima y debajo de la lupa.
  Widget _laboratorioConLupa(
    BuildContext context, {
    required List<_HerramientaLab> herramientas,
    required int modoSeguro,
    required _HerramientaLab herramientaActiva,
    required Reto retoActual,
  }) {
    final colores = context.coloresNaturales;
    final lupa = GestureDetector(
      onTap: () => setState(
        () => _modoHerramienta = (_modoHerramienta + 1) % herramientas.length,
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: Center(
              child: AspectRatio(
                aspectRatio: 1,
                child: LupaLaboratorio(
                  key: Key('lupa-${retoActual.id}-$modoSeguro'),
                  actividadId: widget.actividadId,
                  nivel: widget.nivel,
                  retoId: retoActual.id,
                  modo: modoSeguro,
                  color: herramientaActiva.color,
                ),
              ),
            ),
          ),
          // El ejemplar, en pequeño, para no perder de vista qué se mira.
          Positioned(
            left: 0,
            top: 0,
            child: Container(
              width: 62,
              height: 62,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: colores.superficie(Colors.white),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: colores.borde(
                    herramientaActiva.color.withValues(alpha: 0.55),
                  ),
                  width: 2,
                ),
              ),
              child: FittedBox(
                child: DibujoNuevoJuego(id: retoActual.id, tamano: 120),
              ),
            ),
          ),
        ],
      ),
    );
    // En el móvil las herramientas son solo iconos: el nombre de la activa
    // encabeza lo que se observa.
    Widget observacionCon(String titulo) => Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
      decoration: BoxDecoration(
        color: colores.superficie(Colors.white),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: colores.borde(herramientaActiva.color.withValues(alpha: 0.5)),
          width: 1.5,
        ),
      ),
      child: SingleChildScrollView(
        child: Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: '${context.traducir(titulo)} · ',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  color: colores.contenido(herramientaActiva.color),
                ),
              ),
              TextSpan(
                text: context.traducir(_observacionHerramienta(retoActual)),
              ),
            ],
          ),
          style: TextStyle(
            fontSize: 13,
            height: 1.3,
            fontWeight: FontWeight.w700,
            color: colores.contenido(const Color(0xFF334155)),
          ),
        ),
      ),
    );
    final observacion = observacionCon(retoActual.nombre);
    return LayoutBuilder(
      builder: (context, restricciones) {
        if (restricciones.maxWidth >= 560) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(flex: 6, child: lupa),
              const SizedBox(width: 12),
              Expanded(
                flex: 5,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < herramientas.length; i++) ...[
                      if (i > 0) const SizedBox(height: 6),
                      _botonHerramienta(
                        context,
                        herramientas,
                        i,
                        modoSeguro,
                        grande: true,
                      ),
                    ],
                    const SizedBox(height: 10),
                    Flexible(child: observacion),
                  ],
                ),
              ),
            ],
          );
        }
        if (restricciones.maxHeight < 200 ||
            restricciones.maxWidth > restricciones.maxHeight * 1.5) {
          // Poca altura (móvil en horizontal o pantalla baja): lupa a un
          // lado y herramientas con la observación al otro, con desplazamiento.
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(flex: 5, child: lupa),
              const SizedBox(width: 8),
              Expanded(
                flex: 6,
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          for (var i = 0; i < herramientas.length; i++)
                            _botonHerramienta(
                              context,
                              herramientas,
                              i,
                              modoSeguro,
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      observacion,
                    ],
                  ),
                ),
              ),
            ],
          );
        }
        // Móvil en vertical: la lupa lo más grande posible, con las
        // herramientas en una columna de iconos a su lado.
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: lupa),
                  const SizedBox(width: 6),
                  Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Column(
                        children: [
                          for (var i = 0; i < herramientas.length; i++) ...[
                            if (i > 0) const SizedBox(height: 8),
                            _iconoHerramienta(
                              context,
                              herramientas,
                              i,
                              modoSeguro,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 66),
              child: observacionCon(herramientaActiva.etiqueta),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, restricciones) =>
        _construir(context, movil: restricciones.maxWidth < 560),
  );

  Widget _construir(BuildContext context, {required bool movil}) {
    final retoActual = widget.retos.firstWhere(
      (r) => r.id == widget.seleccionado,
      orElse: () => widget.retos.first,
    );
    final herramientas = _herramientas();
    final modoSeguro = _modoHerramienta.clamp(0, herramientas.length - 1);
    final herramientaActiva = herramientas[modoSeguro];
    // Móvil en vertical: todo un poco más bajo para que quepa la lupa.
    final conLupa = LupaLaboratorio.tiene(widget.actividadId, widget.nivel);
    movil = movil && conLupa;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. Selector compacto de muestras del nivel
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: 10,
            vertical: movil ? 4 : 6,
          ),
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
              if (!movil)
                Text(
                  context.traducir('Muestras:'),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    color: context.coloresNaturales.contenido(
                      const Color(0xFF475569),
                    ),
                  ),
                ),
              if (!movil) const SizedBox(width: 8),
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
        const SizedBox(height: 6),

        // 2. Laboratorio visual interactivo (centro)
        Expanded(
          flex: LupaLaboratorio.tiene(widget.actividadId, widget.nivel) ? 8 : 6,
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: ([
                  const Color(0xFFF8FAFC),
                  const Color(0xFFF0F9FF),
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
            child: LupaLaboratorio.tiene(widget.actividadId, widget.nivel)
                ? _laboratorioConLupa(
                    context,
                    herramientas: herramientas,
                    modoSeguro: modoSeguro,
                    herramientaActiva: herramientaActiva,
                    retoActual: retoActual,
                  )
                : Row(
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
                                  herramientaActiva.color.withValues(
                                    alpha: 0.55,
                                  ),
                                ),
                                width: 2,
                              ),
                            ),
                            child: Stack(
                              children: [
                                Positioned.fill(
                                  child: Padding(
                                    padding: const EdgeInsets.fromLTRB(
                                      10,
                                      26,
                                      10,
                                      24,
                                    ),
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
                                        color: context.coloresNaturales
                                            .contenido(herramientaActiva.color),
                                      ),
                                      const SizedBox(width: 4),
                                      Expanded(
                                        child: Text(
                                          context.traducir(
                                            _tituloLaboratorio(),
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w900,
                                            color: context.coloresNaturales
                                                .contenido(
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
                                        const Color(0xFF64748B),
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
                                    onTap: () =>
                                        setState(() => _modoHerramienta = i),
                                    child: AnimatedContainer(
                                      duration: const Duration(
                                        milliseconds: 160,
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: context.coloresNaturales
                                            .superficie(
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
                                            color: context.coloresNaturales
                                                .contenido(
                                                  modoSeguro == i
                                                      ? Colors.white
                                                      : herramientas[i].color,
                                                ),
                                          ),
                                          const SizedBox(width: 4),
                                          Flexible(
                                            child: Text(
                                              context.traducir(
                                                herramientas[i].etiqueta,
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w800,
                                                color: context.coloresNaturales
                                                    .contenido(
                                                      modoSeguro == i
                                                          ? Colors.white
                                                          : const Color(
                                                              0xFF1E293B,
                                                            ),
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
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Icon(
                                            Icons.biotech_rounded,
                                            size: 16,
                                            color: context.coloresNaturales
                                                .contenido(
                                                  const Color(0xFF0284C7),
                                                ),
                                          ),
                                          const SizedBox(width: 6),
                                          Expanded(
                                            child: Text(
                                              context.traducir(
                                                retoActual.nombre,
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w900,
                                                color: context.coloresNaturales
                                                    .contenido(
                                                      const Color(0xFF0F172A),
                                                    ),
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
                                          color: context.coloresNaturales
                                              .contenido(
                                                const Color(0xFF334155),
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

        // 3. Tarjetas de clasificación inferior. En el móvil, con altura
        // fija y baja para dejar sitio a la lupa.
        _alturaOpciones(
          movil,
          Row(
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
                    compacta: movil,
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

  Widget _alturaOpciones(bool movil, Widget opciones) {
    if (movil) return SizedBox(height: 66, child: opciones);
    // Con lupa, las tarjetas no crecen: el sitio que sobra es para la lupa.
    if (LupaLaboratorio.tiene(widget.actividadId, widget.nivel)) {
      return SizedBox(height: 110, child: opciones);
    }
    return Expanded(flex: 4, child: opciones);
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
    this.compacta = false,
  });

  /// En el móvil: tarjeta baja, con letra algo menor y hasta tres líneas.
  final bool compacta;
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
                    maxLines: compacta ? 3 : 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: compacta
                          ? 12.5
                          : (opcionSinDibujo(opcion.id) ? 14 : 12),
                      height: 1.12,
                      fontWeight: FontWeight.w900,
                      color: context.coloresNaturales.contenido(
                        const Color(0xFF0F172A),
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

/// Cómo es cada semilla, para cada prueba de «Polen y semillas viajeras», Medio.
const _observacionesSemillas = <String, List<String>>{
  'diente-leon': [
    'Pesa menos que una pluma y lleva arriba un penacho de pelillos abierto como un paracaídas.',
    'Al mojarse, los pelillos se pegan unos a otros y ya no la sostienen.',
    'Es lisa y seca, sin ganchos ni pulpa que comer.',
  ],
  'samara-arce': [
    'Tiene una lámina fina y seca a un lado; al caer gira como las aspas de un helicóptero.',
    'La lámina se empapa y la semilla del extremo pesa.',
    'Es seca y lisa, sin ganchos ni pulpa que comer.',
  ],
  'coco-costa': [
    'Es grande y muy pesado, y el aire pasa por encima sin moverlo.',
    'Bajo la piel tiene una capa gruesa de fibras con aire dentro y una cáscara que no deja pasar el líquido.',
    'Es demasiado grande y duro para que un animal lo lleve o se lo trague.',
  ],
  'nenufar-semilla': [
    'Es pequeña, pero no tiene alas ni pelillos.',
    'Va envuelta en una bolsita esponjosa llena de burbujas de aire.',
    'Es lisa y blanda, sin ganchos ni pulpa dulce.',
  ],
  'cereza-pajaro': [
    'Es un fruto carnoso y pesado, sin alas ni pelillos.',
    'La pulpa se empapa y el hueso de dentro es macizo.',
    'Es roja, blanda y dulce, y el hueso duro de dentro no se digiere.',
  ],
  'cadillo-pelo': [
    'Es una bolita compacta, sin alas ni pelillos.',
    'Está muy apretada, sin bolsas de aire.',
    'Sus pinchos tienen la punta doblada en gancho, como el velcro.',
  ],
  'bellota-ardilla': [
    'Es dura y pesada, sin alas ni pelillos.',
    'Es maciza, sin aire dentro.',
    'Es un fruto seco lleno de alimento que se guarda bien todo el invierno.',
  ],
};

/// Lo que se ve con cada herramienta en «Polen y semillas viajeras», Difícil.
const _observacionesPlantas = <String, List<String>>{
  'manzano-flor': [
    'Al cortar la manzana, en el centro hay una estrella con pepitas, rodeada de pulpa jugosa.',
    'Con la lupa: la flor tiene pétalos y, en su centro, una cámara cerrada con óvulos.',
    'Crece en huertos soleados; en primavera lo visitan las abejas.',
  ],
  'trigo-espiga': [
    'Al cortar el grano, la semilla está pegada a una piel finísima que la envuelve entera. Es seco, no jugoso.',
    'Con la lupa: la espiga tiene florecitas verdes sin pétalos, con los estambres colgando por fuera.',
    'Crece en campos abiertos y soleados.',
  ],
  'pino-pina': [
    'Al abrir la piña, los piñones están apoyados sobre las escamas de madera, a la vista.',
    'Con la lupa: una escama de madera con dos piñones encima, sin nada que los cubra.',
    'Crece en laderas secas y soleadas.',
  ],
  'abeto-cono': [
    'Al abrir el cono, las semillas, cada una con un ala, están sobre las escamas, a la vista.',
    'Con la lupa: una escama con dos semillas que tienen un ala fina.',
    'Crece en montañas frías, donde nieva en invierno.',
  ],
  'enebro-galbulo': [
    'Entera, la bolita tiene una costura en forma de Y. Abierta por ahí, son tres escamas carnosas unidas por la base, y cada semilla va encima de una escama.',
    'Con la lupa: hojas en aguja de tres en tres. Las bolitas jóvenes son verdes, con sus tres escamas aún separadas; al madurar se cierran y se vuelven azuladas.',
    'Arbusto pinchudo de laderas secas y pedregosas, a pleno sol. En ninguna época del año se le ven pétalos.',
  ],
  'helecho-soros': [
    'Al cortar la hoja no aparece ninguna semilla, solo hojitas y, debajo, puntitos marrones.',
    'Con la lupa: los puntitos marrones se abren y sueltan un polvillo finísimo.',
    'Crece a la sombra, en suelos húmedos del bosque.',
  ],
  'musgo-capsula': [
    'Al separar el musgo no hay flores ni semillas, sino hojitas diminutas y, en lo alto de unos hilos, cápsulas.',
    'Con la lupa: la cápsula ha perdido la tapa y sale un polvillo finísimo.',
    'Crece sobre piedras y troncos húmedos, a la sombra.',
  ],
};

/// Lo que se ve con cada herramienta en «Los árboles y las estaciones».
const _observacionesEstaciones = <String, List<String>>{
  'haya-otono': [
    'La copa se llena de hojas verdes, finas y brillantes.',
    'Las hojas se vuelven cobrizas y el viento las va arrancando.',
    'Las ramas están desnudas; en las puntas hay yemas cerradas.',
  ],
  'roble-bosque': [
    'Hojas verdes con el borde en lóbulos redondeados.',
    'Las hojas se ponen pardas y amarillas y caen al suelo.',
    'Ramas sin hojas, con nieve encima.',
  ],
  'cerezo-valle': [
    'En primavera se cubre de flores blancas y rosadas.',
    'Sus hojas se vuelven rojas y anaranjadas y caen.',
    'Ramas desnudas; las yemas esperan la primavera.',
  ],
  'pino-verde': [
    'Agujas verdes y piñas en lo alto del tronco.',
    'Las agujas siguen verdes en la copa.',
    'La nieve se posa sobre las agujas verdes.',
  ],
  'encina-dehesa': [
    'Copa redonda y oscura, llena de hojas pequeñas.',
    'La copa sigue igual de verde y maduran las bellotas.',
    'Bajo la nieve, la copa sigue llena de hojas.',
  ],
  'olivo-campo': [
    'Hojas verde-plateadas en un tronco retorcido.',
    'Las hojas siguen en la copa y las aceitunas se oscurecen.',
    'Con la nieve, las hojas siguen en sus ramas.',
  ],
  'roble-lobulada': [
    'Hoja grande, fina y blanda, con el borde en lóbulos redondeados. A su lado, una bellota.',
    'Con el sol fuerte, la hoja suelta mucho vapor de agua, se arruga y amarillea.',
    'En invierno la ramita está desnuda, con las yemas cerradas; la hoja seca está en el suelo.',
  ],
  'castano-aserrada': [
    'Hoja grande, alargada y fina, con el borde en dientes de sierra. A su lado, un erizo con castañas.',
    'Con el sol fuerte, la hoja suelta mucho vapor de agua, se arruga y amarillea.',
    'En invierno la ramita está desnuda, con las yemas cerradas; la hoja seca está en el suelo.',
  ],
  'encina-coriacea': [
    'Hoja pequeña, gruesa y dura como el cuero, brillante por arriba y con pelusilla blanca por debajo. A su lado, una bellota.',
    'Con el sol fuerte, la hoja brilla y apenas suelta vapor.',
    'En invierno la ramita sigue con sus hojas, con escarcha en el borde.',
  ],
  'olivo-lanceolada': [
    'Hoja estrecha y dura, verde por arriba y plateada por abajo. A su lado, unas aceitunas.',
    'Con el sol fuerte, la hoja brilla y apenas suelta vapor.',
    'En invierno la ramita sigue con sus hojas, con escarcha en el borde.',
  ],
  'pino-acicula': [
    'Hojas largas y finísimas, de dos en dos. A su lado, una piña.',
    'Con el sol fuerte, las hojas casi no sueltan vapor.',
    'En invierno las hojas siguen en la rama y la nieve resbala por ellas.',
  ],
  'cedro-aguja': [
    'Ramilletes de hojitas cortas, finas y duras. A su lado, una piña con forma de barril.',
    'Con el sol fuerte, las hojas casi no sueltan vapor.',
    'En invierno las hojas siguen en la rama y la nieve resbala por ellas.',
  ],
  'hayedo-niebla': [
    'Llueve mucho todos los meses y la temperatura es suave, sin mucho frío en invierno ni mucho calor en verano.',
    'Corteza lisa y gris. Hoja fina, ovalada y de borde ondulado.',
    'En invierno se queda sin hojas, entre la niebla, sobre una capa gruesa de hojarasca.',
  ],
  'robledal-humedo': [
    'Llueve mucho casi todo el año y las temperaturas son suaves.',
    'Corteza parda con grietas. Hoja fina con lóbulos redondeados.',
    'En invierno se queda sin hojas, entre la niebla, sobre una capa gruesa de hojarasca.',
  ],
  'encinar-seco': [
    'En julio y agosto casi no llueve y hace mucho calor; los inviernos son suaves.',
    'Corteza oscura cuarteada. Hoja pequeña y dura, con pelusilla blanca por debajo.',
    'En pleno verano el suelo está seco y agrietado; sus raíces bajan muy hondo y la copa sigue verde.',
  ],
  'alcornocal-corcho': [
    'Veranos muy calurosos y casi sin lluvia; inviernos suaves con algo de lluvia.',
    'Corteza muy gruesa y esponjosa, de corcho; abajo, rojiza donde se ha sacado. Hoja pequeña y dura.',
    'En pleno verano el suelo está seco y agrietado; sus raíces bajan muy hondo y la copa sigue verde.',
  ],
  'pinar-cumbre': [
    'Varios meses por debajo de 0 °C; en invierno, lo que cae es nieve.',
    'Corteza en placas y escamas. Agujas rígidas de dos en dos.',
    'En la ventisca, la nieve resbala por la copa en forma de cono.',
  ],
  'abetal-nieve': [
    'Inviernos bajo cero con mucha nieve y veranos frescos.',
    'Corteza gris con bolsitas de resina. Agujas planas con dos rayas blancas por debajo.',
    'En la ventisca, la nieve resbala por la copa en forma de cono.',
  ],
};
