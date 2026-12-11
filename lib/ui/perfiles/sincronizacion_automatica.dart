import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/datos/aula/aula.dart';
import 'package:naturalmente/datos/perfiles.dart';

/// Junta el progreso del jugador con el de sus otros dispositivos sin que se
/// note: al abrir la app, al volver a ella y al cambiar de jugador.
///
/// Solo actúa si el jugador tiene llave mágica, y [Aula] no repite antes de
/// [Aula.pausaSincronizacion]. Sin conexión no enseña nada: el botón
/// «Sincronizar progreso» de «Mi llave mágica» queda para hacerlo a mano.
class SincronizacionAutomatica extends StatefulWidget {
  const SincronizacionAutomatica({
    required this.aula,
    required this.perfiles,
    required this.child,
    super.key,
  });

  final Aula aula;
  final Perfiles perfiles;
  final Widget child;

  @override
  State<SincronizacionAutomatica> createState() =>
      _SincronizacionAutomaticaState();
}

class _SincronizacionAutomaticaState extends State<SincronizacionAutomatica>
    with WidgetsBindingObserver {
  String? _jugador;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.perfiles.addListener(_alCambiarPerfiles);
    // Tras el primer fotograma, para no retrasar el arranque.
    WidgetsBinding.instance.addPostFrameCallback((_) => _sincronizar());
  }

  @override
  void didUpdateWidget(SincronizacionAutomatica anterior) {
    super.didUpdateWidget(anterior);
    if (anterior.perfiles != widget.perfiles) {
      anterior.perfiles.removeListener(_alCambiarPerfiles);
      widget.perfiles.addListener(_alCambiarPerfiles);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    widget.perfiles.removeListener(_alCambiarPerfiles);
    super.dispose();
  }

  void _alCambiarPerfiles() {
    if (widget.perfiles.activo.id != _jugador) _sincronizar();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState estado) {
    if (estado == AppLifecycleState.resumed) _sincronizar();
  }

  void _sincronizar() {
    if (!mounted) return;
    final id = widget.perfiles.activo.id;
    _jugador = id;
    unawaited(widget.aula.sincronizarEnSegundoPlano(id));
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
