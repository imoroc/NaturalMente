import 'package:flutter/foundation.dart';

/// Deja constancia, solo en desarrollo, de un error que la app ya recupera.
///
/// Muchos guardados fallan en silencio a propósito (devuelven `false`, deshacen
/// el cambio en memoria o muestran un aviso), porque un niño no debe ver
/// trazas. Así el fallo sigue visible en la consola de quien desarrolla, sin
/// cambiar lo que ve el jugador. En la versión publicada no hace nada.
void registrarError(Object error, StackTrace pila, String donde) {
  if (!kDebugMode) return;
  debugPrint('[$donde] $error');
  debugPrintStack(stackTrace: pila, maxFrames: 4);
}
