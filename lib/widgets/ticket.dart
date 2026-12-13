import 'dart:math';                     // случайные числа и углы
import 'package:flutter/material.dart'; // базовые виджеты
import '../models/app_user.dart';       // владелец билета
import '../models/event.dart';          // мероприятие
import '../utils/app_theme.dart';       // шрифт и цвета
import '../utils/category_style.dart';  // цвет категории
import '../utils/helpers.dart';         // тексты и номер билета
import 'appear.dart';                   // сжатие при нажатии
import 'photo.dart';                    // обложки

const _stub = 92.0; // высота отрывной части

class Ticket extends StatelessWidget {                                            // билет на мероприятие
  const Ticket({super.key, required this.event, required this.user, this.onTap}); // поля
  final Event event;                                                              // мероприятие
  final AppUser user;                                                             // владелец
  final VoidCallback? onTap;                                                      // что сделать при нажатии

  @override                                                                               // рисуем билет
  Widget build(BuildContext context) {                                                    // построение виджета
    final body = ClipPath(                                                                // вырезаем форму билета
      clipper: const _TicketShape(),                                                      // с полукругами по бокам
      clipBehavior: Clip.antiAliasWithSaveLayer,                                          // все слои режем разом
      child: ColoredBox(                                                                  // фон билета
        color: context.card,                                                              // цвет карточки
        child: Column(                                                                    // сверху вниз
          mainAxisSize: MainAxisSize.min,                                                 // по размеру содержимого
          children: [                                                                     // части билета
            SizedBox(height: 150, child: _photo(context)),                                // фото с названием
            Padding(                                                                      // когда и где
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),                         // отступы
              child: Row(                                                                 // в строку
                crossAxisAlignment: CrossAxisAlignment.start,                             // по верху
                children: [                                                               // две колонки
                  Expanded(                                                               // когда
                    child: _Label(                                                        // подпись и значение
                      context.t.when,                                                     // «Когда»
                      '${context.date(event.startsAt)}\n${context.time(event.startsAt)}', // дата и время
                    ),                                                                    // конец _Label
                  ),                                                                      // конец Expanded
                  Expanded(child: _Label(context.t.where, event.location)),               // где
                ],                                                                        // конец списка children
              ),                                                                          // конец Row
            ),                                                                            // конец Padding
            SizedBox(height: _stub, child: _code(context)),                               // отрывная часть
          ],                                                                              // конец списка children
        ),                                                                                // конец Column
      ),                                                                                  // конец ColoredBox
    );                                                                                    // конец ClipPath
    if (onTap == null) return body;                                                       // просто картинка
    return Press(onTap: onTap!, child: body);                                             // можно нажать
  }                                                                                       // конец build

  Widget _photo(BuildContext context) => Stack(                                            // фото с названием
    fit: StackFit.expand,                                                                  // на всё место
    clipBehavior: Clip.none,                                                               // запас в пиксель не обрезаем
    children: [                                                                            // слои
      event.isPast                                                                         // уже прошло?
          ? ColorFiltered(colorFilter: grayscale, child: Shaded(event.photo))              // чёрно-белое
          : Shaded(event.photo),                                                           // обычное
      Positioned(                                                                          // обратный отсчёт
        right: 16,                                                                         // справа
        top: 14,                                                                           // сверху
        child: Container(                                                                  // плашка
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),                // отступы
          decoration: BoxDecoration(color: sun, borderRadius: BorderRadius.circular(20)),  // солнечная
          child: Text(                                                                     // сколько осталось
            context.countdown(event.startsAt),                                             // «через 2 дн.»
            style: const TextStyle(color: ink, fontSize: 12, fontWeight: FontWeight.w700), // тёмный
          ),                                                                               // конец Text
        ),                                                                                 // конец Container
      ),                                                                                   // конец Positioned
      Positioned(                                                                          // название
        left: 20,                                                                          // слева
        right: 20,                                                                         // справа
        bottom: 14,                                                                        // снизу
        child: Text(                                                                       // сам текст
          event.title,                                                                     // название
          maxLines: 2,                                                                     // не больше двух строк
          overflow: TextOverflow.ellipsis,                                                 // лишнее — многоточие
          style: poster(25, color: Colors.white),                                          // плакатный
        ),                                                                                 // конец Text
      ),                                                                                   // конец Positioned
    ],                                                                                     // конец списка children
  );                                                                                       // конец Stack

  Widget _code(BuildContext context) {                                                     // отрывная часть с кодом
    final code = ticketCode(event.id, user.id);                                            // номер билета
    return CustomPaint(                                                                    // линия отрыва сверху
      painter: _DashPainter(context.colors.outlineVariant),                                // пунктир
      child: Padding(                                                                      // отступы
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 22),                                // по краям
        child: Row(                                                                        // в строку
          children: [                                                                      // элементы
            Expanded(child: _Label(user.name, '№ $code')),                                 // имя и номер
            SizedBox(                                                                      // штрихкод
              width: 130,                                                                  // ширина
              height: 46,                                                                  // высота
              child: CustomPaint(painter: BarcodePainter(code, context.colors.onSurface)), // полоски
            ),                                                                             // конец SizedBox
          ],                                                                               // конец списка children
        ),                                                                                 // конец Row
      ),                                                                                   // конец Padding
    );                                                                                     // конец CustomPaint
  }                                                                                        // конец _code
}                                                                                          // конец класса Ticket

const grayscale = ColorFilter.matrix(<double>[ // чёрно-белый фильтр
  0.2126, 0.7152, 0.0722, 0, 0,                // красный
  0.2126, 0.7152, 0.0722, 0, 0,                // зелёный
  0.2126, 0.7152, 0.0722, 0, 0,                // синий
  0, 0, 0, 1, 0,                               // прозрачность не меняем
]);                                            // конец matrix

class _Label extends StatelessWidget {  // подпись и значение
  const _Label(this.label, this.value); // два текста
  final String label;                   // подпись
  final String value;                   // значение

  @override                                                                          // рисуем тексты
  Widget build(BuildContext context) => Column(                                      // сверху вниз
    crossAxisAlignment: CrossAxisAlignment.start,                                    // по левому краю
    mainAxisSize: MainAxisSize.min,                                                  // по размеру текста
    children: [                                                                      // строки
      Text(label, maxLines: 1, style: TextStyle(color: context.soft, fontSize: 12)), // подпись
      const SizedBox(height: 2),                                                     // отступ
      Text(value, style: const TextStyle(fontWeight: FontWeight.w700, height: 1.3)), // значение
    ],                                                                               // конец списка children
  );                                                                                 // конец Column
}                                                                                    // конец класса _Label

class _TicketShape extends CustomClipper<Path> { // форма билета
  const _TicketShape();                          // без параметров

  @override                                                                               // строим контур
  Path getClip(Size size) {                                                               // по размеру билета
    final y = size.height - _stub;                                                        // где линия отрыва
    final card = Path()                                                                   // прямоугольник
      ..addRRect(RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(24))); // круглые углы
    final holes = Path()                                                                  // два полукруга
      ..addOval(Rect.fromCircle(center: Offset(0, y), radius: 11))                        // слева
      ..addOval(Rect.fromCircle(center: Offset(size.width, y), radius: 11));              // справа
    return Path.combine(PathOperation.difference, card, holes);                           // вырезаем
  }                                                                                       // конец getClip

  @override                                     // нужна ли новая форма
  bool shouldReclip(_TicketShape old) => false; // форма не меняется
}                                               // конец класса _TicketShape

class _DashPainter extends CustomPainter { // пунктир отрыва
  const _DashPainter(this.color);          // цвет линии
  final Color color;                       // цвет

  @override                                                   // рисуем линию
  void paint(Canvas canvas, Size size) {                      // на холсте
    final brush = Paint()                                     // кисть
      ..color = color                                         // цвет
      ..strokeWidth = 2                                       // толщина
      ..strokeCap = StrokeCap.round;                          // круглые концы
    for (var x = 22.0; x < size.width - 20; x += 10) {        // слева направо
      canvas.drawLine(Offset(x, 0), Offset(x + 4, 0), brush); // короткий штрих
    }                                                         // конец for
  }                                                           // конец paint

  @override                                                   // нужно ли перерисовать
  bool shouldRepaint(_DashPainter old) => old.color != color; // если сменился цвет
}                                                             // конец класса _DashPainter

class BarcodePainter extends CustomPainter {   // штрихкод из номера
  const BarcodePainter(this.code, this.color); // номер и цвет
  final String code;                           // номер
  final Color color;                           // цвет

  @override                                                                             // рисуем полоски
  void paint(Canvas canvas, Size size) {                                                // на холсте
    final random = Random(textHash(code));                                              // одинаковый номер — одинаковый код
    final brush = Paint()..color = color;                                               // кисть
    var x = 0.0;                                                                        // начало слева
    while (x < size.width) {                                                            // до правого края
      final w = 1.0 + random.nextInt(3);                                                // толщина полоски
      canvas.drawRect(Rect.fromLTWH(x, 0, min(w, size.width - x), size.height), brush); // полоска
      x += w + 1.5 + random.nextInt(3);                                                 // пробел
    }                                                                                   // конец цикла
  }                                                                                     // конец paint

  @override                                                                         // нужно ли перерисовать
  bool shouldRepaint(BarcodePainter old) => old.code != code || old.color != color; // если изменились данные
}                                                                                   // конец класса BarcodePainter

Future<void> showTicket(BuildContext context, Event event, AppUser user, {bool party = false}) { // показать билет
  return showGeneralDialog<void>(                                                                // окно поверх экрана
    context: context,                                                                            // где показать
    barrierDismissible: true,                                                                    // закрыть нажатием мимо
    barrierLabel: 'ticket',                                                                      // имя для озвучки
    barrierColor: const Color(0xD9000000),                                                       // тёмный фон
    transitionDuration: const Duration(milliseconds: 520),                                       // длительность появления
    transitionBuilder: (_, animation, _, child) => FadeTransition(                               // проявление
      opacity: CurvedAnimation(parent: animation, curve: const Interval(0, 0.5)),                // быстро
      child: SlideTransition(                                                                    // и выезд снизу
        position: Tween(begin: const Offset(0, 0.35), end: Offset.zero)                          // с трети экрана
            .animate(CurvedAnimation(                                                            // ход движения
          parent: animation,                                                                     // время окна
          curve: Curves.easeOutBack,                                                             // с лёгким отскоком
          reverseCurve: Curves.easeIn,                                                           // назад без отскока
        )),                                                                                      // конец animate
        child: child,                                                                            // содержимое
      ),                                                                                         // конец SlideTransition
    ),                                                                                           // конец FadeTransition
    pageBuilder: (c, _, _) => _TicketDialog(event: event, user: user, party: party),             // содержимое
  );                                                                                             // конец showGeneralDialog
}                                                                                                // конец showTicket

class _TicketDialog extends StatelessWidget {                                          // окно с билетом
  const _TicketDialog({required this.event, required this.user, required this.party}); // поля
  final Event event;                                                                   // мероприятие
  final AppUser user;                                                                  // владелец
  final bool party;                                                                    // праздновать ли

  @override                                                                          // рисуем окно
  Widget build(BuildContext context) => Material(                                    // основа для текста
    type: MaterialType.transparency,                                                 // без фона
    child: Stack(                                                                    // слои
      children: [                                                                    // слои
        Center(                                                                      // по центру
          child: SingleChildScrollView(                                              // если экран маленький
            padding: const EdgeInsets.all(26),                                       // отступы
            child: Column(                                                           // сверху вниз
              children: [                                                            // элементы
                if (party) ...[                                                      // только что записались
                  Text(context.t.gotTicket, style: poster(38, color: Colors.white)), // «Билет ваш!»
                  const SizedBox(height: 20),                                        // отступ
                ],                                                                   // конец списка
                Ticket(event: event, user: user),                                    // билет
                const SizedBox(height: 18),                                          // отступ
                Text(                                                                // подсказка
                  context.t.gotTicketText,                                           // «Покажите на входе»
                  textAlign: TextAlign.center,                                       // по центру
                  style: const TextStyle(color: Colors.white70),                     // светлая
                ),                                                                   // конец Text
                const SizedBox(height: 18),                                          // отступ
                FilledButton(                                                        // кнопка
                  onPressed: () => Navigator.pop(context),                           // закрыть
                  child: Text(context.t.great),                                      // «Отлично»
                ),                                                                   // конец FilledButton
              ],                                                                     // конец списка children
            ),                                                                       // конец Column
          ),                                                                         // конец SingleChildScrollView
        ),                                                                           // конец Center
        if (party)                                                                   // праздник
          Positioned.fill(                                                           // на весь экран
            child: IgnorePointer(child: Confetti(event.category.color)),             // конфетти не мешает нажимать
          ),                                                                         // конец fill
      ],                                                                             // конец списка children
    ),                                                                               // конец Stack
  );                                                                                 // конец Material
}                                                                                    // конец класса _TicketDialog

class Confetti extends StatefulWidget {    // падающее конфетти
  const Confetti(this.color, {super.key}); // цвет категории
  final Color color;                       // цвет

  @override                                          // создаём состояние
  State<Confetti> createState() => _ConfettiState(); // хранит анимацию
}                                                    // конец класса Confetti

class _ConfettiState extends State<Confetti> with SingleTickerProviderStateMixin {                  // одна анимация
  late final _time = AnimationController(vsync: this, duration: const Duration(milliseconds: 2400)) // время
    ..forward();                                                                                    // запускаем сразу

  @override          // при удалении
  void dispose() {   // освобождаем ресурсы
    _time.dispose(); // останавливаем
    super.dispose(); // стандартное завершение
  }                  // конец dispose

  @override                                                             // рисуем
  Widget build(BuildContext context) => RepaintBoundary(                // перерисовываем только конфетти
    child: CustomPaint(painter: _ConfettiPainter(_time, widget.color)), // частицы
  );                                                                    // конец RepaintBoundary
}                                                                       // конец класса _ConfettiState

class _ConfettiPainter extends CustomPainter {                    // рисует частицы
  _ConfettiPainter(this.time, this.color) : super(repaint: time); // обновляется по времени
  final Animation<double> time;                                   // ход анимации
  final Color color;                                              // цвет категории

  @override                                                                                    // рисуем кадр
  void paint(Canvas canvas, Size size) {                                                       // на холсте
    final random = Random(7);                                                                  // одни и те же частицы
    final palette = [color, coral, sun, Colors.white];                                         // цвета
    final t = time.value;                                                                      // прошедшее время
    for (var i = 0; i < 70; i++) {                                                             // каждая частица
      final x0 = random.nextDouble();                                                          // откуда
      final speed = 0.7 + random.nextDouble() * 0.9;                                           // скорость
      final sway = sin(t * 9 + i) * 14;                                                        // покачивание
      final y = (-0.15 + t * speed * 1.2) * size.height;                                       // высота
      final brush = Paint()                                                                    // кисть
        ..color = palette[i % 4].withValues(alpha: (1 - t * t).clamp(0, 1));                   // к концу исчезает
      canvas.save();                                                                           // запоминаем холст
      canvas.translate(x0 * size.width + sway, y);                                             // место частицы
      canvas.rotate(t * 8 + i);                                                                // вращение
      canvas.drawRRect(                                                                        // бумажка
        RRect.fromRectAndRadius(const Rect.fromLTWH(-4, -6, 8, 12), const Radius.circular(2)), // размер
        brush,                                                                                 // цвет
      );                                                                                       // конец drawRRect
      canvas.restore();                                                                        // возвращаем холст
    }                                                                                          // конец for
  }                                                                                            // конец paint

  @override                                          // нужно ли перерисовать
  bool shouldRepaint(_ConfettiPainter old) => false; // обновляет время
}                                                    // конец класса _ConfettiPainter
