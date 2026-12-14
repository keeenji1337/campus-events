import 'package:flutter/material.dart';                  // базовые виджеты
import 'package:flutter_bloc/flutter_bloc.dart';         // чтение состояния
import 'package:lucide_icons_flutter/lucide_icons.dart'; // набор значков
import '../bloc/registrations_cubit.dart';               // мои записи
import '../models/event.dart';                           // мероприятие
import '../screens/event_details_screen.dart';           // экран подробностей
import '../utils/app_theme.dart';                        // шрифт и цвета
import '../utils/category_style.dart';                   // цвет категории
import '../utils/helpers.dart';                          // тексты и даты
import 'appear.dart';                                    // сжатие при нажатии
import 'photo.dart';                                     // обложки

Future<void> openEvent(BuildContext context, String id, String tag) async {         // открыть мероприятие
  for (final edge in [                                                              // сначала показываем карточку целиком
    ScrollPositionAlignmentPolicy.keepVisibleAtEnd,                                 // если спряталась снизу
    ScrollPositionAlignmentPolicy.keepVisibleAtStart,                               // если спряталась сверху
  ]) {                                                                              // чтобы полёт обложки был чистым
    await Scrollable.ensureVisible(context, duration: fast, alignmentPolicy: edge); // докручиваем
    if (!context.mounted) return;                                                   // экран закрыли
  }                                                                                 // конец блока
  await context.open<void>(EventDetailsScreen(id: id, tag: tag), slide: false);     // обложка летит сама
}                                                                                   // конец openEvent

class EventPoster extends StatelessWidget {                                                 // большая афиша мероприятия
  const EventPoster({super.key, required this.event, required this.onTap, this.shift = 0}); // поля
  final Event event;                                                                        // мероприятие
  final VoidCallback onTap;                                                                 // что сделать при нажатии
  final double shift;                                                                       // сдвиг от центра для объёма

  @override                                            // рисуем афишу
  Widget build(BuildContext context) => Press(         // сжимается при нажатии
    onTap: onTap,                                      // открыть
    child: HeroCover(                                  // обложка перелетит на экран события
      tag: 'poster-${event.id}',                       // метка перехода
      cover: Cover(                                    // фото с надписями
        event.photo,                                   // фото события
        radius: 28,                                    // круглые углы
        align: Alignment(shift.clamp(-1, 1) * 0.7, 0), // фото едет медленнее карточки
        overlay: _PosterText(event),                   // надписи
      ),                                               // конец Cover
    ),                                                 // конец HeroCover
  );                                                   // конец Press
}                                                      // конец класса EventPoster

class _PosterText extends StatelessWidget { // надписи на афише
  const _PosterText(this.event);            // мероприятие
  final Event event;                        // мероприятие

  @override                                                                                                       // рисуем надписи
  Widget build(BuildContext context) {                                                                            // построение виджета
    final joined = context.select((RegistrationsCubit c) => c.state.ids.contains(event.id));                      // есть билет
    return Stack(                                                                                                 // слои друг на друге
      fit: StackFit.expand,                                                                                       // на всю афишу
      children: [                                                                                                 // слои
        Positioned(left: 16, top: 16, child: DateBlock(event.startsAt)),                                          // дата слева
        if (joined)                                                                                               // уже записан
          Positioned(                                                                                             // метка справа
            right: 16,                                                                                            // от правого края
            top: 16,                                                                                              // от верха
            child: Pill(LucideIcons.ticketCheck, context.t.joined),                                               // «Вы записаны»
          ),                                                                                                      // конец Positioned
        Positioned(                                                                                               // текст внизу
          left: 20,                                                                                               // от левого края
          right: 20,                                                                                              // от правого края
          bottom: 20,                                                                                             // от низа
          child: Column(                                                                                          // сверху вниз
            crossAxisAlignment: CrossAxisAlignment.start,                                                         // по левому краю
            mainAxisSize: MainAxisSize.min,                                                                       // по размеру текста
            children: [                                                                                           // строки
              Text(                                                                                               // категория
                event.category.label(context.t),                                                                  // название
                style: TextStyle(color: event.category.color, fontWeight: FontWeight.w700),                       // её цвет
              ),                                                                                                  // конец Text
              const SizedBox(height: 4),                                                                          // отступ
              Text(                                                                                               // название
                event.title,                                                                                      // сам текст
                maxLines: 3,                                                                                      // не больше трёх строк
                overflow: TextOverflow.ellipsis,                                                                  // лишнее — многоточие
                style: poster(31, color: Colors.white),                                                           // плакатный шрифт
              ),                                                                                                  // конец Text
              const SizedBox(height: 8),                                                                          // отступ
              Text(                                                                                               // время, место и обратный отсчёт
                '${context.time(event.startsAt)}  ·  ${event.location}  ·  ${context.countdown(event.startsAt)}', // строка
                maxLines: 1,                                                                                      // одна строка
                overflow: TextOverflow.ellipsis,                                                                  // лишнее — многоточие
                style: const TextStyle(color: Colors.white70, fontSize: 13.5),                                    // светлый текст
              ),                                                                                                  // конец Text
            ],                                                                                                    // конец списка children
          ),                                                                                                      // конец Column
        ),                                                                                                        // конец Positioned
      ],                                                                                                          // конец списка children
    );                                                                                                            // конец Stack
  }                                                                                                               // конец build
}                                                                                                                 // конец класса _PosterText

class DateBlock extends StatelessWidget {  // отрывной листок календаря
  const DateBlock(this.date, {super.key}); // какая дата
  final DateTime date;                     // дата

  @override                                                                                // рисуем листок
  Widget build(BuildContext context) => Container(                                         // белый листок
    width: 54,                                                                             // ширина
    padding: const EdgeInsets.symmetric(vertical: 7),                                      // отступы
    decoration: BoxDecoration(                                                             // оформление
      color: Colors.white,                                                                 // белый
      borderRadius: BorderRadius.circular(14),                                             // круглые углы
    ),                                                                                     // конец BoxDecoration
    child: Column(                                                                         // сверху вниз
      children: [                                                                          // число и месяц
        Text('${date.day}', style: poster(24, color: ink)),                                // крупное число
        Text(                                                                              // месяц
          context.month(date),                                                             // «ДЕК»
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: coral), // коралловый
        ),                                                                                 // конец Text
      ],                                                                                   // конец списка children
    ),                                                                                     // конец Column
  );                                                                                       // конец Container
}                                                                                          // конец класса DateBlock

class Pill extends StatelessWidget {             // метка со значком
  const Pill(this.icon, this.text, {super.key}); // значок и текст
  final IconData icon;                           // значок
  final String text;                             // текст

  @override                                                                              // рисуем метку
  Widget build(BuildContext context) => Container(                                       // капсула
    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),                    // отступы
    decoration: BoxDecoration(color: sun, borderRadius: BorderRadius.circular(20)),      // солнечный фон
    child: Row(                                                                          // в строку
      mainAxisSize: MainAxisSize.min,                                                    // по размеру текста
      children: [                                                                        // элементы
        Icon(icon, size: 15, color: ink),                                                // значок
        const SizedBox(width: 6),                                                        // отступ
        Text(                                                                            // текст
          text,                                                                          // содержимое
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: ink), // тёмный
        ),                                                                               // конец Text
      ],                                                                                 // конец списка children
    ),                                                                                   // конец Row
  );                                                                                     // конец Container
}                                                                                        // конец класса Pill

class EventRow extends StatelessWidget {                                 // строка мероприятия в списке
  const EventRow({super.key, required this.event, required this.place}); // событие и где показано
  final Event event;                                                     // мероприятие
  final String place;                                                    // место показа, чтобы анимации не путались

  @override                                                                                            // рисуем строку
  Widget build(BuildContext context) {                                                                 // построение виджета
    final tag = '$place-${event.id}';                                                                  // метка перехода
    final joined = context.select((RegistrationsCubit c) => c.state.ids.contains(event.id));           // есть билет
    return Press(                                                                                      // сжимается при нажатии
      onTap: () => openEvent(context, event.id, tag),                                                  // подробности
      child: ColoredBox(                                                                               // чтобы нажималась вся строка
        color: Colors.transparent,                                                                     // без цвета
        child: Padding(                                                                                // отступы
          padding: const EdgeInsets.symmetric(vertical: 9),                                            // сверху и снизу
          child: Row(                                                                                  // в строку
            children: [                                                                                // элементы
              SizedBox(                                                                                // фото
                width: 88,                                                                             // ширина
                height: 100,                                                                           // высота
                child: HeroCover(tag: tag, cover: Cover(event.photo, radius: 18)),                     // перелетит на экран
              ),                                                                                       // конец SizedBox
              const SizedBox(width: 16),                                                               // отступ
              Expanded(                                                                                // текст занимает остаток
                child: Column(                                                                         // сверху вниз
                  crossAxisAlignment: CrossAxisAlignment.start,                                        // по левому краю
                  children: [                                                                          // строки
                    Text(                                                                              // когда
                      '${context.dayName(event.startsAt)}, ${context.time(event.startsAt)}',           // день и время
                      style: TextStyle(                                                                // стиль
                        color: context.readable(event.category.color),                                 // цвет категории
                        fontSize: 13,                                                                  // мелкий
                        fontWeight: FontWeight.w700,                                                   // жирный
                      ),                                                                               // конец TextStyle
                    ),                                                                                 // конец Text
                    const SizedBox(height: 3),                                                         // отступ
                    Text(                                                                              // название
                      event.title,                                                                     // сам текст
                      maxLines: 2,                                                                     // не больше двух строк
                      overflow: TextOverflow.ellipsis,                                                 // лишнее — многоточие
                      style: const TextStyle(fontSize: 17, height: 1.25, fontWeight: FontWeight.w700), // жирный
                    ),                                                                                 // конец Text
                    const SizedBox(height: 4),                                                         // отступ
                    Text(                                                                              // место
                      event.location,                                                                  // сам текст
                      maxLines: 1,                                                                     // одна строка
                      overflow: TextOverflow.ellipsis,                                                 // лишнее — многоточие
                      style: TextStyle(color: context.soft, fontSize: 13.5),                           // приглушённый
                    ),                                                                                 // конец Text
                  ],                                                                                   // конец списка children
                ),                                                                                     // конец Column
              ),                                                                                       // конец Expanded
              const SizedBox(width: 10),                                                               // отступ
              _Seats(event, joined: joined),                                                           // места или билет
            ],                                                                                         // конец списка children
          ),                                                                                           // конец Row
        ),                                                                                             // конец Padding
      ),                                                                                               // конец ColoredBox
    );                                                                                                 // конец Press
  }                                                                                                    // конец build
}                                                                                                      // конец класса EventRow

class _Seats extends StatelessWidget {              // сколько мест осталось
  const _Seats(this.event, {required this.joined}); // мероприятие и есть ли билет
  final Event event;                                // мероприятие
  final bool joined;                                // есть ли билет

  @override                                                                           // рисуем метку
  Widget build(BuildContext context) => AnimatedSwitcher(                             // плавная смена
    duration: fast,                                                                   // быстро
    child: joined                                                                     // есть ли билет
        ? Icon(LucideIcons.ticketCheck, color: context.readable(sun), size: 26)       // значок билета
        : Column(                                                                     // число мест
            children: [                                                               // строки
              Text(                                                                   // число
                '${event.free}',                                                      // свободно
                style: poster(22, color: event.isFull ? context.colors.error : null), // красное, если мест нет
              ),                                                                      // конец Text
              Icon(LucideIcons.armchair, size: 15, color: context.soft),              // значок места
            ],                                                                        // конец списка children
          ),                                                                          // конец Column
  );                                                                                  // конец AnimatedSwitcher
}                                                                                     // конец класса _Seats

class SeatsBar extends StatelessWidget {   // полоса занятых мест
  const SeatsBar(this.event, {super.key}); // для какого мероприятия
  final Event event;                       // мероприятие

  @override                                                              // рисуем полосу
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(   // плавно заполняется
    tween: Tween(begin: 0, end: event.fill.clamp(0, 1)),                 // от нуля до доли занятых
    duration: const Duration(milliseconds: 700),                         // не спеша
    curve: Curves.easeOutCubic,                                          // с замедлением
    builder: (context, value, _) => LinearProgressIndicator(             // сама полоса
      value: value,                                                      // текущее заполнение
      minHeight: 5,                                                      // толщина
      borderRadius: BorderRadius.circular(5),                            // круглые концы
      color: event.isFull ? context.colors.error : event.category.color, // красная, если полно
      backgroundColor: context.colors.outlineVariant,                    // серый фон
    ),                                                                   // конец LinearProgressIndicator
  );                                                                     // конец TweenAnimationBuilder
}                                                                        // конец класса SeatsBar
