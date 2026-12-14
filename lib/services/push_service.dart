// ignore_for_file: deprecated_member_use — тестовая отправка в консоли Firebase идёт по токену
import 'package:firebase_messaging/firebase_messaging.dart'; // уведомления FCM
import 'package:flutter/foundation.dart';                    // проверка «это браузер?»
import '../firebase_options.dart';                           // ключ для браузера
import '../models/push_message.dart';                        // наше уведомление

@pragma('vm:entry-point')                               // не удалять при сборке
Future<void> onBackgroundPush(RemoteMessage _) async {} // в фоне уведомление покажет система

enum PushStatus { off, on, denied } // не спрашивали, разрешено, запрещено

class PushService {            // вся работа с FCM
  PushService(this._fm);       // получаем клиент FCM
  final FirebaseMessaging _fm; // клиент FCM

  Future<PushStatus> status() async {              // текущее разрешение
    final s = await _fm.getNotificationSettings(); // спрашиваем у системы
    return _convert(s.authorizationStatus);        // переводим в наш статус
  }                                                // конец status

  Future<PushStatus> ask() async {           // запрос разрешения
    final s = await _fm.requestPermission(); // окно «Разрешить уведомления?»
    return _convert(s.authorizationStatus);  // что ответил пользователь
  }                                          // конец ask

  PushStatus _convert(AuthorizationStatus s) => switch (s) { // упрощаем ответ системы
    AuthorizationStatus.denied => PushStatus.denied,         // запрещено
    AuthorizationStatus.notDetermined => PushStatus.off,     // ещё не спрашивали
    _ => PushStatus.on,                                      // разрешено
  };                                                         // конец выбора

  Future<String?> token() => _fm.getToken(vapidKey: kIsWeb ? webPushKey : null); // адрес устройства
  Future<void> dropToken() => _fm.deleteToken();                                 // больше не получать push
  Stream<String> get tokenChanges => _fm.onTokenRefresh;                         // адрес обновился

  Stream<PushMessage> get foreground =>                  // пришло при открытом приложении
      FirebaseMessaging.onMessage.map(PushMessage.from); // превращаем в нашу модель

  Stream<PushMessage> get opened =>                               // нажали на уведомление в фоне
      FirebaseMessaging.onMessageOpenedApp.map(PushMessage.from); // превращаем в нашу модель

  Future<PushMessage?> launchedBy() async {                // приложение открыли нажатием
    final webId = Uri.base.queryParameters['eventId'];     // номер из адреса страницы
    if (webId != null) return PushMessage(eventId: webId); // открыли из браузера
    final m = await _fm.getInitialMessage();               // открыли на телефоне
    return m == null ? null : PushMessage.from(m);         // обычный запуск — ничего
  }                                                        // конец launchedBy
}                                                          // конец класса PushService
