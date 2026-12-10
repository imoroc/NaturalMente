import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/datos/alcance.dart';
import 'package:naturalmente/datos/catalogo.dart';
import 'package:naturalmente/datos/progreso.dart';
import 'package:naturalmente/idiomas/idioma.dart';
import 'package:naturalmente/reglas/resolver.dart';
import 'package:naturalmente/ui/tema.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../soporte/recorrido_juegos.dart';
import 'soporte_cierre.dart';

/// Juega los 30 juegos en sus tres niveles y, justo antes de cada respuesta,
/// mira lo que hay en pantalla para que ninguna se pueda acertar sin saber:
///
/// - **eco**: palabras de la pregunta que solo repite la opción correcta;
/// - **larga**: la respuesta correcta es mucho más larga que las demás;
/// - **posicion**: la respuesta correcta está siempre en el mismo sitio.
///
/// Algunos casos son legítimos («¿Cultivada o silvestre?» nombra las dos
/// opciones). Esos están revisados en `sin_pistas_permitidas.txt`; cualquier
/// otro hace fallar la prueba. Para regenerar la lista tras revisarla:
/// `flutter test test/ui/sin_pistas_test.dart --dart-define=ACTUALIZAR_PISTAS=true`.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final catalogo = Catalogo.desdeTexto(
    File('content/catalog.json').readAsStringSync(),
  );
  const rutaPermitidas = 'test/ui/sin_pistas_permitidas.txt';
  final hallazgos = <String>{};
  final detalles = <String, String>{};
  final posiciones = <String, List<int>>{};
  var juego = '';
  var nivel = '';

  antesDeTocar = (tester, clave) {
    final foto = _fotografiar(tester, clave);
    if (foto == null) return;
    final id = '$juego $nivel $clave';
    final otras = <String>{
      for (final MapEntry(:key, :value) in foto.opciones.entries)
        if (key != clave) ..._raices(value),
    };
    final eco = _raices(foto.pregunta)
        .intersection(_raices(foto.opciones[clave]!))
        .difference(otras);
    String detalle() => [
      '  pregunta: ${foto.pregunta.join(' | ')}',
      for (final MapEntry(:key, :value) in foto.opciones.entries)
        '  ${key == clave ? '*' : '-'} $key: ${value.join(' | ')}',
    ].join('\n');
    if (eco.isNotEmpty) {
      final h = '$id eco ${(eco.toList()..sort()).join(',')}';
      hallazgos.add(h);
      detalles[h] = detalle();
    }

    final larga = foto.opciones[clave]!.join(' ').length;
    final resto = [
      for (final MapEntry(:key, :value) in foto.opciones.entries)
        if (key != clave) value.join(' ').length,
    ];
    if (resto.isNotEmpty && larga > 25) {
      final mayor = resto.reduce((a, b) => a > b ? a : b);
      if (larga > mayor * 1.5) {
        hallazgos.add('$id larga');
        detalles['$id larga'] = detalle();
      }
    }
    posiciones
        .putIfAbsent('$juego ${foto.grupo}', () => [])
        .add(foto.orden.indexOf(clave));
  };

  setUp(() {
    // Misma mezcla en cada ejecución: algunos juegos enseñan el detalle de la
    // tarjeta que cae primera, y la lista de casos revisados debe ser estable.
    BarajadorOpciones.fijarSemilla(7);
    SharedPreferences.setMockInitialValues({
      'sonido': false,
      'vibracion': false,
    });
  });

  for (final actividad in catalogo.actividades) {
    testWidgets('${actividad.id}: sin pistas en sus tres niveles', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(430, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final progreso = await Progreso.abrir();
      final idioma = Idioma(await SharedPreferences.getInstance(), const {});
      await tester.pumpWidget(
        IdiomaScope(
          idioma: idioma,
          child: Alcance(
            catalogo: catalogo,
            progreso: progreso,
            child: MaterialApp(
              theme: TemaNatural.crear(Brightness.light),
              home: Builder(
                builder: (context) => Scaffold(
                  body: Center(
                    child: FilledButton(
                      key: const Key('abrir'),
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => paginaJuego(actividad),
                        ),
                      ),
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
      await tocarClave(tester, 'abrir');
      juego = actividad.id;
      for (final n in ['facil', 'medio', 'dificil']) {
        nivel = n;
        await tocarClave(tester, 'nivel-$n');
        await jugarNivel(tester, actividad, n);
        await omitirSobreSiAparece(tester);
        if (n != 'dificil') await tocarClave(tester, 'fin-nivel');
      }
    });
  }

  test('no aparecen pistas nuevas', () {
    for (final MapEntry(:key, :value) in posiciones.entries) {
      if (value.length >= 6 && value.toSet().length == 1) {
        hallazgos.add('$key posicion ${value.first}');
      }
    }
    final todos = hallazgos.toList()..sort();
    final fichero = File(rutaPermitidas);
    if (const bool.fromEnvironment('ACTUALIZAR_PISTAS')) {
      fichero.writeAsStringSync(
        '# Casos revisados de la prueba de pistas (test/ui/sin_pistas_test.dart).\n'
        '# Cada línea es legítima: la palabra o la posición no regala la respuesta.\n'
        '${todos.join('\n')}\n',
      );
      return;
    }
    final permitidas = fichero
        .readAsLinesSync()
        .where((l) => l.trim().isNotEmpty && !l.startsWith('#'))
        .toSet();
    final nuevas = todos.where((h) => !permitidas.contains(h)).toList();
    // Con --dart-define=DETALLE_PISTAS=true se ve qué hay en pantalla en cada caso.
    if (const bool.fromEnvironment('DETALLE_PISTAS')) {
      for (final h in todos) {
        // ignore: avoid_print
        print('$h\n${detalles[h] ?? ''}');
      }
    }
    expect(
      nuevas,
      isEmpty,
      reason:
          'Posibles pistas en las respuestas. Corrígelas siguiendo «Preguntas sin '
          'pistas» en docs/organizacion.md o, si están revisadas y son legítimas, '
          'añádelas a $rutaPermitidas.',
    );
  });
}

class _Foto {
  const _Foto(this.grupo, this.pregunta, this.opciones, this.orden);

  final String grupo;
  final List<String> pregunta;
  final Map<String, List<String>> opciones;
  final List<String> orden;
}

/// Claves que no son una respuesta: navegar, elegir pieza o confirmar.
const _navegacion = [
  'nivel-',
  'continuar-paso',
  'comprobar',
  'avanzar',
  'luz-empezar',
  'carrera-ya',
  'pieza-',
  'corredor-',
  'animal-',
  'objeto-',
  'ingrediente-',
  'masticar',
  'abrir',
  'fin-',
  'eco-pieza-',
  'eco-restaurar',
  'prueba-',
  'observar-',
  'ver-pista',
  'luz-probar',
  'maceta-',
  'hueco-',
  'dia-mas',
  'lampara-',
  'sitio-',
  'regadera',
  'luz-seguir',
  'ficha-',
  'ranura-',
  'semilla-',
  'lupa',
  'altura-',
  'germinador-',
];

/// Familias de claves en las que el grupo de opciones se distingue por los dos
/// primeros trozos (`control-agua-…`, `respuesta-boca-…`).
const _dobles = {
  'control',
  'eco',
  'respuesta',
  'funcion',
  'adaptacion',
  'final',
};

final _rotulos = RegExp(
  r'^(Fácil|Medio|Difícil) · |^Cambiar nivel$|^Natu dice$|^\d+$|^Muestras:|'
  r'^Toca el visor|^Arrastra |^Lleva cada|^Toca |^Elige |^Ver curiosidad|'
  r'^¡Pregunta extra!|^✓ Lugar',
);

_Foto? _fotografiar(WidgetTester tester, String clave) {
  if (_navegacion.any(clave.startsWith)) return null;
  final claves = <String>{
    for (final e
        in find.byWidgetPredicate((w) => w.key is ValueKey<String>).evaluate())
      (e.widget.key! as ValueKey<String>).value,
  };
  final partes = clave.split('-');
  final grupo =
      '${partes.take(_dobles.contains(partes.first) ? 2 : 1).join('-')}-';
  final familia = claves.where((k) => k.startsWith(grupo)).toList();
  if (familia.length < 2) return null;

  final enOpciones = <Element>{};
  final opciones = <String, List<String>>{};
  final sitio = <String, Offset>{};
  for (final k in familia) {
    final textos = find.descendant(
      of: find.byKey(ValueKey(k)),
      matching: find.byType(Text),
    );
    enOpciones.addAll(textos.evaluate());
    opciones[k] = _textos(textos.evaluate());
    sitio[k] = tester.getTopLeft(find.byKey(ValueKey(k)).first);
  }
  final pregunta =
      _textos(
        find.byType(Text).evaluate().where((e) => !enOpciones.contains(e)),
      ).where(
        (t) => !_rotulos.hasMatch(t) && !RegExp(r' · \d+ de \d+$').hasMatch(t),
      );
  final orden = familia.toList()
    ..sort((a, b) {
      final pa = sitio[a]!, pb = sitio[b]!;
      return pa.dy != pb.dy ? pa.dy.compareTo(pb.dy) : pa.dx.compareTo(pb.dx);
    });
  return _Foto(grupo, pregunta.toList(), opciones, orden);
}

List<String> _textos(Iterable<Element> elementos) => {
  for (final e in elementos)
    if ((e.widget as Text).data?.trim() case final t? when t.isNotEmpty) t,
}.toList();

const _vacias = {
  'para',
  'pero',
  'como',
  'cuando',
  'donde',
  'esta',
  'este',
  'esto',
  'estos',
  'estas',
  'sobre',
  'entre',
  'hasta',
  'desde',
  'tiene',
  'tienen',
  'hace',
  'hacen',
  'puede',
  'pueden',
  'cada',
  'todo',
  'toda',
  'todos',
  'todas',
  'otro',
  'otra',
  'otros',
  'otras',
  'porque',
  'solo',
  'mucho',
  'mucha',
  'muchos',
  'muchas',
  'tambien',
  'antes',
  'despues',
  'mismo',
  'misma',
  'nada',
  'algo',
  'bien',
  'parte',
  'partes',
  'cual',
  'cuales',
  'tras',
  'unas',
  'unos',
};

String _limpia(String t) {
  const con = 'áàäéèëíìïóòöúùü';
  const sin = 'aaaeeeiiiooouuu';
  final b = StringBuffer();
  for (final c in t.toLowerCase().split('')) {
    final i = con.indexOf(c);
    b.write(i < 0 ? c : sin[i]);
  }
  return b.toString();
}

Set<String> _raices(List<String> textos) => {
  for (final t in textos)
    for (final p in RegExp('[a-zñ]+').allMatches(_limpia(t)))
      if (p[0]!.length >= 4 && !_vacias.contains(p[0]))
        p[0]!.substring(0, 5.clamp(0, p[0]!.length)),
};
