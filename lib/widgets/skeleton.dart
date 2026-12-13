import 'package:flutter/material.dart'; // базовые виджеты

class Skeleton extends StatefulWidget {                           // мерцающие заготовки при загрузке
  const Skeleton({super.key, this.count = 3, this.height = 190}); // сколько и какой высоты
  final int count;                                                // количество заготовок
  final double height;                                            // высота одной

  @override                                          // создаём состояние
  State<Skeleton> createState() => _SkeletonState(); // хранит анимацию
}                                                    // конец класса Skeleton

class _SkeletonState extends State<Skeleton> with SingleTickerProviderStateMixin { // одна анимация на все
  late final _control = AnimationController(                                       // управление временем
    vsync: this,                                                                   // синхронно с экраном
    duration: const Duration(milliseconds: 900),                                   // одно мерцание
    lowerBound: 0.35,                                                              // самое бледное
  )..repeat(reverse: true);                                                        // туда и обратно

  @override             // при удалении
  void dispose() {      // освобождаем ресурсы
    _control.dispose(); // останавливаем мерцание
    super.dispose();    // стандартное завершение
  }                     // конец dispose

  @override                                                                               // рисуем заготовки
  Widget build(BuildContext context) => FadeTransition(                                   // меняем прозрачность
    opacity: _control,                                                                    // по таймеру
    child: Column(                                                                        // сверху вниз
      children: [                                                                         // список заготовок
        for (var i = 0; i < widget.count; i++)                                            // нужное количество
          Container(                                                                      // одна заготовка
            height: widget.height,                                                        // высота
            margin: const EdgeInsets.only(bottom: 14),                                    // отступ снизу
            decoration: BoxDecoration(                                                    // оформление
              color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.4), // серый цвет
              borderRadius: BorderRadius.circular(22),                                    // как у карточек
            ),                                                                            // конец BoxDecoration
          ),                                                                              // конец Container
      ],                                                                                  // конец списка children
    ),                                                                                    // конец Column
  );                                                                                      // конец FadeTransition
}                                                                                         // конец класса _SkeletonState
