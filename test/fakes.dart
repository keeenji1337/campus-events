import 'package:campus_events/app.dart';                         // само приложение
import 'package:campus_events/models/event.dart';                // мероприятие
import 'package:campus_events/models/weather.dart';              // модели погоды
import 'package:campus_events/services/prefs_service.dart';      // локальные настройки
import 'package:campus_events/services/weather_api.dart';        // запросы погоды
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart'; // база в памяти
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';   // вход без сервера
import 'package:flutter/widgets.dart';                           // размеры окна
import 'package:flutter_test/flutter_test.dart';                 // инструменты тестов
import 'package:shared_preferences/shared_preferences.dart';     // память устройства

class FakeWeatherApi implements WeatherApi { // поддельный сервер погоды
  FakeWeatherApi({this.daily, this.error});  // что ответить
  final DailyDto? daily;                     // прогноз
  final Object? error;                       // ошибка

  @override                                                             // ответ на запрос прогноза
  Future<ForecastDto> forecast(double latitude, double longitude,       // координаты
      {String daily = '', String timezone = '', int days = 14}) async { // параметры
    if (error != null) throw error!;                                    // имитируем сбой
    return ForecastDto(daily: this.daily);                              // имитируем успех
  }                                                                     // конец блока

  @override                                                                            // ответ на поиск города
  Future<CitySearchDto> cities(String name, String language, {int count = 8}) async => // параметры
      const CitySearchDto();                                                           // ничего не найдено
}                                                                                      // конец класса FakeWeatherApi

Event testEvent({int capacity = 2}) => Event(            // мероприятие для проверок
  title: 'Тестовое',                                     // название
  description: 'Описание',                               // описание
  category: EventCategory.it,                            // категория
  location: 'Ауд. 101',                                  // место
  startsAt: DateTime.now().add(const Duration(days: 1)), // завтра
  capacity: capacity,                                    // количество мест
  authorId: 'author',                                    // автор
  authorName: 'Автор',                                   // имя автора
);                                                       // конец Event

Future<PrefsService> testPrefs([Map<String, Object> values = const {}]) async { // память для проверок
  SharedPreferences.setMockInitialValues(values);                               // начальные значения
  return PrefsService(await SharedPreferences.getInstance());                   // наш сервис
}                                                                               // конец testPrefs

Future<void> wait(WidgetTester tester, [int times = 15]) async { // ждём анимации и данные
  for (var i = 0; i < times; i++) {                              // несколько кадров
    await tester.pump(const Duration(milliseconds: 100));        // по 100 мс
  }                                                              // конец for
}                                                                // конец wait

Future<void> openApp(WidgetTester tester, {bool signedIn = true}) async {              // запуск приложения
  tester.view.physicalSize = const Size(430, 900);                                     // размер телефона
  tester.view.devicePixelRatio = 1;                                                    // без увеличения
  addTearDown(tester.view.reset);                                                      // вернуть после теста
  final user = MockUser(uid: 'u1', email: 'student@campus.test', displayName: 'Тест'); // пользователь
  await tester.pumpWidget(CampusApp(                                                   // показываем приложение
    auth: MockFirebaseAuth(signedIn: signedIn, mockUser: user),                        // вход в памяти
    db: FakeFirebaseFirestore(),                                                       // база в памяти
    prefs: await testPrefs({'firstRunDone': true, 'language': 'ru'}),                  // приветствие пройдено
  ));                                                                                  // конец pumpWidget
  await wait(tester);                                                                  // ждём загрузку
}                                                                                      // конец openApp
