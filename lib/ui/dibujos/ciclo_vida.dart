part of '../dibujos.dart';

class DibujoPasoVida extends StatelessWidget {
  const DibujoPasoVida({
    required this.id,
    this.tamano = 48,
    this.sinFondo = false,
    super.key,
  });

  final bool sinFondo;

  final String id;
  final double tamano;

  @override
  Widget build(BuildContext context) {
    if (sinFondo) {
      return SizedBox.square(
        dimension: tamano,
        child: IlustracionEstatica.pintada(
          grupo: 'vida',
          id: 'paso-$id',
          pintor: _PintorPasoVida(id: id, variante: 1),
        ),
      );
    }
    final (fondo, borde) = switch (id) {
      'celulas' ||
      'division' => (const Color(0xFFEDE9FE), const Color(0xFF8B5CF6)),
      'tejidos' ||
      'embrion' => (const Color(0xFFE0E7FF), const Color(0xFF6366F1)),
      'utero' ||
      'embarazo' ||
      'feto' => (const Color(0xFFFCE7F3), const Color(0xFFEC4899)),
      'nace' || 'bebe' => (const Color(0xFFFEF3C7), const Color(0xFFF59E0B)),
      'infancia' => (const Color(0xFFE0F2FE), const Color(0xFF0284C7)),
      'adolescencia' => (const Color(0xFFFEF9C3), const Color(0xFFCA8A04)),
      'adultez' ||
      'cuidados' ||
      'organismo' => (const Color(0xFFDCFCE7), const Color(0xFF10B981)),
      _ => (const Color(0xFFE0F2FE), const Color(0xFF0284C7)),
    };
    return Container(
      width: tamano,
      height: tamano,
      decoration: BoxDecoration(
        color: context.coloresNaturales.superficie(fondo),
        borderRadius: BorderRadius.circular(tamano * 0.28),
        border: Border.all(
          color: context.coloresNaturales.borde(borde.withValues(alpha: 0.65)),
          width: 2.0,
        ),
      ),
      padding: EdgeInsets.all(tamano * 0.08),
      child: IlustracionEstatica.pintada(
        grupo: 'vida',
        id: 'paso-$id',
        pintor: _PintorPasoVida(id: id, variante: 1),
      ),
    );
  }
}

class EscenaVidaInteractiva extends StatefulWidget {
  const EscenaVidaInteractiva({
    required this.etapaActiva,
    required this.onSeleccionarEtapa,
    this.nivelId = 'facil',
    super.key,
  });

  final String etapaActiva;
  final ValueChanged<String> onSeleccionarEtapa;
  final String nivelId;

  @override
  State<EscenaVidaInteractiva> createState() => _EscenaVidaInteractivaState();
}

class _EscenaVidaInteractivaState extends State<EscenaVidaInteractiva> {
  int _subModo = 0;

  @override
  void didUpdateWidget(covariant EscenaVidaInteractiva oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.etapaActiva != widget.etapaActiva ||
        oldWidget.nivelId != widget.nivelId) {
      _subModo = 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Sin pestañas: estaban en el orden correcto y daban la solución.

    final (titulo, subBotones, nota) = _datosEtapa(
      widget.nivelId,
      widget.etapaActiva,
      _subModo,
    );

    return Container(
      padding: const EdgeInsets.fromLTRB(10, 7, 10, 7),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: ([
            const Color(0xFFFDFBF7),
            const Color(0xFFF0F9FF),
          ]).map(context.coloresNaturales.superficie).toList(),
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: context.coloresNaturales.borde(const Color(0xFFBAE6FD)),
          width: 2,
        ),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () =>
                setState(() => _subModo = (_subModo + 1) % subBotones.length),
            child: Container(
              width: 68,
              height: 62,
              decoration: BoxDecoration(
                color: context.coloresNaturales.superficie(
                  const Color(0xFFFDF6E2),
                ),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: context.coloresNaturales.borde(
                    const Color(0xFFBAE6FD),
                  ),
                  width: 1.5,
                ),
              ),
              padding: const EdgeInsets.all(4),
              child: CustomPaint(
                painter: _PintorPasoVida(
                  id: widget.etapaActiva,
                  variante: _subModo,
                ),
              ),
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Texto(
                        titulo,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w900,
                          color: context.coloresNaturales.contenido(
                            const Color(0xFF0369A1),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Texto(
                  nota,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    height: 1.16,
                    color: context.coloresNaturales.contenido(
                      const Color(0xFF334155),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 4,
                  runSpacing: 3,
                  children: [
                    for (var i = 0; i < subBotones.length; i++)
                      InkWell(
                        borderRadius: BorderRadius.circular(999),
                        onTap: () => setState(() => _subModo = i),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: context.coloresNaturales.superficie(
                              _subModo == i
                                  ? const Color(0xFF0284C7)
                                  : Colors.white,
                            ),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: context.coloresNaturales.borde(
                                const Color(0xFF38BDF8),
                              ),
                            ),
                          ),
                          child: Texto(
                            subBotones[i],
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: context.coloresNaturales.contenido(
                                _subModo == i
                                    ? Colors.white
                                    : const Color(0xFF0369A1),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  (String, List<String>, String) _datosEtapa(
    String nivelId,
    String etapa,
    int sub,
  ) {
    if (nivelId == 'medio') {
      return switch (etapa) {
        'celulas' => (
          'Fecundación: 2 células se unen en 1',
          ['2 células', 'Fusión', '1ª célula'],
          switch (sub) {
            0 => 'Todo empieza cuando dos células reproductoras muy pequeñas se encuentran.',
            1 => 'Las dos células se unen y juntan sus instrucciones para iniciar una nueva vida.',
            _ => 'De esa unión nace una única primera célula, más pequeña que la punta de un alfiler.',
          },
        ),
        'embrion' => (
          'Primeros meses (1-2): el embrión',
          ['Semana 4', 'Mes 2 · Latido', 'Esbozos'],
          switch (sub) {
            0 => 'En el primer mes el embrión se instala protegido en el interior del útero materno.',
            1 => 'Hacia el segundo mes mide como una habichuela y su diminuto corazón ya empieza a latir.',
            _ => 'Empiezan a distinguirse la cabeza, los ojos y unos pequeños brotes de brazos y piernas.',
          },
        ),
        'feto' => (
          'En el útero (Meses 3-9): el feto',
          ['Mes 4 · Cordón', 'Mes 6 · Oye voces', 'Mes 9 · Listo'],
          switch (sub) {
            0 => 'A partir del tercer mes se llama feto y recibe alimento y oxígeno por el cordón umbilical.',
            1 => 'Flota calentito en el líquido amniótico, mueve manos y pies y oye la voz desde dentro.',
            _ => 'Al noveno mes mide unos 50 cm, sus órganos están listos y se coloca para nacer.',
          },
        ),
        'nace' => (
          'El nacimiento: primera respiración',
          ['Pulmones y aire', 'El ombligo', 'Bienvenida'],
          switch (sub) {
            0 => 'Al salir del útero, el recién nacido llena sus pulmones de aire por primera vez.',
            1 => 'Ya no necesita el cordón umbilical. Al cortarlo queda la cicatriz de nuestro ombligo.',
            _ => 'Al nacer aún no tiene dientes visibles y necesita el calor y el contacto de su familia.',
          },
        ),
        _ => (
          'Bebé y primera infancia',
          ['Lactancia', 'Dientes de leche', 'Primeros pasos'],
          switch (sub) {
            0 => 'Durante los primeros meses se alimenta solo de leche y duerme muchas horas para crecer.',
            1 => 'Hacia los 6 meses asoman los primeros dientes de leche para probar purés y trocitos.',
            _ => 'Sus huesos y músculos cobran fuerza para gatear, caminar, hablar y jugar en la infancia.',
          },
        ),
      };
    }

    if (nivelId == 'dificil') {
      return switch (etapa) {
        'celulas' => (
          'Fecundación: 2 células forman 1 cigoto',
          ['2 gametos', 'Se fusionan', '1 cigoto nuevo'],
          switch (sub) {
            0 => 'Dos células reproductoras diminutas se encuentran para dar comienzo a una nueva vida.',
            1 => 'Ambas células se unen para siempre combinando la información genética del nuevo ser.',
            _ => 'Resultado: las 2 células se convierten en 1 sola célula nueva llamada cigoto.',
          },
        ),
        'division' => (
          'Multiplicación: el cigoto hace copias',
          ['1 → 2 copias', '2 → 4 copias', 'Mórula (8+)'],
          switch (sub) {
            0 => '¡La unión no se deshace! Ese cigoto único se duplica y crea 2 células completas iguales.',
            1 => 'Cada célula vuelve a copiarse, y de 2 pasamos a 4 células unidas como un equipo.',
            _ => 'Al seguir multiplicándose (8, 16, 32...) forman una esfera de células llamada mórula.',
          },
        ),
        'tejidos' => (
          'Diferenciación: tejidos y órganos',
          ['Tejidos', '1º Latido', 'Embrión'],
          switch (sub) {
            0 => 'Las copias celulares se especializan y se agrupan formando tejidos (muscular, nervioso, óseo).',
            1 => 'Los tejidos se unen para construir los primeros órganos. ¡El corazón embrionario empieza a latir!',
            _ => 'El embrión ya tiene esbozos de cerebro, columna vertebral, ojos y extremidades.',
          },
        ),
        'utero' => (
          'Etapa fetal y placenta',
          ['Placenta y cordón', 'Órganos maduros', 'Mes 9'],
          switch (sub) {
            0 => 'A través de la placenta y el cordón umbilical el feto recibe oxígeno y nutrientes.',
            1 => 'Sus aparatos digestivo, respiratorio y nervioso maduran dentro del líquido amniótico.',
            _ => 'Al noveno mes el feto mide unos 50 cm y se coloca cabeza abajo para nacer.',
          },
        ),
        'nace' => (
          'Nacimiento y adaptación al aire',
          ['Alvéolos pulmonares', 'Ombligo', 'Termorregulación'],
          switch (sub) {
            0 => 'Con el primer llanto los pulmones se expanden y captan oxígeno directamente del aire.',
            1 => 'La circulación cambia al cortar el cordón umbilical, que deja la cicatriz del ombligo.',
            _ => 'Fuera del útero el recién nacido necesita calor, leche y protección.',
          },
        ),
        _ => (
          'Crecimiento: infancia, adolescencia y madurez',
          ['Infancia', 'Adolescencia', 'Madurez'],
          switch (sub) {
            0 => 'Tras nacer, durante la infancia aprendemos a hablar, caminar y nuestros huesos y músculos crecen.',
            1 => 'En la adolescencia el cuerpo experimenta un gran estirón y sigue madurando.',
            _ => 'Al llegar a la etapa adulta o madurez el cuerpo alcanza su desarrollo completo.',
          },
        ),
      };
    }

    return switch (etapa) {
      'celulas' => (
        'Dos células se unen en una sola',
        ['2 células', '1ª célula', 'Muchas copias'],
        switch (sub) {
          0 => 'Dos células diminutas se unen y forman la primera célula con toda la información.',
          1 => 'Esa primera célula no se separa, sino que empieza a hacer copias de sí misma.',
          _ => 'Las células se multiplican (2, 4, 8, 16...) para empezar a formar el cuerpo del bebé.',
        },
      ),
      'utero' => (
        'En el útero: 9 meses creciendo dentro',
        ['Mes 2 · Latido', 'Mes 5 · Cordón', 'Mes 9 · Listo'],
        switch (sub) {
          0 => 'A los 2 meses mide como una habichuela y su diminuto corazón ya late.',
          1 => 'Por el cordón umbilical recibe oxígeno y alimento dentro del líquido amniótico.',
          _ => 'A los 9 meses ya tiene todos sus órganos listos y se coloca para nacer.',
        },
      ),
      'nace' => (
        'El nacimiento: primera respiración',
        ['1ª Respiración', 'El ombligo'],
        switch (sub) {
          0 => 'Al salir al exterior, sus pulmones se llenan de aire por primera vez.',
          _ => 'El cordón umbilical ya no hace falta. Al cortarlo deja la cicatriz del ombligo.',
        },
      ),
      _ => (
        'Cuidados y cariño en familia',
        ['Leche y abrigo', 'Primeros pasos', 'Crecer sano'],
        switch (sub) {
          0 => 'El recién nacido necesita leche, abrigo, sueño tranquilo y mucho cariño.',
          1 => 'Con la ayuda de su familia aprende poco a poco a caminar, hablar y jugar.',
          _ => 'Gracias a los cuidados diarios crece fuerte y sano durante toda la infancia.',
        },
      ),
    };
  }
}

class _PintorPasoVida extends CustomPainter {
  const _PintorPasoVida({required this.id, required this.variante});

  final String id;
  final int variante;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w * 0.5;
    final cy = h * 0.5;

    switch (id) {
      case 'celulas':
        canvas.drawCircle(
          Offset(cx, cy),
          math.min(w, h) * 0.46,
          Paint()..color = const Color(0xFFEDE9FE),
        );
        canvas.drawCircle(
          Offset(cx, cy),
          math.min(w, h) * 0.46,
          _lineaCuerpo(const Color(0xFF7C3AED), 2.0),
        );
        if (variante == 0) {
          final c1 = Offset(cx - w * 0.16, cy);
          final c2 = Offset(cx + w * 0.16, cy);
          final r = math.min(w, h) * 0.20;
          canvas.drawCircle(c1, r, Paint()..color = const Color(0xFFC084FC));
          canvas.drawCircle(c2, r, Paint()..color = const Color(0xFF38BDF8));
          canvas.drawCircle(
            c1,
            r * 0.4,
            Paint()..color = const Color(0xFF581C87),
          );
          canvas.drawCircle(
            c2,
            r * 0.4,
            Paint()..color = const Color(0xFF0369A1),
          );
          // Signo '+' de unión en el centro
          canvas.drawLine(
            Offset(cx - 4, cy),
            Offset(cx + 4, cy),
            _lineaCuerpo(const Color(0xFF4C1D95), 2.2),
          );
          canvas.drawLine(
            Offset(cx, cy - 4),
            Offset(cx, cy + 4),
            _lineaCuerpo(const Color(0xFF4C1D95), 2.2),
          );
        } else {
          // Dos células pequeñas arriba fusionándose en 1 cigoto grande abajo
          final rPeq = math.min(w, h) * 0.11;
          final c1 = Offset(cx - w * 0.14, cy - h * 0.20);
          final c2 = Offset(cx + w * 0.14, cy - h * 0.20);
          canvas.drawCircle(c1, rPeq, Paint()..color = const Color(0xFFC084FC));
          canvas.drawCircle(c2, rPeq, Paint()..color = const Color(0xFF38BDF8));
          final rCigoto = math.min(w, h) * 0.24;
          final cCigoto = Offset(cx, cy + h * 0.10);
          canvas.drawLine(
            c1,
            cCigoto,
            _lineaCuerpo(const Color(0xFF7C3AED), 1.5),
          );
          canvas.drawLine(
            c2,
            cCigoto,
            _lineaCuerpo(const Color(0xFF0284C7), 1.5),
          );
          canvas.drawCircle(
            cCigoto,
            rCigoto,
            Paint()..color = const Color(0xFFA855F7),
          );
          canvas.drawCircle(
            cCigoto,
            rCigoto,
            _lineaCuerpo(const Color(0xFF581C87), 1.8),
          );
          canvas.drawCircle(
            cCigoto,
            rCigoto * 0.42,
            Paint()..color = const Color(0xFFFDE047),
          );
        }

      case 'division':
        canvas.drawCircle(
          Offset(cx, cy),
          math.min(w, h) * 0.46,
          Paint()..color = const Color(0xFFEDE9FE),
        );
        canvas.drawCircle(
          Offset(cx, cy),
          math.min(w, h) * 0.46,
          _lineaCuerpo(const Color(0xFF7C3AED), 2.0),
        );
        // Mostramos cómo 1 cigoto a la izquierda se multiplica en un racimo unido de copias a la derecha
        final cOrigen = Offset(cx - w * 0.22, cy);
        final rOrigen = math.min(w, h) * 0.13;
        canvas.drawCircle(
          cOrigen,
          rOrigen,
          Paint()..color = const Color(0xFFA855F7),
        );
        canvas.drawCircle(
          cOrigen,
          rOrigen * 0.4,
          Paint()..color = const Color(0xFFFDE047),
        );
        // Flecha de multiplicación ->
        canvas.drawLine(
          Offset(cx - w * 0.06, cy),
          Offset(cx + w * 0.04, cy),
          _lineaCuerpo(const Color(0xFF4C1D95), 2.0),
        );
        final centroRacimo = Offset(cx + w * 0.18, cy);
        final offsets = switch (variante) {
          0 => [Offset(0, -h * 0.11), Offset(0, h * 0.11)],
          1 => [
            Offset(-w * 0.08, -h * 0.10),
            Offset(w * 0.08, -h * 0.10),
            Offset(-w * 0.08, h * 0.10),
            Offset(w * 0.08, h * 0.10),
          ],
          _ => [
            Offset(-w * 0.09, -h * 0.11),
            Offset(w * 0.09, -h * 0.11),
            Offset(-w * 0.11, 0),
            Offset(w * 0.11, 0),
            Offset(-w * 0.09, h * 0.11),
            Offset(w * 0.09, h * 0.11),
            Offset.zero,
          ],
        };
        final r = variante == 0
            ? math.min(w, h) * 0.13
            : (variante == 1 ? math.min(w, h) * 0.11 : math.min(w, h) * 0.095);
        for (final off in offsets) {
          final c = centroRacimo + off;
          canvas.drawCircle(c, r, Paint()..color = const Color(0xFF9333EA));
          canvas.drawCircle(c, r, _lineaCuerpo(const Color(0xFF581C87), 1.2));
          canvas.drawCircle(
            c,
            r * 0.36,
            Paint()..color = const Color(0xFFFDE047),
          );
        }

      case 'embrion':
        // Saco embrionario temprano con embrión en forma de C (habichuela) y latido cardíaco brillante
        final rectSaco = Rect.fromCenter(
          center: Offset(cx, cy),
          width: w * 0.84,
          height: h * 0.82,
        );
        canvas.drawOval(rectSaco, Paint()..color = const Color(0xFFE0E7FF));
        canvas.drawOval(
          rectSaco.deflate(5),
          Paint()..color = const Color(0xFFDBEAFE),
        );
        canvas.drawOval(rectSaco, _lineaCuerpo(const Color(0xFF4F46E5), 2.0));
        // Cuerpo curvado como habichuela
        final pEmbrion = Paint()
          ..color = const Color(0xFFFDA4AF)
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.min(w, h) * (variante == 0 ? 0.18 : 0.22)
          ..strokeCap = StrokeCap.round;
        canvas.drawArc(
          Rect.fromCenter(
            center: Offset(cx + w * 0.04, cy),
            width: w * 0.36,
            height: h * 0.42,
          ),
          1.4,
          3.5,
          false,
          pEmbrion,
        );
        // Cabeza embrionaria y ojo en formación
        canvas.drawCircle(
          Offset(cx, cy - h * 0.15),
          math.min(w, h) * 0.13,
          Paint()..color = const Color(0xFFFDA4AF),
        );
        if (variante >= 1) {
          // Latido del corazón embrionario con ondas
          final cCorazon = Offset(cx - w * 0.08, cy + h * 0.02);
          canvas.drawCircle(
            cCorazon,
            math.min(w, h) * 0.13,
            Paint()..color = const Color(0xFFF43F5E).withValues(alpha: 0.3),
          );
          canvas.drawCircle(
            cCorazon,
            math.min(w, h) * 0.075,
            Paint()..color = const Color(0xFFE11D48),
          );
        }

      case 'tejidos':
        // Red de células formando tejido + pequeño corazón embrionario en el centro
        final rFondo = RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(cx, cy),
            width: w * 0.86,
            height: h * 0.80,
          ),
          const Radius.circular(10),
        );
        canvas.drawRRect(rFondo, Paint()..color = const Color(0xFFE0E7FF));
        canvas.drawRRect(rFondo, _lineaCuerpo(const Color(0xFF4F46E5), 1.8));
        for (var fila = -1; fila <= 1; fila++) {
          for (var col = -1; col <= 1; col++) {
            final c = Offset(cx + col * w * 0.22, cy + fila * h * 0.20);
            canvas.drawOval(
              Rect.fromCenter(center: c, width: w * 0.20, height: h * 0.16),
              Paint()..color = const Color(0xFF818CF8).withValues(alpha: 0.55),
            );
            canvas.drawCircle(c, 2.0, Paint()..color = const Color(0xFF312E81));
          }
        }
        // Corazón embrionario latiendo en el centro
        canvas.drawCircle(
          Offset(cx, cy),
          math.min(w, h) * 0.18,
          Paint()..color = const Color(0xFFE11D48),
        );
        canvas.drawCircle(
          Offset(cx, cy),
          math.min(w, h) * 0.08,
          Paint()..color = const Color(0xFFFDE047),
        );

      case 'utero':
      case 'embarazo':
      case 'feto':
        final rectUtero = Rect.fromCenter(
          center: Offset(cx, cy),
          width: w * 0.84,
          height: h * 0.82,
        );
        canvas.drawOval(rectUtero, Paint()..color = const Color(0xFFFCE7F3));
        canvas.drawOval(
          rectUtero.deflate(4),
          Paint()..color = const Color(0xFFBAE6FD).withValues(alpha: 0.45),
        );
        canvas.drawOval(rectUtero, _lineaCuerpo(const Color(0xFFBE185D), 2.2));
        // Placenta en la pared superior derecha del útero
        canvas.drawArc(
          rectUtero.deflate(3),
          -1.1,
          0.9,
          false,
          _lineaCuerpo(const Color(0xFFDB2777), 4.2),
        );
        final cordon = Path()
          ..moveTo(cx + w * 0.04, cy + h * 0.06)
          ..quadraticBezierTo(
            cx + w * 0.24,
            cy - h * 0.06,
            cx + w * 0.26,
            cy - h * 0.24,
          );
        canvas.drawPath(cordon, _lineaCuerpo(const Color(0xFFE11D48), 2.4));

        final escalaBebe = variante == 0 ? 0.68 : (variante == 1 ? 0.86 : 1.0);
        final pBebe = Paint()..color = const Color(0xFFFDBA74);
        canvas.drawCircle(
          Offset(cx - w * 0.10 * escalaBebe, cy - h * 0.08 * escalaBebe),
          w * 0.13 * escalaBebe,
          pBebe,
        );
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(
              cx + w * 0.05 * escalaBebe,
              cy + h * 0.08 * escalaBebe,
            ),
            width: w * 0.26 * escalaBebe,
            height: h * 0.22 * escalaBebe,
          ),
          pBebe,
        );
        canvas.drawCircle(
          Offset(cx, cy + h * 0.04),
          3.2,
          Paint()..color = const Color(0xFFE11D48),
        );

      case 'nace':
        final cuerpoManta = RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(cx, cy + h * 0.14),
            width: w * 0.58,
            height: h * 0.48,
          ),
          Radius.circular(w * 0.26),
        );
        canvas.drawRRect(cuerpoManta, Paint()..color = const Color(0xFF60A5FA));
        canvas.drawRRect(
          cuerpoManta,
          _lineaCuerpo(const Color(0xFF1E3A8A), 1.8),
        );
        final cara = Offset(cx, cy - h * 0.14);
        canvas.drawCircle(
          cara,
          w * 0.19,
          Paint()..color = const Color(0xFFFED7AA),
        );
        canvas.drawCircle(
          cara,
          w * 0.19,
          _lineaCuerpo(const Color(0xFF9A3412), 1.6),
        );
        if (variante == 0) {
          canvas.drawArc(
            Rect.fromCenter(
              center: Offset(cx + w * 0.24, cara.dy),
              width: 12,
              height: 12,
            ),
            -1.2,
            2.4,
            false,
            _lineaCuerpo(const Color(0xFF0284C7), 2.0),
          );
        } else {
          canvas.drawCircle(
            Offset(cx, cy + h * 0.16),
            4.5,
            Paint()..color = const Color(0xFFFDE047),
          );
          canvas.drawCircle(
            Offset(cx, cy + h * 0.16),
            2.2,
            Paint()..color = const Color(0xFF9A3412),
          );
        }

      case 'bebe':
        // Bebé sentado/gateando con biberón o sonajero
        final cabeza = Offset(cx, cy - h * 0.16);
        canvas.drawCircle(
          cabeza,
          w * 0.18,
          Paint()..color = const Color(0xFFFED7AA),
        );
        canvas.drawCircle(
          cabeza,
          w * 0.18,
          _lineaCuerpo(const Color(0xFF9A3412), 1.6),
        );
        // Rizo superior de bebé
        canvas.drawArc(
          Rect.fromCenter(
            center: Offset(cx, cabeza.dy - w * 0.16),
            width: 10,
            height: 8,
          ),
          0,
          3.14,
          false,
          _lineaCuerpo(const Color(0xFF78350F), 2.0),
        );
        final pelele = RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(cx, cy + h * 0.16),
            width: w * 0.44,
            height: h * 0.36,
          ),
          const Radius.circular(10),
        );
        canvas.drawRRect(pelele, Paint()..color = const Color(0xFFFBBF24));
        canvas.drawRRect(pelele, _lineaCuerpo(const Color(0xFFB45309), 1.6));
        // Sonajero / diente de leche destacado
        canvas.drawCircle(
          Offset(cx + w * 0.26, cy + h * 0.04),
          w * 0.09,
          Paint()..color = const Color(0xFF38BDF8),
        );

      case 'infancia':
        // Niño/a en crecimiento con mochila escolar / balón
        final cabeza = Offset(cx, cy - h * 0.22);
        canvas.drawCircle(
          cabeza,
          w * 0.15,
          Paint()..color = const Color(0xFFFED7AA),
        );
        canvas.drawCircle(
          cabeza,
          w * 0.15,
          _lineaCuerpo(const Color(0xFF9A3412), 1.5),
        );
        final camiseta = RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(cx, cy + h * 0.08),
            width: w * 0.36,
            height: h * 0.34,
          ),
          const Radius.circular(8),
        );
        canvas.drawRRect(camiseta, Paint()..color = const Color(0xFF0284C7));
        // Piernas más largas
        canvas.drawLine(
          Offset(cx - w * 0.08, cy + h * 0.24),
          Offset(cx - w * 0.10, cy + h * 0.42),
          _lineaCuerpo(const Color(0xFF1E3A8A), 4.0),
        );
        canvas.drawLine(
          Offset(cx + w * 0.08, cy + h * 0.24),
          Offset(cx + w * 0.10, cy + h * 0.42),
          _lineaCuerpo(const Color(0xFF1E3A8A), 4.0),
        );

      case 'adolescencia':
        // Joven alto en pleno estirón con regla de estatura al lado
        canvas.drawLine(
          Offset(cx - w * 0.30, cy - h * 0.38),
          Offset(cx - w * 0.30, cy + h * 0.40),
          _lineaCuerpo(const Color(0xFFCA8A04), 2.2),
        );
        for (final dy in [-0.32, -0.12, 0.08, 0.28]) {
          canvas.drawLine(
            Offset(cx - w * 0.30, cy + h * dy),
            Offset(cx - w * 0.20, cy + h * dy),
            _lineaCuerpo(const Color(0xFFCA8A04), 1.8),
          );
        }
        final cabeza = Offset(cx + w * 0.06, cy - h * 0.26);
        canvas.drawCircle(
          cabeza,
          w * 0.14,
          Paint()..color = const Color(0xFFFED7AA),
        );
        final torso = RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(cx + w * 0.06, cy + h * 0.04),
            width: w * 0.34,
            height: h * 0.38,
          ),
          const Radius.circular(8),
        );
        canvas.drawRRect(torso, Paint()..color = const Color(0xFFEAB308));
        canvas.drawLine(
          Offset(cx, cy + h * 0.22),
          Offset(cx - w * 0.02, cy + h * 0.42),
          _lineaCuerpo(const Color(0xFF713F12), 4.2),
        );
        canvas.drawLine(
          Offset(cx + w * 0.12, cy + h * 0.22),
          Offset(cx + w * 0.14, cy + h * 0.42),
          _lineaCuerpo(const Color(0xFF713F12), 4.2),
        );

      case 'adultez':
        // Adulto y persona mayor juntos
        for (final (dx, colorRopa, colorPelo) in [
          (-w * 0.16, const Color(0xFF059669), const Color(0xFF451A03)),
          (w * 0.16, const Color(0xFF0D9488), const Color(0xFFCBD5E1)),
        ]) {
          final x = cx + dx;
          canvas.drawCircle(
            Offset(x, cy - h * 0.22),
            w * 0.13,
            Paint()..color = const Color(0xFFFED7AA),
          );
          canvas.drawArc(
            Rect.fromCenter(
              center: Offset(x, cy - h * 0.24),
              width: w * 0.26,
              height: w * 0.22,
            ),
            3.14,
            3.14,
            true,
            Paint()..color = colorPelo,
          );
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(
                center: Offset(x, cy + h * 0.10),
                width: w * 0.26,
                height: h * 0.40,
              ),
              const Radius.circular(7),
            ),
            Paint()..color = colorRopa,
          );
        }

      case 'organismo':
      case 'cuidados':
      default:
        final alturas = [0.22, 0.34, 0.46];
        final xs = [cx - w * 0.24, cx, cx + w * 0.24];
        for (var i = 0; i < 3; i++) {
          final activo = i <= variante;
          final color = activo
              ? const Color(0xFF059669)
              : const Color(0xFF94A3B8);
          final hCuerpo = h * alturas[i];
          final x = xs[i];
          final base = cy + h * 0.36;
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(x - w * 0.08, base - hCuerpo, w * 0.16, hCuerpo),
              const Radius.circular(6),
            ),
            Paint()..color = color,
          );
          canvas.drawCircle(
            Offset(x, base - hCuerpo - w * 0.08),
            w * 0.075,
            Paint()..color = color,
          );
        }
    }
  }

  @override
  bool shouldRepaint(covariant _PintorPasoVida oldDelegate) =>
      oldDelegate.id != id || oldDelegate.variante != variante;
}

class _Ovalo extends StatelessWidget {
  const _Ovalo({
    required this.width,
    required this.height,
    required this.color,
  });

  final double width;
  final double height;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: context.coloresNaturales.superficie(color),
        borderRadius: BorderRadius.circular(height),
      ),
    );
  }
}
