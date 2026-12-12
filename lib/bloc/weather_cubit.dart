import 'package:equatable/equatable.dart';        // сравнение состояний
import 'package:flutter_bloc/flutter_bloc.dart';  // Cubit
import '../models/weather.dart';                  // модели погоды
import '../repositories/weather_repository.dart'; // загрузка погоды
import '../services/prefs_service.dart';          // память устройства
import '../utils/app_error.dart';                 // единые ошибки
import '../utils/helpers.dart';                   // сравнение дат

class WeatherState extends Equatable {                                                    // состояние погоды
  const WeatherState(this.city, {this.loading = true, this.days = const [], this.error}); // поля
  final City city;                                                                        // выбранный город
  final bool loading;                                                                     // идёт загрузка
  final List<ForecastDay> days;                                                           // прогноз по дням
  final AppError? error;                                                                  // причина ошибки

  ForecastDay? on(DateTime date) {         // прогноз на нужный день
    for (final d in days) {                // перебираем дни
      if (sameDay(d.date, date)) return d; // нашли
    }                                      // конец цикла
    return null;                           // так далеко прогноза нет
  }                                        // конец on

  @override                                                // переопределяем сравнение
  List<Object?> get props => [city, loading, days, error]; // сравниваем все поля
}                                                          // конец класса WeatherState

class WeatherCubit extends Cubit<WeatherState> {                            // логика погоды
  WeatherCubit(this._repo, this._prefs) : super(WeatherState(_prefs.city)); // прошлый город
  final WeatherRepository _repo;                                            // загрузка погоды
  final PrefsService _prefs;                                                // память устройства

  Future<void> load() async {                                                   // загрузить прогноз
    final city = state.city;                                                    // для какого города
    emit(WeatherState(city));                                                   // показываем загрузку
    var days = const <ForecastDay>[];                                           // сюда придут данные
    final error = await attempt(() async => days = await _repo.forecast(city)); // запрос
    if (isClosed || city != state.city) return;                                 // город успели сменить
    emit(WeatherState(city, loading: false, days: days, error: error));         // показываем итог
  }                                                                             // конец load

  Future<void> choose(City city) { // выбрать другой город
    _prefs.setCity(city);          // запоминаем
    emit(WeatherState(city));      // показываем загрузку
    return load();                 // загружаем прогноз
  }                                // конец choose
}                                  // конец класса WeatherCubit

class CitySearchState extends Equatable {                                 // состояние поиска города
  const CitySearchState({this.loading = false, this.cities, this.error}); // сначала пусто
  final bool loading;                                                     // идёт поиск
  final List<City>? cities;                                               // null — ещё не искали
  final AppError? error;                                                  // причина ошибки

  @override                                            // переопределяем сравнение
  List<Object?> get props => [loading, cities, error]; // сравниваем все поля
}                                                      // конец класса CitySearchState

class CitySearchCubit extends Cubit<CitySearchState> {          // логика поиска города
  CitySearchCubit(this._repo) : super(const CitySearchState()); // сначала пусто
  final WeatherRepository _repo;                                // запросы к API
  int _last = 0;                                                // номер последнего запроса

  Future<void> search(String text, String lang) async {                                     // поиск по названию
    final id = ++_last;                                                                     // запоминаем номер
    if (text.trim().length < 2) return emit(const CitySearchState());                       // слишком коротко
    emit(const CitySearchState(loading: true));                                             // показываем загрузку
    await Future<void>.delayed(const Duration(milliseconds: 400));                          // ждём, пока допечатает
    if (isClosed || id != _last) return;                                                    // ввели новый текст
    var found = const <City>[];                                                             // сюда придут города
    final error = await attempt(() async => found = await _repo.cities(text.trim(), lang)); // запрос
    if (isClosed || id != _last) return;                                                    // ответ уже не нужен
    emit(CitySearchState(cities: error == null ? found : null, error: error));              // показываем итог
  }                                                                                         // конец search
}                                                                                           // конец класса CitySearchCubit
