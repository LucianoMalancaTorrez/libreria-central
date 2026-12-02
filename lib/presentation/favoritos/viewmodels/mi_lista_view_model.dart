import 'package:libreria/core/viewmodels/view_model.dart';
import 'package:libreria/domain/models/libro.dart';
import 'package:libreria/domain/repositories/libro_repository.dart';
import 'package:libreria/presentation/favoritos/viewmodels/favoritos_view_model.dart';

/// Estado de la pantalla "Mi lista": cruza los ids guardados con el catálogo
/// actual. Así la pantalla no escucha ningún repositorio.
class MiListaViewModel extends ViewModel {
  MiListaViewModel(this._libros, this.favoritos) {
    // Si la lista cambia desde otra pantalla (el corazón), esta se redibuja.
    favoritos.addListener(notifyListeners);
  }

  final LibroRepository _libros;
  final FavoritosViewModel favoritos;
  Map<String, Libro> _catalogo = const {};

  /// Los libros guardados, en el orden que eligió la persona. Los que ya no
  /// están en el catálogo no se muestran.
  List<Libro> get libros => [
    for (final id in favoritos.ids)
      if (_catalogo[id] != null) _catalogo[id]!,
  ];

  Future<void> cargar() => escuchar<List<Libro>>(
    _libros.observarLibros(),
    (lista) => _catalogo = {for (final libro in lista) libro.id: libro},
    mensajeError: 'No se pudo cargar tu lista.',
  );

  /// Devuelve la posición que ocupaba, para poder deshacer.
  int quitar(String id) => favoritos.quitar(id);
  void insertar(int posicion, String id) => favoritos.insertar(posicion, id);
  void vaciar() => favoritos.vaciar();

  void reordenar(int desde, int hasta) {
    final visibles = [for (final libro in libros) libro.id];
    favoritos.reordenar(visibles, desde, hasta);
  }

  void destacar(String id) {
    final visibles = [for (final libro in libros) libro.id];
    favoritos.reordenar(visibles, visibles.indexOf(id), 0);
  }

  @override
  void dispose() {
    favoritos.removeListener(notifyListeners);
    super.dispose();
  }
}
