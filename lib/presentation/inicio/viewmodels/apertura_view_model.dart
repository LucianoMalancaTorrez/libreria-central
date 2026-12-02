import 'package:libreria/core/viewmodels/view_model.dart';
import 'package:libreria/domain/models/horario_atencion.dart';
import 'package:libreria/domain/repositories/horarios_repository.dart';

/// Horarios que usa el indicador "Abierto ahora / Cerrado". Mientras no llegan
/// los de Amelia usa los habituales.
class AperturaViewModel extends ViewModel {
  AperturaViewModel(this._repositorio);

  final HorariosRepository _repositorio;
  Horarios _horarios = Horarios.habituales;

  Horarios get horarios => _horarios;

  /// Con [silencioso] (al volver a la app) no muestra "cargando".
  Future<void> cargar({bool silencioso = false}) => escuchar<Horarios>(
    _repositorio.observarHorarios(),
    (nuevos) => _horarios = nuevos,
    mensajeError: 'No se pudieron cargar los horarios.',
    silencioso: silencioso,
  );
}
