import 'dart:convert';                                       // перевод объекта в текст
import 'package:shared_preferences/shared_preferences.dart'; // память устройства
import '../models/weather.dart';                             // модель города

class PrefsService {           // локальные настройки пользователя
  const PrefsService(this._p); // получаем открытую память
  final SharedPreferences _p;  // хранилище «ключ — значение»

  String? get language => _p.getString('language');                  // сохранённый язык
  Future<void> setLanguage(String v) => _p.setString('language', v); // запомнить язык

  String? get theme => _p.getString('theme');                  // сохранённая тема
  Future<void> setTheme(String v) => _p.setString('theme', v); // запомнить тему

  bool get firstRunDone => _p.getBool('firstRunDone') ?? false;       // приветствие уже видели
  Future<void> setFirstRunDone() => _p.setBool('firstRunDone', true); // больше не показывать

  bool get pushOff => _p.getBool('pushOff') ?? false;          // уведомления отключены вручную
  Future<void> setPushOff(bool v) => _p.setBool('pushOff', v); // запомнить выбор

  String? get category => _p.getString('category');                    // выбранный фильтр
  Future<void> setCategory(String? v) =>                               // запомнить фильтр
      v == null ? _p.remove('category') : _p.setString('category', v); // нет фильтра — удаляем

  City get city {                                                   // город для погоды
    final text = _p.getString('city');                              // читаем сохранённое
    if (text == null) return City.astana;                           // ничего нет — Астана
    return City.fromJson(jsonDecode(text) as Map<String, dynamic>); // восстанавливаем город
  }                                                                 // конец city

  Future<void> setCity(City c) => _p.setString('city', jsonEncode(c.toJson())); // запомнить город
}                                                                               // конец класса PrefsService
