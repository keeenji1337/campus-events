import 'package:flutter/material.dart';                  // базовые виджеты
import 'package:lucide_icons_flutter/lucide_icons.dart'; // набор значков

class AppField extends StatefulWidget { // единое поле ввода
  const AppField({                      // создание поля
    super.key,                          // ключ виджета
    required this.control,              // хранит введённый текст
    required this.label,                // подпись
    required this.icon,                 // значок слева
    this.check,                         // проверка значения
    this.secret = false,                // скрывать ли текст
    this.lines = 1,                     // высота в строках
    this.type,                          // вид клавиатуры
    this.onDone,                        // нажали Enter
  });                                   // конец AppField

  final TextEditingController control;    // введённый текст
  final String label;                     // подпись
  final IconData icon;                    // значок
  final String? Function(String?)? check; // проверка
  final bool secret;                      // пароль
  final int lines;                        // число строк
  final TextInputType? type;              // клавиатура
  final VoidCallback? onDone;             // действие по Enter

  @override                                          // создаём состояние
  State<AppField> createState() => _AppFieldState(); // помнит видимость пароля
}                                                    // конец класса AppField

class _AppFieldState extends State<AppField> { // состояние поля
  late bool _hidden = widget.secret;           // скрыт ли текст

  @override                                                                           // рисуем поле
  Widget build(BuildContext context) => Padding(                                      // отступ между полями
    padding: const EdgeInsets.only(bottom: 12),                                       // снизу
    child: TextFormField(                                                             // поле с проверкой
      controller: widget.control,                                                     // куда пишется текст
      validator: widget.check,                                                        // как проверять
      obscureText: _hidden,                                                           // точки вместо букв
      maxLines: widget.lines,                                                         // высота поля
      keyboardType: widget.type,                                                      // нужная клавиатура
      autovalidateMode: AutovalidateMode.onUserInteraction,                           // проверяем при вводе
      onFieldSubmitted: widget.onDone == null ? null : (_) => widget.onDone!(),       // отправка по Enter
      decoration: InputDecoration(                                                    // вид поля
        labelText: widget.label,                                                      // подпись
        prefixIcon: Icon(widget.icon, size: 20),                                      // значок слева
        suffixIcon: !widget.secret                                                    // пароль ли это
            ? null                                                                    // обычное поле
            : IconButton(                                                             // глазок справа
                icon: Icon(_hidden ? LucideIcons.eye : LucideIcons.eyeOff, size: 20), // открыт или закрыт
                onPressed: () => setState(() => _hidden = !_hidden),                  // показать или скрыть
              ),                                                                      // конец IconButton
      ),                                                                              // конец InputDecoration
    ),                                                                                // конец TextFormField
  );                                                                                  // конец Padding
}                                                                                     // конец класса _AppFieldState

class BusyButton extends StatelessWidget {                                           // кнопка с загрузкой
  const BusyButton({super.key, required this.text, required this.busy, this.onTap}); // поля
  final String text;                                                                 // надпись
  final bool busy;                                                                   // идёт запрос
  final VoidCallback? onTap;                                                         // действие

  @override                                                       // рисуем кнопку
  Widget build(BuildContext context) => FilledButton(             // главная кнопка
    onPressed: busy ? null : onTap,                               // во время запроса не нажать
    child: AnimatedSwitcher(                                      // плавная смена надписи
      duration: const Duration(milliseconds: 220),                // быстро
      child: busy                                                 // что показать
          ? const SizedBox.square(                                // идёт запрос
              key: ValueKey('busy'),                              // отличаем от надписи
              dimension: 22,                                      // размер колёсика
              child: CircularProgressIndicator(strokeWidth: 2.4), // колёсико
            )                                                     // конец square
          : Text(text, key: ValueKey(text)),                      // обычная надпись
    ),                                                            // конец AnimatedSwitcher
  );                                                              // конец FilledButton
}                                                                 // конец класса BusyButton

class RoundButton extends StatelessWidget {                                                                  // круглая кнопка со значком
  const RoundButton(this.icon, {super.key, required this.onTap, required this.hint, this.color, this.back}); // поля
  final IconData icon;                                                                                       // значок
  final VoidCallback onTap;                                                                                  // действие
  final String hint;                                                                                         // подсказка
  final Color? color;                                                                                        // цвет значка
  final Color? back;                                                                                         // цвет фона

  @override                                                                       // рисуем кнопку
  Widget build(BuildContext context) => IconButton(                               // кнопка-значок
    onPressed: onTap,                                                             // действие
    tooltip: hint,                                                                // подсказка при наведении
    icon: Icon(icon, size: 21, color: color),                                     // значок
    style: IconButton.styleFrom(                                                  // вид
      fixedSize: const Size.square(46),                                           // размер
      backgroundColor: back ?? Theme.of(context).colorScheme.surfaceContainerLow, // фон
    ),                                                                            // конец styleFrom
  );                                                                              // конец IconButton
}                                                                                 // конец класса RoundButton
