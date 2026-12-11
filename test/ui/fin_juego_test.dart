import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/idiomas/idioma.dart';
import 'package:naturalmente/ui/dibujos.dart';
import 'package:naturalmente/ui/feedback_acierto.dart';
import 'package:naturalmente/ui/fin_juego.dart';
import 'package:naturalmente/ui/tema.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _JuegoFinal extends StatefulWidget {
  const _JuegoFinal({required this.guardar});
  final Future<bool> Function() guardar;

  @override
  State<_JuegoFinal> createState() => _JuegoFinalState();
}

class _JuegoFinalState extends State<_JuegoFinal>
    with FeedbackAcierto<_JuegoFinal> {
  bool completo = false;
  int aciertos = 0;

  @override
  DatosFinJuego? construirFinJuego() => completo
      ? DatosFinJuego(
          actividad: 'Herbario desmontable',
          nivel: 'Fácil',
          resumen: Text('Aciertos: $aciertos'),
          onRepetir: () {
            ocultarAcierto();
            setState(() => completo = false);
          },
          onCambiarNivel: () {
            ocultarAcierto();
            setState(() => completo = false);
          },
          onVolver: () => Navigator.of(context).pop(),
        )
      : null;

  @override
  Widget construirPantalla(BuildContext context) => Scaffold(
    body: Column(
      children: [
        Text('Aciertos: $aciertos'),
        FilledButton(
          key: const Key('completar'),
          onPressed: completo
              ? null
              : () {
                  setState(() {
                    completo = true;
                    aciertos++;
                  });
                  mostrarAcierto(finalDeNivel: true);
                  registrarGuardadoFinal(widget.guardar);
                },
          child: const Text('Completar'),
        ),
        TextButton(
          key: const Key('reiniciar'),
          onPressed: () {
            ocultarAcierto();
            setState(() => completo = false);
          },
          child: const Text('Reiniciar'),
        ),
      ],
    ),
  );
}

void main() {
  for (final brillo in Brightness.values) {
    group(brillo.name, () {
      setUp(
        () => SharedPreferences.setMockInitialValues({
          'sonido': false,
          'vibracion': false,
        }),
      );

      Future<void> abrir(
        WidgetTester tester, {
        Future<bool> Function()? guardar,
        Size size = const Size(390, 780),
        double escala = 1,
        bool reducido = false,
        String codigo = 'es',
        TargetPlatform plataforma = TargetPlatform.android,
      }) async {
        await tester.binding.setSurfaceSize(size);
        addTearDown(() => tester.binding.setSurfaceSize(null));
        SharedPreferences.setMockInitialValues({
          'sonido': false,
          'vibracion': false,
          'idioma': codigo,
        });
        final traducciones = (jsonDecode(
          File('content/en.json').readAsStringSync(),
        ) as Map).cast<String, String>();
        final idioma = Idioma(
          await SharedPreferences.getInstance(),
          traducciones,
        );
        await tester.pumpWidget(
          IdiomaScope(
            idioma: idioma,
            child: MaterialApp(
              theme: TemaNatural.crear(brillo).copyWith(platform: plataforma),
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  textScaler: TextScaler.linear(escala),
                  disableAnimations: reducido,
                ),
                child: child!,
              ),
              home: Scaffold(
                body: Builder(
                  builder: (context) => FilledButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            _JuegoFinal(guardar: guardar ?? () async => true),
                      ),
                    ),
                    child: const Text('Mundo de prueba'),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Mundo de prueba'));
        await tester.pumpAndSettle();
      }

      Future<void> completar(WidgetTester tester) async {
        await tester.tap(find.byKey(const Key('completar')));
        await tester.pumpAndSettle();
      }

      testWidgets(
        'cambia el tema durante victoria y guardado sin repetir recompensas',
        (tester) async {
          final tema = ValueNotifier(brillo);
          addTearDown(tema.dispose);
          final guardado = Completer<bool>();
          var intentos = 0;
          await tester.pumpWidget(
            ValueListenableBuilder<Brightness>(
              valueListenable: tema,
              builder: (context, valor, _) => MaterialApp(
                theme: TemaNatural.crear(valor),
                home: _JuegoFinal(
                  guardar: () {
                    intentos++;
                    return intentos == 1 ? guardado.future : Future.value(true);
                  },
                ),
              ),
            ),
          );
          await tester.tap(find.byKey(const Key('completar')));
          await tester.pump();
          final estado = tester.state<_JuegoFinalState>(
            find.byType(_JuegoFinal),
          );
          expect(find.byType(AnimacionAcierto), findsOneWidget);
          tema.value = brillo == Brightness.dark
              ? Brightness.light
              : Brightness.dark;
          await tester.pumpAndSettle();
          expect(tester.state(find.byType(_JuegoFinal)), same(estado));
          expect(find.byType(FinJuego), findsOneWidget);
          expect(estado.aciertos, 1);
          expect(intentos, 1);
          tema.value = brillo;
          await tester.pumpAndSettle();
          expect(find.text('Guardando tu progreso…'), findsOneWidget);
          guardado.complete(false);
          await tester.pumpAndSettle();
          await tester.tap(find.byKey(const Key('fin-guardar')));
          await tester.pumpAndSettle();
          expect(intentos, 2);
          expect(estado.aciertos, 1);
          expect(find.byType(FinJuego), findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );

      testWidgets(
        'encadena victoria, opciones y repetición sin duplicar el cierre',
        (tester) async {
          await abrir(tester);
          await tester.tap(find.byKey(const Key('completar')));
          await tester.pump();
          expect(find.byType(AnimacionAcierto), findsOneWidget);
          expect(find.byType(FinJuego), findsNothing);
          await tester.tap(
            find.byKey(const Key('reiniciar')),
            warnIfMissed: false,
          );
          expect(
            tester
                .widget<FilledButton>(find.byKey(const Key('completar')))
                .onPressed,
            isNull,
          );
          await tester.pump(const Duration(milliseconds: 2200));
          expect(find.byType(FinJuego), findsNothing);
          await tester.pumpAndSettle();
          expect(find.byType(AnimacionAcierto), findsNothing);
          expect(find.byType(FinJuego), findsOneWidget);
          final zonaVisible = tester.getRect(
            find.byType(SingleChildScrollView),
          );
          final inicio = tester
              .getTopLeft(
                find
                    .descendant(
                      of: find.byType(FinJuego),
                      matching: find.byType(DibujoMascota),
                    )
                    .first,
              )
              .dy;
          final fin = tester.getBottomLeft(find.byType(ExpansionTile)).dy;
          final margenSuperior = inicio - zonaVisible.top;
          final margenInferior = zonaVisible.bottom - fin;
          expect(margenSuperior, greaterThan(8));
          expect(margenSuperior, closeTo(margenInferior, 1));
          await tester.tap(find.byKey(const Key('fin-repetir')));
          await tester.pumpAndSettle();
          expect(find.byType(FinJuego), findsNothing);
          await completar(tester);
          expect(find.byType(FinJuego), findsOneWidget);
          final resumen = find.text('Resumen de la partida');
          await tester.ensureVisible(resumen);
          await tester.tap(resumen);
          await tester.pumpAndSettle();
          expect(
            find.descendant(
              of: find.byType(FinJuego),
              matching: find.text('Aciertos: 2'),
            ),
            findsOneWidget,
          );
        },
      );

      testWidgets(
        'dos avisos de victoria conservan el guardado en curso y un solo cierre',
        (tester) async {
          final guardado = Completer<bool>();
          await abrir(tester, guardar: () => guardado.future);
          await tester.tap(find.byKey(const Key('completar')));
          await tester.pump();
          tester
              .state<_JuegoFinalState>(find.byType(_JuegoFinal))
              .mostrarAcierto(finalDeNivel: true);
          await tester.pumpAndSettle();
          expect(find.byType(FinJuego), findsOneWidget);
          expect(
            tester
                .widget<InkWell>(
                  find.descendant(
                    of: find.byKey(const Key('fin-nivel')),
                    matching: find.byType(InkWell),
                  ),
                )
                .onTap,
            isNull,
          );
          guardado.complete(true);
          await tester.pumpAndSettle();
          expect(
            tester
                .widget<InkWell>(
                  find.descendant(
                    of: find.byKey(const Key('fin-nivel')),
                    matching: find.byType(InkWell),
                  ),
                )
                .onTap,
            isNotNull,
          );
        },
      );

      testWidgets(
        'espera el guardado y permite reintentar sin volver a puntuar',
        (tester) async {
          final guardado = Completer<bool>();
          var intentos = 0;
          await abrir(
            tester,
            guardar: () {
              intentos++;
              return intentos == 1 ? guardado.future : Future.value(true);
            },
          );
          await completar(tester);
          expect(find.text('Guardando tu progreso…'), findsOneWidget);
          expect(
            tester
                .widget<InkWell>(
                  find.descendant(
                    of: find.byKey(const Key('fin-nivel')),
                    matching: find.byType(InkWell),
                  ),
                )
                .onTap,
            isNull,
          );
          guardado.complete(false);
          await tester.pumpAndSettle();
          expect(find.byKey(const Key('fin-guardar')), findsOneWidget);
          expect(
            tester
                .widget<InkWell>(
                  find.descendant(
                    of: find.byKey(const Key('fin-repetir')),
                    matching: find.byType(InkWell),
                  ),
                )
                .onTap,
            isNull,
          );
          await tester.tap(find.byKey(const Key('fin-guardar')));
          await tester.pumpAndSettle();
          expect(intentos, 2);
          expect(
            tester
                .state<_JuegoFinalState>(
                  find.byType(_JuegoFinal, skipOffstage: false),
                )
                .aciertos,
            1,
          );
          expect(
            tester
                .widget<InkWell>(
                  find.descendant(
                    of: find.byKey(const Key('fin-nivel')),
                    matching: find.byType(InkWell),
                  ),
                )
                .onTap,
            isNotNull,
          );
          await tester.tap(find.byKey(const Key('fin-volver')));
          await tester.pumpAndSettle();
          expect(find.byType(FinJuego), findsNothing);
          expect(find.text('Mundo de prueba'), findsOneWidget);
        },
      );

      testWidgets(
        'cancelar o desmontar durante la victoria no deja un cierre pendiente',
        (tester) async {
          await abrir(tester);
          await tester.tap(find.byKey(const Key('completar')));
          await tester.pump();
          tester
              .widget<TextButton>(find.byKey(const Key('reiniciar')))
              .onPressed!();
          await tester.pumpAndSettle();
          expect(find.byType(FinJuego), findsNothing);
          await tester.tap(find.byKey(const Key('completar')));
          await tester.pump();
          await tester.pumpWidget(const MaterialApp(home: SizedBox()));
          await tester.pumpAndSettle();
          expect(find.byType(FinJuego), findsNothing);
          expect(tester.takeException(), isNull);
        },
      );

      for (final plataforma in [TargetPlatform.android, TargetPlatform.iOS]) {
        testWidgets('Atrás en ${plataforma.name} vuelve al mundo', (
          tester,
        ) async {
          final guardado = Completer<bool>();
          await abrir(
            tester,
            plataforma: plataforma,
            guardar: () => guardado.future,
          );
          await completar(tester);

          Future<void> atras() async {
            if (plataforma == TargetPlatform.iOS) {
              await tester.flingFrom(
                const Offset(2, 300),
                const Offset(300, 0),
                1000,
              );
            } else {
              await tester.binding.handlePopRoute();
            }
            await tester.pumpAndSettle();
          }

          await atras();
          expect(find.byType(FinJuego), findsOneWidget);
          expect(find.byKey(const Key('fin-seguir')), findsNothing);
          expect(find.byKey(const Key('completar')), findsNothing);
          guardado.complete(true);
          await tester.pumpAndSettle();

          await atras();
          expect(find.text('Mundo de prueba'), findsOneWidget);
          expect(find.byType(_JuegoFinal, skipOffstage: false), findsNothing);
          expect(find.byType(FinJuego), findsNothing);
        });
      }

      for (final size in [const Size(320, 568), const Size(700, 360)]) {
        testWidgets(
          '$size: opciones visibles con texto doble, inglés y movimiento reducido',
          (tester) async {
            await abrir(
              tester,
              size: size,
              escala: 2,
              reducido: true,
              codigo: 'en',
            );
            await completar(tester);
            expect(find.text('Level complete!'), findsOneWidget);
            expect(find.text('Your progress is saved.'), findsNothing);
            expect(find.text('What would you like to do?'), findsNothing);
            for (final key in ['fin-nivel', 'fin-repetir', 'fin-volver']) {
              final accion = find.byKey(Key(key));
              await tester.ensureVisible(accion);
              await tester.pumpAndSettle();
              final rect = tester.getRect(accion);
              expect(rect.left, greaterThanOrEqualTo(0));
              expect(rect.right, lessThanOrEqualTo(size.width));
              expect(rect.top, greaterThanOrEqualTo(0));
              expect(rect.bottom, lessThanOrEqualTo(size.height));
            }
            expect(tester.takeException(), isNull);
          },
        );
      }
    });
  }
}
