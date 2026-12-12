import 'package:equatable/equatable.dart';       // сравнение состояний
import 'package:flutter/material.dart';          // режим темы
import 'package:flutter_bloc/flutter_bloc.dart'; // Cubit
import '../services/prefs_service.dart';         // память устройства

const languages = {'kk': 'Қазақша', 'ru': 'Русский', 'en': 'English'}; // языки приложения

class SettingsState extends Equatable {                              // текущие настройки
  const SettingsState(this.language, this.theme, this.firstRunDone); // все поля
  final String language;                                             // код языка
  final ThemeMode theme;                                             // светлая, тёмная или авто
  final bool firstRunDone;                                           // приветствие пройдено

  @override                                                   // переопределяем сравнение
  List<Object?> get props => [language, theme, firstRunDone]; // сравниваем все поля
}                                                             // конец класса SettingsState

class SettingsCubit extends Cubit<SettingsState> {                                            // управление настройками
  SettingsCubit(this._prefs, String deviceLanguage)                                           // память и язык устройства
      : super(SettingsState(                                                                  // восстанавливаем прошлые настройки
          _prefs.language ?? (languages.containsKey(deviceLanguage) ? deviceLanguage : 'ru'), // язык
          ThemeMode.values.asNameMap()[_prefs.theme] ?? ThemeMode.system,                     // тема
          _prefs.firstRunDone,                                                                // был ли первый запуск
        ));                                                                                   // конец super

  final PrefsService _prefs; // память устройства

  void setLanguage(String code) {                               // смена языка
    emit(SettingsState(code, state.theme, state.firstRunDone)); // меняем сразу, без перезапуска
    _prefs.setLanguage(code);                                   // запоминаем
  }                                                             // конец setLanguage

  void setTheme(ThemeMode mode) {                                  // смена темы
    emit(SettingsState(state.language, mode, state.firstRunDone)); // меняем сразу
    _prefs.setTheme(mode.name);                                    // запоминаем
  }                                                                // конец setTheme

  void finishFirstRun() {                                   // закончили приветствие
    emit(SettingsState(state.language, state.theme, true)); // переходим ко входу
    _prefs.setFirstRunDone();                               // запоминаем
  }                                                         // конец finishFirstRun
}                                                           // конец класса SettingsCubit
