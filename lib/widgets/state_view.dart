import 'package:flutter/material.dart';                  // базовые виджеты
import 'package:lucide_icons_flutter/lucide_icons.dart'; // набор значков
import '../utils/app_error.dart';                        // единые ошибки
import '../utils/app_theme.dart';                        // шрифт
import '../utils/helpers.dart';                          // тексты и цвета
import 'appear.dart';                                    // плавное появление

class StateView extends StatelessWidget { // экран «пусто» или «ошибка»
  const StateView({                       // создание заглушки
    super.key,                            // ключ виджета
    required this.icon,                   // значок
    required this.title,                  // заголовок
    this.text,                            // пояснение
    this.action,                          // надпись кнопки
    this.onAction,                        // действие кнопки
  });                                     // конец StateView

  factory StateView.error(BuildContext context, AppError error, VoidCallback onRetry) => StateView( // ошибка
    icon: error == AppError.network ? LucideIcons.wifiOff : LucideIcons.triangleAlert,              // значок
    title: context.t.errorTitle,                                                                    // «Что-то пошло не так»
    text: error.text(context.t),                                                                    // причина
    action: context.t.retry,                                                                        // «Повторить»
    onAction: onRetry,                                                                              // загрузить снова
  );                                                                                                // конец StateView

  final IconData icon;          // значок
  final String title;           // заголовок
  final String? text;           // пояснение
  final String? action;         // надпись кнопки
  final VoidCallback? onAction; // действие кнопки

  @override                                                                        // рисуем заглушку
  Widget build(BuildContext context) {                                             // построение виджета
    return Appear(                                                                 // появляется плавно
      child: Center(                                                               // по центру
        child: Padding(                                                            // отступы по краям
          padding: const EdgeInsets.all(32),                                       // со всех сторон
          child: Column(                                                           // сверху вниз
            mainAxisSize: MainAxisSize.min,                                        // по размеру содержимого
            children: [                                                            // элементы
              Icon(icon, size: 52, color: context.soft),                           // значок
              const SizedBox(height: 20),                                          // отступ
              Text(title, style: poster(24), textAlign: TextAlign.center),         // заголовок
              if (text != null) ...[                                               // есть пояснение
                const SizedBox(height: 6),                                         // отступ
                Text(                                                              // пояснение
                  text!,                                                           // сам текст
                  textAlign: TextAlign.center,                                     // по центру
                  style: TextStyle(color: context.colors.onSurfaceVariant),        // приглушённый цвет
                ),                                                                 // конец Text
              ],                                                                   // конец списка
              if (action != null) ...[                                             // есть кнопка
                const SizedBox(height: 20),                                        // отступ
                FilledButton(                                                      // кнопка действия
                  onPressed: onAction,                                             // действие
                  style: FilledButton.styleFrom(minimumSize: const Size(160, 46)), // размер
                  child: Text(action!),                                            // надпись
                ),                                                                 // конец tonal
              ],                                                                   // конец списка
            ],                                                                     // конец списка children
          ),                                                                       // конец Column
        ),                                                                         // конец Padding
      ),                                                                           // конец Center
    );                                                                             // конец Appear
  }                                                                                // конец build
}                                                                                  // конец класса StateView
