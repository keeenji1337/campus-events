import 'package:flutter/material.dart'; // базовые виджеты
import 'photo.dart';                    // фотография

class MovingPhoto extends StatefulWidget {   // фото, которое медленно приближается
  const MovingPhoto(this.name, {super.key}); // какое фото
  final String name;                         // имя файла

  @override                                                // создаём состояние
  State<MovingPhoto> createState() => _MovingPhotoState(); // хранит анимацию
}                                                          // конец класса MovingPhoto

class _MovingPhotoState extends State<MovingPhoto> with SingleTickerProviderStateMixin { // одна анимация
  late final _time = AnimationController(                                                // управление временем
    vsync: this,                                                                         // синхронно с экраном
    duration: const Duration(seconds: 14),                                               // очень медленно
  )..repeat(reverse: true);                                                              // туда и обратно

  @override          // при удалении
  void dispose() {   // освобождаем ресурсы
    _time.dispose(); // останавливаем
    super.dispose(); // стандартное завершение
  }                  // конец dispose

  @override                                                                                        // рисуем фото
  Widget build(BuildContext context) => ClipRect(                                                  // не выходим за край
    child: ScaleTransition(                                                                        // меняем масштаб
      scale: _time.drive(Tween(begin: 1.0, end: 1.12).chain(CurveTween(curve: Curves.easeInOut))), // до 112%
      child: Photo(widget.name),                                                                   // само фото
    ),                                                                                             // конец ScaleTransition
  );                                                                                               // конец ClipRect
}                                                                                                  // конец класса _MovingPhotoState
