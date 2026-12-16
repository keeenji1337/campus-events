import 'package:campus_events/bloc/search_cubit.dart';               // поиск
import 'package:campus_events/bloc/settings_cubit.dart';             // настройки
import 'package:campus_events/bloc/weather_cubit.dart';              // погода
import 'package:campus_events/models/app_user.dart';                 // пользователь
import 'package:campus_events/models/event.dart';                    // мероприятие
import 'package:campus_events/models/weather.dart';                  // модели погоды
import 'package:campus_events/repositories/event_repository.dart';   // работа с базой
import 'package:campus_events/repositories/weather_repository.dart'; // работа с погодой
import 'package:campus_events/utils/app_error.dart';                 // единые ошибки
import 'package:campus_events/utils/helpers.dart';                   // номер билета
import 'package:dio/dio.dart';                                       // ошибки сети
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';     // база в памяти
import 'package:firebase_auth/firebase_auth.dart';                   // ошибки входа
import 'package:flutter/material.dart';                              // режим темы
import 'package:flutter_test/flutter_test.dart';                     // инструменты тестов
import 'fakes.dart';                                                 // поддельные сервисы

const user = AppUser(id: 'u1', email: 'a@b.kz', name: 'Даниил'); // первый участник
const other = AppUser(id: 'u2', email: 'c@d.kz', name: 'Артем'); // второй участник

Future<Event> first(EventRepository repo) async => (await repo.watchAll().first).single; // единственное мероприятие

void main() {                                                                      // список проверок
  group('Ошибки', () {                                                             // понятные сообщения
    test('неверный пароль', () {                                                   // вход с ошибкой
      final e = FirebaseAuthException(code: 'invalid-credential');                 // ответ Firebase
      expect(AppError.from(e), AppError.credentials);                              // наша ошибка
    });                                                                            // конец test

    test('почта занята', () {                                                      // повторная регистрация
      final e = FirebaseAuthException(code: 'email-already-in-use');               // ответ Firebase
      expect(AppError.from(e), AppError.emailInUse);                               // наша ошибка
    });                                                                            // конец test

    test('запрет правил Firestore', () {                                           // чужая запись
      final e = FirebaseException(plugin: 'firestore', code: 'permission-denied'); // ответ Firebase
      expect(AppError.from(e), AppError.permission);                               // наша ошибка
    });                                                                            // конец test
  });                                                                              // конец group

  group('Мероприятия', () {                                                         // операции с базой
    late EventRepository repo;                                                      // работа с базой
    setUp(() => repo = EventRepository(FakeFirebaseFirestore()));                   // чистая база

    test('создание, чтение, изменение, удаление', () async {                        // полный CRUD
      await repo.create(testEvent());                                               // создаём
      final e = await first(repo);                                                  // читаем
      expect(e.title, 'Тестовое');                                                  // название сохранилось
      await repo.update(Event(                                                      // изменяем
        id: e.id,                                                                   // то же мероприятие
        title: 'Новое имя',                                                         // новое название
        description: e.description,                                                 // описание прежнее
        category: e.category,                                                       // категория прежняя
        location: e.location,                                                       // место прежнее
        startsAt: e.startsAt,                                                       // время прежнее
        capacity: e.capacity,                                                       // места прежние
        authorId: e.authorId,                                                       // автор прежний
        authorName: e.authorName,                                                   // имя прежнее
      ));                                                                           // конец update
      expect((await first(repo)).title, 'Новое имя');                               // название обновилось
      await repo.delete(e);                                                         // удаляем
      expect(await repo.watchAll().first, isEmpty);                                 // список пуст
    });                                                                             // конец test

    test('запись и отмена меняют счётчик мест', () async {                          // участие
      await repo.create(testEvent());                                               // создаём
      await repo.join(await first(repo), user);                                     // записываемся
      expect((await first(repo)).registered, 1);                                    // занято одно место
      await repo.join(await first(repo), user);                                     // записываемся ещё раз
      expect((await first(repo)).registered, 1);                                    // повторно не считается
      await repo.leave(await first(repo), user);                                    // отменяем
      expect((await first(repo)).registered, 0);                                    // место свободно
    });                                                                             // конец test

    test('нельзя записаться без мест', () async {                                   // всё занято
      await repo.create(testEvent(capacity: 1));                                    // одно место
      await repo.join(await first(repo), user);                                     // первый занял
      final error = await attempt(() async => repo.join(await first(repo), other)); // второй пробует
      expect(error, AppError.eventFull);                                            // отказ
    });                                                                             // конец test
  });                                                                               // конец group

  group('Погода', () {                                                           // работа с API
    Future<WeatherState> load(FakeWeatherApi api) async {                        // загрузка с нужным ответом
      final cubit = WeatherCubit(WeatherRepository(api), await testPrefs());     // логика погоды
      await cubit.load();                                                        // загружаем
      return cubit.state;                                                        // итог
    }                                                                            // конец load

    test('успешный ответ', () async {                                            // сервер работает
      final state = await load(FakeWeatherApi(                                   // ответ сервера
        daily: const DailyDto(['2026-12-11'], [71], [-1.4], [-7.2], [60], [20]), // один день
      ));                                                                        // конец load
      expect(state.days.single.kind, WeatherKind.snow);                          // код 71 — снег
      expect(state.days.single.max, -1);                                         // температура округлена
    });                                                                          // конец test

    test('пустой ответ', () async {                                              // данных нет
      final state = await load(FakeWeatherApi());                                // без прогноза
      expect(state.days, isEmpty);                                               // список пуст
      expect(state.error, isNull);                                               // но это не ошибка
    });                                                                          // конец test

    test('нет интернета', () async {                                             // сбой сети
      final error = DioException.connectionError(                                // ошибка соединения
        requestOptions: RequestOptions(),                                        // любой запрос
        reason: 'offline',                                                       // причина
      );                                                                         // конец connectionError
      final state = await load(FakeWeatherApi(error: error));                    // загрузка со сбоем
      expect(state.error, AppError.network);                                     // понятная ошибка
    });                                                                          // конец test
  });                                                                            // конец group

  test('поиск учитывает текст и свободные места', () {                // логика поиска
    final cubit = SearchCubit([testEvent(), testEvent(capacity: 0)]); // одно без мест
    cubit.type('тест');                                               // ищем по названию
    expect(cubit.state.found.length, 2);                              // нашлись оба
    cubit.toggleFree();                                               // только со свободными местами
    expect(cubit.state.found.length, 1);                              // осталось одно
    cubit.type('футбол');                                             // чего нет
    expect(cubit.state.found, isEmpty);                               // ничего
  });                                                                 // конец test

  test('номер билета одинаков для одного участника', () {                     // номер билета
    expect(ticketCode('event', 'user'), ticketCode('event', 'user'));         // всегда один
    expect(ticketCode('event', 'user'), isNot(ticketCode('event', 'other'))); // у другого свой
  });                                                                         // конец test

  test('настройки сохраняются после перезапуска', () async {       // SharedPreferences
    final prefs = await testPrefs();                               // чистая память
    SettingsCubit(prefs, 'ru')                                     // первый запуск
      ..setLanguage('kk')                                          // казахский
      ..setTheme(ThemeMode.dark)                                   // тёмная тема
      ..finishFirstRun();                                          // приветствие пройдено
    final next = SettingsCubit(prefs, 'ru').state;                 // второй запуск
    expect(next, const SettingsState('kk', ThemeMode.dark, true)); // всё восстановилось
  });                                                              // конец test
}                                                                  // конец main
