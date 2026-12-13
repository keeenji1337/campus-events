import 'dart:math';                                      // число пи
import 'package:flutter/material.dart';                  // базовые виджеты
import 'package:lucide_icons_flutter/lucide_icons.dart'; // набор значков
import '../models/app_user.dart';                        // пользователь
import '../utils/app_theme.dart';                        // шрифт и цвета
import '../utils/helpers.dart';                          // тексты
import 'ticket.dart';                                    // штрихкод

class StudentCard extends StatefulWidget {                     // студенческий билет
  const StudentCard(this.user, {super.key, this.flip = true}); // чей и можно ли перевернуть
  final AppUser user;                                          // владелец
  final bool flip;                                             // переворачивается ли

  @override                                                // создаём состояние
  State<StudentCard> createState() => _StudentCardState(); // хранит переворот
}                                                          // конец класса StudentCard

class _StudentCardState extends State<StudentCard> with SingleTickerProviderStateMixin { // одна анимация
  late final _turn = AnimationController(                                                // переворот
    vsync: this,                                                                         // синхронно с экраном
    duration: const Duration(milliseconds: 600),                                         // длительность
  );                                                                                     // конец AnimationController

  void _tap() => _turn.value < 0.5 ? _turn.forward() : _turn.reverse(); // туда или обратно

  @override          // при удалении
  void dispose() {   // освобождаем ресурсы
    _turn.dispose(); // останавливаем
    super.dispose(); // стандартное завершение
  }                  // конец dispose

  @override                                                              // рисуем карту
  Widget build(BuildContext context) => GestureDetector(                 // ловим нажатие
    onTap: widget.flip ? _tap : null,                                    // перевернуть
    child: AnimatedBuilder(                                              // каждый кадр
      animation: _turn,                                                  // ход переворота
      builder: (context, _) {                                            // рисуем кадр
        final angle = Curves.easeInOutCubic.transform(_turn.value) * pi; // угол
        final back = angle > pi / 2;                                     // видна ли обратная сторона
        return Transform(                                                // поворот в объёме
          alignment: Alignment.center,                                   // вокруг центра
          transform: Matrix4.identity()                                  // основа
            ..setEntry(3, 2, 0.0012)                                     // перспектива
            ..rotateY(back ? angle - pi : angle),                        // текст не зеркальный
          child: back ? _Back(widget.user) : _Front(widget.user),        // нужная сторона
        );                                                               // конец Transform
      },                                                                 // конец builder
    ),                                                                   // конец AnimatedBuilder
  );                                                                     // конец GestureDetector
}                                                                        // конец класса _StudentCardState

class _Base extends StatelessWidget { // основа карты
  const _Base({required this.child}); // содержимое
  final Widget child;                 // содержимое

  @override                                                                                   // рисуем основу
  Widget build(BuildContext context) => AspectRatio(                                          // пропорции пластиковой карты
    aspectRatio: 1.6,                                                                         // ширина к высоте
    child: ClipRRect(                                                                         // круглые углы
      borderRadius: BorderRadius.circular(24),                                                // радиус
      child: ColoredBox(                                                                      // фон
        color: petrol,                                                                        // цвет бренда
        child: Stack(                                                                         // слои
          children: [                                                                         // слои
            Positioned(                                                                       // большая шапка на фоне
              right: -34,                                                                     // выходит за край
              bottom: -44,                                                                    // выходит за край
              child: Icon(                                                                    // значок
                LucideIcons.graduationCap,                                                    // академическая шапка
                size: 210,                                                                    // крупно
                color: Colors.white.withValues(alpha: 0.06),                                  // едва заметно
              ),                                                                              // конец Icon
            ),                                                                                // конец Positioned
            Positioned.fill(child: Padding(padding: const EdgeInsets.all(22), child: child)), // содержимое
          ],                                                                                  // конец списка children
        ),                                                                                    // конец Stack
      ),                                                                                      // конец ColoredBox
    ),                                                                                        // конец ClipRRect
  );                                                                                          // конец AspectRatio
}                                                                                             // конец класса _Base

class _Front extends StatelessWidget { // лицевая сторона
  const _Front(this.user);             // владелец
  final AppUser user;                  // владелец

  @override                                                                                               // рисуем сторону
  Widget build(BuildContext context) {                                                                    // построение виджета
    final study = [user.faculty, user.group].where((s) => s.isNotEmpty).join(' · ');                      // факультет и группа
    return _Base(                                                                                         // основа карты
      child: Column(                                                                                      // сверху вниз
        crossAxisAlignment: CrossAxisAlignment.start,                                                     // по левому краю
        children: [                                                                                       // части
          Row(                                                                                            // верхняя строка
            children: [                                                                                   // элементы
              Expanded(                                                                                   // название занимает остаток
                child: Text(                                                                              // сам текст
                  'Campus Events',                                                                        // название
                  maxLines: 1,                                                                            // одна строка
                  style: poster(16, color: Colors.white),                                                 // плакатный
                ),                                                                                        // конец Text
              ),                                                                                          // конец Expanded
              Text(context.t.studentCard, style: const TextStyle(color: Colors.white60, fontSize: 12.5)), // вид карты
            ],                                                                                            // конец списка children
          ),                                                                                              // конец Row
          const Spacer(),                                                                                 // свободное место
          Row(                                                                                            // аватар и имя
            children: [                                                                                   // элементы
              Container(                                                                                  // квадрат с буквами
                width: 62,                                                                                // ширина
                height: 72,                                                                               // высота
                alignment: Alignment.center,                                                              // по центру
                decoration: BoxDecoration(                                                                // оформление
                  color: coral,                                                                           // коралловый
                  borderRadius: BorderRadius.circular(16),                                                // круглые углы
                ),                                                                                        // конец BoxDecoration
                child: Text(user.initials, style: poster(28, color: Colors.white)),                       // «ДА»
              ),                                                                                          // конец Container
              const SizedBox(width: 16),                                                                  // отступ
              Expanded(                                                                                   // текст занимает остаток
                child: Column(                                                                            // сверху вниз
                  crossAxisAlignment: CrossAxisAlignment.start,                                           // по левому краю
                  children: [                                                                             // строки
                    Text(                                                                                 // имя
                      user.name.isEmpty ? context.t.yourName : user.name,                                 // имя или подсказка
                      maxLines: 1,                                                                        // одна строка
                      overflow: TextOverflow.ellipsis,                                                    // лишнее — многоточие
                      style: poster(26, color: Colors.white),                                             // плакатный
                    ),                                                                                    // конец Text
                    Text(                                                                                 // учёба
                      study.isEmpty ? user.email : study,                                                 // или почта
                      maxLines: 1,                                                                        // одна строка
                      overflow: TextOverflow.ellipsis,                                                    // лишнее — многоточие
                      style: const TextStyle(color: Colors.white70, fontSize: 13.5),                      // светлый
                    ),                                                                                    // конец Text
                  ],                                                                                      // конец списка children
                ),                                                                                        // конец Column
              ),                                                                                          // конец Expanded
            ],                                                                                            // конец списка children
          ),                                                                                              // конец Row
        ],                                                                                                // конец списка children
      ),                                                                                                  // конец Column
    );                                                                                                    // конец _Base
  }                                                                                                       // конец build
}                                                                                                         // конец класса _Front

class _Back extends StatelessWidget { // обратная сторона
  const _Back(this.user);             // владелец
  final AppUser user;                 // владелец

  @override                                                                                           // рисуем сторону
  Widget build(BuildContext context) {                                                                // построение виджета
    final code = ticketCode(user.id, user.email);                                                     // номер карты
    return _Base(                                                                                     // основа карты
      child: Column(                                                                                  // сверху вниз
        crossAxisAlignment: CrossAxisAlignment.start,                                                 // по левому краю
        children: [                                                                                   // части
          Text(user.email, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)), // почта
          const SizedBox(height: 4),                                                                  // отступ
          Text('№ $code', style: const TextStyle(color: Colors.white60)),                             // номер
          const Spacer(),                                                                             // свободное место
          SizedBox(                                                                                   // штрихкод
            width: double.infinity,                                                                   // на всю ширину
            height: 64,                                                                               // высота
            child: CustomPaint(painter: BarcodePainter(code, Colors.white)),                          // полоски
          ),                                                                                          // конец SizedBox
        ],                                                                                            // конец списка children
      ),                                                                                              // конец Column
    );                                                                                                // конец _Base
  }                                                                                                   // конец build
}                                                                                                     // конец класса _Back
