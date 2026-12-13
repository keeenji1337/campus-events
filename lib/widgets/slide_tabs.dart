import 'package:flutter/material.dart'; // базовые виджеты
import '../utils/app_theme.dart';       // длительность анимаций
import '../utils/helpers.dart';         // цвета

class SlideTabs extends StatelessWidget {                                                       // переключатель с бегунком
  const SlideTabs({super.key, required this.labels, required this.index, required this.onTap}); // поля
  final List<String> labels;                                                                    // надписи
  final int index;                                                                              // что выбрано
  final ValueChanged<int> onTap;                                                                // что сделать

  @override                                                                        // рисуем переключатель
  Widget build(BuildContext context) => Container(                                 // дорожка
    height: 48,                                                                    // высота
    padding: const EdgeInsets.all(4),                                              // отступ бегунка от края
    decoration: BoxDecoration(                                                     // оформление
      color: context.card,                                                         // фон дорожки
      borderRadius: BorderRadius.circular(16),                                     // круглые углы
    ),                                                                             // конец BoxDecoration
    child: Stack(                                                                  // бегунок под надписями
      children: [                                                                  // слои
        AnimatedAlign(                                                             // бегунок скользит
          alignment: Alignment(-1 + 2 * index / (labels.length - 1), 0),           // под выбранную надпись
          duration: const Duration(milliseconds: 280),                             // плавно
          curve: Curves.easeOutCubic,                                              // с замедлением
          child: FractionallySizedBox(                                             // доля ширины
            widthFactor: 1 / labels.length,                                        // одна надпись
            heightFactor: 1,                                                       // вся высота
            child: DecoratedBox(                                                   // сам бегунок
              decoration: BoxDecoration(                                           // оформление
                color: context.colors.onSurface,                                   // контрастный цвет
                borderRadius: BorderRadius.circular(12),                           // круглые углы
              ),                                                                   // конец BoxDecoration
            ),                                                                     // конец DecoratedBox
          ),                                                                       // конец FractionallySizedBox
        ),                                                                         // конец AnimatedAlign
        Row(                                                                       // надписи
          children: [                                                              // все варианты
            for (final (i, label) in labels.indexed)                               // каждый вариант
              Expanded(                                                            // равная ширина
                child: GestureDetector(                                            // ловим нажатие
                  behavior: HitTestBehavior.opaque,                                // вся область
                  onTap: () => onTap(i),                                           // выбрать
                  child: Center(                                                   // по центру
                    child: AnimatedDefaultTextStyle(                               // цвет меняется плавно
                      duration: fast,                                              // быстро
                      style: TextStyle(                                            // стиль надписи
                        fontFamily: 'Onest',                                       // основной шрифт
                        fontSize: 14,                                              // размер
                        fontWeight: FontWeight.w700,                               // жирный
                        color: i == index ? context.colors.surface : context.soft, // на бегунке — обратный
                      ),                                                           // конец TextStyle
                      child: Text(label, maxLines: 1),                             // надпись
                    ),                                                             // конец AnimatedDefaultTextStyle
                  ),                                                               // конец Center
                ),                                                                 // конец GestureDetector
              ),                                                                   // конец Expanded
          ],                                                                       // конец списка children
        ),                                                                         // конец Row
      ],                                                                           // конец списка children
    ),                                                                             // конец Stack
  );                                                                               // конец Container
}                                                                                  // конец класса SlideTabs
