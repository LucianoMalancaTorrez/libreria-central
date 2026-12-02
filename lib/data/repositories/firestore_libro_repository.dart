import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:libreria/domain/models/libro.dart';
import 'package:libreria/domain/repositories/libro_repository.dart';

/// Catálogo en Firestore. Solo entrega lo que viene de la nube: si falla,
/// avisa con el error para que otra capa decida qué mostrar.
///
/// C1 · Implementación en data del contrato, usando Firestore.
class FirestoreLibroRepository
    implements LibroRepository, CatalogoAdminRepository {
  FirestoreLibroRepository(this._base);

  final FirebaseFirestore _base;

  CollectionReference<Map<String, dynamic>> get _libros =>
      _base.collection('libros');

  @override
  Stream<List<Libro>> observarLibros() => observarPublicados();

  // D3 · snapshots es el Stream en vivo de Firestore: un cambio del panel
  // llega solo.
  @override
  Stream<List<Libro>> observarPublicados() => _libros.snapshots().map(_aLibros);

  /// Una sola lectura directa al servidor, sin usar la caché.
  Future<List<Libro>> descargar() async =>
      _aLibros(await _libros.get(const GetOptions(source: Source.server)));

  List<Libro> _aLibros(QuerySnapshot<Map<String, dynamic>> consulta) =>
      [for (final doc in consulta.docs) Libro.fromJson(doc.data(), id: doc.id)]
        ..sort((a, b) => a.titulo.compareTo(b.titulo));

  // F1 · Persistencia en la nube: crea el documento o reemplaza el existente.
  @override
  Future<void> guardar(Libro libro) => libro.id.isEmpty
      ? _libros.add(libro.toJson())
      : _libros.doc(libro.id).set(libro.toJson());

  @override
  Future<void> eliminar(String id) => _libros.doc(id).delete();

  @override
  Future<void> importar(List<Libro> libros) async {
    // Un lote admite hasta 500 escrituras; las reglas verifican cada una.
    for (var i = 0; i < libros.length; i += 10) {
      final lote = _base.batch();
      for (final libro in libros.skip(i).take(10)) {
        lote.set(_libros.doc(libro.id), libro.toJson());
      }
      await lote.commit();
    }
  }
}
