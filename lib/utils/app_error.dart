import 'dart:async';                               // ошибка долгого ожидания
import 'package:dio/dio.dart';                     // ошибки сетевых запросов
import 'package:firebase_core/firebase_core.dart'; // ошибки Firebase
import '../l10n/l10n.dart';                        // тексты на трёх языках

enum AppError implements Exception { // все ошибки приложения в одном месте
  network,                           // нет интернета
  timeout,                           // сервер долго молчит
  permission,                        // нет прав на действие
  notFound,                          // данные не найдены
  credentials,                       // неверная почта или пароль
  emailInUse,                        // почта уже занята
  weakPassword,                      // слишком короткий пароль
  invalidEmail,                      // почта с опечаткой
  tooMany,                           // слишком много попыток
  eventFull,                         // закончились места
  server,                            // сбой на сервере
  unknown;                           // всё остальное

  factory AppError.from(Object error) {                               // превращаем любую ошибку в понятную
    if (error is AppError) return error;                              // ошибка уже наша
    if (error is TimeoutException) return timeout;                    // истекло время ожидания
    if (error is DioException) return _fromDio(error);                // ошибка погодного API
    if (error is FirebaseException) return _fromFirebase(error.code); // ошибка Firebase
    return unknown;                                                   // причина неизвестна
  }                                                                   // конец from

  static AppError _fromDio(DioException e) => switch (e.type) { // разбор ошибки запроса
    DioExceptionType.connectionTimeout => timeout,              // не успели подключиться
    DioExceptionType.receiveTimeout => timeout,                 // не дождались ответа
    DioExceptionType.sendTimeout => timeout,                    // не успели отправить запрос
    DioExceptionType.badResponse => server,                     // сервер вернул код ошибки
    DioExceptionType.connectionError => network,                // нет соединения
    _ => unknown,                                               // другая причина
  };                                                            // конец выбора

  static AppError _fromFirebase(String code) => switch (code) {         // разбор кода Firebase
    'network-request-failed' || 'unavailable' => network,               // нет связи с Firebase
    'deadline-exceeded' => timeout,                                     // Firebase не успел ответить
    'permission-denied' => permission,                                  // запрет правил безопасности
    'not-found' => notFound,                                            // документ не существует
    'wrong-password' || 'user-not-found' => credentials,                // неверные данные входа
    'invalid-credential' || 'invalid-login-credentials' => credentials, // то же в новых версиях
    'email-already-in-use' => emailInUse,                               // такой аккаунт уже есть
    'weak-password' => weakPassword,                                    // пароль короче шести символов
    'invalid-email' => invalidEmail,                                    // почта введена неверно
    'too-many-requests' => tooMany,                                     // временная блокировка входа
    _ => unknown,                                                       // другой код
  };                                                                    // конец выбора

  String text(L10n t) => switch (this) { // текст ошибки на языке пользователя
    network => t.errNetwork,             // про интернет
    timeout => t.errTimeout,             // про долгое ожидание
    permission => t.errPermission,       // про нехватку прав
    notFound => t.errNotFound,           // про отсутствие данных
    credentials => t.errCredentials,     // про неверный вход
    emailInUse => t.errEmailInUse,       // про занятую почту
    weakPassword => t.needPassword,      // про короткий пароль
    invalidEmail => t.needEmail,         // про неверную почту
    tooMany => t.errTooMany,             // про частые попытки
    eventFull => t.full,                 // про занятые места
    server => t.errServer,               // про сбой сервера
    unknown => t.errUnknown,             // общий текст
  };                                     // конец выбора
}                                        // конец перечисления AppError

Future<AppError?> attempt(Future<void> Function() action) async { // выполняем действие безопасно
  try {                                                           // пробуем
    await action().timeout(const Duration(seconds: 15));          // ждём не дольше 15 секунд
    return null;                                                  // ошибок нет
  } catch (e) {                                                   // что-то сломалось
    return AppError.from(e);                                      // возвращаем понятную причину
  }                                                               // конец обработки ошибки
}                                                                 // конец attempt
