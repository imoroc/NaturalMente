import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

/// Lo que dura el fundido con el que aparece una imagen recién decodificada.
const duracionAparicion = Duration(milliseconds: 180);

/// `frameBuilder` común de las imágenes de la app.
///
/// Si la imagen ya estaba en memoria se pinta tal cual, sin fundido. Solo si
/// hay que decodificarla aparece con un fundido corto, para que no salte de
/// golpe, y con el movimiento reducido aparece sin animación.
Widget aparicionSuave(
  BuildContext context,
  Widget imagen,
  int? fotograma,
  bool sincrona,
) {
  if (sincrona) return imagen;
  final reducido = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
  return AnimatedOpacity(
    opacity: fotograma == null ? 0 : 1,
    duration: reducido ? Duration.zero : duracionAparicion,
    curve: Curves.easeOut,
    child: imagen,
  );
}

/// Imágenes de las pantallas por las que se pasa siempre: los iconos de
/// inicio, los paisajes y juegos de cada mundo y las texturas de los cromos.
bool _esComun(String ruta) =>
    ruta.startsWith('assets/inicio/') ||
    ruta.startsWith('assets/mundos/') ||
    ruta.startsWith('assets/cromos/textura-') ||
    ruta == 'assets/cromos/libro-abierto.webp' ||
    ruta == 'assets/cromos/natu-victoria.webp';

/// Decodifica en segundo plano, de una en una, las imágenes comunes para que
/// al abrir sus pantallas ya estén en memoria y se pinten sin fundido.
///
/// Son pocas y pequeñas (menos de 1000 px), así que no retrasa el arranque ni
/// llena la memoria; el resto de ilustraciones se cargan al verse.
Future<void> precargarImagenesComunes([AssetBundle? bundle]) async {
  final paquete = bundle ?? rootBundle;
  final List<String> rutas;
  try {
    final manifest = await AssetManifest.loadFromAssetBundle(paquete);
    rutas = manifest.listAssets().where(_esComun).toList()
      // Primero lo que se ve antes: inicio, paisajes y luego el resto.
      ..sort((a, b) => _orden(a).compareTo(_orden(b)));
  } catch (_) {
    return;
  }
  for (final ruta in rutas) {
    await _decodificar(AssetImage(ruta, bundle: bundle));
  }
}

int _orden(String ruta) => ruta.startsWith('assets/inicio/')
    ? 0
    : ruta.contains('/paisaje-')
    ? 1
    : 2;

Future<void> _decodificar(ImageProvider imagen) {
  final lista = Completer<void>();
  final flujo = imagen.resolve(ImageConfiguration.empty);
  late final ImageStreamListener oyente;
  void terminar() {
    // Como `precacheImage`: se suelta después, cuando la caché ya la guarda.
    scheduleMicrotask(() => flujo.removeListener(oyente));
    if (!lista.isCompleted) lista.complete();
  }

  oyente = ImageStreamListener(
    (_, _) => terminar(),
    onError: (_, _) => terminar(),
  );
  flujo.addListener(oyente);
  return lista.future;
}
