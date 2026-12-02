import 'dart:async';
import 'dart:typed_data';

import 'package:libreria/app/dependencias.dart';
import 'package:libreria/domain/models/libro.dart';
import 'package:libreria/domain/repositories/libro_repository.dart';
import 'package:libreria/domain/repositories/preferencias_repository.dart';
import 'package:libreria/domain/services/auth_service.dart';
import 'package:libreria/domain/services/avisos.dart';
import 'package:libreria/domain/services/fotos.dart';
import 'package:libreria/domain/services/info_libro_service.dart';
import 'package:libreria/domain/services/push.dart';

const librosDePrueba = [
  Libro(id: '1', titulo: 'Rayuela', autor: 'Julio Cortázar', genero: 'Novela'),
  Libro(
    id: '2',
    titulo: 'Cien Años de Soledad',
    autor: 'Gabriel García Márquez',
    genero: 'Novela',
  ),
  Libro(
    id: '3',
    titulo: 'Ficciones',
    autor: 'Jorge Luis Borges',
    genero: 'Cuento',
  ),
];

// C4 · Falso: cumple el mismo contrato que el repositorio real, sin Firebase.
class LibrosFalsos implements LibroRepository {
  LibrosFalsos({this.falla = false});
  final bool falla;

  @override
  Stream<List<Libro>> observarLibros() => falla
      ? Stream.error(Exception('Sin conexión'))
      : Stream.value(librosDePrueba);
}

class PreferenciasEnMemoria implements PreferenciasRepository {
  final Map<String, Object> datos = {};

  @override
  Future<List<String>> leerLista(String clave) async =>
      List.of(datos[clave] as List<String>? ?? const []);

  @override
  Future<void> guardarLista(String clave, List<String> valor) async =>
      datos[clave] = valor;

  @override
  Future<bool> leerBool(String clave) async => datos[clave] as bool? ?? false;

  @override
  Future<void> guardarBool(String clave, bool valor) async =>
      datos[clave] = valor;
}

class AvisosFalsos implements ServicioAvisos {
  AvisosFalsos([this.permiso = ResultadoPermiso.concedido]);
  final ResultadoPermiso permiso;
  bool? semanal;
  final mostrados = <({String? destino, bool novedad})>[];
  DateTime? programado;
  final _toques = StreamController<String>.broadcast();

  void tocar(String destino) => _toques.add(destino);

  @override
  Stream<String> get toques => _toques.stream;
  @override
  Future<String?> tocadoAlAbrir() async => null;
  @override
  Future<void> programar(DateTime cuando, String titulo, String cuerpo) async =>
      programado = cuando;

  @override
  bool get soportaSegundoPlano => true;
  @override
  Future<ResultadoPermiso> pedirPermiso() async => permiso;
  @override
  Future<void> mostrar(
    String titulo,
    String cuerpo, {
    String? destino = destinoClub,
    bool novedad = false,
  }) async => mostrados.add((destino: destino, novedad: novedad));
  @override
  Future<void> programarSemanal(bool activa) async => semanal = activa;
  @override
  Future<void> abrirAjustes() async {}
}

class InfoFalsa implements InfoLibroService {
  @override
  Future<InfoExterna?> buscar(String titulo, String autor) async =>
      const InfoExterna(primeraEdicion: 1963);
}

Servicios serviciosDePrueba({bool conexion = true}) => Servicios(
  libros: LibrosFalsos(),
  preferencias: PreferenciasEnMemoria(),
  infoLibros: InfoFalsa(),
  avisos: AvisosFalsos(),
  conexion: () => Stream.value(conexion),
);

class AuthFalso implements AuthService {
  AuthFalso({this.admin = true, this.falla = false});
  final bool admin;
  final bool falla;
  final _cambios = StreamController<Usuario?>.broadcast();

  @override
  Stream<Usuario?> observarUsuario() => _cambios.stream;
  @override
  Future<void> ingresar(String email, String clave) async {
    if (falla) throw Exception('clave incorrecta');
    _cambios.add(Usuario(uid: 'uid-1', email: email));
  }

  @override
  Future<void> salir() async => _cambios.add(null);
  @override
  Future<bool> esAdministrador(String uid) async => admin;
}

class FuenteFalsa implements FuenteFotos {
  FuenteFalsa(this.respuestas);
  final List<Uint8List?> respuestas;

  @override
  Future<Uint8List?> elegir(OrigenFoto origen) async => respuestas.removeAt(0);
  @override
  Future<Uint8List?> recuperarPerdida() async => null;
}

class BorradorEnMemoria implements BorradorFoto {
  final datos = <String, Uint8List>{};

  @override
  Future<void> guardar(String clave, Uint8List foto) async =>
      datos[clave] = foto;
  @override
  Future<Uint8List?> leer(String clave) async => datos[clave];
  @override
  Future<void> borrar(String clave) async => datos.remove(clave);
}

class LibrosFijos implements LibroRepository {
  LibrosFijos(this.libros);
  final List<Libro> libros;

  @override
  Stream<List<Libro>> observarLibros() => Stream.value(libros);
}

class PushFalso implements ServicioPush {
  final _recibidos = StreamController<AvisoPush>.broadcast();

  void llega(String? destino) => _recibidos.add((
    titulo: 'Novedad',
    cuerpo: 'Llegó un libro',
    destino: destino,
  ));

  @override
  Future<void> suscribir(bool activo) async {}
  @override
  Stream<AvisoPush> get recibidos => _recibidos.stream;
  @override
  Stream<String> get toques => const Stream.empty();
  @override
  Future<String?> tocadoAlAbrir() async => null;
}
