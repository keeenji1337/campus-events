import 'package:flutter/material.dart';                  // базовые виджеты
import 'package:flutter/services.dart';                  // виброотклик
import 'package:flutter_bloc/flutter_bloc.dart';         // чтение состояния
import 'package:lucide_icons_flutter/lucide_icons.dart'; // набор значков
import '../bloc/events_cubit.dart';                      // мероприятия
import '../bloc/participants_cubit.dart';                // участники
import '../bloc/profile_cubit.dart';                     // профиль
import '../bloc/registrations_cubit.dart';               // мои записи
import '../bloc/weather_cubit.dart';                     // погода
import '../models/event.dart';                           // мероприятие
import '../models/registration.dart';                    // запись участника
import '../repositories/event_repository.dart';          // работа с базой
import '../utils/app_theme.dart';                        // шрифт и цвета
import '../utils/category_style.dart';                   // цвет категории
import '../utils/helpers.dart';                          // тексты и даты
import '../utils/weather_style.dart';                    // вид погоды
import '../widgets/app_field.dart';                      // кнопки
import '../widgets/appear.dart';                         // плавное появление
import '../widgets/event_tiles.dart';                    // листок календаря и места
import '../widgets/photo.dart';                          // обложка
import '../widgets/skeleton.dart';                       // загрузка
import '../widgets/state_view.dart';                     // заглушки
import '../widgets/ticket.dart';                         // билет
import 'event_form_screen.dart';                         // изменение

class EventDetailsScreen extends StatefulWidget {                             // подробности мероприятия
  const EventDetailsScreen({super.key, required this.id, required this.tag}); // номер и метка анимации
  final String id;                                                            // номер мероприятия
  final String tag;                                                           // метка перехода

  @override                                                              // создаём состояние
  State<EventDetailsScreen> createState() => _EventDetailsScreenState(); // помнит последние данные
}                                                                        // конец класса EventDetailsScreen

class _EventDetailsScreenState extends State<EventDetailsScreen> { // состояние экрана
  Event? _last;                                                    // последние известные данные

  @override                                                                              // рисуем экран
  Widget build(BuildContext context) {                                                   // построение виджета
    final fresh = context.select((EventsCubit c) => c.state.byId(widget.id));            // свежие данные
    final closing = !(ModalRoute.of(context)?.isCurrent ?? true);                        // экран закрывается
    if (fresh != null || !closing) _last = fresh;                                        // при закрытии оставляем прежние
    final event = _last;                                                                 // что показываем
    final loading = context.select((EventsCubit c) => c.state.loading);                  // идёт ли загрузка
    final userId = context.select((ProfileCubit c) => c.state?.id);                      // кто смотрит
    if (event == null) {                                                                 // мероприятия нет в списке
      return Scaffold(                                                                   // простая страница
        appBar: AppBar(),                                                                // кнопка «назад»
        body: loading                                                                    // почему нет
            ? const Padding(padding: EdgeInsets.all(20), child: Skeleton())              // ещё загружается
            : StateView(icon: LucideIcons.calendarX2, title: context.t.gone),            // удалено
      );                                                                                 // конец Scaffold
    }                                                                                    // конец условия
    final mine = event.authorId == userId;                                               // я организатор
    final open = ModalRoute.of(context)!.animation!;                                     // ход открытия экрана
    return Scaffold(                                                                     // основа экрана
      body: SafeArea(                                                                    // не залезаем под вырезы
        bottom: false,                                                                   // снизу своя панель
        child: ListView(                                                                 // прокрутка
          padding: const EdgeInsets.fromLTRB(10, 10, 10, 24),                            // отступы
          children: [                                                                    // части
            SizedBox(                                                                    // фото и кнопки
              height: 360,                                                               // высота
              child: Stack(                                                              // слои
                fit: StackFit.expand,                                                    // на всё место
                children: [                                                              // слои
                  HeroCover(tag: widget.tag, cover: Cover(event.photo, radius: 28)),     // фото прилетает с карточки
                  _TopButtons(event, mine: mine),                                        // кнопки поверх
                ],                                                                       // конец списка children
              ),                                                                         // конец Stack
            ),                                                                           // конец SizedBox
            SlideTransition(                                                             // текст подъезжает снизу
              position: open.drive(Tween(begin: const Offset(0, 0.08), end: Offset.zero) // лёгкий сдвиг
                  .chain(CurveTween(curve: Curves.easeOutCubic))),                       // с замедлением
              child: Padding(                                                            // отступы
                padding: const EdgeInsets.fromLTRB(12, 22, 12, 0),                       // по краям
                child: _Info(event, mine: mine),                                         // вся информация
              ),                                                                         // конец Padding
            ),                                                                           // конец SlideTransition
          ],                                                                             // конец списка children
        ),                                                                               // конец ListView
      ),                                                                                 // конец SafeArea
      bottomNavigationBar: _JoinBar(event),                                              // кнопка записи
    );                                                                                   // конец Scaffold
  }                                                                                      // конец build
}                                                                                        // конец класса EventDetailsScreen

class _TopButtons extends StatelessWidget {            // кнопки поверх фото
  const _TopButtons(this.event, {required this.mine}); // мероприятие и моё ли
  final Event event;                                   // мероприятие
  final bool mine;                                     // я организатор

  Future<void> _delete(BuildContext context) async {                                 // удаление
    final t = context.t;                                                             // тексты
    if (!await context.confirm(t.deleteTitle, t.delete, text: t.deleteText)) return; // переспросили
    if (!context.mounted) return;                                                    // экран закрыли
    final events = context.read<EventsCubit>();                                      // логика мероприятий
    final messenger = ScaffoldMessenger.of(context);                                 // сообщения
    final back = Navigator.of(context);                                              // переходы
    back.pop();                                                                      // сначала спокойно закрываем экран
    final error = await events.remove(event);                                        // потом удаляем из базы
    messenger.showSnackBar(SnackBar(content: Text(error?.text(t) ?? t.deletedMsg))); // сообщаем итог
  }                                                                                  // конец _delete

  @override                                                                     // рисуем кнопки
  Widget build(BuildContext context) {                                          // построение виджета
    const back = Color(0x99000000);                                             // полупрозрачный фон
    return Align(                                                               // вверху
      alignment: Alignment.topCenter,                                           // по верхнему краю
      child: Padding(                                                           // отступы
        padding: const EdgeInsets.all(12),                                      // по краям
        child: Row(                                                             // в строку
          children: [                                                           // кнопки
            RoundButton(                                                        // назад
              LucideIcons.arrowLeft,                                            // стрелка
              hint: MaterialLocalizations.of(context).backButtonTooltip,        // «Назад»
              color: Colors.white,                                              // белая
              back: back,                                                       // тёмный фон
              onTap: () => Navigator.of(context).maybePop(),                    // вернуться
            ),                                                                  // конец RoundButton
            const Spacer(),                                                     // свободное место
            if (mine) ...[                                                      // только организатору
              RoundButton(                                                      // изменить
                LucideIcons.pencil,                                             // карандаш
                hint: context.t.edit,                                           // подсказка
                color: Colors.white,                                            // белый
                back: back,                                                     // тёмный фон
                onTap: () => context.open<void>(EventFormScreen(event: event)), // открыть форму
              ),                                                                // конец RoundButton
              const SizedBox(width: 8),                                         // отступ
              RoundButton(                                                      // удалить
                LucideIcons.trash2,                                             // корзина
                hint: context.t.delete,                                         // подсказка
                color: Colors.white,                                            // белая
                back: back,                                                     // тёмный фон
                onTap: () => _delete(context),                                  // удалить с вопросом
              ),                                                                // конец RoundButton
            ],                                                                  // конец списка
          ],                                                                    // конец списка children
        ),                                                                      // конец Row
      ),                                                                        // конец Padding
    );                                                                          // конец Align
  }                                                                             // конец build
}                                                                               // конец класса _TopButtons

class _Info extends StatelessWidget {            // вся информация о событии
  const _Info(this.event, {required this.mine}); // мероприятие и моё ли
  final Event event;                             // мероприятие
  final bool mine;                               // я организатор

  @override                                                                                // рисуем информацию
  Widget build(BuildContext context) {                                                     // построение виджета
    final t = context.t;                                                                   // тексты
    return Column(                                                                         // сверху вниз
      crossAxisAlignment: CrossAxisAlignment.start,                                        // по левому краю
      children: [                                                                          // блоки
        Text(                                                                              // категория и обратный отсчёт
          '${event.category.label(t)}  ·  ${context.countdown(event.startsAt)}',           // строка
          style: TextStyle(                                                                // стиль
            color: context.readable(event.category.color),                                 // цвет категории
            fontWeight: FontWeight.w700,                                                   // жирный
          ),                                                                               // конец TextStyle
        ),                                                                                 // конец Text
        const SizedBox(height: 6),                                                         // отступ
        Text(event.title, style: poster(36)),                                              // название
        const SizedBox(height: 22),                                                        // отступ
        Row(                                                                               // когда и где
          children: [                                                                      // элементы
            DateBlock(event.startsAt),                                                     // листок календаря
            const SizedBox(width: 16),                                                     // отступ
            Expanded(                                                                      // текст занимает остаток
              child: Column(                                                               // сверху вниз
                crossAxisAlignment: CrossAxisAlignment.start,                              // по левому краю
                children: [                                                                // строки
                  Text(                                                                    // день и время
                    '${context.dayName(event.startsAt)}, ${context.time(event.startsAt)}', // строка
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),     // жирно
                  ),                                                                       // конец Text
                  const SizedBox(height: 2),                                               // отступ
                  Text(event.location, style: TextStyle(color: context.soft)),             // место
                ],                                                                         // конец списка children
              ),                                                                           // конец Column
            ),                                                                             // конец Expanded
          ],                                                                               // конец списка children
        ),                                                                                 // конец Row
        _Forecast(event),                                                                  // погода в этот день
        const SizedBox(height: 24),                                                        // отступ
        SeatsBar(event),                                                                   // заполненность
        const SizedBox(height: 8),                                                         // отступ
        Text(                                                                              // места
          event.isFull ? t.full : t.seats(event.free, event.capacity),                     // сколько свободно
          style: TextStyle(color: context.soft, fontSize: 13),                             // приглушённо
        ),                                                                                 // конец Text
        if (event.description.isNotEmpty) ...[                                             // есть описание
          _Title(t.about),                                                                 // «О событии»
          Text(event.description, style: const TextStyle(height: 1.55, fontSize: 15)),     // описание
        ],                                                                                 // конец списка
        _Title(t.organizer),                                                               // «Организатор»
        _Person(event.authorName, null),                                                   // кто проводит
        if (mine) _Participants(event),                                                    // участники для организатора
      ],                                                                                   // конец списка children
    );                                                                                     // конец Column
  }                                                                                        // конец build
}                                                                                          // конец класса _Info

class _Title extends StatelessWidget { // заголовок блока
  const _Title(this.text);             // текст
  final String text;                   // текст

  @override                                              // рисуем заголовок
  Widget build(BuildContext context) => Padding(         // отступы
    padding: const EdgeInsets.only(top: 28, bottom: 10), // сверху и снизу
    child: Text(text, style: poster(22)),                // плакатный шрифт
  );                                                     // конец Padding
}                                                        // конец класса _Title

class _Person extends StatelessWidget { // строка человека
  const _Person(this.name, this.note);  // имя и пометка
  final String name;                    // имя
  final String? note;                   // номер билета

  @override                                                                                                // рисуем строку
  Widget build(BuildContext context) => Padding(                                                           // отступы
    padding: const EdgeInsets.symmetric(vertical: 6),                                                      // между людьми
    child: Row(                                                                                            // в строку
      children: [                                                                                          // элементы
        CircleAvatar(                                                                                      // круг с буквой
          radius: 20,                                                                                      // размер
          backgroundColor: petrol,                                                                         // цвет бренда
          child: Text(name.isEmpty ? '?' : name[0].toUpperCase(), style: poster(16, color: Colors.white)), // буква
        ),                                                                                                 // конец CircleAvatar
        const SizedBox(width: 12),                                                                         // отступ
        Expanded(child: Text(name, style: const TextStyle(fontWeight: FontWeight.w500))),                  // имя
        if (note != null) Text(note!, style: TextStyle(color: context.soft)),                              // номер билета
      ],                                                                                                   // конец списка children
    ),                                                                                                     // конец Row
  );                                                                                                       // конец Padding
}                                                                                                          // конец класса _Person

class _Forecast extends StatelessWidget { // погода в день мероприятия
  const _Forecast(this.event);            // мероприятие
  final Event event;                      // мероприятие

  @override                                                                                 // рисуем блок
  Widget build(BuildContext context) {                                                      // построение виджета
    final day = context.select((WeatherCubit c) => c.state.on(event.startsAt));             // прогноз на дату
    final city = context.select((WeatherCubit c) => c.state.city.name);                     // для какого города
    if (day == null) return const SizedBox.shrink();                                        // прогноза нет — не показываем
    return Padding(                                                                         // отступ сверху
      padding: const EdgeInsets.only(top: 18),                                              // от прошлого блока
      child: Row(                                                                           // в строку
        children: [                                                                         // элементы
          SizedBox(width: 54, child: Icon(day.kind.icon, color: day.kind.color, size: 28)), // значок
          const SizedBox(width: 16),                                                        // отступ
          Expanded(                                                                         // текст занимает остаток
            child: Text(                                                                    // прогноз
              '${day.max}° / ${day.min}°  ·  ${day.kind.label(context.t)}, $city',          // строка
              style: TextStyle(color: context.soft),                                        // приглушённо
            ),                                                                              // конец Text
          ),                                                                                // конец Expanded
        ],                                                                                  // конец списка children
      ),                                                                                    // конец Row
    );                                                                                      // конец Padding
  }                                                                                         // конец build
}                                                                                           // конец класса _Forecast

class _Participants extends StatelessWidget { // список участников
  const _Participants(this.event);            // мероприятие
  final Event event;                          // мероприятие

  @override                                                                                        // рисуем блок
  Widget build(BuildContext context) => BlocProvider(                                              // логика живёт вместе с блоком
    create: (c) => ParticipantsCubit(c.read<EventRepository>(), event),                            // загружаем участников
    child: BlocBuilder<ParticipantsCubit, List<Registration>>(                                     // следим за списком
      builder: (context, list) => Column(                                                          // сверху вниз
        crossAxisAlignment: CrossAxisAlignment.start,                                              // по левому краю
        children: [                                                                                // элементы
          _Title(context.t.participants(list.length)),                                             // «Участники: 5»
          if (list.isEmpty) Text(context.t.noParticipants, style: TextStyle(color: context.soft)), // никого
          for (final r in list)                                                                    // каждый участник
            Appear(child: _Person(r.userName, '№ ${ticketCode(event.id, r.userId)}')),             // имя и номер билета
        ],                                                                                         // конец списка children
      ),                                                                                           // конец Column
    ),                                                                                             // конец BlocBuilder
  );                                                                                               // конец BlocProvider
}                                                                                                  // конец класса _Participants

class _JoinBar extends StatelessWidget { // нижняя панель с кнопкой
  const _JoinBar(this.event);            // мероприятие
  final Event event;                     // мероприятие

  Future<void> _join(BuildContext context) async {                               // записаться
    final user = context.read<ProfileCubit>().state;                             // кто записывается
    if (user == null) return;                                                    // никто не вошёл
    final error = await context.read<RegistrationsCubit>().toggle(event, user);  // запрос в базу
    if (!context.mounted) return;                                                // экран закрыли
    if (error != null) return context.toast(error.text(context.t), error: true); // не получилось
    HapticFeedback.mediumImpact();                                               // лёгкая вибрация
    await showTicket(context, event, user, party: true);                         // праздник с билетом
  }                                                                              // конец _join

  Future<void> _leave(BuildContext context) async {                             // отменить запись
    final t = context.t;                                                        // тексты
    final user = context.read<ProfileCubit>().state;                            // кто отменяет
    if (user == null || !await context.confirm('${t.leave}?', t.leave)) return; // переспросили
    if (!context.mounted) return;                                               // экран закрыли
    final error = await context.read<RegistrationsCubit>().toggle(event, user); // запрос в базу
    if (context.mounted) context.showResult(error, t.leftMsg);                  // сообщаем итог
  }                                                                             // конец _leave

  void _show(BuildContext context) {                    // показать билет
    final user = context.read<ProfileCubit>().state;    // владелец
    if (user != null) showTicket(context, event, user); // открываем
  }                                                     // конец _show

  @override                                                                                           // рисуем панель
  Widget build(BuildContext context) {                                                                // построение виджета
    final t = context.t;                                                                              // тексты
    final joined = context.select((RegistrationsCubit c) => c.state.ids.contains(event.id));          // есть билет
    final busy = context.select((RegistrationsCubit c) => c.state.busy.contains(event.id));           // идёт запрос
    final closed = event.isPast || event.isFull;                                                      // записаться нельзя
    final label = event.isPast ? t.past : event.isFull ? t.full : t.join;                             // надпись
    return DecoratedBox(                                                                              // фон панели
      decoration: BoxDecoration(                                                                      // оформление
        color: context.colors.surface,                                                                // цвет фона
        border: Border(top: BorderSide(color: context.colors.outlineVariant)),                        // тонкая линия сверху
      ),                                                                                              // конец BoxDecoration
      child: SafeArea(                                                                                // не залезаем под жесты
        minimum: const EdgeInsets.fromLTRB(22, 12, 16, 14),                                           // отступы
        child: Row(                                                                                   // в строку
          children: [                                                                                 // элементы
            Column(                                                                                   // сколько мест
              mainAxisSize: MainAxisSize.min,                                                         // по размеру
              crossAxisAlignment: CrossAxisAlignment.start,                                           // по левому краю
              children: [                                                                             // строки
                Text('${event.free}', style: poster(26)),                                             // число
                Text(t.seatsLeft, style: TextStyle(color: context.soft, fontSize: 11.5)),             // подпись
              ],                                                                                      // конец списка children
            ),                                                                                        // конец Column
            const SizedBox(width: 20),                                                                // отступ
            Expanded(                                                                                 // главная кнопка
              child: joined                                                                           // есть ли билет
                  ? BusyButton(text: t.showTicket, busy: busy, onTap: () => _show(context))           // показать
                  : BusyButton(text: label, busy: busy, onTap: closed ? null : () => _join(context)), // записаться
            ),                                                                                        // конец Expanded
            if (joined && !event.isPast) ...[                                                         // можно отменить
              const SizedBox(width: 8),                                                               // отступ
              RoundButton(LucideIcons.x, hint: t.leave, onTap: () => _leave(context)),                // отменить запись
            ],                                                                                        // конец списка
          ],                                                                                          // конец списка children
        ),                                                                                            // конец Row
      ),                                                                                              // конец SafeArea
    );                                                                                                // конец DecoratedBox
  }                                                                                                   // конец build
}                                                                                                     // конец класса _JoinBar
