import 'package:campus_events/app.dart';                         // само приложение
import 'package:campus_events/services/prefs_service.dart';      // локальные настройки
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart'; // база в памяти
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';   // вход без сервера
import 'package:flutter/widgets.dart';                           // запуск приложения
import 'package:shared_preferences/shared_preferences.dart';     // память устройства

Future<void> main() async {                                                                         // запуск без Firebase, для проверки экранов
  WidgetsFlutterBinding.ensureInitialized();                                                        // готовим Flutter
  final prefs = await SharedPreferences.getInstance();                                              // открываем память
  runApp(CampusApp(                                                                                 // показываем приложение
    auth: MockFirebaseAuth(                                                                         // вход в памяти
      signedIn: true,                                                                               // уже вошли
      mockUser: MockUser(uid: 'demo', email: 'student@campus.test', displayName: 'Тест Студентов'), // тестовый пользователь
    ),                                                                                              // конец MockFirebaseAuth
    db: FakeFirebaseFirestore(),                                                                    // база в памяти
    prefs: PrefsService(prefs),                                                                     // локальные настройки
  ));                                                                                               // конец runApp
}                                                                                                   // конец main
