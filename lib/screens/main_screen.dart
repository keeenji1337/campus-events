import 'package:flutter/material.dart';                  // базовые виджеты
import 'package:flutter_bloc/flutter_bloc.dart';         // чтение состояния
import 'package:lucide_icons_flutter/lucide_icons.dart'; // набор значков
import '../bloc/events_cubit.dart';                      // мероприятия
import '../bloc/search_cubit.dart';                      // вкладки
import '../models/event.dart';                           // мероприятие
import '../utils/app_theme.dart';                        // длительность анимаций
import '../utils/helpers.dart';                          // тексты
import 'events_screen.dart';                             // афиша
import 'my_events_screen.dart';                          // билеты
import 'profile_screen.dart';                            // профиль
import 'weather_screen.dart';                            // погода

class MainScreen extends StatefulWidget { // главный экран с вкладками
  const MainScreen({super.key});          // без параметров

  @override                                              // создаём состояние
  State<MainScreen> createState() => _MainScreenState(); // помнит открытые вкладки
}                                                        // конец класса MainScreen

class _MainScreenState extends State<MainScreen> with SingleTickerProviderStateMixin { // с анимацией
  late final _fade = AnimationController(vsync: this, duration: fast, value: 1);       // плавная смена
  final _seen = <int>{};                                                               // какие вкладки уже открывали

  static const _pages = [EventsScreen(), MyEventsScreen(), WeatherScreen(), ProfileScreen()]; // вкладки

  @override          // при удалении
  void dispose() {   // освобождаем ресурсы
    _fade.dispose(); // останавливаем анимацию
    super.dispose(); // стандартное завершение
  }                  // конец dispose

  void _prepare(BuildContext context, List<Event> events) {            // загружаем фото заранее
    for (final photo in {for (final e in events) e.photo}) {           // каждое один раз
      precacheImage(AssetImage('assets/images/$photo.webp'), context); // чтобы не мигали
    }                                                                  // конец цикла
  }                                                                    // конец _prepare

  @override                                                                                      // рисуем экран
  Widget build(BuildContext context) {                                                           // построение виджета
    final t = context.t;                                                                         // тексты
    final tab = context.watch<TabCubit>().state;                                                 // текущая вкладка
    _seen.add(tab);                                                                              // запоминаем
    return MultiBlocListener(                                                                    // следим за событиями
      listeners: [                                                                               // два слушателя
        BlocListener<TabCubit, int>(listener: (_, _) => _fade.forward(from: 0)),                 // вкладка: плавно проявляем
        BlocListener<EventsCubit, EventsState>(listener: (c, s) => _prepare(c, s.all)),          // мероприятия: готовим фото
      ],                                                                                         // конец списка listeners
      child: Scaffold(                                                                           // основа экрана
        body: SafeArea(                                                                          // не залезаем под вырезы
          bottom: false,                                                                         // снизу своё меню
          child: FadeTransition(                                                                 // плавная смена вкладок
            opacity: _fade,                                                                      // прозрачность
            child: IndexedStack(                                                                 // вкладки сохраняют состояние
              clipBehavior: Clip.none,                                                           // не обрезаем свечение афиши
              index: tab,                                                                        // какая видна
              children: [                                                                        // все вкладки
                for (final (i, page) in _pages.indexed)                                          // по очереди
                  _seen.contains(i) ? page : const SizedBox.shrink(),                            // грузим при первом открытии
              ],                                                                                 // конец списка children
            ),                                                                                   // конец IndexedStack
          ),                                                                                     // конец FadeTransition
        ),                                                                                       // конец SafeArea
        bottomNavigationBar: NavigationBar(                                                      // нижнее меню
          selectedIndex: tab,                                                                    // текущая вкладка
          onDestinationSelected: context.read<TabCubit>().open,                                  // переключение
          destinations: [                                                                        // четыре вкладки
            NavigationDestination(icon: const Icon(LucideIcons.compass), label: t.tabEvents),    // афиша
            NavigationDestination(icon: const Icon(LucideIcons.ticket), label: t.tabMy),         // билеты
            NavigationDestination(icon: const Icon(LucideIcons.cloudSun), label: t.tabWeather),  // погода
            NavigationDestination(icon: const Icon(LucideIcons.userRound), label: t.tabProfile), // профиль
          ],                                                                                     // конец списка destinations
        ),                                                                                       // конец NavigationBar
      ),                                                                                         // конец Scaffold
    );                                                                                           // конец BlocListener
  }                                                                                              // конец build
}                                                                                                // конец класса _MainScreenState
