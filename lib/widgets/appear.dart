import 'package:flutter/material.dart'; // базовые виджеты
import '../utils/app_theme.dart';       // длительность анимаций

class Appear extends StatefulWidget {                             // плавное появление элемента
  const Appear({super.key, this.index = 0, required this.child}); // номер в списке
  final int index;                                                // чем больше, тем позже
  final Widget child;                                             // что появляется

  @override                                      // создаём состояние
  State<Appear> createState() => _AppearState(); // хранит анимацию
}                                                // конец класса Appear

class _AppearState extends State<Appear>                                                     // состояние появления
    with SingleTickerProviderStateMixin, AutomaticKeepAliveClientMixin {                     // одна анимация, без повтора при прокрутке
  late final _control = AnimationController(vsync: this, duration: smooth);                  // управление временем
  late final _curve = CurvedAnimation(parent: _control, curve: Curves.easeOutCubic);         // мягкое замедление
  late final _slide = Tween(begin: const Offset(0, 0.08), end: Offset.zero).animate(_curve); // снизу вверх

  @override                                                                         // при появлении
  void initState() {                                                                // запуск анимации
    super.initState();                                                              // стандартная подготовка
    final delay = Duration(milliseconds: widget.index < 6 ? 60 * widget.index : 0); // первые идут волной
    Future.delayed(delay, () {                                                      // ждём своей очереди
      if (mounted) _control.forward();                                              // запускаем, если ещё на экране
    });                                                                             // конец delayed
  }                                                                                 // конец initState

  @override             // при удалении
  void dispose() {      // освобождаем ресурсы
    _curve.dispose();   // отключаем кривую
    _control.dispose(); // останавливаем анимацию
    super.dispose();    // стандартное завершение
  }                     // конец dispose

  @override                       // не удалять при прокрутке
  bool get wantKeepAlive => true; // анимация не повторится

  @override                                                          // рисуем элемент
  Widget build(BuildContext context) {                               // построение виджета
    super.build(context);                                            // нужно для сохранения состояния
    return FadeTransition(                                           // меняем прозрачность
      opacity: _curve,                                               // от 0 до 1
      child: SlideTransition(position: _slide, child: widget.child), // и сдвигаем
    );                                                               // конец FadeTransition
  }                                                                  // конец build
}                                                                    // конец класса _AppearState

class Press extends StatefulWidget {                                  // лёгкое сжатие при нажатии
  const Press({super.key, required this.onTap, required this.child}); // действие и содержимое
  final VoidCallback onTap;                                           // что сделать
  final Widget child;                                                 // что сжимается

  @override                                    // создаём состояние
  State<Press> createState() => _PressState(); // помнит нажатие
}                                              // конец класса Press

class _PressState extends State<Press> { // состояние нажатия
  bool _down = false;                    // палец на карточке

  void _set(bool v) => setState(() => _down = v); // обновляем вид

  @override                                          // рисуем элемент
  Widget build(BuildContext context) => MouseRegion( // реакция на мышь
    cursor: SystemMouseCursors.click,                // курсор-рука в браузере
    child: GestureDetector(                          // ловим касания
      onTap: widget.onTap,                           // обычное нажатие
      onTapDown: (_) => _set(true),                  // коснулись
      onTapUp: (_) => _set(false),                   // отпустили
      onTapCancel: () => _set(false),                // увели палец
      child: AnimatedScale(                          // плавно меняем размер
        scale: _down ? 0.97 : 1,                     // чуть меньше при нажатии
        duration: fast,                              // быстро
        curve: Curves.easeOut,                       // с замедлением
        child: widget.child,                         // содержимое
      ),                                             // конец AnimatedScale
    ),                                               // конец GestureDetector
  );                                                 // конец MouseRegion
}                                                    // конец класса _PressState

class SmoothSwitch extends StatelessWidget {                              // смена содержимого без наложения
  const SmoothSwitch({super.key, required this.child, this.grow = true}); // содержимое и рост
  final Widget child;                                                     // что показать
  final bool grow;                                                        // увеличивать ли при появлении

  @override                                                                                        // рисуем смену
  Widget build(BuildContext context) => AnimatedSwitcher(                                          // старое уходит, новое приходит
    duration: smooth,                                                                              // плавно
    switchInCurve: const Interval(0.4, 1, curve: Curves.easeOut),                                  // новое — после старого
    switchOutCurve: const Interval(0.6, 1, curve: Curves.easeIn),                                  // старое исчезает первым
    transitionBuilder: (child, a) => FadeTransition(                                               // проявление
      opacity: a,                                                                                  // прозрачность
      child: ScaleTransition(scale: a.drive(Tween(begin: grow ? 0.97 : 1, end: 1)), child: child), // и лёгкий рост
    ),                                                                                             // конец FadeTransition
    child: child,                                                                                  // содержимое
  );                                                                                               // конец AnimatedSwitcher
}                                                                                                  // конец класса SmoothSwitch
