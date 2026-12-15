import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/datos/alcance.dart';
import 'package:naturalmente/datos/aula/aula.dart';
import 'package:naturalmente/datos/catalogo.dart';
import 'package:naturalmente/datos/perfiles.dart';
import 'package:naturalmente/datos/progreso.dart';
import 'package:naturalmente/idiomas/idioma.dart';
import 'package:naturalmente/modelo/actividad.dart';
import 'package:naturalmente/modelo/aula/juego_aula.dart';
import 'package:naturalmente/modelo/ficha.dart';
import 'package:naturalmente/modelo/herbario.dart';
import 'package:naturalmente/reglas/digestion.dart';
import 'package:naturalmente/ui/accion_natu.dart';
import 'package:naturalmente/ui/adivinanza.dart';
import 'package:naturalmente/ui/aula/juego_aula_page.dart';
import 'package:naturalmente/ui/carta_cromo.dart';
import 'package:naturalmente/ui/cromo_coleccionable.dart';
import 'package:naturalmente/ui/digestion.dart';
import 'package:naturalmente/ui/ecosistema.dart';
import 'package:naturalmente/ui/expedicion_diaria.dart';
import 'package:naturalmente/ui/feedback_acierto.dart';
import 'package:naturalmente/ui/fin_juego.dart';
import 'package:naturalmente/ui/herbario.dart';
import 'package:naturalmente/ui/juego.dart';
import 'package:naturalmente/ui/luz_sobre.dart';
import 'package:naturalmente/ui/memoria.dart';
import 'package:naturalmente/ui/nacimiento.dart';
import 'package:naturalmente/ui/recogida_cromos.dart';
import 'package:naturalmente/ui/rescate.dart';
import 'package:naturalmente/ui/tema.dart';
import 'package:naturalmente/ui/vida.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../soporte/jugar_aula.dart';
import '../soporte/preferencias_controladas.dart';
import '../soporte/recorrido_juegos.dart';
import '../soporte/repositorio_aula_falso.dart';
import 'soporte_cierre.dart';

Widget _pagina(Actividad actividad) => paginaJuego(actividad);

/// Resuelve un paso del reto diario según su formato.
Future<void> _resolverPasoDiario(
  WidgetTester tester,
  PreguntaExpedicion pregunta,
) async {
  final indices = pregunta.tipo == FormatoRetoDiario.ordenar
      ? pregunta.ordenCorrecto
      : [pregunta.indiceCorrecto];
  for (final i in indices) {
    await tester.ensureVisible(find.byKey(Key('opcion-expedicion-$i')));
    await _tocar(tester, 'opcion-expedicion-$i');
  }
}

Future<void> _tocar(WidgetTester tester, String clave) =>
    tocarClave(tester, clave);

Future<void> _jugar(WidgetTester tester, Actividad actividad, String nivelId) =>
    jugarNivel(tester, actividad, nivelId);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final catalogo = Catalogo.desdeTexto(
    File('content/catalog.json').readAsStringSync(),
  );
  late Progreso progreso;

  // La precarga compartida debe terminar antes de entrar al reloj simulado.
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    final idioma = Idioma(await SharedPreferences.getInstance(), const {});
    await idioma.prepararEfectos();
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'sonido': false,
      'vibracion': false,
    });
    progreso = await Progreso.abrir();
  });

  Future<void> abrir(
    WidgetTester tester,
    Widget juego,
    Brightness brillo, {
    Size superficie = const Size(430, 900),
    bool reducido = false,
    bool ingles = false,
    double escalaTexto = 1,
  }) async {
    await tester.binding.setSurfaceSize(superficie);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final preferencias = await SharedPreferences.getInstance();
    final traducciones = ingles
        ? (jsonDecode(
            File('content/en.json').readAsStringSync(),
          ) as Map<String, dynamic>).cast<String, String>()
        : const <String, String>{};
    final idioma = Idioma(preferencias, traducciones);
    if (ingles) await idioma.elegir('en');
    await tester.pumpWidget(
      IdiomaScope(
        idioma: idioma,
        child: Alcance(
          catalogo: catalogo,
          progreso: progreso,
          child: MaterialApp(
            theme: TemaNatural.crear(brillo),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                disableAnimations: reducido,
                textScaler: TextScaler.linear(escalaTexto),
              ),
              child: child!,
            ),
            home: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: FilledButton(
                    key: const Key('abrir'),
                    onPressed: () {
                      Navigator.of(context)
                          .push(MaterialPageRoute<void>(builder: (_) => juego));
                    },
                    child: const Text('Mapa de prueba'),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await _tocar(tester, 'abrir');
  }

  LuzSobreCromos iluminacion(WidgetTester tester) => tester
      .widgetList<CustomPaint>(find.byType(CustomPaint))
      .map((p) => p.foregroundPainter)
      .whereType<LuzSobreCromos>()
      .single;

  testWidgets('cromos nuevos se muestran tras guardar y no se repiten', (
    tester,
  ) async {
    final prefs = PreferenciasControladas();
    progreso = Progreso(prefs, {});
    final actividad = catalogo.actividades.firstWhere((a) => a.id == 'hogar');
    final retos = actividad.nivelesLugar.first.retos;
    await abrir(tester, _pagina(actividad), Brightness.light);
    await _tocar(tester, 'nivel-facil');
    for (final reto in retos.take(retos.length - 1)) {
      await _tocar(tester, 'sitio-${reto.respuesta}');
    }
    prefs.falloEnClave = 'hechos';
    await _tocar(tester, 'sitio-${retos.last.respuesta}');
    expect(find.byKey(const Key('omitir-sobre-cromos')), findsNothing);
    expect(find.byKey(const Key('fin-cromos-nuevos')), findsNothing);
    expect(find.byKey(const Key('fin-guardar')), findsOneWidget);
    prefs.falloEnClave = null;
    await _tocar(tester, 'fin-guardar');
    final semillas = progreso.semillas;
    final escena = find.byKey(const Key('escena-sobre-cromos'));
    final imagenesPaquete = tester
        .widgetList<Image>(
          find.descendant(of: escena, matching: find.byType(Image)),
        )
        .map((imagen) => imagen.image)
        .whereType<ResizeImage>()
        .map((imagen) => imagen.imageProvider)
        .whereType<AssetImage>()
        .map((imagen) => imagen.assetName);
    expect(
      imagenesPaquete,
      containsAll([
        'assets/cromos/paquete-reserva.webp',
        'assets/cromos/paquete-sello-dorado.webp',
      ]),
    );
    expect(find.text('Omitir apertura'), findsOneWidget);
    expect(find.text('Camello'), findsNothing);
    expect(progreso.fichaDesbloqueada('camello'), isTrue);
    final sello = find.byKey(const Key('rasgar-sello-cromos'));
    final muesca = tester.getCenter(sello);
    final bordeInicial = tester.getTopRight(sello).dx;
    await tester.drag(escena, const Offset(100, 0));
    await tester.pumpAndSettle();
    expect(tester.getCenter(sello), muesca);

    final primerGesto = await tester.startGesture(muesca);
    await primerGesto.moveBy(const Offset(55, 0));
    await tester.pump();
    await primerGesto.cancel();
    await tester.pumpAndSettle();
    expect(tester.getTopRight(sello).dx, greaterThan(bordeInicial + 40));
    expect(find.text('Abrir paquete'), findsOneWidget);
    expect(find.text('Camello'), findsNothing);

    final bordeSuelto = tester.getRect(sello).centerLeft + const Offset(30, 0);
    final segundoGesto = await tester.startGesture(bordeSuelto);
    await segundoGesto.moveBy(const Offset(165, 0));
    await segundoGesto.up();
    final tira = find.byKey(const Key('tira-sello-cromos'));
    await tester.pump();
    expect(tira, findsOneWidget);
    expect(find.text('Camello'), findsNothing);
    await tester.pump(const Duration(milliseconds: 125));
    await tester.pump(const Duration(milliseconds: 80));
    expect(tira, findsOneWidget);
    expect(find.text('Camello'), findsOneWidget);
    expect(iluminacion(tester).acabado, AcabadoCromo.comun);
    expect(iluminacion(tester).desdeSobre, isTrue);
    final album = find.byKey(const Key('celebracion-abrir-album'));
    final sacarOtro = find.byKey(const Key('celebracion-sacar-cromo'));
    expect(album, findsNothing);
    await tester.pumpAndSettle();
    expect(tira, findsNothing);
    expect(sello, findsNothing);
    expect(find.text('¡Nuevo cromo!'), findsOneWidget);
    expect(find.text('Camello'), findsOneWidget);
    expect(find.text('Mamífero'), findsOneWidget);
    final marco = tester.widget<CromoColeccionable>(
      find.byType(CromoColeccionable),
    );
    expect(marco.ficha.acabado, AcabadoCromo.comun);
    expect(marco.inclinable, isFalse);
    expect(sacarOtro, findsOneWidget);
    expect(find.byKey(const Key('cromo-nuevo-anterior')), findsNothing);
    expect(find.byKey(const Key('cromo-nuevo-siguiente')), findsNothing);
    final centroAccion = tester.getCenter(sacarOtro);
    await tester.drag(escena, const Offset(-110, 0));
    await tester.pumpAndSettle();
    expect(find.text('Delfín'), findsOneWidget);
    expect(tester.getCenter(sacarOtro), centroAccion);
    expect(album, findsNothing);
    await _tocar(tester, 'cromo-nuevo-anterior');
    expect(iluminacion(tester).desdeSobre, isFalse);
    await _tocar(tester, 'celebracion-sacar-cromo');
    expect(find.text('Cromo 2 de 4'), findsOneWidget);
    await _tocar(tester, 'celebracion-sacar-cromo');
    expect(find.text('Cromo 3 de 4'), findsOneWidget);
    expect(album, findsNothing);
    await tester.ensureVisible(sacarOtro);
    await tester.tap(sacarOtro);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 180));
    await tester.pump();
    expect(find.text('Cromo 4 de 4'), findsOneWidget);
    expect(album, findsNothing);
    await tester.pumpAndSettle();
    expect(album, findsNothing);
    expect(sacarOtro, findsNothing);
    expect(find.byKey(const Key('celebracion-continuar')), findsNothing);
    await _tocar(tester, 'celebracion-recoger-cromos');
    await _tocar(tester, 'fin-cromos-nuevos');
    expect(album, findsOneWidget);
    await _tocar(tester, 'cromo-nuevo-siguiente');
    await _tocar(tester, 'cromo-nuevo-siguiente');
    await _tocar(tester, 'cromo-nuevo-siguiente');
    await _tocar(tester, 'cromo-nuevo-anterior');
    await _tocar(tester, 'cromo-nuevo-anterior');
    expect(find.text('Delfín'), findsOneWidget);
    expect(sacarOtro, findsNothing);
    await _tocar(tester, 'celebracion-abrir-album');
    expect(find.byKey(const Key('cromo-delfin')), findsOneWidget);
    expect(find.text('Recién conseguido'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await _tocar(tester, 'celebracion-continuar');
    expect(find.byKey(const Key('omitir-sobre-cromos')), findsNothing);
    expect(progreso.semillas, semillas);
    await _tocar(tester, 'fin-repetir');
    await _jugar(tester, actividad, 'facil');
    expect(find.byKey(const Key('fin-cromos-nuevos')), findsNothing);
    await _tocar(tester, 'fin-siguiente');
    expect(find.byType(FinJuego), findsNothing);
    expect(find.byKey(const Key('nivel-medio')), findsNothing);
    expect(find.byKey(const Key('sitio-selva')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('un sobre mixto muestra cuatro cromos y solo uno nuevo', (
    tester,
  ) async {
    final actividad = catalogo.actividades.firstWhere((a) => a.id == 'hogar');
    for (final id in ['delfin', 'pinguino', 'oso']) {
      await progreso.desbloquearFicha(id);
    }
    await abrir(tester, _pagina(actividad), Brightness.light);
    await _tocar(tester, 'nivel-facil');
    await _jugar(tester, actividad, 'facil');

    expect(find.text('Omitir apertura'), findsOneWidget);
    expect(progreso.fichaDesbloqueada('camello'), isTrue);
    await _tocar(tester, 'escena-sobre-cromos');
    expect(find.text('Delfín'), findsOneWidget);
    expect(find.text('¡Nueva!'), findsNothing);
    for (final titulo in ['Pingüino emperador', 'Oso pardo']) {
      await _tocar(tester, 'escena-sobre-cromos');
      expect(find.text(titulo), findsOneWidget);
      expect(find.text('¡Nueva!'), findsNothing);
    }
    await _tocar(tester, 'celebracion-sacar-cromo');
    expect(find.text('Camello'), findsOneWidget);
    expect(find.text('Cromo 4 de 4'), findsOneWidget);
    expect(find.text('¡Nueva!'), findsOneWidget);
    final escena = find.byKey(const Key('escena-sobre-cromos'));
    await tester.drag(escena, const Offset(-16, 0));
    await tester.pumpAndSettle();
    expect(find.text('Cromo 4 de 4'), findsOneWidget);

    await tester.drag(escena, const Offset(-130, 0));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 220));
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.byKey(const Key('recogida-cromos')), findsOneWidget);
    expect(find.text('1 cromo nuevo'), findsOneWidget);
    expect(find.text('Delfín'), findsOneWidget);
    expect(find.text('Pingüino emperador'), findsOneWidget);
    expect(find.text('Oso pardo'), findsOneWidget);
    expect(find.text('Camello'), findsOneWidget);
    expect(find.text('¡Nueva!'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(escena, findsNothing);
    expect(find.byType(FinJuego), findsOneWidget);
    final miniatura = find.descendant(
      of: find.byKey(const Key('fin-cromos-nuevos')),
      matching: find.byType(IlustracionCromo),
    );
    expect(find.text('Ver tu nuevo cromo'), findsOneWidget);
    expect(find.text('Ver tus nuevos cromos'), findsNothing);
    expect(miniatura, findsOneWidget);
    expect(tester.widget<IlustracionCromo>(miniatura).ficha.id, 'camello');
    await _tocar(tester, 'fin-cromos-nuevos');
    expect(find.text('Camello'), findsOneWidget);
    expect(find.text('Abrir paquete'), findsNothing);
    expect(find.byKey(const Key('celebracion-abrir-album')), findsOneWidget);
    expect(find.byKey(const Key('celebracion-sacar-cromo')), findsNothing);
    expect(find.byKey(const Key('cromo-nuevo-siguiente')), findsNothing);
  });

  testWidgets(
    'la legendaria sigue brillando y su último gesto recoge el sobre',
    (tester) async {
      final pulpo = catalogo.fichas.firstWhere((ficha) => ficha.id == 'pulpo');
      const canal = MethodChannel('naturalmente/audio');
      final sonidos = <String>[];
      final mensajero = tester.binding.defaultBinaryMessenger;
      mensajero.setMockMethodCallHandler(canal, (llamada) async {
        if (llamada.method == 'reproducirArchivo') {
          sonidos.add(llamada.arguments['id'] as String);
        }
        return null;
      });
      addTearDown(() => mensajero.setMockMethodCallHandler(canal, null));
      final preferencias = await SharedPreferences.getInstance();
      await preferencias.setBool('sonido', true);
      await abrir(
        tester,
        FinJuego(
          datos: DatosFinJuego(
            actividad: 'Cada uno a su hogar',
            nivel: 'Difícil',
            resumen: const SizedBox.shrink(),
            onVolver: () {},
            onRepetir: () {},
          ),
          guardado: Future.value(true),
          onGuardarDeNuevo: () async => true,
          onElegir: (_) {},
          cromosDelSobre: () => [(ficha: pulpo, nueva: true)],
        ),
        Brightness.light,
      );

      final preparada = tester.state(
        find.descendant(
          of: find.byKey(const Key('escena-sobre-cromos')),
          matching: find.byType(CromoColeccionable, skipOffstage: false),
          skipOffstage: false,
        ),
      );
      sonidos.clear();
      await tester.tap(find.byKey(const Key('abrir-sobre-cromos')));
      await tester.pump();
      expect(sonidos, ['rasgado']);
      for (
        var i = 0;
        i < 33 && find.text('Legendaria').evaluate().isEmpty;
        i++
      ) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.text('Legendaria'), findsOneWidget);
      expect(sonidos, ['rasgado', 'legendaria']);
      expect(tester.state(find.byType(CromoColeccionable)), same(preparada));
      expect(find.text('Pulpo'), findsOneWidget);
      final marco = tester.widget<CromoColeccionable>(
        find.byType(CromoColeccionable),
      );
      expect(marco.barrido, isNotNull);
      final inicio = marco.barrido!.value;
      await tester.pump(const Duration(milliseconds: 250));
      expect(marco.barrido!.value, inExclusiveRange(inicio, 1));
      expect(
        find.byKey(const Key('celebracion-recoger-cromos')),
        findsOneWidget,
      );

      await tester.drag(
        find.byKey(const Key('escena-sobre-cromos')),
        const Offset(-130, 0),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 220));
      await tester.pump(const Duration(milliseconds: 450));
      final recogida = tester.widget<RecogidaCromos>(
        find.byType(RecogidaCromos),
      );
      expect(recogida.cromos.map((cromo) => cromo.ficha.id), ['pulpo']);
      final fotograma = recogida.progreso.value;
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump(const Duration(seconds: 4));
      expect(recogida.progreso.value, fotograma);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(find.byType(RecogidaCromos), findsNothing);
      expect(find.byType(FinJuego), findsOneWidget);
    },
  );

  for (final reducido in [false, true]) {
    testWidgets(
      'abrir el paquete con un toque en inglés (movimiento reducido: $reducido)',
      (tester) async {
        final actividad = catalogo.actividades.firstWhere(
          (a) => a.id == 'hogar',
        );
        await abrir(
          tester,
          _pagina(actividad),
          Brightness.dark,
          superficie: reducido ? const Size(680, 360) : const Size(360, 700),
          reducido: reducido,
          ingles: true,
          escalaTexto: reducido ? 1.4 : 1,
        );
        await _tocar(tester, 'nivel-facil');
        await _jugar(tester, actividad, 'facil');
        expect(iluminacion(tester).reducido, reducido);
        expect(find.text('Skip opening'), findsOneWidget);
        expect(find.text('Open pack'), findsOneWidget);
        final sello = find.byKey(const Key('rasgar-sello-cromos'));
        if (reducido) {
          expect(find.text('Swipe to tear'), findsNothing);
          expect(sello, findsNothing);
        } else {
          expect(find.text('Swipe to tear'), findsOneWidget);
          await tester.drag(sello, const Offset(55, 0));
          await tester.pumpAndSettle();
          expect(sello, findsOneWidget);
        }
        await tester.tap(find.byKey(const Key('abrir-sobre-cromos')));
        await tester.pump();
        if (!reducido) {
          expect(find.text('Camel'), findsNothing);
          await tester.pumpAndSettle();
        }
        expect(find.text('Camel'), findsOneWidget);
        await _tocar(tester, 'celebracion-sacar-cromo');
        expect(find.text('Sticker 2 of 4'), findsOneWidget);
        await _tocar(tester, 'cromo-nuevo-anterior');
        expect(find.text('Sticker 1 of 4'), findsOneWidget);
        if (reducido) {
          for (var i = 1; i < 4; i++) {
            await _tocar(tester, 'celebracion-sacar-cromo');
          }
          await _tocar(tester, 'celebracion-recoger-cromos');
          expect(find.text('4 new stickers'), findsOneWidget);
          expect(find.text('Continue'), findsOneWidget);
          await tester.tap(find.text('Continue'));
          await tester.pumpAndSettle();
        } else {
          await tester.pageBack();
          await tester.pumpAndSettle();
        }
        expect(find.byType(FinJuego), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('linterna: reintentar el guardado no duplica las semillas', (
    tester,
  ) async {
    final prefs = PreferenciasControladas()..falloEnClave = 'hechos';
    progreso = Progreso(prefs, {});
    final actividad = catalogo.actividades.firstWhere(
      (a) => a.id == 'linterna',
    );
    await abrir(tester, _pagina(actividad), Brightness.light);
    await _tocar(tester, 'nivel-facil');
    await _jugar(tester, actividad, 'facil');
    expect(find.byKey(const Key('fin-guardar')), findsOneWidget);
    final semillas = progreso.semillas;

    await _tocar(tester, 'fin-guardar');
    expect(find.byKey(const Key('fin-guardar')), findsOneWidget);
    expect(progreso.semillas, semillas);

    prefs.falloEnClave = null;
    await _tocar(tester, 'fin-guardar');
    await omitirSobreSiAparece(tester);
    expect(find.byType(FinJuego), findsOneWidget);
    expect(find.byKey(const Key('fin-guardar')), findsNothing);
    expect(progreso.semillas, semillas);
  });

  for (final brillo in Brightness.values) {
    group(brillo.name, () {
      for (final (id, grupo, dibujo) in [
        ('vivo', 'vivo', 'vivo-gato'),
        ('emociones', 'emociones', 'columpio'),
        ('hogar', 'habitats', 'desierto'),
        ('linterna', 'cuerpo', 'linterna-nino'),
      ]) {
        testWidgets('$id: carga el WebP en la partida y al repetir', (
          tester,
        ) async {
          final recurso = AssetImage(
            'assets/ilustraciones/$grupo/$dibujo.webp',
          );
          final actividad = catalogo.actividades.firstWhere((a) => a.id == id);
          await abrir(tester, _pagina(actividad), brillo);

          Future<void> comprobarIlustracion() async {
            final juego = tester.element(find.byType(Scaffold).first);
            await tester.runAsync(() => precacheImage(recurso, juego));
            await tester.pumpAndSettle();
            final imagen = find.byWidgetPredicate(
              (widget) =>
                  widget is Image &&
                  widget.image is AssetImage &&
                  (widget.image as AssetImage).assetName == recurso.assetName,
            );
            // La linterna muestra el mismo archivo en el tablero y el visor.
            expect(imagen, findsNWidgets(id == 'linterna' ? 2 : 1));
            final fotogramas = find.descendant(
              of: imagen,
              matching: find.byType(RawImage),
            );
            expect(fotogramas, findsNWidgets(id == 'linterna' ? 2 : 1));
            for (final fotograma in tester.widgetList<RawImage>(fotogramas)) {
              expect(fotograma.image, isNotNull);
            }
          }

          await _tocar(tester, 'nivel-facil');
          await comprobarIlustracion();
          await _jugar(tester, actividad, 'facil');
          await omitirSobreSiAparece(tester);
          expect(find.byType(FinJuego), findsOneWidget);
          await _tocar(tester, 'fin-repetir');
          await comprobarIlustracion();
        });
      }

      for (final actividad in catalogo.actividades) {
        testWidgets(
          '${actividad.id}: cierre automático y acciones en los tres niveles',
          (tester) async {
            await abrir(tester, _pagina(actividad), brillo);
            for (final nivel in ['facil', 'medio', 'dificil']) {
              await _tocar(tester, 'nivel-$nivel');
              await _jugar(tester, actividad, nivel);
              await omitirSobreSiAparece(tester);
              expect(find.byType(FinJuego), findsOneWidget);
              expect(find.byKey(const Key('check-acierto')), findsNothing);
              expect(find.byKey(const Key('fin-repetir')), findsNothing);
              final volver = find.byKey(const Key('fin-volver'));
              final secundaria = find.byKey(
                Key(nivel == 'dificil' ? 'fin-otro-juego' : 'fin-siguiente'),
              );
              expect(tester.widget<AccionNatu>(volver).arte, 'volver');
              expect(tester.widget<AccionNatu>(secundaria).arte, 'siguiente');
              expect(
                tester.getBottomLeft(volver).dy,
                lessThan(tester.getTopLeft(secundaria).dy),
              );
              await _tocar(tester, 'fin-opciones');
              for (final clave in ['fin-nivel', 'fin-repetir', 'fin-volver']) {
                expect(find.byKey(Key(clave)), findsOneWidget);
              }
              // Fácil y Medio recomiendan el nivel siguiente; Difícil, otro
              // juego de la zona que aún no está terminado.
              expect(
                find.byKey(const Key('fin-siguiente')),
                nivel == 'dificil' ? findsNothing : findsOneWidget,
              );
              expect(
                find.byKey(const Key('fin-otro-juego')),
                nivel == 'dificil' ? findsOneWidget : findsNothing,
              );
              expect(progreso.nivelJuegoHecho(actividad, nivel), isTrue);
              if (nivel == 'dificil') {
                await _tocar(tester, 'fin-repetir');
                expect(find.byType(FinJuego), findsNothing);

                await _jugar(tester, actividad, nivel);
                expect(find.byType(FinJuego), findsOneWidget);
                await _tocar(tester, 'fin-volver');
                expect(find.text('Mapa de prueba'), findsOneWidget);
              } else {
                await _tocar(tester, 'fin-nivel');
                expect(find.byKey(const Key('nivel-dificil')), findsOneWidget);
              }
            }
            expect(tester.takeException(), isNull);
          },
        );
      }

      testWidgets(
        'tras Difícil se abre otro juego de la zona en lugar del actual',
        (tester) async {
          final carrera = catalogo.actividades.firstWhere(
            (a) => a.id == 'carrera',
          );
          await abrir(tester, _pagina(carrera), brillo);
          await _tocar(tester, 'nivel-dificil');
          await _jugar(tester, carrera, 'dificil');
          await omitirSobreSiAparece(tester);
          // La carrera es el último juego de la reserva: se sigue por el
          // primero que aún no está terminado.
          final otro = catalogo.actividadesDe('reserva').first;
          expect(find.text(otro.titulo), findsWidgets);
          await _tocar(tester, 'fin-otro-juego');
          expect(find.byType(FinJuego), findsNothing);
          expect(find.byKey(const Key('nivel-facil')), findsOneWidget);
          expect(find.text(otro.titulo), findsWidgets);
          // El juego nuevo ocupa el sitio del anterior: atrás vuelve al mapa.
          await tester.pageBack();
          await tester.pumpAndSettle();
          expect(find.text('Mapa de prueba'), findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );

      for (final nivelId in ['facil', 'medio']) {
        testWidgets(
          'hogar $nivelId: confirma el reto antes de avanzar y descarta toques rápidos',
          (tester) async {
            final actividad = catalogo.actividades.firstWhere(
              (a) => a.id == 'hogar',
            );
            final nivel = actividad.nivelesLugar.firstWhere(
              (n) => n.id == nivelId,
            );
            final primero = nivel.retos.first;
            final segundo = nivel.retos[1];
            await abrir(tester, JuegoPage(actividad: actividad), brillo);
            await _tocar(tester, 'nivel-$nivelId');
            final progresoAntes = tester
                .widget<LinearProgressIndicator>(
                  find.byType(LinearProgressIndicator),
                )
                .value;
            final destino = find.byKey(Key('sitio-${primero.respuesta}'));
            await tester.tap(destino);
            await tester.tap(destino);
            await tester.pump();
            await tester.pump(const Duration(milliseconds: 400));
            expect(find.byKey(const Key('check-acierto')), findsOneWidget);
            expect(find.text(primero.pregunta), findsOneWidget);
            expect(find.text(segundo.pregunta), findsNothing);
            expect(
              tester
                  .widget<LinearProgressIndicator>(
                    find.byType(LinearProgressIndicator),
                  )
                  .value,
              progresoAntes,
            );
            expect(progreso.comboActual, 1);
            expect(progreso.semillas, 1);
            if (nivelId == 'medio') {
              expect(find.text(primero.adaptacion!.enunciado), findsNothing);
              await tester.pumpAndSettle();
              expect(find.text(primero.adaptacion!.enunciado), findsOneWidget);
              expect(find.byType(FinJuego), findsNothing);
              final progresoComprension = tester
                  .widget<LinearProgressIndicator>(
                    find.byType(LinearProgressIndicator),
                  )
                  .value;
              final respuesta = find.byKey(
                Key(
                  'adaptacion-${primero.id}-${primero.adaptacion!.respuesta}',
                ),
              );
              await tester.tap(respuesta);
              await tester.tap(respuesta);
              await tester.pump();
              await tester.pump(const Duration(milliseconds: 400));
              expect(find.text(primero.adaptacion!.enunciado), findsOneWidget);
              expect(find.text(segundo.pregunta), findsNothing);
              expect(
                tester
                    .widget<LinearProgressIndicator>(
                      find.byType(LinearProgressIndicator),
                    )
                    .value,
                progresoComprension,
              );
              expect(progreso.comboActual, 2);
            }
            await tester.pumpAndSettle();
            expect(find.text(segundo.pregunta), findsOneWidget);
            expect(find.byKey(const Key('check-acierto')), findsNothing);
            expect(find.byType(FinJuego), findsNothing);
          },
        );
      }

      testWidgets(
        'volver durante el check cancela el avance de la partida anterior',
        (tester) async {
          final actividad = catalogo.actividades.firstWhere(
            (a) => a.id == 'hogar',
          );
          final nivel = actividad.nivelesLugar.first;
          await abrir(tester, JuegoPage(actividad: actividad), brillo);
          await _tocar(tester, 'nivel-facil');
          await tester.tap(
            find.byKey(Key('sitio-${nivel.retos.first.respuesta}')),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));
          await tester.pageBack();
          await tester.pumpAndSettle();
          expect(find.text('Mapa de prueba'), findsOneWidget);
          expect(find.byKey(const Key('check-acierto')), findsNothing);
          await _tocar(tester, 'abrir');
          await _tocar(tester, 'nivel-facil');
          expect(find.text(nivel.retos.first.pregunta), findsOneWidget);
          await tester.pump(const Duration(seconds: 3));
          expect(find.text(nivel.retos.first.pregunta), findsOneWidget);
          expect(find.byType(FinJuego), findsNothing);
          expect(tester.takeException(), isNull);
        },
      );

      testWidgets(
        'en la vida, el reto siguiente llega después del check del anterior',
        (tester) async {
          final actividad = catalogo.actividades.firstWhere(
            (a) => a.id == 'vida',
          );
          final nivel = actividad.vida!.niveles[1];
          final linea = nivel.retos.first;
          final siguiente = nivel.retos[1];
          await abrir(tester, VidaPage(actividad: actividad), brillo);
          await _tocar(tester, 'nivel-medio');
          final etapas = linea.etapas;
          for (final etapa in etapas.take(etapas.length - 1)) {
            await _tocar(tester, 'paso-${etapa.id}');
          }
          final tarjeta = find.byKey(Key('paso-${etapas.last.id}'));
          await tester.ensureVisible(tarjeta);
          await tester.pumpAndSettle();
          await tester.tap(tarjeta);
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 400));
          final pregunta = find.byKey(Key('vida-pregunta-${siguiente.id}'));
          expect(pregunta, findsNothing);
          expect(find.byType(FinJuego), findsNothing);
          await tester.pumpAndSettle();
          expect(pregunta, findsOneWidget);
          expect(find.byType(FinJuego), findsNothing);
        },
      );

      testWidgets(
        'herbario conserva el sitio acertado hasta retirar el check',
        (tester) async {
          final actividad = catalogo.actividades.firstWhere(
            (a) => a.id == 'herbario',
          );
          final retos = actividad.herbario!.niveles[2].retos;
          await abrir(tester, HerbarioPage(actividad: actividad), brillo);
          await _tocar(tester, 'nivel-dificil');
          // Las plantas salen barajadas: se mira cuál está a la vista.
          final reto = retos.firstWhere(
            (r) => find.byKey(Key('reto-${r.id}')).evaluate().isNotEmpty,
          );
          final sitio = find.byKey(Key('habitat-${reto.habitat}'));
          await tester.ensureVisible(sitio);
          await tester.pumpAndSettle();
          await tester.tap(sitio);
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 400));
          expect(sitio, findsOneWidget);
          await tester.pumpAndSettle();
          expect(sitio, findsNothing);
          expect(find.byKey(const Key('parte-raiz')), findsOneWidget);
        },
      );

      testWidgets(
        'nacimiento presenta la comprensión después del check y conserva el ciclo al responder',
        (tester) async {
          final actividad = catalogo.actividades.firstWhere(
            (a) => a.id == 'nacimiento',
          );
          final medio = actividad.nacimiento!.niveles[1];
          final ciclo = medio.ciclos.first;
          await abrir(tester, NacimientoPage(actividad: actividad), brillo);
          await _tocar(tester, 'nivel-medio');
          // En Medio, primero se emparejan las crías y después va el ciclo.
          for (final pareja in medio.parejas) {
            await _tocar(tester, 'cria-${pareja.id}');
            await _tocar(tester, 'adulto-${pareja.adulto.id}');
          }
          for (final paso in ciclo.respuesta) {
            await _tocar(tester, 'paso-$paso');
          }
          final comprobar = find.byKey(const Key('comprobar-ciclo'));
          await tester.ensureVisible(comprobar);
          await tester.pumpAndSettle();
          await tester.tap(comprobar);
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 400));
          expect(find.byKey(Key('pregunta-${ciclo.id}')), findsNothing);
          await tester.pumpAndSettle();
          final respuesta = find.byKey(
            Key('respuesta-${ciclo.id}-${ciclo.pregunta.respuesta}'),
          );
          await tester.ensureVisible(respuesta);
          await tester.pumpAndSettle();
          await tester.tap(respuesta);
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 400));
          expect(find.byKey(Key('pregunta-${ciclo.id}')), findsOneWidget);
          expect(find.byType(FinJuego), findsNothing);
          // La pregunta del ciclo cierra el nivel.
          await tester.pumpAndSettle();
          await omitirSobreSiAparece(tester);
          expect(find.byType(FinJuego), findsOneWidget);
        },
      );

      testWidgets(
        'digestión conserva la pregunta contestada y masticar no entrega aciertos',
        (tester) async {
          final actividad = catalogo.actividades.firstWhere(
            (a) => a.id == 'digestion',
          );
          final nivel = actividad.viaje!.niveles.last;
          final parada = nivel.paradas.first;
          await abrir(tester, ViajePage(actividad: actividad), brillo);
          await _tocar(tester, 'nivel-dificil');
          final destino = find.byKey(Key('destino-${parada.id}'));
          await tester.ensureVisible(destino);
          await tester.pumpAndSettle();
          await tester.tap(destino);
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 400));
          expect(find.text(parada.pregunta!.enunciado), findsNothing);
          await tester.pumpAndSettle();
          if (nivel.masticar) {
            final antes = progreso.semillas;
            for (var i = 0; i < mordiscosNecesarios; i++) {
              await _tocar(tester, 'masticar');
              expect(find.byKey(const Key('check-acierto')), findsNothing);
            }
            expect(progreso.semillas, antes);
          }
          final respuesta = find.byKey(
            Key('respuesta-${parada.id}-${parada.pregunta!.respuesta}'),
          );
          await tester.ensureVisible(respuesta);
          await tester.pumpAndSettle();
          await tester.tap(respuesta);
          await tester.tap(respuesta);
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 400));
          expect(find.text(parada.pregunta!.enunciado), findsOneWidget);
          expect(progreso.comboActual, 2);
          await tester.pumpAndSettle();
          expect(find.text(parada.pregunta!.enunciado), findsNothing);
        },
      );

      testWidgets(
        'memoria solo confirma la segunda carta y no abre otra bajo el check',
        (tester) async {
          final actividad = catalogo.actividades.firstWhere(
            (a) => a.id == 'memoria-plantas',
          );
          final parejas = actividad.memoria!.niveles.first.parejas;
          await abrir(tester, MemoriaPage(actividad: actividad), brillo);
          await _tocar(tester, 'nivel-facil');
          await _tocar(tester, 'carta-${parejas.first.id}-a');
          expect(find.byKey(const Key('check-acierto')), findsNothing);
          expect(progreso.semillas, 0);
          await tester.tap(find.byKey(Key('carta-${parejas.first.id}-b')));
          await tester.tap(find.byKey(Key('carta-${parejas[1].id}-a')));
          await tester.pumpAndSettle();
          expect(progreso.semillas, 1);
          await _tocar(tester, 'carta-${parejas[1].id}-b');
          expect(find.byKey(const Key('check-acierto')), findsNothing);
          expect(progreso.semillas, 1);
          await _tocar(tester, 'carta-${parejas[1].id}-a');
          expect(progreso.semillas, 3);
        },
      );

      testWidgets(
        'ecosistemas explica lo que no sirve y no pasa al siguiente ser vivo',
        (tester) async {
          final actividad = catalogo.actividades.firstWhere(
            (a) => a.id == 'ecosistemas',
          );
          final nivel = actividad.ecosistema!.niveles.first;
          final hierba = nivel.visitas.first;
          await abrir(tester, EcosistemaPage(actividad: actividad), brillo);
          await _tocar(tester, 'nivel-facil');
          expect(find.text(hierba.llegada), findsOneWidget);
          await _tocar(tester, 'recurso-piedra');
          final piedra = nivel.recursos.firstWhere((r) => r.id == 'piedra');
          expect(find.text(piedra.mal), findsOneWidget);
          await _tocar(tester, 'recurso-${hierba.necesidades.first.recurso}');
          expect(
            find.text(hierba.necesidades.first.bien),
            findsOneWidget,
            reason: 'Con una necesidad cubierta aún falta la otra',
          );
          expect(find.text(nivel.visitas[1].llegada), findsNothing);
          await _tocar(tester, 'recurso-${hierba.necesidades.last.recurso}');
          expect(find.text(nivel.visitas[1].llegada), findsOneWidget);
        },
      );

      testWidgets(
        'rescate confirma el mismo residuo y no evalúa dos contenedores',
        (tester) async {
          final actividad = catalogo.actividades.firstWhere(
            (a) => a.id == 'cuida-reserva',
          );
          final nivel = actividad.rescate!.niveles[1];
          await abrir(tester, RescatePage(actividad: actividad), brillo);
          await _tocar(tester, 'nivel-medio');
          final contenedor = find.byKey(
            Key('contenedor-${nivel.residuos.first.contenedor}'),
          );
          await tester.tap(contenedor);
          await tester.tap(contenedor);
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 400));
          expect(
            find.byKey(ValueKey('residuo-${nivel.residuos.first.id}')),
            findsOneWidget,
          );
          expect(
            find.byKey(ValueKey('residuo-${nivel.residuos[1].id}')),
            findsNothing,
          );
          expect(progreso.semillas, 1);
          await tester.pumpAndSettle();
          expect(
            find.byKey(ValueKey('residuo-${nivel.residuos[1].id}')),
            findsOneWidget,
          );
        },
      );

      testWidgets(
        'adivinanza pasa sola al animal siguiente sin volver a puntuar',
        (tester) async {
          final actividad = catalogo.actividades.firstWhere(
            (a) => a.id == 'quien-soy',
          );
          final nivel = actividad.adivinanza!.niveles.first;
          await abrir(tester, AdivinanzaPage(actividad: actividad), brillo);
          await _tocar(tester, 'nivel-facil');
          final respuesta = find.byKey(
            Key('adivina-${nivel.rondas.first.respuesta}'),
          );
          await tester.tap(respuesta);
          await tester.tap(respuesta);
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 400));
          expect(find.text(nivel.rondas.first.pistas.first), findsOneWidget);
          expect(find.byKey(const Key('continuar-paso')), findsNothing);
          await tester.pumpAndSettle();
          expect(find.byKey(const Key('continuar-paso')), findsNothing);
          expect(find.text(nivel.rondas[1].pistas.first), findsOneWidget);
          final semillas = progreso.semillas;
          await tester.pump(const Duration(seconds: 20));
          expect(progreso.semillas, semillas);
        },
      );

      testWidgets(
        'diario conserva la explicación y un guardado lento o fallido no duplica semillas',
        (tester) async {
          final bloqueo = Completer<void>();
          final prefs = PreferenciasControladas()..bloqueo = bloqueo;
          progreso = Progreso(prefs, {});
          final fecha = DateTime(2026, 11, 16);
          final mision = ExpedicionDiariaPage.generarMisionDelDia(fecha);
          await abrir(
            tester,
            ExpedicionDiariaPage(progreso: progreso, fechaReferencia: fecha),
            brillo,
          );
          await _tocar(tester, 'dificultad-reto-facil');
          final respuesta = find.byKey(
            Key('opcion-expedicion-${mision.first.indiceCorrecto}'),
          );
          await tester.ensureVisible(respuesta);
          await tester.pump();
          await tester.tap(respuesta);
          await tester.tap(respuesta);
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 400));
          expect(find.text(mision.first.pregunta), findsOneWidget);
          expect(find.text(mision[1].pregunta), findsNothing);
          expect(progreso.semillas, 1);
          expect(find.text(mision.first.explicacion), findsOneWidget);
          await tester.pumpAndSettle();
          // Pasa sola a la siguiente y lo aprendido sigue a la vista.
          expect(find.byKey(const Key('continuar-paso')), findsNothing);
          expect(find.text(mision[1].pregunta), findsOneWidget);
          expect(find.byKey(const Key('explicacion-anterior')), findsOneWidget);
          for (final pregunta in mision.skip(1)) {
            await _resolverPasoDiario(tester, pregunta);
          }
          expect(find.byType(FinJuego), findsOneWidget);
          expect(
            tester
                .widget<FilledButton>(find.byKey(const Key('fin-volver')))
                .onPressed,
            isNull,
          );
          final total = progreso.semillas;
          // 8 del nivel + 8 de la pregunta sorpresa + 12 de los cinco pasos.
          expect(total, 28);
          prefs.fallar = true;
          bloqueo.complete();
          await tester.pumpAndSettle();
          expect(find.byKey(const Key('fin-guardar')), findsOneWidget);
          prefs.fallar = false;
          await _tocar(tester, 'fin-guardar');
          expect(progreso.expedicionHoyHecha(fecha), isTrue);
          expect(progreso.semillas, total);
          expect(find.byKey(const Key('fin-repetir')), findsNothing);
          expect(find.byKey(const Key('fin-nivel')), findsNothing);
        },
      );

      testWidgets(
        'reabrir un diario cuyo guardado falló recupera solo el cierre',
        (tester) async {
          final prefs = PreferenciasControladas()..falloEnClave = 'hechos';
          progreso = Progreso(prefs, {});
          final fecha = DateTime(2026, 11, 16);
          final mision = ExpedicionDiariaPage.generarMisionDelDia(fecha);
          await abrir(
            tester,
            ExpedicionDiariaPage(progreso: progreso, fechaReferencia: fecha),
            brillo,
          );
          await _tocar(tester, 'dificultad-reto-facil');
          for (final pregunta in mision) {
            await _resolverPasoDiario(tester, pregunta);
          }
          expect(progreso.expedicionHoyHecha(fecha), isFalse);
          final total = progreso.semillas;
          await tester.binding.handlePopRoute();
          await tester.pumpAndSettle();
          prefs.falloEnClave = null;
          await _tocar(tester, 'abrir');
          expect(find.byType(FinJuego), findsOneWidget);
          expect(find.byType(AnimacionAcierto), findsNothing);
          expect(find.byKey(const Key('dificultad-reto-facil')), findsNothing);
          expect(progreso.semillas, total);
          expect(progreso.expedicionHoyHecha(fecha), isTrue);
        },
      );

      for (final id in ['hogar', 'herbario']) {
        testWidgets(
          '$id: salir en la victoria cancela el efecto, pero conserva el guardado aceptado',
          (tester) async {
            final prefs = PreferenciasControladas();
            progreso = Progreso(prefs, {});
            final actividad = catalogo.actividades.firstWhere(
              (a) => a.id == id,
            );
            await abrir(tester, _pagina(actividad), brillo);
            await _tocar(tester, 'nivel-facil');
            late String ultimaAccion;
            if (id == 'hogar') {
              final retos = actividad.nivelesLugar.first.retos;
              for (final reto in retos.take(retos.length - 1)) {
                await _tocar(tester, 'sitio-${reto.respuesta}');
              }
              ultimaAccion = 'sitio-${retos.last.respuesta}';
            } else {
              final nivel = actividad.herbario!.niveles.first;
              for (var i = 0; i < nivel.retos.length; i++) {
                // Los retos salen barajados: se mira cuál está a la vista.
                final reto = nivel.retos.whereType<RetoPrueba>().firstWhere(
                  (r) => find.byKey(Key('reto-${r.id}')).evaluate().isNotEmpty,
                );
                await _tocar(tester, 'pieza-${reto.eleccion.respuesta}');
                await _tocar(tester, 'probar');
              }
              ultimaAccion = 'final-herbario-${nivel.pregunta.respuesta}';
              await tester.ensureVisible(find.byKey(Key(ultimaAccion)));
              await tester.pumpAndSettle();
            }
            final bloqueo = Completer<void>();
            prefs.bloqueo = bloqueo;
            await tester.tap(find.byKey(Key(ultimaAccion)));
            await tester.pump();
            await tester.pump(const Duration(milliseconds: 400));
            expect(find.byKey(const Key('check-acierto')), findsOneWidget);
            await tester.binding.handlePopRoute();
            await tester.pumpAndSettle();
            expect(find.text('Mapa de prueba'), findsOneWidget);
            bloqueo.complete();
            await tester.pumpAndSettle();
            expect(progreso.nivelJuegoHecho(actividad, 'facil'), isTrue);
            expect(find.byType(FinJuego), findsNothing);
            expect(find.byKey(const Key('check-acierto')), findsNothing);
            expect(tester.takeException(), isNull);
          },
        );
      }

      testWidgets(
        'reto diario: el curso marca el nivel, ordenar da pista sin perder lo colocado y la sorpresa paga doble',
        (tester) async {
          SharedPreferences.setMockInitialValues({
            'sonido': false,
            'vibracion': false,
            'perfil/curso': 4,
          });
          progreso = await Progreso.abrir();
          final fecha = DateTime(2026, 11, 16);
          final mision = ExpedicionDiariaPage.generarMisionDelDia(
            fecha,
            'medio',
          );
          final pasoOrdenar = mision.indexWhere(
            (p) => p.tipo == FormatoRetoDiario.ordenar,
          );
          expect(pasoOrdenar, isNot(-1));
          await abrir(
            tester,
            ExpedicionDiariaPage(progreso: progreso, fechaReferencia: fecha),
            brillo,
          );
          expect(find.byKey(const Key('tema-del-dia')), findsOneWidget);
          await _tocar(tester, 'empezar-reto-recomendado');
          expect(find.text('Reto 1 / 5'), findsOneWidget);
          for (var paso = 0; paso < mision.length; paso++) {
            final pregunta = mision[paso];
            if (paso == pasoOrdenar) {
              final orden = pregunta.ordenCorrecto;
              await tester.ensureVisible(
                find.byKey(Key('opcion-expedicion-${orden[0]}')),
              );
              await _tocar(tester, 'opcion-expedicion-${orden[0]}');
              await tester.ensureVisible(
                find.byKey(Key('opcion-expedicion-${orden[2]}')),
              );
              await _tocar(tester, 'opcion-expedicion-${orden[2]}');
              expect(
                find.text('¡Casi! Esa no va ahora. Piensa qué pasa antes.'),
                findsOneWidget,
              );
              expect(find.text('1'), findsOneWidget);
              for (final i in orden.skip(1)) {
                await tester.ensureVisible(
                  find.byKey(Key('opcion-expedicion-$i')),
                );
                await _tocar(tester, 'opcion-expedicion-$i');
              }
            } else {
              if (pregunta.sorpresa) {
                expect(
                  find.byKey(const Key('pregunta-sorpresa')),
                  findsOneWidget,
                );
              }
              await _resolverPasoDiario(tester, pregunta);
            }
          }
          expect(find.byType(FinJuego), findsOneWidget);
          expect(find.byKey(const Key('sorpresa-acertada')), findsOneWidget);
          expect(progreso.dificultadExpedicionHoy(fecha), 'medio');
          expect(progreso.aciertosExpedicionHoy(fecha), 4);
        },
      );

      for (final dificultad in ['facil', 'medio', 'dificil']) {
        testWidgets(
          'reto diario $dificultad: cierre sin repetir una misión ya guardada',
          (tester) async {
            final fecha = DateTime(2026, 10, 28);
            await abrir(
              tester,
              ExpedicionDiariaPage(progreso: progreso, fechaReferencia: fecha),
              brillo,
            );
            await _tocar(tester, 'dificultad-reto-$dificultad');
            for (final pregunta in ExpedicionDiariaPage.generarMisionDelDia(
              fecha,
              dificultad,
            )) {
              await _resolverPasoDiario(tester, pregunta);
              expect(find.byKey(const Key('continuar-paso')), findsNothing);
            }
            expect(find.byType(FinJuego), findsOneWidget);
            expect(find.byKey(const Key('fin-repetir')), findsNothing);
            expect(find.byKey(const Key('fin-nivel')), findsNothing);
            expect(progreso.expedicionHoyHecha(fecha), isTrue);
            if (dificultad == 'facil') {
              await _tocar(tester, 'fin-extra');
              expect(
                find.byKey(const Key('cerrar-armario-natu')),
                findsOneWidget,
              );
              await _tocar(tester, 'cerrar-armario-natu');
              expect(find.byType(FinJuego), findsOneWidget);
              await _tocar(tester, 'fin-volver');
              await _tocar(tester, 'abrir');
            } else {
              final semillas = progreso.semillas;
              await _tocar(tester, 'fin-volver');
              expect(find.text('Mapa de prueba'), findsOneWidget);
              await _tocar(tester, 'abrir');
              expect(find.byType(FinJuego), findsNothing);
              expect(
                find.byKey(Key('dificultad-reto-$dificultad')),
                findsNothing,
              );
              expect(progreso.semillas, semillas);
            }
            expect(
              find.byKey(const Key('expedicion-completada')),
              findsOneWidget,
            );
            expect(tester.takeException(), isNull);
          },
        );
      }
    });
  }

  // Juegos de Aula: los crea el profesor desde el panel con plantillas.
  for (final brillo in Brightness.values) {
    group('aula ${brillo.name}', () {
      late PreferenciasControladas prefs;
      late Perfiles perfiles;
      late Aula aula;
      late RepositorioAulaFalso repositorio;

      setUp(() {
        prefs = PreferenciasControladas();
        progreso = Progreso(prefs, {});
        perfiles = Perfiles.leer(prefs);
        repositorio = RepositorioAulaFalso();
        aula = Aula(repositorio: repositorio, perfiles: perfiles, prefs: prefs);
      });

      Widget pagina(JuegoAula juego, {bool vistaPrevia = false}) =>
          PerfilesScope(
            perfiles: perfiles,
            child: AulaScope(
              aula: aula,
              child: JuegoAulaPage(juego: juego, vistaPrevia: vistaPrevia),
            ),
          );

      Future<void> responderBien(WidgetTester tester, JuegoAula juego) async {
        for (final reto in juego.preguntas) {
          expect(find.byType(FinJuego), findsNothing);
          await resolverReto(tester, reto, (clave) => _tocar(tester, clave));
          if (reto.explicacion.isNotEmpty && reto != juego.preguntas.last) {
            await _tocar(tester, 'continuar-paso');
          }
        }
      }

      testWidgets(
        'opción múltiple: pista, explicación, cierre, repetir y volver',
        (tester) async {
          final juego = juegoDePrueba();
          await abrir(tester, pagina(juego), brillo);
          expect(
            find.text('¡Vamos a repasar los vertebrados!'),
            findsOneWidget,
          );

          // Un fallo no celebra ni avanza: enseña la pista del profesor.
          await _tocar(tester, 'opcion-aula-1');
          expect(find.byKey(const Key('check-acierto')), findsNothing);
          expect(
            find.text('Piensa en cuál respira por pulmones.'),
            findsOneWidget,
          );
          expect(find.text(juego.preguntas.first.enunciado), findsOneWidget);

          // El acierto espera a Continuar para que se lea la explicación.
          await _tocar(tester, 'opcion-aula-0');
          expect(
            find.text('El delfín respira aire y amamanta a sus crías.'),
            findsOneWidget,
          );
          expect(find.text(juego.preguntas.first.enunciado), findsOneWidget);
          await _tocar(tester, 'continuar-paso');
          await _tocar(tester, 'opcion-aula-1');
          expect(find.byType(FinJuego), findsNothing);
          await _tocar(tester, 'opcion-aula-0');

          expect(find.byType(FinJuego), findsOneWidget);
          expect(find.byKey(const Key('check-acierto')), findsNothing);
          await _tocar(tester, 'fin-opciones');
          expect(find.byKey(const Key('fin-repetir')), findsOneWidget);
          expect(find.byKey(const Key('fin-volver')), findsOneWidget);
          expect(find.byKey(const Key('fin-nivel')), findsNothing);
          expect(progreso.juegoAulaHecho(juego.id, juego.version), isTrue);
          final semillas = progreso.semillas;
          expect(semillas, greaterThan(0));
          expect(
            aula.pendientes(Perfiles.idPrincipal),
            isEmpty,
            reason: 'con conexión el resultado ya se ha enviado',
          );
          expect(repositorio.totalRecibidos, 1);
          final enviado = repositorio.recibidos.values.single.values.single;
          expect((enviado.aciertos, enviado.total), (2, 3));
          expect(enviado.respuestas, [false, true, true]);

          // Repetir se puede, pero las semillas solo se dan la primera vez.
          await _tocar(tester, 'fin-repetir');
          expect(find.byType(FinJuego), findsNothing);
          await responderBien(tester, juego);
          expect(find.byType(FinJuego), findsOneWidget);
          expect(progreso.semillas, semillas);
          expect(repositorio.totalRecibidos, 2);

          await _tocar(tester, 'fin-volver');
          expect(find.text('Mapa de prueba'), findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );

      testWidgets('una versión nueva del juego vuelve a dar semillas', (
        tester,
      ) async {
        final juego = juegoDePrueba();
        await progreso.marcarJuegoAula(juego.id, 1);
        await abrir(tester, pagina(juegoDePrueba(version: 2)), brillo);
        await responderBien(tester, juego);
        expect(progreso.semillas, greaterThan(0));
        expect(progreso.juegoAulaHecho(juego.id, 2), isTrue);
      });

      testWidgets('verdadero o falso se cierra igual', (tester) async {
        final juego = juegoDePrueba(plantilla: PlantillaAula.verdaderoFalso);
        await abrir(tester, pagina(juego), brillo);
        expect(find.text('Verdadero'), findsOneWidget);
        await responderBien(tester, juego);
        expect(find.byType(FinJuego), findsOneWidget);
        expect(progreso.juegoAulaHecho(juego.id, juego.version), isTrue);
      });

      testWidgets('sin conexión el resultado espera y se envía una sola vez', (
        tester,
      ) async {
        repositorio.sinConexion = true;
        final juego = juegoDePrueba();
        await abrir(tester, pagina(juego), brillo);
        await responderBien(tester, juego);
        expect(find.byType(FinJuego), findsOneWidget);
        expect(aula.pendientes(Perfiles.idPrincipal), hasLength(1));
        expect(repositorio.totalRecibidos, 0);

        repositorio.sinConexion = false;
        await tester.runAsync(aula.enviarPendientes);
        await tester.runAsync(aula.enviarPendientes);
        expect(aula.pendientes(Perfiles.idPrincipal), isEmpty);
        expect(repositorio.totalRecibidos, 1);
        expect(repositorio.perfilesCreados, hasLength(1));
      });

      testWidgets(
        'un guardado fallido se reintenta sin duplicar semillas ni resultados',
        (tester) async {
          final juego = juegoDePrueba();
          await abrir(tester, pagina(juego), brillo);
          prefs.falloEnClave = 'aula/pendientes';
          await responderBien(tester, juego);
          expect(find.byKey(const Key('fin-guardar')), findsOneWidget);
          final semillas = progreso.semillas;
          prefs.falloEnClave = null;
          await _tocar(tester, 'fin-guardar');
          expect(find.byKey(const Key('fin-guardar')), findsNothing);
          expect(progreso.semillas, semillas);
          await tester.runAsync(aula.enviarPendientes);
          expect(repositorio.totalRecibidos, 1);
        },
      );

      testWidgets('la vista previa del panel no guarda ni da semillas', (
        tester,
      ) async {
        final juego = juegoDePrueba();
        await abrir(tester, pagina(juego, vistaPrevia: true), brillo);
        await responderBien(tester, juego);
        expect(find.byType(FinJuego), findsOneWidget);
        expect(progreso.semillas, 0);
        expect(progreso.juegoAulaHecho(juego.id, juego.version), isFalse);
        expect(repositorio.totalRecibidos, 0);
        expect(find.text('Volver al editor'), findsOneWidget);
      });

      testWidgets(
        'un juego con los 10 tipos de reto se juega entero y se cierra',
        (tester) async {
          await tester.binding.setSurfaceSize(const Size(430, 1400));
          final juego = juegoConTodosLosTipos();
          await abrir(tester, pagina(juego), brillo);
          await tester.binding.setSurfaceSize(const Size(430, 1400));
          await tester.pumpAndSettle();
          expect(find.byKey(const Key('lectura-texto')), findsOneWidget);
          await responderBien(tester, juego);

          expect(find.byType(FinJuego), findsOneWidget);
          expect(find.byKey(const Key('check-acierto')), findsNothing);
          expect(progreso.juegoAulaHecho(juego.id, juego.version), isTrue);
          final enviado = repositorio.recibidos.values.single.values.single;
          expect(
            (enviado.aciertos, enviado.total),
            (9, 9),
            reason: 'la tarjeta para leer no se puntúa',
          );
          expect(tester.takeException(), isNull);
        },
      );

      testWidgets(
        'los fallos en ordenar, número y parejas dan pista sin avanzar',
        (tester) async {
          await tester.binding.setSurfaceSize(const Size(430, 1400));
          const juego = JuegoAula(
            id: 'fallos',
            titulo: 'Fallos',
            plantilla: PlantillaAula.libre,
            version: 1,
            cursos: [3],
            preguntas: [
              OrdenarAula(
                enunciado: 'Ciclo de la rana',
                pasos: [
                  OpcionAula(texto: 'Huevo'),
                  OpcionAula(texto: 'Renacuajo'),
                  OpcionAula(texto: 'Rana'),
                ],
                pista: 'Empieza por el huevo.',
              ),
              NumeroAula(enunciado: '¿Patas de una araña?', respuesta: 8),
              ParejasAula(
                enunciado: 'Une',
                parejas: [
                  (OpcionAula(texto: 'Vaca'), OpcionAula(texto: 'Hierba')),
                  (OpcionAula(texto: 'León'), OpcionAula(texto: 'Carne')),
                ],
              ),
            ],
          );
          await abrir(tester, pagina(juego), brillo);
          await tester.binding.setSurfaceSize(const Size(430, 1400));
          await tester.pumpAndSettle();

          // Ordenar al revés: pista, sin check ni avance.
          for (final i in [2, 1, 0]) {
            await _tocar(tester, 'ordenar-paso-$i');
          }
          await _tocar(tester, 'comprobar-aula');
          expect(find.text('Empieza por el huevo.'), findsOneWidget);
          expect(find.byKey(const Key('check-acierto')), findsNothing);
          expect(find.text('Ciclo de la rana'), findsOneWidget);
          await _tocar(tester, 'ordenado-0');
          await resolverReto(
            tester,
            juego.preguntas[0],
            (c) => _tocar(tester, c),
          );

          // Número equivocado y luego el bueno.
          await _tocar(tester, 'numero-tecla-6');
          await _tocar(tester, 'comprobar-aula');
          expect(find.byKey(const Key('pista-aula')), findsOneWidget);
          await _tocar(tester, 'numero-borrar');
          await resolverReto(
            tester,
            juego.preguntas[1],
            (c) => _tocar(tester, c),
          );

          // Pareja equivocada.
          await _tocar(tester, 'pareja-a-0');
          await _tocar(tester, 'pareja-b-1');
          expect(find.byKey(const Key('pista-aula')), findsOneWidget);
          expect(find.byType(FinJuego), findsNothing);
          await resolverReto(
            tester,
            juego.preguntas[2],
            (c) => _tocar(tester, c),
          );

          expect(find.byType(FinJuego), findsOneWidget);
          final enviado = repositorio.recibidos.values.single.values.single;
          expect(enviado.respuestas, [false, false, false]);
          expect(tester.takeException(), isNull);
        },
      );
    });
  }
}
