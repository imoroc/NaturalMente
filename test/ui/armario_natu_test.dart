import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/datos/progreso.dart';
import 'package:naturalmente/modelo/objeto_natu.dart';
import 'package:naturalmente/reglas/sobre_natu.dart';
import 'package:naturalmente/ui/armario_natu/armario_pestanas.dart';
import 'package:naturalmente/ui/dibujos.dart';
import 'package:naturalmente/ui/expedicion_diaria.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<Progreso> _abrirArmario(WidgetTester tester, {int semillas = 0}) async {
  // Pantalla alta: así la tienda entera cabe sin tener que desplazarse.
  await tester.binding.setSurfaceSize(const Size(430, 1800));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  SharedPreferences.setMockInitialValues({});
  final progreso = await Progreso.abrir();
  if (semillas > 0) await progreso.sumarSemillas(semillas);
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('es')],
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            key: const Key('abrir-armario-prueba'),
            onPressed: () => mostrarArmarioNatu(context, progreso),
            child: const Text('abrir'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.byKey(const Key('abrir-armario-prueba')));
  await tester.pumpAndSettle();
  return progreso;
}

Future<void> _tocar(WidgetTester tester, String clave) async {
  final buscado = find.byKey(Key(clave));
  final vista = find.byKey(const Key('vista-desbloquear-natu'));
  if (buscado.evaluate().isEmpty && vista.evaluate().isNotEmpty) {
    // La lista construye solo lo que se ve: hay que bajar hasta el objeto.
    await tester.scrollUntilVisible(
      buscado,
      120,
      scrollable: find
          .descendant(of: vista, matching: find.byType(Scrollable))
          .first,
    );
  }
  await tester.ensureVisible(buscado);
  await tester.pumpAndSettle();
  await tester.tap(buscado);
  await tester.pumpAndSettle();
}

/// Acciona una tarjeta de la lista sin depender de dónde queda en pantalla.
Future<void> _tocarTarjeta(WidgetTester tester, String clave) async {
  final tarjeta = find.byKey(Key(clave));
  final vista = find.byKey(const Key('vista-desbloquear-natu'));
  if (tarjeta.evaluate().isEmpty && vista.evaluate().isNotEmpty) {
    // La lista construye solo lo que se ve: hay que bajar hasta la tarjeta.
    await tester.scrollUntilVisible(
      tarjeta,
      120,
      scrollable: find
          .descendant(of: vista, matching: find.byType(Scrollable))
          .first,
    );
  }
  expect(tarjeta, findsOneWidget);
  final tinta = find.descendant(of: tarjeta, matching: find.byType(InkWell));
  tester.widget<InkWell>(tinta.first).onTap!();
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('el retrato cambia de pose sin mover los controles', (
    tester,
  ) async {
    final progreso = await _abrirArmario(tester);
    final pose = find.text('Celebración');
    final origen = tester.getCenter(pose);
    await tester.tap(pose);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 70));
    final retrato = find.byKey(const ValueKey(('feliz', 'ninguno')));
    final ancho =
        tester.getTopRight(retrato).dx - tester.getTopLeft(retrato).dx;
    expect(ancho, lessThan(tester.getSize(retrato).width));
    await tester.pumpAndSettle();
    expect(tester.widget<DibujoMascota>(retrato).gesto, progreso.poseEquipada);
    expect(tester.getCenter(pose).dy, origen.dy);
    expect(find.byKey(const ValueKey(('hola', 'ninguno'))), findsNothing);
  });

  testWidgets('el armario abre en Desbloquear y cambia a Colección', (
    tester,
  ) async {
    await _abrirArmario(tester);
    expect(find.byKey(const Key('vista-desbloquear-natu')), findsOneWidget);
    expect(find.byKey(const Key('vista-coleccion-natu')), findsNothing);
    await _tocar(tester, 'armario-pestana-coleccion');
    expect(find.byKey(const Key('vista-coleccion-natu')), findsOneWidget);
    expect(find.byKey(const Key('contador-coleccion-natu')), findsOneWidget);
    await _tocar(tester, 'armario-pestana-desbloquear');
    expect(find.byKey(const Key('vista-desbloquear-natu')), findsOneWidget);
    await _tocar(tester, 'cerrar-armario-natu');
    expect(tester.takeException(), isNull);
  });

  testWidgets('sin semillas no se puede abrir el sobre', (tester) async {
    await _abrirArmario(tester);
    final boton = tester.widget<FilledButton>(
      find.byKey(const Key('abrir-sobre-natu')),
    );
    expect(boton.onPressed, isNull);
  });

  testWidgets('el aviso del sobre se puede cancelar sin gastar', (
    tester,
  ) async {
    final progreso = await _abrirArmario(tester, semillas: 500);
    await _tocar(tester, 'abrir-sobre-natu');
    expect(find.byKey(const Key('confirmar-sobre')), findsOneWidget);
    await _tocar(tester, 'cancelar-sobre');
    expect(progreso.semillas, 500);
    expect(progreso.clavesObjetosNatu, isEmpty);
  });

  testWidgets('abrir un sobre cobra, enseña los premios y los guarda', (
    tester,
  ) async {
    final progreso = await _abrirArmario(tester, semillas: 500);
    await _tocar(tester, 'abrir-sobre-natu');
    await _tocar(tester, 'confirmar-sobre');
    await tester.pumpAndSettle(const Duration(seconds: 1));
    // El sobre ya está cobrado y guardado antes de la animación.
    expect(progreso.clavesObjetosNatu, isNotEmpty);
    expect(find.byKey(const Key('abrir-paquete-natu')), findsOneWidget);
    await _tocar(tester, 'abrir-paquete-natu');
    await tester.pumpAndSettle(const Duration(seconds: 1));
    for (var i = 0; i < 5; i++) {
      if (find.byKey(const Key('terminar-sobre-natu')).evaluate().isNotEmpty) {
        break;
      }
      await _tocar(tester, 'objeto-natu-siguiente');
    }
    expect(find.byKey(const Key('terminar-sobre-natu')), findsOneWidget);
    expect(
      progreso.semillas,
      greaterThanOrEqualTo(500 - configSobreNatu.precio),
    );
    await _tocar(tester, 'terminar-sobre-natu');
    expect(find.byKey(const Key('abrir-sobre-natu')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('comprar un accesorio pide confirmación', (tester) async {
    final progreso = await _abrirArmario(tester, semillas: 500);
    expect(progreso.trajeDesbloqueado('explorador'), isFalse);
    await _tocarTarjeta(tester, 'tienda-natu-explorador');
    expect(find.byKey(const Key('confirmar-compra')), findsOneWidget);
    await _tocar(tester, 'cancelar-compra');
    expect(progreso.trajeDesbloqueado('explorador'), isFalse);
    await _tocarTarjeta(tester, 'tienda-natu-explorador');
    await _tocar(tester, 'confirmar-compra');
    expect(progreso.trajeDesbloqueado('explorador'), isTrue);
    expect(progreso.semillas, lessThan(500));
  });

  Future<void> abrirAviso(
    WidgetTester tester, {
    required int sinLegendario,
    required List<ObjetoNatu> catalogo,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [Locale('es')],
        home: Scaffold(
          body: SingleChildScrollView(
            child: AvisoSobreNatu(
              config: configSobreNatu,
              sobresSinLegendario: sinLegendario,
              catalogo: catalogo,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  const legendario = ObjetoNatu(
    id: 'prueba',
    tipo: TipoObjetoNatu.disfraz,
    rareza: RarezaNatu.legendario,
  );
  const comun = ObjetoNatu(
    id: 'otro',
    tipo: TipoObjetoNatu.disfraz,
    rareza: RarezaNatu.comun,
  );

  testWidgets('el aviso del sobre cuenta los sobres de la garantía', (
    tester,
  ) async {
    await abrirAviso(
      tester,
      sinLegendario: 4,
      catalogo: const [legendario, comun],
    );
    final contador = find.byKey(const Key('contador-garantia-sobre'));
    expect(tester.widget<Text>(contador).data, 'Sobre 5 de 12');
    expect(find.textContaining('el sobre 12 lo trae seguro'), findsOneWidget);
  });

  testWidgets('el aviso anuncia el legendario seguro en el último sobre', (
    tester,
  ) async {
    await abrirAviso(
      tester,
      sinLegendario: 11,
      catalogo: const [legendario, comun],
    );
    final contador = find.byKey(const Key('contador-garantia-sobre'));
    expect(tester.widget<Text>(contador).data, 'Sobre 12 de 12');
    expect(find.text('Este sobre trae un legendario seguro.'), findsOneWidget);
  });

  testWidgets('el aviso no habla de la garantía si no hay legendarios', (
    tester,
  ) async {
    await abrirAviso(tester, sinLegendario: 6, catalogo: const [comun]);
    expect(find.byKey(const Key('contador-garantia-sobre')), findsNothing);
  });
}
