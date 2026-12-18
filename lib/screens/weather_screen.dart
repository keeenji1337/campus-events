import 'package:flutter/material.dart';                  // базовые виджеты
import 'package:flutter_bloc/flutter_bloc.dart';         // чтение состояния
import 'package:lucide_icons_flutter/lucide_icons.dart'; // набор значков
import '../bloc/events_cubit.dart';                      // мероприятия
import '../bloc/registrations_cubit.dart';               // мои записи
import '../bloc/weather_cubit.dart';                     // погода
import '../models/weather.dart';                         // модели погоды
import '../repositories/weather_repository.dart';        // загрузка погоды
import '../utils/app_theme.dart';                        // плакатный шрифт
import '../utils/helpers.dart';                          // тексты и даты
import '../utils/weather_style.dart';                    // вид погоды
import '../widgets/appear.dart';                         // плавное появление
import '../widgets/skeleton.dart';                       // загрузка
import '../widgets/state_view.dart';                     // заглушки

class WeatherScreen extends StatelessWidget { // прогноз погоды из API
  const WeatherScreen({super.key});           // без параметров

  Future<void> _chooseCity(BuildContext context) async {             // выбор города
    final weather = context.read<WeatherCubit>();                    // логика погоды
    final city = await showModalBottomSheet<City>(                   // окно снизу
      context: context,                                              // где показать
      isScrollControlled: true,                                      // можно на весь экран
      showDragHandle: true,                                          // полоска для смахивания
      builder: (c) => BlocProvider(                                  // логика поиска живёт в окне
        create: (_) => CitySearchCubit(c.read<WeatherRepository>()), // создаём поиск
        child: const _CitySheet(),                                   // содержимое окна
      ),                                                             // конец BlocProvider
    );                                                               // конец showModalBottomSheet
    if (city != null) await weather.choose(city);                    // загружаем новый город
  }                                                                  // конец _chooseCity

  @override                                                                      // рисуем экран
  Widget build(BuildContext context) => BlocBuilder<WeatherCubit, WeatherState>( // следим за погодой
    builder: (context, s) => Column(                                             // сверху вниз
      children: [                                                                // элементы
        ListTile(                                                                // строка с городом
          contentPadding: const EdgeInsets.fromLTRB(20, 12, 20, 0),              // отступы
          onTap: () => _chooseCity(context),                                     // сменить город
          title: Text(                                                           // название города
            s.city.name,                                                         // город
            style: poster(38),                                                   // крупно
          ),                                                                     // конец Text
          subtitle: Text([s.city.country, 'Open-Meteo.com'].join(' · ')),        // страна и источник данных
          trailing: const Icon(LucideIcons.search),                              // лупа
        ),                                                                       // конец ListTile
        Expanded(                                                                // остальное место
          child: RefreshIndicator(                                               // потянуть для обновления
            onRefresh: context.read<WeatherCubit>().load,                        // загрузить снова
            child: SmoothSwitch(child: _body(context, s)),                       // плавная смена
          ),                                                                     // конец RefreshIndicator
        ),                                                                       // конец Expanded
      ],                                                                         // конец списка children
    ),                                                                           // конец Column
  );                                                                             // конец BlocBuilder

  Widget _body(BuildContext context, WeatherState s) {                      // что показать
    final reload = context.read<WeatherCubit>().load;                       // повторная загрузка
    if (s.loading) {                                                        // идёт загрузка
      return const SingleChildScrollView(                                   // можно прокрутить
        padding: EdgeInsets.all(20),                                        // отступы
        child: Skeleton(count: 5, height: 84),                              // заготовки
      );                                                                    // конец SingleChildScrollView
    }                                                                       // конец условия
    if (s.error != null) return StateView.error(context, s.error!, reload); // ошибка и повтор
    if (s.days.isEmpty) {                                                   // сервер ответил пустотой
      return StateView(                                                     // заглушка
        icon: LucideIcons.cloudOff,                                         // значок
        title: context.t.emptyForecast,                                     // «Нет данных прогноза»
        action: context.t.retry,                                            // «Повторить»
        onAction: reload,                                                   // загрузить снова
      );                                                                    // конец StateView
    }                                                                       // конец условия
    return ListView.separated(                                              // список дней
      key: ValueKey(s.city),                                                // новый город — новая анимация
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),                   // отступы
      itemCount: s.days.length,                                             // сколько дней
      separatorBuilder: (_, _) => const SizedBox(height: 10),               // отступ между ними
      itemBuilder: (_, i) => Appear(                                        // плавное появление
        index: i,                                                           // порядок
        child: i == 0 ? _Today(s.days[i]) : _DayRow(s.days[i]),             // сегодня крупно
      ),                                                                    // конец Appear
    );                                                                      // конец separated
  }                                                                         // конец _body
}                                                                           // конец класса WeatherScreen

class _Today extends StatelessWidget { // крупная карточка сегодня
  const _Today(this.day);              // прогноз
  final ForecastDay day;               // прогноз дня

  @override                                                            // рисуем карточку
  Widget build(BuildContext context) {                                 // построение виджета
    final t = context.t;                                               // тексты
    return Container(                                                  // карточка
      padding: const EdgeInsets.all(22),                               // отступы
      decoration: BoxDecoration(                                       // оформление
        borderRadius: BorderRadius.circular(26),                       // круглые углы
        gradient: LinearGradient(                                      // переход цвета
          colors: [const Color(0xFF00474F), day.kind.color],           // от тёмного к цвету погоды
          begin: Alignment.topLeft,                                    // из левого верха
          end: Alignment.bottomRight,                                  // в правый низ
        ),                                                             // конец LinearGradient
      ),                                                               // конец BoxDecoration
      child: DefaultTextStyle.merge(                                   // общий стиль
        style: const TextStyle(color: Colors.white),                   // белый текст
        child: Row(                                                    // в строку
          children: [                                                  // элементы
            Expanded(                                                  // левая часть
              child: Column(                                           // сверху вниз
                crossAxisAlignment: CrossAxisAlignment.start,          // по левому краю
                children: [                                            // строки
                  Text('${t.today} · ${day.kind.label(t)}'),           // «Сегодня · Снег»
                  Text(                                                // температура
                    '${day.max}°',                                     // днём
                    style: poster(64, color: Colors.white),            // очень крупно
                  ),                                                   // конец Text
                  Text('${t.rain(day.rain)}  ·  ${t.wind(day.wind)}'), // осадки и ветер
                ],                                                     // конец списка children
              ),                                                       // конец Column
            ),                                                         // конец Expanded
            Icon(day.kind.icon, size: 76, color: Colors.white),        // значок погоды
          ],                                                           // конец списка children
        ),                                                             // конец Row
      ),                                                               // конец merge
    );                                                                 // конец Container
  }                                                                    // конец build
}                                                                      // конец класса _Today

class _DayRow extends StatelessWidget { // строка одного дня
  const _DayRow(this.day);              // прогноз
  final ForecastDay day;                // прогноз дня

  @override                                                                                    // рисуем строку
  Widget build(BuildContext context) {                                                         // построение виджета
    final t = context.t;                                                                       // тексты
    final ids = context.select((RegistrationsCubit c) => c.state.ids);                         // куда записан
    final count = context.select((EventsCubit c) =>                                            // сколько моих мероприятий в этот день
        c.state.all.where((e) => ids.contains(e.id) && sameDay(e.startsAt, day.date)).length); // считаем
    return Card(                                                                               // карточка
      child: ListTile(                                                                         // значок и тексты
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),               // отступы
        leading: Icon(day.kind.icon, color: day.kind.color, size: 30),                         // значок погоды
        title: Text(context.date(day.date)),                                                   // дата
        subtitle: Text(                                                                        // пояснение
          count > 0 ? t.myEventsDay(count) : '${day.kind.label(t)} · ${t.rain(day.rain)}',     // события или осадки
          style: count > 0 ? TextStyle(color: context.colors.primary) : null,                  // события выделяем
        ),                                                                                     // конец Text
        trailing: Text(                                                                        // температура
          '${day.max}° / ${day.min}°',                                                         // днём и ночью
          style: poster(18, color: context.colors.onSurface),                                  // плакатный шрифт
        ),                                                                                     // конец Text
      ),                                                                                       // конец ListTile
    );                                                                                         // конец Card
  }                                                                                            // конец build
}                                                                                              // конец класса _DayRow

class _CitySheet extends StatelessWidget { // окно поиска города
  const _CitySheet();                      // без параметров

  @override                                                                              // рисуем окно
  Widget build(BuildContext context) {                                                   // построение виджета
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;                            // высота клавиатуры
    return SizedBox(                                                                     // размер окна
      height: MediaQuery.sizeOf(context).height * 0.7,                                   // 70% экрана
      child: Padding(                                                                    // отступы
        padding: EdgeInsets.fromLTRB(20, 0, 20, keyboard),                               // над клавиатурой
        child: Column(                                                                   // сверху вниз
          children: [                                                                    // элементы
            TextField(                                                                   // поле поиска
              autofocus: true,                                                           // сразу можно печатать
              textAlignVertical: TextAlignVertical.center,                               // текст посередине
              onChanged: (v) => context.read<CitySearchCubit>().search(v, context.lang), // ищем при вводе
              decoration: InputDecoration(                                               // вид поля
                hintText: context.t.cityHint,                                            // «Название города»
                prefixIcon: const Icon(LucideIcons.building2),                           // значок
              ),                                                                         // конец InputDecoration
            ),                                                                           // конец TextField
            const SizedBox(height: 12),                                                  // отступ
            Expanded(                                                                    // остальное место
              child: BlocBuilder<CitySearchCubit, CitySearchState>(builder: _result),    // результат поиска
            ),                                                                           // конец Expanded
          ],                                                                             // конец списка children
        ),                                                                               // конец Column
      ),                                                                                 // конец Padding
    );                                                                                   // конец SizedBox
  }                                                                                      // конец build

  Widget _result(BuildContext context, CitySearchState s) {                 // что нашли
    final t = context.t;                                                    // тексты
    final cities = s.cities;                                                // найденные города
    if (s.loading) return const Center(child: CircularProgressIndicator()); // идёт поиск
    if (s.error != null) {                                                  // ошибка
      return StateView(icon: LucideIcons.wifiOff, title: s.error!.text(t)); // причина
    }                                                                       // конец условия
    if (cities == null) return const SizedBox.shrink();                     // ещё не искали
    if (cities.isEmpty) {                                                   // ничего не нашли
      return StateView(icon: LucideIcons.mapPinOff, title: t.emptyCity);    // «Город не найден»
    }                                                                       // конец условия
    return ListView(                                                        // список городов
      children: [                                                           // все найденные
        for (final c in cities)                                             // каждый город
          ListTile(                                                         // строка
            leading: const Icon(LucideIcons.mapPin),                        // значок
            title: Text(c.name),                                            // город
            subtitle: Text(c.country),                                      // страна
            onTap: () => Navigator.pop(context, c),                         // выбрать
          ),                                                                // конец ListTile
      ],                                                                    // конец списка children
    );                                                                      // конец ListView
  }                                                                         // конец _result
}                                                                           // конец класса _CitySheet
