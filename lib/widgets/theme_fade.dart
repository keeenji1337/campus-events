import 'dart:ui' as ui;                  // снимок экрана
import 'package:flutter/material.dart';  // базовые виджеты
import 'package:flutter/rendering.dart'; // доступ к рисунку экрана

class ThemeFade extends StatefulWidget {             // плавная смена темы
  const ThemeFade({super.key, required this.child}); // внутри — приложение
  final Widget child;                                // содержимое

  static void run(BuildContext context, VoidCallback change) =>         // сменить тему красиво
      context.findAncestorStateOfType<_ThemeFadeState>()!._run(change); // находим себя выше по дереву

  @override                                            // создаём состояние
  State<ThemeFade> createState() => _ThemeFadeState(); // хранит снимок
}                                                      // конец класса ThemeFade

class _ThemeFadeState extends State<ThemeFade> with SingleTickerProviderStateMixin {                // с анимацией
  late final _fade = AnimationController(vsync: this, duration: const Duration(milliseconds: 300)); // ход
  final _screen = GlobalKey();                                                                      // что фотографируем
  ui.Image? _old;                                                                                   // снимок старой темы

  void _run(VoidCallback change) {                               // смена темы
    final box = _screen.currentContext?.findRenderObject();      // рисунок экрана
    if (box is RenderRepaintBoundary) {                          // есть что снимать
      final ratio = MediaQuery.devicePixelRatioOf(context);      // чёткость экрана
      _old?.dispose();                                           // прошлый снимок не нужен
      setState(() => _old = box.toImageSync(pixelRatio: ratio)); // фотографируем старую тему
      _fade.forward(from: 0).whenComplete(_clear);               // и плавно растворяем снимок
    }                                                            // конец условия
    change();                                                    // под снимком тема меняется сразу
  }                                                              // конец _run

  void _clear() {                // анимация закончилась
    if (!mounted) return;        // приложение закрыто
    _old?.dispose();             // освобождаем память
    setState(() => _old = null); // убираем снимок
  }                              // конец _clear

  @override          // при удалении
  void dispose() {   // освобождаем ресурсы
    _fade.dispose(); // анимация
    _old?.dispose(); // снимок
    super.dispose(); // стандартное завершение
  }                  // конец dispose

  @override                                                 // рисуем слои
  Widget build(BuildContext context) => Stack(              // снимок поверх приложения
    fit: StackFit.expand,                                   // на весь экран
    children: [                                             // слои
      RepaintBoundary(key: _screen, child: widget.child),   // само приложение
      if (_old != null)                                     // идёт смена темы
        IgnorePointer(                                      // не мешает нажимать
          child: FadeTransition(                            // растворяется
            opacity: ReverseAnimation(_fade),               // от 1 до 0
            child: RawImage(image: _old, fit: BoxFit.fill), // снимок старой темы
          ),                                                // конец FadeTransition
        ),                                                  // конец IgnorePointer
    ],                                                      // конец списка children
  );                                                        // конец Stack
}                                                           // конец класса _ThemeFadeState
