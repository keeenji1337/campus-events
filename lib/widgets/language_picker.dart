import 'package:flutter/material.dart';          // базовые виджеты
import 'package:flutter_bloc/flutter_bloc.dart'; // чтение состояния
import '../bloc/settings_cubit.dart';            // настройки
import '../utils/app_theme.dart';                // длительность анимаций
import '../utils/helpers.dart';                  // цвета

class LanguagePicker extends StatelessWidget {           // переключатель языка
  const LanguagePicker({super.key, this.light = false}); // светлый вид для тёмного фона
  final bool light;                                      // белый текст

  @override                                                                     // рисуем переключатель
  Widget build(BuildContext context) {                                          // построение виджета
    final current = context.select((SettingsCubit c) => c.state.language);      // текущий язык
    final main = light ? Colors.white : context.colors.primary;                 // основной цвет
    return Row(                                                                 // в строку
      mainAxisSize: MainAxisSize.min,                                           // по размеру кнопок
      children: [                                                               // три языка
        for (final code in languages.keys)                                      // каждый язык
          GestureDetector(                                                      // ловим нажатие
            onTap: () => context.read<SettingsCubit>().setLanguage(code),       // сменить язык
            child: AnimatedContainer(                                           // плавная подсветка
              duration: fast,                                                   // быстро
              margin: const EdgeInsets.only(left: 6),                           // отступ между кнопками
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7), // размер кнопки
              decoration: BoxDecoration(                                        // оформление
                color: main.withValues(alpha: code == current ? 0.22 : 0),      // выбранный подсвечен
                borderRadius: BorderRadius.circular(20),                        // круглая
              ),                                                                // конец BoxDecoration
              child: Text(                                                      // код языка
                code.toUpperCase(),                                             // KK, RU, EN
                style: TextStyle(color: main, fontWeight: FontWeight.w700),     // жирный
              ),                                                                // конец Text
            ),                                                                  // конец AnimatedContainer
          ),                                                                    // конец GestureDetector
      ],                                                                        // конец списка children
    );                                                                          // конец Row
  }                                                                             // конец build
}                                                                               // конец класса LanguagePicker
