import 'package:flutter/material.dart';                  // цвета и значки
import 'package:lucide_icons_flutter/lucide_icons.dart'; // набор значков
import '../l10n/l10n.dart';                              // переводы
import '../models/weather.dart';                         // типы погоды

extension WeatherStyle on WeatherKind {              // внешний вид погоды
  IconData get icon => switch (this) {               // значок погоды
    WeatherKind.clear => LucideIcons.sun,            // солнце
    WeatherKind.cloudy => LucideIcons.cloud,         // облако
    WeatherKind.fog => LucideIcons.cloudFog,         // туман
    WeatherKind.rain => LucideIcons.cloudRain,       // капля
    WeatherKind.snow => LucideIcons.snowflake,       // снежинка
    WeatherKind.storm => LucideIcons.cloudLightning, // гроза
  };                                                 // конец выбора

  Color get color => switch (this) {               // цвет значка
    WeatherKind.clear => const Color(0xFFF5A623),  // жёлтый
    WeatherKind.cloudy => const Color(0xFF7A97A8), // серо-голубой
    WeatherKind.fog => const Color(0xFF8E9AA3),    // серый
    WeatherKind.rain => const Color(0xFF3B82C4),   // синий
    WeatherKind.snow => const Color(0xFF4FB3D9),   // голубой
    WeatherKind.storm => const Color(0xFF6B5BB5),  // фиолетовый
  };                                               // конец выбора

  String label(L10n t) => switch (this) { // название на языке пользователя
    WeatherKind.clear => t.wClear,        // ясно
    WeatherKind.cloudy => t.wCloudy,      // облачно
    WeatherKind.fog => t.wFog,            // туман
    WeatherKind.rain => t.wRain,          // дождь
    WeatherKind.snow => t.wSnow,          // снег
    WeatherKind.storm => t.wStorm,        // гроза
  };                                      // конец выбора
}                                         // конец расширения WeatherStyle
