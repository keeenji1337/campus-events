import 'package:firebase_core/firebase_core.dart' show FirebaseOptions; // настройки Firebase
import 'package:flutter/foundation.dart';                               // определяем платформу запуска

// Публичный ключ для web-уведомлений
const webPushKey = 'BNalhK-HuBHbXL6DmK78cPigkWQAGi9BUQ6uUlYUb3MlnS0TbCTn_Fmb16md_YKpkkv0oaCe79rn5DaPd5RjUFo'; // ключ VAPID

const _web = FirebaseOptions(                               // настройки для браузера
  apiKey: 'AIzaSyA0Pd3NJqZWy2tWGWvc7IBEK5Yt-rk_Hls',        // публичный ключ API
  appId: '1:260795843960:web:6f55a18e8e21888675748d',       // номер web-приложения
  messagingSenderId: '260795843960',                        // отправитель уведомлений
  projectId: 'campus-events-23bce',                         // имя проекта Firebase
  authDomain: 'campus-events-23bce.firebaseapp.com',        // домен авторизации
  storageBucket: 'campus-events-23bce.firebasestorage.app', // хранилище файлов
);                                                          // конец FirebaseOptions

const _android = FirebaseOptions(                           // настройки для Android
  apiKey: 'AIzaSyA0Pd3NJqZWy2tWGWvc7IBEK5Yt-rk_Hls',        // публичный ключ API
  appId: '1:260795843960:android:48ed997dce56754875748d',   // номер Android-приложения
  messagingSenderId: '260795843960',                        // отправитель уведомлений
  projectId: 'campus-events-23bce',                         // имя проекта Firebase
  storageBucket: 'campus-events-23bce.firebasestorage.app', // хранилище файлов
);                                                          // конец FirebaseOptions

FirebaseOptions get firebaseOptions {                                   // настройки текущей платформы
  if (kIsWeb) return _web;                                              // открыто в браузере
  if (defaultTargetPlatform == TargetPlatform.android) return _android; // открыто на Android
  throw UnsupportedError('Platform is not configured');                 // другая платформа не настроена
}                                                                       // конец firebaseOptions
