import 'package:flutter/material.dart'; // базовые виджеты
import 'package:intl/intl.dart';        // формат дат
import '../l10n/l10n.dart';             // переводы
import 'app_error.dart';                // единые ошибки
import 'app_theme.dart';                // переход между экранами

extension ContextHelpers on BuildContext {                                // короткие команды для экранов
  L10n get t => L10n.of(this);                                            // тексты на текущем языке
  ColorScheme get colors => Theme.of(this).colorScheme;                   // цвета темы
  TextTheme get texts => Theme.of(this).textTheme;                        // стили текста
  Color get card => colors.surfaceContainerLow;                           // фон карточек
  Color get soft => colors.onSurfaceVariant;                              // приглушённый текст
  Color readable(Color c) => Theme.of(this).brightness == Brightness.dark // тёмная тема?
      ? c                                                                 // яркий цвет виден
      : Color.lerp(c, ink, 0.38)!;                                        // на светлом делаем темнее
  String get lang => Localizations.localeOf(this).languageCode;           // код языка

  String date(DateTime d) => DateFormat('d MMMM, EEE', lang).format(d); // «11 декабря, пт»
  String time(DateTime d) => DateFormat.Hm(lang).format(d);             // «10:00»
  String month(DateTime d) => _short('MMM', d);                         // «ДЕК»
  String weekday(DateTime d) => _short('EEE', d);                       // «ПТ»

  String _short(String pattern, DateTime d) =>                               // короткое слово заглавными
      DateFormat(pattern, lang).format(d).replaceAll('.', '').toUpperCase(); // без точки

  String dayName(DateTime d) {                                                           // день понятными словами
    final today = DateTime.now();                                                        // сегодня
    if (sameDay(d, today)) return t.today;                                               // «Сегодня»
    if (sameDay(d, DateTime(today.year, today.month, today.day + 1))) return t.tomorrow; // «Завтра»
    return date(d);                                                                      // обычная дата
  }                                                                                      // конец dayName

  String countdown(DateTime d) {                           // сколько осталось
    final left = d.difference(DateTime.now());             // разница во времени
    if (left.isNegative) return t.past;                    // уже прошло
    if (left.inHours < 1) return t.soon;                   // меньше часа
    if (left.inHours < 24) return t.inHours(left.inHours); // в часах
    return t.inDays(left.inDays);                          // в днях
  }                                                        // конец countdown

  void toast(String text, {bool error = false}) {   // короткое сообщение снизу
    final messenger = ScaffoldMessenger.of(this);   // кто показывает сообщение
    messenger.hideCurrentSnackBar();                // убираем прошлое сообщение
    messenger.showSnackBar(SnackBar(                // показываем новое
      content: Text(text),                          // текст сообщения
      backgroundColor: error ? colors.error : null, // красный фон для ошибки
      duration: const Duration(seconds: 3),         // исчезнет через 3 секунды
    ));                                             // конец showSnackBar
  }                                                 // конец toast

  void showResult(AppError? error, String success) {                    // итог действия для пользователя
    error == null ? toast(success) : toast(error.text(t), error: true); // успех или ошибка
  }                                                                     // конец showResult

  Future<T?> open<T>(Widget screen, {bool slide = true}) async {          // переход на новый экран
    if (ModalRoute.of(this)?.isCurrent == false) return null;             // двойное нажатие — уже открываем
    return Navigator.of(this).push<T>(AppRoute<T>(screen, slide: slide)); // открываем поверх
  }                                                                       // конец open

  Future<bool> confirm(String title, String action, {String? text}) async { // вопрос перед действием
    final answer = await showDialog<bool>(                                  // ждём ответ пользователя
      context: this,                                                        // где показать окно
      builder: (c) => AlertDialog(                                          // само окно
        title: Text(title, style: poster(22)),                              // вопрос
        content: text == null ? null : Text(text),                          // пояснение
        actions: [                                                          // кнопки окна
          TextButton(                                                       // отказ
            onPressed: () => Navigator.pop(c, false),                       // ответ «нет»
            child: Text(t.cancel, style: TextStyle(color: soft)),           // надпись «Отмена»
          ),                                                                // конец TextButton
          TextButton(                                                       // согласие
            onPressed: () => Navigator.pop(c, true),                        // ответ «да»
            child: Text(action, style: TextStyle(color: colors.error)),     // красная надпись
          ),                                                                // конец TextButton
        ],                                                                  // конец списка actions
      ),                                                                    // конец AlertDialog
    );                                                                      // конец showDialog
    return answer ?? false;                                                 // закрыли окно — значит «нет»
  }                                                                         // конец confirm
}                                                                           // конец расширения ContextHelpers

bool sameDay(DateTime a, DateTime b) => DateUtils.isSameDay(a, b); // совпадают ли дни

int textHash(String text) {         // число из текста, всегда одинаковое
  var h = 7;                        // начальное значение
  for (final c in text.codeUnits) { // каждая буква
    h = (h * 31 + c) % 2147483647;  // смешиваем
  }                                 // конец цикла
  return h;                         // итоговое число
}                                   // конец textHash

String ticketCode(String eventId, String userId) {                                           // номер билета, например 7KF-2QX
  final code = textHash('$eventId/$userId').toRadixString(36).toUpperCase().padLeft(6, '0'); // шесть знаков
  return '${code.substring(0, 3)}-${code.substring(3, 6)}';                                  // делим пополам
}                                                                                            // конец ticketCode
