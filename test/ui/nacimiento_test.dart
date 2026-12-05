import 'dart:convert';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:naturalmente/datos/alcance.dart';
import 'package:naturalmente/datos/catalogo.dart';
import 'package:naturalmente/datos/progreso.dart';
import 'package:naturalmente/idiomas/idioma.dart';
import 'package:naturalmente/main.dart';
import 'package:naturalmente/modelo/actividad.dart';
import 'package:naturalmente/ui/nacimiento.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'soporte_cierre.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Catalogo catalogo;
  late Progreso progreso;
  late Actividad actividad;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    catalogo = Catalogo.desdeTexto(
      File('content/catalog.json').readAsStringSync(),
    );
    progreso = await Progreso.abrir();
    actividad = catalogo.actividades.firstWhere((a) => a.id == 'nacimiento');
  });

  Future<void> abrir(
    WidgetTester tester, {
    double escala = 1,
    String idioma = 'es',
  }) async {
    final traducciones = (jsonDecode(
      File('content/en.json').readAsStringSync(),
    ) as Map).cast<String, String>();
    SharedPreferences.setMockInitialValues({'idioma': idioma});
    final preferencias = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      IdiomaScope(
        idioma: Idioma(preferencias, traducciones),
        child: Alcance(
          catalogo: catalogo,
          progreso: progreso,
          child: MaterialApp(
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(escala)),
              child: child!,
            ),
            home: NacimientoPage(actividad: actividad),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tocar(WidgetTester tester, String key) async {
  await seguirExplorando(tester);
    final finder = find.byKey(Key(key));
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    // Con el texto ampliado una tarjeta puede ser más alta que la pantalla:
    // se toca su parte visible, como haría el niño.
    final rect = tester.getRect(finder);
    final alto = tester.getSize(find.byType(Scaffold).first).height;
    if (rect.center.dy > alto) {
      await tester.tapAt(rect.topLeft + const Offset(24, 24));
    } else {
      await tester.tap(finder);
    }
    await tester.pumpAndSettle();
  }

  Future<void> ordenarCiclo(WidgetTester tester, List<String> pasos) async {
    for (final paso in pasos) {
      await tocar(tester, 'paso-$paso');
    }
    await tocar(tester, 'comprobar-ciclo');
  }

  Future<void> emparejar(WidgetTester tester) async {
    final nivel = actividad.nacimiento!.niveles[1];
    for (final pareja in nivel.parejas) {
      await tocar(tester, 'cria-${pareja.id}');
      await tocar(tester, 'adulto-${pareja.adulto.id}');
    }
  }

  Future<void> resolverDificil(WidgetTester tester) async {
    final nivel = actividad.nacimiento!.niveles[2];
    for (final d in nivel.desarrollos) {
      await tocar(tester, 'tipo-${d.id}-${d.tipo}');
    }
    for (final ser in nivel.seres) {
      await tocar(tester, 'animal-${ser.id}');
      await tocar(tester, 'nido-${ser.respuesta}');
    }
  }

  testWidgets('el juego se abre desde La reserva con sus tres niveles', (
    tester,
  ) async {
    await tester.pumpWidget(const NaturalmenteApp(conBienvenida: false));
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 50));
      if (find.byKey(const Key('zona-reserva')).evaluate().isNotEmpty) break;
    }
    await tocar(tester, 'zona-reserva');
    expect(find.text('¿Huevo o barriga?'), findsOneWidget);
    await tocar(tester, 'juego-nacimiento');
    for (final nivel in ['facil', 'medio', 'dificil']) {
      expect(find.byKey(Key('nivel-$nivel')), findsOneWidget);
    }
    expect(find.text('Cromo: Huevo o barriga'), findsOneWidget);
  });

  testWidgets('Fácil: se falla sin castigo, se consulta y se guarda', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 740));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await abrir(tester);
    await tocar(tester, 'nivel-facil');
    expect(find.text('Animales colocados: 0 de 6'), findsOneWidget);

    await tocar(tester, 'nido-huevo');
    expect(find.text('Elige primero un animal.'), findsOneWidget);

    await tocar(tester, 'animal-delfin');
    expect(
      find.text('Seleccionado: El delfín. Toca cómo nace.'),
      findsOneWidget,
    );
    await tocar(tester, 'nido-huevo');
    expect(find.textContaining('no es un pez'), findsOneWidget);
    expect(find.byIcon(Icons.replay_rounded), findsOneWidget);
    await tocar(tester, 'nido-huevo');
    expect(find.textContaining('respira aire'), findsOneWidget);
    await tocar(tester, 'nido-barriga');
    expect(find.text('Animales colocados: 1 de 6'), findsOneWidget);
    expect(find.byKey(const Key('animal-delfin')), findsNothing);

    await tocar(tester, 'colocado-delfin');
    expect(find.text('CUADERNO DE NATU'), findsOneWidget);
    expect(find.textContaining('cola por delante'), findsOneWidget);
    await tocar(tester, 'cerrar-curiosidad');

    final nacimiento = actividad.nacimiento!;
    for (final id in nacimiento.niveles.first.animales) {
      if (id == 'delfin') continue;
      await tocar(tester, 'animal-$id');
      await tocar(tester, 'nido-${nacimiento.animal(id).respuesta}');
    }
    await omitirSobreSiAparece(tester);
    expect(find.byKey(const Key('nacimiento-completo')), findsOneWidget);
    expect(progreso.nivelJuegoHecho(actividad, 'facil'), isTrue);
    expect(progreso.fichaDesbloqueada('huevo'), isTrue);
    expect(progreso.fichaDesbloqueada('renacuajo'), isFalse);
    expect(progreso.medallaConseguida(catalogo.actividades), isFalse);

    await tocar(tester, 'nacimiento-otra-vez');
    expect(find.text('Animales colocados: 0 de 6'), findsOneWidget);
    await tocar(tester, 'nacimiento-cambiar-nivel');
    expect(find.text('✓ Nivel superado'), findsOneWidget);
  });

  testWidgets('Fácil: un animal también se lleva arrastrándolo', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await abrir(tester);
    await tocar(tester, 'nivel-facil');
    final animal = find.byKey(const Key('animal-pinguino'));
    final nido = find.byKey(const Key('nido-huevo'));
    final inicio = tester.getCenter(animal);
    final gesto = await tester.startGesture(inicio);
    await gesto.moveTo(inicio + const Offset(0, -20));
    await tester.pump();
    await gesto.moveTo(tester.getCenter(nido));
    await tester.pump();
    await gesto.up();
    await tester.pumpAndSettle();
    expect(find.text('Animales colocados: 1 de 6'), findsOneWidget);
    expect(find.byKey(const Key('colocado-pinguino')), findsOneWidget);
  });

  testWidgets('Medio: empareja crías, descubre quién cambia y ordena el ciclo', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 740));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await abrir(tester);
    await tocar(tester, 'nivel-medio');
    expect(find.text('Parejas: 0 de 4'), findsOneWidget);

    // Tocar un adulto sin cría elegida solo avisa.
    await tocar(tester, 'adulto-gallina');
    expect(find.text('Elige primero una cría.'), findsOneWidget);

    await tocar(tester, 'cria-pollito');
    await tocar(tester, 'adulto-perro');
    expect(find.textContaining('pico y plumas'), findsOneWidget);
    expect(find.text('Parejas: 0 de 4'), findsOneWidget);
    await tocar(tester, 'adulto-gallina');
    expect(find.text('Parejas: 1 de 4'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('columna-se-parece')),
        matching: find.byKey(const Key('pareja-pollito')),
      ),
      findsOneWidget,
    );

    // También se puede arrastrar la cría hasta su adulto.
    await tester.ensureVisible(find.byKey(const Key('cria-renacuajo')));
    await tester.pumpAndSettle();
    final gesto = await tester.startGesture(
      tester.getCenter(find.byKey(const Key('cria-renacuajo'))),
    );
    await tester.pump(const Duration(milliseconds: 50));
    await gesto.moveTo(tester.getCenter(find.byKey(const Key('adulto-rana'))));
    await tester.pump();
    await gesto.up();
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byKey(const Key('columna-cambia')),
        matching: find.byKey(const Key('pareja-renacuajo')),
      ),
      findsOneWidget,
    );

    await tocar(tester, 'cria-oruga');
    await tocar(tester, 'adulto-mariposa');
    await tocar(tester, 'cria-cachorro');
    await tocar(tester, 'adulto-perro');
    await seguirExplorando(tester);

    // Después, el ciclo de la rana.
    expect(find.text('Ciclo 1 de 1: La rana'), findsOneWidget);
    await tocar(tester, 'comprobar-ciclo');
    expect(find.textContaining('Faltan pasos'), findsOneWidget);
    await ordenarCiclo(tester, ['renacuajo', 'huevos-rana', 'ranita', 'rana']);
    expect(find.textContaining('muchos huevos blanditos'), findsOneWidget);
    await tocar(tester, 'hueco-0');
    await tocar(tester, 'hueco-1');
    expect(find.text('Pasos colocados: 2 de 4'), findsOneWidget);
    await tocar(tester, 'paso-huevos-rana');
    await tocar(tester, 'paso-renacuajo');
    await tocar(tester, 'comprobar-ciclo');
    expect(find.byKey(const Key('pregunta-rana')), findsOneWidget);
    await tocar(tester, 'respuesta-rana-arbol');
    expect(find.textContaining('Aún no tiene patas'), findsOneWidget);
    expect(progreso.nivelJuegoHecho(actividad, 'medio'), isFalse);
    await tocar(tester, 'respuesta-rana-agua');
    await omitirSobreSiAparece(tester);
    expect(find.byKey(const Key('nacimiento-completo')), findsOneWidget);
    expect(progreso.nivelJuegoHecho(actividad, 'medio'), isTrue);
    expect(progreso.fichaDesbloqueada('renacuajo'), isTrue);
    expect(progreso.fichaDesbloqueada('mariposa'), isFalse);
  });

  testWidgets('Difícil: tipos de desarrollo, tres grupos y el último cromo', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 740));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await abrir(tester);
    await tocar(tester, 'nivel-dificil');
    expect(find.text('Animal 1 de 3: La mariposa'), findsOneWidget);
    expect(find.byKey(const Key('etapas-mariposa')), findsOneWidget);
    expect(find.text('Pupa'), findsOneWidget);

    await tocar(tester, 'tipo-mariposa-directo');
    expect(find.textContaining('cambia por completo'), findsOneWidget);
    await tocar(tester, 'tipo-mariposa-completa');
    await seguirExplorando(tester);
    expect(find.text('Animal 2 de 3: El saltamontes'), findsOneWidget);
    // La mariposa queda a la vista para compararla, con su curiosidad.
    await tocar(tester, 'comparado-mariposa');
    expect(find.textContaining('escarabajos'), findsWidgets);
    await tocar(tester, 'cerrar-curiosidad');
    expect(find.text('Ninfa'), findsOneWidget);
    await tocar(tester, 'tipo-saltamontes-incompleta');
    await tocar(tester, 'tipo-gallina-directo');

    expect(find.text('¿Cómo nace cada animal?'), findsOneWidget);
    await tocar(tester, 'animal-serpiente');
    await tocar(tester, 'nido-huevo');
    expect(find.textContaining('Muchas serpientes ponen huevos'), findsOneWidget);
    await tocar(tester, 'nido-ovoviviparo');
    expect(find.text('Animales colocados: 1 de 6'), findsOneWidget);
    for (final ser in actividad.nacimiento!.niveles[2].seres) {
      if (ser.id == 'serpiente') continue;
      await tocar(tester, 'animal-${ser.id}');
      await tocar(tester, 'nido-${ser.respuesta}');
    }
    await omitirSobreSiAparece(tester);
    expect(find.byKey(const Key('nacimiento-completo')), findsOneWidget);
    expect(progreso.fichaDesbloqueada('mariposa'), isTrue);
    expect(progreso.nivelesSuperadosDe(actividad), 1);
  });

  testWidgets('se juega en inglés sin cambiar las respuestas', (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 740));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await abrir(tester, idioma: 'en');
    expect(find.text('Egg or tummy?'), findsOneWidget);
    await tocar(tester, 'nivel-facil');
    await tocar(tester, 'animal-camello');
    expect(
      find.text('Selected: The camel. Tap how it is born.'),
      findsOneWidget,
    );
    await tocar(tester, 'nido-huevo');
    expect(find.textContaining('it does not lay eggs'), findsOneWidget);
    await tocar(tester, 'nido-barriga');
    expect(find.text('Animals placed: 1 of 6'), findsOneWidget);
    await tocar(tester, 'nacimiento-cambiar-nivel');
    await tocar(tester, 'nivel-medio');
    expect(find.text('What will each baby animal become?'), findsOneWidget);
    expect(find.text('Pairs: 0 of 4'), findsOneWidget);
    expect(find.text('Chick'), findsOneWidget);
    await tocar(tester, 'nacimiento-cambiar-nivel');
    await tocar(tester, 'nivel-dificil');
    expect(find.text('Animal 1 of 3: The butterfly'), findsOneWidget);
    expect(find.text('Complete metamorphosis'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final size in [
    const Size(320, 568),
    const Size(700, 360),
    const Size(1024, 768),
  ]) {
    testWidgets('sin desbordamientos en $size con texto ampliado', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(size);
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await abrir(tester, escala: 2);
      expect(tester.takeException(), isNull);
      await tocar(tester, 'nivel-facil');
      await tocar(tester, 'animal-oso');
      await tocar(tester, 'nido-huevo');
      expect(tester.takeException(), isNull);
      await tocar(tester, 'nido-barriga');
      await tocar(tester, 'colocado-oso');
      expect(tester.takeException(), isNull);
      await tocar(tester, 'cerrar-curiosidad');
      await tocar(tester, 'nacimiento-cambiar-nivel');
      await tocar(tester, 'nivel-medio');
      await tocar(tester, 'cria-oruga');
      await tocar(tester, 'adulto-gallina');
      expect(tester.takeException(), isNull);
      await emparejar(tester);
      expect(tester.takeException(), isNull);
      await tocar(tester, 'nacimiento-cambiar-nivel');
      await tocar(tester, 'nivel-dificil');
      await resolverDificil(tester);
      await omitirSobreSiAparece(tester);
      expect(find.byKey(const Key('nacimiento-completo')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
