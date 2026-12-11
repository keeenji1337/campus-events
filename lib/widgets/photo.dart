import 'package:flutter/material.dart'; // базовые виджеты

class Photo extends StatelessWidget {                                 // фотография из папки assets
  const Photo(this.name, {super.key, this.align = Alignment.center}); // имя файла и положение
  final String name;                                                  // имя без расширения
  final Alignment align;                                              // какая часть видна

  @override                                              // рисуем фото
  Widget build(BuildContext context) => Image.asset(     // картинка из сборки
    'assets/images/$name.webp',                          // путь к файлу
    fit: BoxFit.cover,                                   // заполняет всё место
    alignment: align,                                    // видимая часть
    gaplessPlayback: true,                               // без мигания при смене
    frameBuilder: (_, child, frame, ready) => ready      // уже в памяти
        ? child                                          // показываем сразу
        : AnimatedOpacity(                               // иначе проявляем
            opacity: frame == null ? 0 : 1,              // пока грузится — прозрачно
            duration: const Duration(milliseconds: 300), // плавно
            child: child,                                // сама картинка
          ),                                             // конец AnimatedOpacity
  );                                                     // конец asset
}                                                        // конец класса Photo

class Cover extends StatelessWidget {                                                                              // фото со скруглением и надписями
  const Cover(this.photo, {super.key, this.radius = 20, this.align = Alignment.center, this.overlay, this.shade}); // поля
  final String photo;                                                                                              // какое фото
  final double radius;                                                                                             // скругление углов
  final Alignment align;                                                                                           // какая часть видна
  final Widget? overlay;                                                                                           // надписи поверх
  final double? shade;                                                                                             // сила затемнения от 0 до 1

  @override                                                                         // рисуем обложку
  Widget build(BuildContext context) {                                              // построение виджета
    final dark = shade ?? (overlay == null ? 0 : 1);                                // под надписи затемняем
    return ClipRRect(                                                               // обрезаем углы
      borderRadius: BorderRadius.circular(radius),                                  // радиус
      clipBehavior: overlay == null ? Clip.antiAlias : Clip.antiAliasWithSaveLayer, // все слои режем разом
      child: Stack(                                                                 // слои друг на друге
        fit: StackFit.expand,                                                       // на всё место
        clipBehavior: Clip.none,                                                    // запас в пиксель не обрезаем
        children: [                                                                 // слои
          Shaded(photo, align: align, shade: dark.toDouble()),                      // фото с затемнением
          ?overlay,                                                                 // надписи сверху
        ],                                                                          // конец списка children
      ),                                                                            // конец Stack
    );                                                                              // конец ClipRRect
  }                                                                                 // конец build
}                                                                                   // конец класса Cover

class Shaded extends StatelessWidget {                                                  // фото с затемнением под текст
  const Shaded(this.photo, {super.key, this.align = Alignment.center, this.shade = 1}); // поля
  final String photo;                                                                   // какое фото
  final Alignment align;                                                                // какая часть видна
  final double shade;                                                                   // сила затемнения

  @override                                                                                         // рисуем слои
  Widget build(BuildContext context) => Stack(                                                      // слои друг на друге
    clipBehavior: Clip.none,                                                                        // не обрезаем запас
    children: [                                                                                     // слои чуть больше рамки, чтобы край не просвечивал
      Positioned.fill(left: -1, top: -1, right: -1, bottom: -1, child: Photo(photo, align: align)), // фото
      if (shade > 0)                                                                                // нужно ли затемнять
        Positioned.fill(                                                                            // поверх фото
          left: -1,                                                                                 // запас слева
          top: -1,                                                                                  // запас сверху
          right: -1,                                                                                // запас справа
          bottom: -1,                                                                               // запас снизу
          child: DecoratedBox(                                                                      // затемнение
            decoration: BoxDecoration(                                                              // оформление
              gradient: LinearGradient(                                                             // переход
                begin: Alignment.topCenter,                                                         // сверху почти прозрачно
                end: Alignment.bottomCenter,                                                        // снизу темно
                colors: [_black(0.25), _black(0), _black(0.94)],                                    // три ступени
                stops: const [0, 0.3, 0.92],                                                        // где какая
              ),                                                                                    // конец LinearGradient
            ),                                                                                      // конец BoxDecoration
          ),                                                                                        // конец DecoratedBox
        ),                                                                                          // конец fill
    ],                                                                                              // конец списка children
  );                                                                                                // конец Stack

  Color _black(double strength) => Color.fromRGBO(0, 0, 0, strength * shade); // чёрный нужной силы
}                                                                             // конец класса Shaded

class HeroCover extends StatelessWidget {                               // обложка, которая перелетает между экранами
  const HeroCover({super.key, required this.tag, required this.cover}); // метка и обложка
  final String tag;                                                     // одинаковая на обоих экранах
  final Cover cover;                                                    // что перелетает

  @override                                                 // рисуем обложку
  Widget build(BuildContext context) => Hero(               // общий элемент двух экранов
    tag: tag,                                               // по метке находят друг друга
    createRectTween: (a, b) => RectTween(begin: a, end: b), // летит по прямой
    flightShuttleBuilder: _fly,                             // как выглядит в полёте
    child: cover,                                           // обложка
  );                                                        // конец Hero

  static Widget _fly(                                               // вид обложки в полёте
    BuildContext context,                                           // где рисуем
    Animation<double> animation,                                    // ход полёта
    HeroFlightDirection direction,                                  // туда или обратно
    BuildContext from,                                              // откуда
    BuildContext to,                                                // куда
  ) {                                                               // собираем вид
    final a = (from.widget as Hero).child as Cover;                 // обложка первого экрана
    final b = (to.widget as Hero).child as Cover;                   // обложка второго экрана
    final push = direction == HeroFlightDirection.push;             // летим вперёд
    final (small, big) = push ? (a, b) : (b, a);                    // карточка и большое фото
    return AnimatedBuilder(                                         // каждый кадр
      animation: animation,                                         // 0 — карточка, 1 — большое фото
      builder: (_, _) {                                             // рисуем кадр
        final v = animation.value;                                  // положение полёта
        return Material(                                            // основа для текста
          type: MaterialType.transparency,                          // без фона
          child: Cover(                                             // обложка
            small.photo,                                            // то же фото
            radius: small.radius + (big.radius - small.radius) * v, // углы меняются плавно
            align: Alignment.lerp(small.align, big.align, v)!,      // кадр без скачка
            shade: small.overlay == null ? 0 : 1 - v,               // затемнение уходит вместе с надписями
            overlay: Opacity(                                       // надписи карточки
              opacity: (1 - v * 2.5).clamp(0, 1),                   // исчезают в начале, появляются в конце
              child: small.overlay,                                 // надписи
            ),                                                      // конец Opacity
          ),                                                        // конец Cover
        );                                                          // конец Material
      },                                                            // конец builder
    );                                                              // конец AnimatedBuilder
  }                                                                 // конец блока
}                                                                   // конец класса HeroCover
