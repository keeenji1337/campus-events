import 'package:flutter/material.dart'; // базовые виджеты

class PhoneFrame extends StatelessWidget {            // вид телефона на большом экране
  const PhoneFrame({super.key, required this.child}); // внутри — приложение
  final Widget child;                                 // содержимое

  @override                                                                                       // рисуем рамку
  Widget build(BuildContext context) {                                                            // построение виджета
    final media = MediaQuery.of(context);                                                         // размеры окна
    if (media.size.width < 600) return child;                                                     // настоящий телефон — без рамки
    final height = (media.size.height - 32).clamp(0.0, 900.0).floorToDouble();                    // высота в целых пикселях
    final size = Size(430, height);                                                               // размер как у телефона
    final rect = Offset(                                                                          // место по центру
      ((media.size.width - size.width) / 2).floorToDouble(),                                      // слева, без дробей
      ((media.size.height - size.height) / 2).floorToDouble(),                                    // сверху, без дробей
    ) & size;                                                                                     // точка и размер
    final dark = Theme.of(context).brightness == Brightness.dark;                                 // тёмная ли тема
    return CustomPaint(                                                                           // края рисуем поверх — ничего не просвечивает
      foregroundPainter: _Border(rect, dark ? const Color(0xFF060A0B) : const Color(0xFFDDE6E7)), // фон вокруг
      child: Stack(                                                                               // приложение на своём месте
        children: [                                                                               // один слой
          Positioned.fromRect(                                                                    // точное место
            rect: rect,                                                                           // рамка телефона
            child: RepaintBoundary(                                                               // рисуется отдельно от рамки
              child: MediaQuery(                                                                  // сообщаем экранам новый размер
                data: media.copyWith(size: size, padding: EdgeInsets.zero),                       // без системных отступов
                child: child,                                                                     // само приложение
              ),                                                                                  // конец MediaQuery
            ),                                                                                    // конец RepaintBoundary
          ),                                                                                      // конец fromRect
        ],                                                                                        // конец списка children
      ),                                                                                          // конец Stack
    );                                                                                            // конец CustomPaint
  }                                                                                               // конец build
}                                                                                                 // конец класса PhoneFrame

class _Border extends CustomPainter {   // фон вокруг телефона
  const _Border(this.rect, this.color); // место телефона и цвет
  final Rect rect;                      // место телефона
  final Color color;                    // цвет фона

  @override                                                   // рисуем фон
  void paint(Canvas canvas, Size size) => canvas.drawDRRect(  // всё, кроме телефона
    RRect.fromRectAndRadius(Offset.zero & size, Radius.zero), // снаружи — весь экран
    RRect.fromRectAndRadius(rect, const Radius.circular(32)), // внутри — круглые углы
    Paint()..color = color,                                   // цвет
  );                                                          // конец drawDRRect

  @override                               // нажатия проходят сквозь фон
  bool hitTest(Offset position) => false; // фон не мешает

  @override                                                                  // нужно ли перерисовать
  bool shouldRepaint(_Border old) => old.rect != rect || old.color != color; // если изменились
}                                                                            // конец класса _Border
