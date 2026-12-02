import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:libreria/app/dependencias.dart';
import 'package:libreria/core/plataforma/politicas.dart';
import 'package:libreria/data/local/libros_dao.dart';
import 'package:libreria/data/repositories/asset_libro_repository.dart';
import 'package:libreria/data/repositories/firestore_horarios_repository.dart';
import 'package:libreria/data/repositories/firestore_libro_repository.dart';
import 'package:libreria/data/repositories/libro_repository_con_copia_local.dart';
import 'package:libreria/data/repositories/libro_repository_con_respaldo.dart';
import 'package:libreria/data/services/firebase_auth_service.dart';
import 'package:libreria/data/services/push_firebase.dart';
import 'package:libreria/data/services/sin_push.dart';

/// Arma los servicios conectados a la nube.
///
/// C1 · Único lugar que elige las implementaciones que usa la app.
Servicios serviciosFirebase(FirebaseFirestore base, FirebaseAuth auth) {
  const politicas = Politicas();
  final respaldo = AssetLibroRepository();
  final nube = FirestoreLibroRepository(base);
  final horarios = FirestoreHorariosRepository(base);
  return Servicios(
    libros: LibroRepositoryConRespaldo(
      // D1 · La decisión la toma una política, no una pregunta por la
      // plataforma.
      politicas.usarBaseLocal
          ? LibroRepositoryConCopiaLocal(nube, LibrosDao.enDispositivo())
          : nube,
      respaldo,
    ),
    horarios: horarios,
    push: politicas.recibirPush ? PushFirebase() : const SinPush(),
    administracion: Administracion(
      auth: FirebaseAuthService(auth, base),
      catalogo: nube,
      horarios: horarios,
      catalogoDeEjemplo: respaldo,
    ),
  );
}
