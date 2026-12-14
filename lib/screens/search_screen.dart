import 'package:flutter/material.dart';                  // базовые виджеты
import 'package:flutter_bloc/flutter_bloc.dart';         // чтение состояния
import 'package:lucide_icons_flutter/lucide_icons.dart'; // набор значков
import '../bloc/events_cubit.dart';                      // мероприятия
import '../bloc/search_cubit.dart';                      // логика поиска
import '../models/event.dart';                           // категории
import '../utils/app_theme.dart';                        // шрифт и цвета
import '../utils/category_style.dart';                   // вид категорий
import '../utils/helpers.dart';                          // тексты
import '../widgets/appear.dart';                         // плавное появление
import '../widgets/event_tiles.dart';                    // строка мероприятия
import '../widgets/photo.dart';                          // фотографии
import '../widgets/state_view.dart';                     // заглушка

class SearchScreen extends StatelessWidget { // экран поиска
  const SearchScreen({super.key});           // без параметров

  @override                                                      // рисуем экран
  Widget build(BuildContext context) => BlocProvider(            // логика живёт вместе с экраном
    create: (c) => SearchCubit(c.read<EventsCubit>().state.all), // ищем среди загруженных
    child: const _Body(),                                        // содержимое
  );                                                             // конец BlocProvider
}                                                                // конец класса SearchScreen

class _Body extends StatefulWidget { // содержимое поиска
  const _Body();                     // без параметров

  @override                                   // создаём состояние
  State<_Body> createState() => _BodyState(); // хранит текст
}                                             // конец класса _Body

class _BodyState extends State<_Body> {  // состояние поиска
  final _text = TextEditingController(); // что ввели

  @override          // при удалении
  void dispose() {   // освобождаем ресурсы
    _text.dispose(); // поле ввода
    super.dispose(); // стандартное завершение
  }                  // конец dispose

  void _reset() {               // сброс поиска
    _text.clear();              // очищаем поле
    context.read<SearchCubit>() // логика поиска
      ..type('')                // без текста
      ..pick(null);             // без категории
  }                             // конец _reset

  @override                                                                                             // рисуем экран
  Widget build(BuildContext context) {                                                                  // построение виджета
    final t = context.t;                                                                                // тексты
    final cubit = context.read<SearchCubit>();                                                          // логика поиска
    final s = context.watch<SearchCubit>().state;                                                       // состояние
    return Scaffold(                                                                                    // основа экрана
      body: SafeArea(                                                                                   // не залезаем под вырезы
        child: Column(                                                                                  // сверху вниз
          children: [                                                                                   // элементы
            Padding(                                                                                    // строка поиска
              padding: const EdgeInsets.fromLTRB(8, 10, 16, 6),                                         // отступы
              child: Row(                                                                               // в строку
                children: [                                                                             // элементы
                  const BackButton(),                                                                   // назад
                  Expanded(                                                                             // поле занимает остаток
                    child: TextField(                                                                   // поле ввода
                      controller: _text,                                                                // текст
                      autofocus: true,                                                                  // сразу можно печатать
                      onChanged: cubit.type,                                                            // ищем при вводе
                      textAlignVertical: TextAlignVertical.center,                                      // текст посередине
                      decoration: InputDecoration(                                                      // вид поля
                        hintText: t.search,                                                             // подсказка
                        prefixIcon: const Icon(LucideIcons.search, size: 20),                           // лупа
                        suffixIcon: !s.active                                                           // начат ли поиск
                            ? null                                                                      // нечего сбрасывать
                            : IconButton(icon: const Icon(LucideIcons.x, size: 20), onPressed: _reset), // сброс
                      ),                                                                                // конец InputDecoration
                    ),                                                                                  // конец TextField
                  ),                                                                                    // конец Expanded
                ],                                                                                      // конец списка children
              ),                                                                                        // конец Row
            ),                                                                                          // конец Padding
            SizedBox(                                                                                   // быстрые фильтры
              height: 52,                                                                               // высота
              child: ListView(                                                                          // прокрутка вбок
                scrollDirection: Axis.horizontal,                                                       // по горизонтали
                padding: const EdgeInsets.symmetric(horizontal: 16),                                    // отступы
                children: [                                                                             // фильтры
                  _Filter(t.thisWeek, LucideIcons.calendarDays, s.week, cubit.toggleWeek),              // на неделе
                  _Filter(t.onlyFree, LucideIcons.armchair, s.free, cubit.toggleFree),                  // есть места
                  if (s.category != null)                                                               // выбрана категория
                    _Filter(s.category!.label(t), s.category!.icon, true, () => cubit.pick(null)),      // снять
                ],                                                                                      // конец списка children
              ),                                                                                        // конец ListView
            ),                                                                                          // конец SizedBox
            Expanded(                                                                                   // остальное место
              child: SmoothSwitch(                                                                      // плавная смена
                child: s.active ? _Found(s) : const _Browse(),                                          // результаты или категории
              ),                                                                                        // конец AnimatedSwitcher
            ),                                                                                          // конец Expanded
          ],                                                                                            // конец списка children
        ),                                                                                              // конец Column
      ),                                                                                                // конец SafeArea
    );                                                                                                  // конец Scaffold
  }                                                                                                     // конец build
}                                                                                                       // конец класса _BodyState

class _Filter extends StatelessWidget {                     // кнопка фильтра
  const _Filter(this.text, this.icon, this.on, this.onTap); // поля
  final String text;                                        // надпись
  final IconData icon;                                      // значок
  final bool on;                                            // включён ли
  final VoidCallback onTap;                                 // переключить

  @override                                                                          // рисуем кнопку
  Widget build(BuildContext context) {                                               // построение виджета
    final color = on ? context.colors.surface : context.colors.onSurface;            // цвет текста
    return Press(                                                                    // сжимается при нажатии
      onTap: onTap,                                                                  // переключить
      child: AnimatedContainer(                                                      // фон меняется плавно
        duration: fast,                                                              // быстро
        margin: const EdgeInsets.fromLTRB(4, 6, 4, 6),                               // отступы снаружи
        padding: const EdgeInsets.symmetric(horizontal: 14),                         // отступы внутри
        decoration: BoxDecoration(                                                   // оформление
          color: on ? context.colors.onSurface : context.card,                       // включённый контрастный
          borderRadius: BorderRadius.circular(14),                                   // круглые углы
        ),                                                                           // конец BoxDecoration
        child: Row(                                                                  // в строку
          children: [                                                                // элементы
            Icon(icon, size: 16, color: color),                                      // значок
            const SizedBox(width: 8),                                                // отступ
            Text(text, style: TextStyle(color: color, fontWeight: FontWeight.w500)), // надпись
          ],                                                                         // конец списка children
        ),                                                                           // конец Row
      ),                                                                             // конец AnimatedContainer
    );                                                                               // конец Press
  }                                                                                  // конец build
}                                                                                    // конец класса _Filter

class _Browse extends StatelessWidget { // категории плитками
  const _Browse();                      // без параметров

  @override                                                                                      // рисуем плитки
  Widget build(BuildContext context) => ListView(                                                // прокрутка
    padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),                                          // отступы
    children: [                                                                                  // элементы
      Text(context.t.browse, style: poster(26)),                                                 // «Что по душе?»
      const SizedBox(height: 14),                                                                // отступ
      GridView.count(                                                                            // сетка
        crossAxisCount: 2,                                                                       // две колонки
        shrinkWrap: true,                                                                        // по размеру содержимого
        physics: const NeverScrollableScrollPhysics(),                                           // крутится весь экран
        mainAxisSpacing: 12,                                                                     // отступ по вертикали
        crossAxisSpacing: 12,                                                                    // отступ по горизонтали
        childAspectRatio: 1.25,                                                                  // пропорции плитки
        children: [                                                                              // плитки
          for (final (i, c) in EventCategory.values.indexed)                                     // каждая категория
            Appear(                                                                              // плавное появление
              index: i,                                                                          // волной
              child: Press(                                                                      // сжимается при нажатии
                onTap: () => context.read<SearchCubit>().pick(c),                                // выбрать категорию
                child: Cover(                                                                    // фото с подписью
                  '${c.name}_1',                                                                 // фото категории
                  overlay: Stack(                                                                // слои
                    children: [                                                                  // слои
                      Positioned(                                                                // подпись
                        left: 14,                                                                // слева
                        bottom: 10,                                                              // снизу
                        child: Text(c.label(context.t), style: poster(21, color: Colors.white)), // название
                      ),                                                                         // конец Positioned
                    ],                                                                           // конец списка children
                  ),                                                                             // конец Stack
                ),                                                                               // конец Cover
              ),                                                                                 // конец Press
            ),                                                                                   // конец Appear
        ],                                                                                       // конец списка children
      ),                                                                                         // конец count
    ],                                                                                           // конец списка children
  );                                                                                             // конец ListView
}                                                                                                // конец класса _Browse

class _Found extends StatelessWidget { // результаты поиска
  const _Found(this.state);            // состояние
  final SearchState state;             // состояние

  @override                                                                                       // рисуем результаты
  Widget build(BuildContext context) {                                                            // построение виджета
    final t = context.t;                                                                          // тексты
    final list = state.found;                                                                     // найденное
    if (list.isEmpty) {                                                                           // ничего нет
      return StateView(icon: LucideIcons.searchX, title: t.emptySearch, text: t.emptySearchText); // заглушка
    }                                                                                             // конец условия
    return ListView.separated(                                                                    // список
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),                                          // отступы
      itemCount: list.length + 1,                                                                 // заголовок и строки
      separatorBuilder: (_, i) => i == 0 ? const SizedBox.shrink() : const Divider(),             // линия
      itemBuilder: (_, i) => i == 0                                                               // первая строка
          ? Padding(                                                                              // заголовок
              padding: const EdgeInsets.only(bottom: 8),                                          // отступ снизу
              child: Text(t.found(list.length), style: TextStyle(color: context.soft)),           // «Нашлось: 3»
            )                                                                                     // конец Padding
          : EventRow(event: list[i - 1], place: 'search'),                                        // строка мероприятия
    );                                                                                            // конец separated
  }                                                                                               // конец build
}                                                                                                 // конец класса _Found
