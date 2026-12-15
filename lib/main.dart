import 'package:cloud_firestore/cloud_firestore.dart';       // база данных
import 'package:firebase_auth/firebase_auth.dart';           // авторизация
import 'package:firebase_core/firebase_core.dart';           // запуск Firebase
import 'package:firebase_messaging/firebase_messaging.dart'; // уведомления
import 'package:flutter/foundation.dart';                    // проверка «это браузер?»
import 'package:flutter/widgets.dart';                       // запуск приложения
import 'package:shared_preferences/shared_preferences.dart'; // память устройства
import 'app.dart';                                           // само приложение
import 'firebase_options.dart';                              // настройки Firebase
import 'services/prefs_service.dart';                        // локальные настройки
import 'services/push_service.dart';                         // работа с push

Future<void> main() async {                                             // точка входа
  WidgetsFlutterBinding.ensureInitialized();                            // готовим Flutter
  final (_, prefs) = await (                                            // запускаем два дела сразу, так быстрее
    Firebase.initializeApp(options: firebaseOptions),                   // подключаем Firebase
    SharedPreferences.getInstance(),                                    // открываем память устройства
  ).wait;                                                               // ждём оба
  FirebaseFirestore.instance.settings = const Settings(                 // настройки базы
    persistenceEnabled: true,                                           // данные доступны и без сети
    webPersistentTabManager: WebPersistentMultipleTabManager(),         // можно открыть две вкладки
  );                                                                    // конец Settings
  if (!kIsWeb) FirebaseMessaging.onBackgroundMessage(onBackgroundPush); // push при закрытом приложении
  runApp(CampusApp(                                                     // показываем приложение
    auth: FirebaseAuth.instance,                                        // авторизация
    db: FirebaseFirestore.instance,                                     // база данных
    prefs: PrefsService(prefs),                                         // локальные настройки
    push: PushService(FirebaseMessaging.instance),                      // уведомления
    deviceLanguage: PlatformDispatcher.instance.locale.languageCode,    // язык устройства
  ));                                                                   // конец runApp
}                                                                       // конец main
