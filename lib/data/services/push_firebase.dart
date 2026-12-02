import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:libreria/domain/services/avisos.dart';
import 'package:libreria/domain/services/push.dart';
import 'package:libreria/firebase_options.dart';

/// Android. Todos los suscriptos al tema `club` reciben el mismo aviso.
class PushFirebase implements ServicioPush {
  FirebaseMessaging get _mensajes => FirebaseMessaging.instance;

  // E1 · Push: el teléfono se suscribe al tema club, al que se envía desde la
  // consola.
  @override
  Future<void> suscribir(bool activo) => activo
      ? _mensajes.subscribeToTopic('club')
      : _mensajes.unsubscribeFromTopic('club');

  @override
  Stream<AvisoPush> get recibidos => FirebaseMessaging.onMessage
      .where((m) => m.notification != null)
      .map(
        (m) => (
          titulo: m.notification!.title ?? 'Librería Central',
          cuerpo: m.notification!.body ?? '',
          destino: destinoValido(m.data['destino']),
        ),
      );

  @override
  Stream<String> get toques => FirebaseMessaging.onMessageOpenedApp
      .map((m) => destinoValido(m.data['destino']))
      .where((destino) => destino != null)
      .cast<String>();

  @override
  Future<String?> tocadoAlAbrir() async =>
      destinoValido((await _mensajes.getInitialMessage())?.data['destino']);
}

/// Con la app cerrada, Android muestra la notificación solo; esta función
/// queda registrada para los mensajes que traigan datos.
@pragma('vm:entry-point')
Future<void> alRecibirEnSegundoPlano(RemoteMessage mensaje) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
}
