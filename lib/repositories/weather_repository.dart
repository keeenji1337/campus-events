import '../models/weather.dart';       // модели погоды
import '../services/weather_api.dart'; // запросы к API

class WeatherRepository {                                 // погода с запоминанием
  WeatherRepository(this._api);                           // получаем API
  final WeatherApi _api;                                  // запросы Open-Meteo
  final _cache = <City, (DateTime, List<ForecastDay>)>{}; // уже загруженные прогнозы

  Future<List<ForecastDay>> forecast(City city) async {                        // прогноз для города
    final saved = _cache[city];                                                // смотрим в памяти
    if (saved != null && DateTime.now().difference(saved.$1).inMinutes < 30) { // моложе 30 минут
      return saved.$2;                                                         // повторный запрос не нужен
    }                                                                          // конец условия
    final dto = await _api.forecast(city.latitude, city.longitude);            // запрос к серверу
    final days = dto.daily?.toDays() ?? const <ForecastDay>[];                 // список дней
    if (days.isNotEmpty) _cache[city] = (DateTime.now(), days);                // запоминаем результат
    return days;                                                               // отдаём прогноз
  }                                                                            // конец forecast

  Future<List<City>> cities(String name, String lang) async => // поиск города
      (await _api.cities(name, lang)).results;                 // список найденных
}                                                              // конец класса WeatherRepository
