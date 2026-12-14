import 'package:flutter/material.dart';                  // базовые виджеты
import 'package:flutter_bloc/flutter_bloc.dart';         // чтение состояния
import 'package:lucide_icons_flutter/lucide_icons.dart'; // набор значков
import '../bloc/events_cubit.dart';                      // мероприятия
import '../bloc/profile_cubit.dart';                     // профиль
import '../bloc/registrations_cubit.dart';               // мои записи
import '../bloc/search_cubit.dart';                      // вкладки
import '../models/app_user.dart';                        // пользователь
import '../models/event.dart';                           // мероприятие
import '../utils/app_theme.dart';                        // шрифт и длительность
import '../utils/helpers.dart';                          // тексты
import '../widgets/appear.dart';                         // плавное появление
import '../widgets/event_tiles.dart';                    // строка мероприятия
import '../widgets/skeleton.dart';                       // загрузка
import '../widgets/slide_tabs.dart';                     // переключатель
import '../widgets/state_view.dart';                     // заглушки
import '../widgets/ticket.dart';                         // билет
import 'event_details_screen.dart';                      // подробности
import 'event_form_screen.dart';                         // создание

class MyEventsScreen extends StatefulWidget { // мои билеты
  const MyEventsScreen({super.key});          // без параметров

  @override                                                      // создаём состояние
  State<MyEventsScreen> createState() => _MyEventsScreenState(); // помнит раздел
}                                                                // конец класса MyEventsScreen

class _MyEventsScreenState extends State<MyEventsScreen> { // состояние экрана
  int _part = 0;                                           // будущие, прошедшие или мои

  @override                                                    // рисуем экран
  Widget build(BuildContext context) {                         // построение виджета
    final t = context.t;                                       // тексты
    return Column(                                             // сверху вниз
      crossAxisAlignment: CrossAxisAlignment.start,            // по левому краю
      children: [                                              // элементы
        Padding(                                               // заголовок
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),  // отступы
          child: Text(t.tabMy, style: poster(38)),             // «Билеты»
        ),                                                     // конец Padding
        Padding(                                               // переключатель
          padding: const EdgeInsets.symmetric(horizontal: 20), // отступы
          child: SlideTabs(                                    // с бегунком
            labels: [t.upcoming, t.pastTab, t.segCreated],     // три раздела
            index: _part,                                      // выбранный
            onTap: (i) => setState(() => _part = i),           // переключить
          ),                                                   // конец SlideTabs
        ),                                                     // конец Padding
        Expanded(                                              // остальное место
          child: SmoothSwitch(                                 // плавная смена разделов
            child: _Part(_part, key: ValueKey(_part)),         // раздел
          ),                                                   // конец AnimatedSwitcher
        ),                                                     // конец Expanded
      ],                                                       // конец списка children
    );                                                         // конец Column
  }                                                            // конец build
}                                                              // конец класса _MyEventsScreenState

class _Part extends StatelessWidget {   // один раздел
  const _Part(this.index, {super.key}); // какой раздел
  final int index;                      // номер раздела

  @override                                                                                 // рисуем раздел
  Widget build(BuildContext context) {                                                      // построение виджета
    final loading = context.select((EventsCubit c) => c.state.loading);                     // идёт загрузка
    final all = context.select((EventsCubit c) => c.state.all);                             // все мероприятия
    final ids = context.select((RegistrationsCubit c) => c.state.ids);                      // куда записан
    final user = context.watch<ProfileCubit>().state;                                       // кто смотрит
    if (user == null) return const SizedBox.shrink();                                       // вышел — пусто
    if (loading) {                                                                          // ещё загружается
      return const SingleChildScrollView(                                                   // можно прокрутить
        padding: EdgeInsets.all(20),                                                        // отступы
        child: Skeleton(count: 2, height: 320),                                             // заготовки билетов
      );                                                                                    // конец SingleChildScrollView
    }                                                                                       // конец условия
    final mine = all.where((e) => ids.contains(e.id));                                      // куда записан
    return switch (index) {                                                                 // по номеру раздела
      0 => _tickets(context, user, mine.where((e) => !e.isPast).toList()),                  // будущие
      1 => _tickets(context, user, mine.where((e) => e.isPast).toList().reversed.toList()), // прошедшие
      _ => _hosting(context, all.where((e) => e.authorId == user.id).toList()),             // организую
    };                                                                                      // конец выбора
  }                                                                                         // конец build

  Widget _tickets(BuildContext context, AppUser user, List<Event> list) {                                   // список билетов
    final t = context.t;                                                                                    // тексты
    if (list.isEmpty && index == 0) {                                                                       // нет будущих
      return StateView(                                                                                     // заглушка
        icon: LucideIcons.ticket,                                                                           // значок билета
        title: t.emptyTickets,                                                                              // «Билетов пока нет»
        text: t.emptyTicketsText,                                                                           // подсказка
        action: t.toFeed,                                                                                   // «Открыть афишу»
        onAction: () => context.read<TabCubit>().open(0),                                                   // на первую вкладку
      );                                                                                                    // конец StateView
    }                                                                                                       // конец условия
    if (list.isEmpty) return StateView(icon: LucideIcons.ticketCheck, title: t.emptyPast);                  // нет прошедших
    return ListView.separated(                                                                              // прокручиваемый список
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),                                                   // отступы
      itemCount: list.length,                                                                               // сколько
      separatorBuilder: (_, _) => const SizedBox(height: 18),                                               // отступ между билетами
      itemBuilder: (_, i) => Appear(                                                                        // плавное появление
        key: ValueKey(list[i].id),                                                                          // узнаём билет при обновлении
        index: i,                                                                                           // порядок
        child: Ticket(                                                                                      // билет
          event: list[i],                                                                                   // мероприятие
          user: user,                                                                                       // владелец
          onTap: () => context.open<void>(EventDetailsScreen(id: list[i].id, tag: 'ticket-${list[i].id}')), // подробности
        ),                                                                                                  // конец Ticket
      ),                                                                                                    // конец Appear
    );                                                                                                      // конец separated
  }                                                                                                         // конец _tickets

  Widget _hosting(BuildContext context, List<Event> list) => ListView(            // что организую
    padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),                           // отступы
    children: [                                                                   // элементы
      OutlinedButton.icon(                                                        // создать новое
        onPressed: () => context.open<void>(const EventFormScreen()),             // открыть форму
        icon: const Icon(LucideIcons.plus, size: 19),                             // плюс
        label: Text(context.t.createEvent),                                       // надпись
        style: OutlinedButton.styleFrom(                                          // вид кнопки
          minimumSize: const Size.fromHeight(54),                                 // высота
          foregroundColor: context.colors.onSurface,                              // цвет текста
          side: BorderSide(color: context.colors.outlineVariant, width: 1.4),     // тонкая рамка
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), // круглые углы
        ),                                                                        // конец styleFrom
      ),                                                                          // конец icon
      const SizedBox(height: 10),                                                 // отступ
      for (final (i, e) in list.indexed)                                          // каждое мероприятие
        Appear(                                                                   // плавное появление
          key: ValueKey(e.id),                                                    // узнаём строку
          index: i,                                                               // порядок
          child: EventRow(event: e, place: 'host'),                               // строка
        ),                                                                        // конец Appear
    ],                                                                            // конец списка children
  );                                                                              // конец ListView
}                                                                                 // конец класса _Part
