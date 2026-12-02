import 'dart:async';

import 'package:flutter/material.dart';
import 'package:libreria/app/dependencias.dart';
import 'package:libreria/core/theme/app_theme.dart';
import 'package:libreria/domain/logic/horario_comercial.dart';
import 'package:libreria/presentation/inicio/viewmodels/apertura_view_model.dart';

/// "Abierto ahora / Cerrado", actualizado solo mientras está en pantalla.
class IndicadorApertura extends StatefulWidget {
  const IndicadorApertura({super.key, this.reloj = DateTime.now});

  final DateTime Function() reloj;

  @override
  State<IndicadorApertura> createState() => _IndicadorAperturaState();
}

class _IndicadorAperturaState extends State<IndicadorApertura> {
  AperturaViewModel? _viewModel;
  late final Timer _reloj;
  late final AppLifecycleListener _cicloDeVida;

  // B2 · Corre una sola vez: crea el Timer y el listener del ciclo de vida.
  @override
  void initState() {
    super.initState();
    _reloj = Timer.periodic(const Duration(seconds: 30), (_) => _refrescar());
    // Al volver a la app puede haber pasado mucho tiempo: se piden los
    // horarios otra vez y se recalcula.
    _cicloDeVida = AppLifecycleListener(
      onResume: () {
        _viewModel?.cargar(silencioso: true);
        _refrescar();
      },
    );
  }

  // B2 · Corre después de initState: acá se pide lo que depende del context,
  // en este caso el repositorio de horarios.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _viewModel ??= AperturaViewModel(Dependencias.of(context).horarios)
      ..cargar();
  }

  void _refrescar() => setState(() {});

  // B2 · Se libera todo lo creado: Timer, ViewModel (que cancela su
  // suscripción) y listener. Sin esto habría fuga de memoria.
  @override
  void dispose() {
    _reloj.cancel();
    _viewModel?.dispose();
    _cicloDeVida.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _viewModel!,
      builder: (context, _) => _indicador(context),
    );
  }

  Widget _indicador(BuildContext context) {
    final estado = estadoDelLocal(widget.reloj(), _viewModel!.horarios);
    final color = estado.abierto
        ? context.colores.bottleGreen
        : context.colores.leatherDeep;
    final texto =
        '${estado.abierto ? 'Abierto ahora' : 'Cerrado'} · ${estado.detalle}';
    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color, width: 1.5),
      ),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: Row(
          key: ValueKey(texto),
          children: [
            Icon(
              estado.abierto ? Icons.door_front_door : Icons.lock_clock,
              color: color,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                texto,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
