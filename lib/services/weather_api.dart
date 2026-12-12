import 'package:dio/dio.dart';           // сетевые запросы
import 'package:retrofit/retrofit.dart'; // описание API аннотациями
import '../models/weather.dart';         // модели ответов

part 'weather_api.g.dart'; // сюда создаётся код запросов

const _daily = 'weather_code,temperature_2m_max,temperature_2m_min,' // какие данные нужны
    'precipitation_probability_max,wind_speed_10m_max';              // осадки и ветер

@RestApi()                                   // Retrofit сам напишет реализацию
abstract class WeatherApi {                  // открытое API Open-Meteo
  factory WeatherApi(Dio dio) = _WeatherApi; // работает через Dio

  @GET('https://api.open-meteo.com/v1/forecast') // запрос прогноза
  Future<ForecastDto> forecast(                  // прогноз по координатам
    @Query('latitude') double latitude,          // широта города
    @Query('longitude') double longitude, {      // долгота города
    @Query('daily') String daily = _daily,       // список показателей
    @Query('timezone') String timezone = 'auto', // часовой пояс города
    @Query('forecast_days') int days = 14,       // на две недели вперёд
  });                                            // конец forecast

  @GET('https://geocoding-api.open-meteo.com/v1/search') // запрос поиска города
  Future<CitySearchDto> cities(                          // города по названию
    @Query('name') String name,                          // что ввёл пользователь
    @Query('language') String language, {                // язык названий
    @Query('count') int count = 8,                       // не больше восьми
  });                                                    // конец cities
}                                                        // конец класса WeatherApi

Dio createDio() => Dio(BaseOptions(            // настройка сетевого клиента
  connectTimeout: const Duration(seconds: 10), // ждём подключения
  receiveTimeout: const Duration(seconds: 10), // ждём ответа
));                                            // конец Dio
