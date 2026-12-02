import 'package:libreria/domain/models/libro.dart';

/// Contrato del catálogo, independiente de dónde estén guardados los datos.
///
/// C1 · Contrato en domain: dice qué se puede pedir, sin saber de dónde salen
/// los datos.
abstract class LibroRepository {
  /// Emite la lista completa cada vez que cambia.
  ///
  /// D3 · Stream: entrega la lista cada vez que cambia, no una sola vez.
  Stream<List<Libro>> observarLibros();
}

/// Escritura del catálogo: solo la usa el panel de administración.
abstract class CatalogoAdminRepository {
  /// Solo lo que está en la nube, sin el catálogo de ejemplo.
  Stream<List<Libro>> observarPublicados();

  /// Si [libro] no tiene id, se crea uno nuevo.
  Future<void> guardar(Libro libro);
  Future<void> eliminar(String id);
  Future<void> importar(List<Libro> libros);
}
