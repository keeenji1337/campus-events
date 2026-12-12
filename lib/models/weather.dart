import 'package:equatable/equatable.dart';             // сравнение объектов по полям
import 'package:json_annotation/json_annotation.dart'; // разбор JSON без ручного кода

part 'weather.g.dart'; // сюда создаётся код разбора

@JsonSerializable()            // создать чтение и запись JSON
class City extends Equatable { // город для прогноза
  const City({                 // создание города
    required this.name,        // название
    this.country = '',         // страна может отсутствовать
    required this.latitude,    // широта
    required this.longitude,   // долгота
  });                          // конец City

  factory City.fromJson(Map<String, dynamic> json) => _$CityFromJson(json); // из ответа сервера
  Map<String, dynamic> toJson() => _$CityToJson(this);                      // для сохранения в память

  static const astana = City( // город по умолчанию
    name: 'Астана',           // столица
    country: 'Казахстан',     // страна
    latitude: 51.1694,        // широта Астаны
    longitude: 71.4491,       // долгота Астаны
  );                          // конец City

  final String name;      // название города
  final String country;   // страна
  final double latitude;  // широта
  final double longitude; // долгота

  @override                                               // переопределяем сравнение
  List<Object?> get props => [name, latitude, longitude]; // город определяют название и точка
}                                                         // конец класса City

@JsonSerializable(createToJson: false)            // нужно только чтение
class CitySearchDto {                             // ответ поиска городов
  const CitySearchDto({this.results = const []}); // нет поля — пустой список

  factory CitySearchDto.fromJson(Map<String, dynamic> json) => _$CitySearchDtoFromJson(json); // из JSON

  final List<City> results; // найденные города
}                           // конец класса CitySearchDto

@JsonSerializable(createToJson: false) // нужно только чтение
class ForecastDto {                    // ответ с прогнозом
  const ForecastDto({this.daily});     // прогноза может не быть

  factory ForecastDto.fromJson(Map<String, dynamic> json) => _$ForecastDtoFromJson(json); // из JSON

  final DailyDto? daily; // данные по дням
}                        // конец класса ForecastDto

@JsonSerializable(createToJson: false)                                            // нужно только чтение
class DailyDto {                                                                  // прогноз столбцами, как отдаёт сервер
  const DailyDto(this.time, this.code, this.max, this.min, this.rain, this.wind); // все столбцы

  factory DailyDto.fromJson(Map<String, dynamic> json) => _$DailyDtoFromJson(json); // из JSON

  final List<String> time;                        // даты
  @JsonKey(name: 'weather_code')                  // имя поля на сервере
  final List<num?> code;                          // коды погоды
  @JsonKey(name: 'temperature_2m_max')            // имя поля на сервере
  final List<num?> max;                           // температура днём
  @JsonKey(name: 'temperature_2m_min')            // имя поля на сервере
  final List<num?> min;                           // температура ночью
  @JsonKey(name: 'precipitation_probability_max') // имя поля на сервере
  final List<num?> rain;                          // вероятность осадков
  @JsonKey(name: 'wind_speed_10m_max')            // имя поля на сервере
  final List<num?> wind;                          // скорость ветра

  List<ForecastDay> toDays() => [                            // превращаем столбцы в дни
    for (var i = 0; i < time.length; i++)                    // идём по каждой дате
      if (max[i] != null && min[i] != null)                  // пропускаем дни без данных
        ForecastDay(                                         // прогноз одного дня
          date: DateTime.parse(time[i]),                     // дата
          kind: WeatherKind.fromCode(code[i]?.toInt() ?? 0), // тип погоды
          max: max[i]!.round(),                              // днём, без дробей
          min: min[i]!.round(),                              // ночью, без дробей
          rain: rain[i]?.round() ?? 0,                       // осадки в процентах
          wind: wind[i]?.round() ?? 0,                       // ветер в км/ч
        ),                                                   // конец ForecastDay
  ];                                                         // конец списка
}                                                            // конец класса DailyDto

enum WeatherKind {                       // типы погоды
  clear, cloudy, fog, rain, snow, storm; // шесть понятных вариантов

  factory WeatherKind.fromCode(int code) => switch (code) { // расшифровка кода WMO
    0 || 1 => clear,                                        // ясно
    2 || 3 => cloudy,                                       // облачно
    45 || 48 => fog,                                        // туман
    >= 95 => storm,                                         // гроза
    >= 71 && <= 77 || 85 || 86 => snow,                     // снег
    _ => rain,                                              // остальное — дождь
  };                                                        // конец выбора
}                                                           // конец перечисления WeatherKind

class ForecastDay extends Equatable { // прогноз на один день
  const ForecastDay({                 // создание прогноза
    required this.date,               // дата
    required this.kind,               // тип погоды
    required this.max,                // днём
    required this.min,                // ночью
    required this.rain,               // осадки
    required this.wind,               // ветер
  });                                 // конец ForecastDay

  final DateTime date;    // дата
  final WeatherKind kind; // тип погоды
  final int max;          // температура днём
  final int min;          // температура ночью
  final int rain;         // осадки, %
  final int wind;         // ветер, км/ч

  @override                                                      // переопределяем сравнение
  List<Object?> get props => [date, kind, max, min, rain, wind]; // сравниваем все поля
}                                                                // конец класса ForecastDay
