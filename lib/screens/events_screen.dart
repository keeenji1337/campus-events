import 'package:flutter/material.dart';                  // базовые виджеты
import 'package:flutter_bloc/flutter_bloc.dart';         // чтение состояния
import 'package:lucide_icons_flutter/lucide_icons.dart'; // набор значков
import '../bloc/events_cubit.dart';                      // мероприятия
import '../bloc/profile_cubit.dart';                     // профиль
import '../bloc/search_cubit.dart';                      // вкладки
import '../bloc/weather_cubit.dart';                     // погода
import '../models/event.dart';                           // мероприятие
import '../utils/app_theme.dart';                        // шрифт и цвета
import '../utils/category_style.dart';                   // вид категорий
import '../utils/helpers.dart';                          // тексты
import '../utils/weather_style.dart';                    // вид погоды
import '../widgets/app_field.dart';                      // круглая кнопка
import '../widgets/appear.dart';                         // плавное появление
import '../widgets/event_tiles.dart';                    // афиша и строка
import '../widgets/skeleton.dart';                       // загрузка
import '../widgets/state_view.dart';                     // пусто и ошибка
import 'event_form_screen.dart';                         // создание
import 'search_screen.dart';                             // поиск

class EventsScreen extends StatelessWidget { // афиша мероприятий
  const EventsScreen({super.key});           // без параметров

  @override                                                                           // рисуем экран
  Widget build(BuildContext context) {                                                // построение виджета
    final s = context.watch<EventsCubit>().state;                                     // состояние афиши
    return Stack(                                                                     // слои друг на друге
      clipBehavior: Clip.none,                                                        // свечение видно под строкой состояния
      children: [                                                                     // слои
        _Glow(s.category),                                                            // свечение цвета категории
        CustomScrollView(                                                             // общая прокрутка
          slivers: [                                                                  // части экрана
            const SliverToBoxAdapter(child: _Header()),                               // приветствие
            SliverPersistentHeader(pinned: true, delegate: _CategoryBar(s.category)), // категории
            ..._content(context, s),                                                  // афиши и список
            const SliverToBoxAdapter(child: SizedBox(height: 24)),                    // отступ снизу
          ],                                                                          // конец списка slivers
        ),                                                                            // конец CustomScrollView
      ],                                                                              // конец списка children
    );                                                                                // конец Stack
  }                                                                                   // конец build

  List<Widget> _content(BuildContext context, EventsState s) {                            // основная часть
    final t = context.t;                                                                  // тексты
    final cubit = context.read<EventsCubit>();                                            // логика афиши
    final user = context.read<ProfileCubit>().state;                                      // кто вошёл
    if (s.loading) {                                                                      // идёт загрузка
      return const [                                                                      // заготовки
        SliverPadding(                                                                    // с отступами
          padding: EdgeInsets.fromLTRB(28, 12, 28, 0),                                    // по краям
          sliver: SliverToBoxAdapter(child: Skeleton(count: 2, height: 300)),             // две афиши
        ),                                                                                // конец SliverPadding
      ];                                                                                  // конец списка
    }                                                                                     // конец условия
    if (s.error != null && s.all.isEmpty) {                                               // ошибка и показать нечего
      return [_fill(StateView.error(context, s.error!, () => cubit.bind(user)))];         // причина и повтор
    }                                                                                     // конец условия
    if (s.visible.isEmpty) {                                                              // мероприятий нет
      return [                                                                            // одна заглушка
        _fill(StateView(                                                                  // что показать
          key: ValueKey(s.category),                                                      // новая категория — новая анимация
          icon: s.category?.icon ?? LucideIcons.calendarX2,                               // значок
          title: s.category == null ? t.emptyEvents : t.emptyCategory,                    // заголовок
          text: s.category == null ? t.emptyEventsText : t.emptyCategoryText,             // совет
          action: s.category == null ? t.addSamples : t.createEvent,                      // надпись кнопки
          onAction: () => s.category == null ? _addSamples(context) : _create(context),   // действие
        )),                                                                               // конец _fill
      ];                                                                                  // конец списка
    }                                                                                     // конец условия
    return [                                                                              // афиши, дни и список
      SliverToBoxAdapter(                                                                 // большие афиши
        child: SmoothSwitch(                                                              // плавная смена при фильтре
          child: _Posters(key: ValueKey(s.category), events: s.visible.take(6).toList()), // до шести
        ),                                                                                // конец AnimatedSwitcher
      ),                                                                                  // конец SliverToBoxAdapter
      SliverToBoxAdapter(child: _DayStrip(s)),                                            // выбор дня
      SliverPadding(                                                                      // список
        padding: const EdgeInsets.symmetric(horizontal: 20),                              // отступы
        sliver: SliverList.separated(                                                     // рисуем только видимые
          key: ValueKey((s.category, s.day)),                                             // новый фильтр — новая анимация
          itemCount: s.list.length,                                                       // сколько
          separatorBuilder: (_, _) => const Divider(),                                    // тонкая линия
          itemBuilder: (_, i) => Appear(                                                  // плавное появление
            key: ValueKey(s.list[i].id),                                                  // узнаём строку при обновлении
            index: i,                                                                     // порядок
            child: EventRow(event: s.list[i], place: 'feed'),                             // строка
          ),                                                                              // конец Appear
        ),                                                                                // конец separated
      ),                                                                                  // конец SliverPadding
    ];                                                                                    // конец списка
  }                                                                                       // конец _content

  Widget _fill(Widget child) => SliverFillRemaining(hasScrollBody: false, child: child); // на весь остаток

  void _create(BuildContext context) => context.open<void>(const EventFormScreen()); // новое мероприятие

  Future<void> _addSamples(BuildContext context) async {                // добавить примеры
    final user = context.read<ProfileCubit>().state;                    // от чьего имени
    if (user == null) return;                                           // никто не вошёл
    final error = await context.read<EventsCubit>().addSamples(user);   // создаём в базе
    if (context.mounted) context.showResult(error, context.t.savedMsg); // сообщаем итог
  }                                                                     // конец _addSamples
}                                                                       // конец класса EventsScreen

class _Glow extends StatelessWidget { // цветное свечение сверху
  const _Glow(this.category);         // выбранная категория
  final EventCategory? category;      // категория или все

  @override                                                                                   // рисуем свечение
  Widget build(BuildContext context) {                                                        // построение виджета
    final dark = Theme.of(context).brightness == Brightness.dark;                             // тёмная ли тема
    final color = category?.color ?? (dark ? petrol : sun);                                   // цвет категории или общий
    final view = View.of(context);                                                            // экран устройства
    return Positioned(                                                                        // в верхней части
      top: -view.viewPadding.top / view.devicePixelRatio,                                     // заходит под строку состояния
      left: 0,                                                                                // от левого края
      right: 0,                                                                               // до правого края
      height: 360,                                                                            // высота
      child: AnimatedContainer(                                                               // цвет перетекает плавно
        duration: smooth,                                                                     // при смене категории
        decoration: BoxDecoration(                                                            // оформление
          gradient: LinearGradient(                                                           // переход
            begin: Alignment.topCenter,                                                       // сверху цвет
            end: Alignment.bottomCenter,                                                      // снизу прозрачно
            colors: [color.withValues(alpha: dark ? 0.3 : 0.22), color.withValues(alpha: 0)], // две ступени
          ),                                                                                  // конец LinearGradient
        ),                                                                                    // конец BoxDecoration
      ),                                                                                      // конец AnimatedContainer
    );                                                                                        // конец Positioned
  }                                                                                           // конец build
}                                                                                             // конец класса _Glow

class _Header extends StatelessWidget { // приветствие и кнопки
  const _Header();                      // без параметров

  @override                                                                                         // рисуем шапку
  Widget build(BuildContext context) {                                                              // построение виджета
    final t = context.t;                                                                            // тексты
    final name = context.select((ProfileCubit c) => c.state?.name ?? '');                           // имя пользователя
    final today = context.select((WeatherCubit c) => c.state.days.firstOrNull);                     // погода сегодня
    return Padding(                                                                                 // отступы
      padding: const EdgeInsets.fromLTRB(20, 14, 16, 4),                                            // по краям
      child: Column(                                                                                // сверху вниз
        crossAxisAlignment: CrossAxisAlignment.start,                                               // по левому краю
        children: [                                                                                 // строки
          Row(                                                                                      // верхняя строка
            children: [                                                                             // элементы
              Expanded(                                                                             // дата и погода
                child: GestureDetector(                                                             // ловим нажатие
                  onTap: () => context.read<TabCubit>().open(2),                                    // на вкладку погоды
                  child: Row(                                                                       // в строку
                    children: [                                                                     // элементы
                      Text(context.date(DateTime.now()), style: TextStyle(color: context.soft)),    // дата
                      if (today != null) ...[                                                       // погода загрузилась
                        const SizedBox(width: 10),                                                  // отступ
                        Icon(today.kind.icon, size: 17, color: today.kind.color),                   // значок
                        const SizedBox(width: 4),                                                   // отступ
                        Text('${today.max}°', style: const TextStyle(fontWeight: FontWeight.w700)), // градусы
                      ],                                                                            // конец списка
                    ],                                                                              // конец списка children
                  ),                                                                                // конец Row
                ),                                                                                  // конец GestureDetector
              ),                                                                                    // конец Expanded
              RoundButton(                                                                          // поиск
                LucideIcons.search,                                                                 // лупа
                hint: t.search,                                                                     // подсказка
                onTap: () => context.open<void>(const SearchScreen()),                              // открыть поиск
              ),                                                                                    // конец RoundButton
              const SizedBox(width: 6),                                                             // отступ
              RoundButton(                                                                          // создание
                LucideIcons.plus,                                                                   // плюс
                hint: t.newEvent,                                                                   // подсказка
                color: Colors.white,                                                                // белый значок
                back: coral,                                                                        // коралловый фон
                onTap: () => context.open<void>(const EventFormScreen()),                           // новое мероприятие
              ),                                                                                    // конец RoundButton
            ],                                                                                      // конец списка children
          ),                                                                                        // конец Row
          const SizedBox(height: 14),                                                               // отступ
          Text(                                                                                     // «Куда сегодня, Даниил?»
            name.isEmpty ? t.feedTitleShort : t.feedTitle(name.split(' ').first),                   // пока имени нет — без него
            style: poster(38),                                                                      // плакатный шрифт
          ),                                                                                        // конец Text
        ],                                                                                          // конец списка children
      ),                                                                                            // конец Column
    );                                                                                              // конец Padding
  }                                                                                                 // конец build
}                                                                                                   // конец класса _Header

class _CategoryBar extends SliverPersistentHeaderDelegate { // закреплённая полоса категорий
  const _CategoryBar(this.current);                         // что выбрано
  final EventCategory? current;                             // выбранная категория

  @override                   // высота в раскрытом виде
  double get maxExtent => 88; // пикселей
  @override                   // высота в сжатом виде
  double get minExtent => 88; // не меняется

  @override                                                       // нужно ли перерисовать
  bool shouldRebuild(_CategoryBar old) => old.current != current; // если сменили категорию

  @override                                                                     // рисуем полосу
  Widget build(BuildContext context, double shrink, bool overlaps) => ClipRect( // не выходим за полосу
    child: Stack(                                                               // слои
      fit: StackFit.expand,                                                     // на всю полосу
      children: [                                                               // слои
        if (shrink > 0) ...[                                                    // полоса прилипла к верху
          ColoredBox(color: context.colors.surface),                            // сплошной фон
          _Glow(current),                                                       // то же свечение — стыка не видно
        ],                                                                      // конец списка
        ListView(                                                               // прокрутка вбок
          scrollDirection: Axis.horizontal,                                     // по горизонтали
          padding: const EdgeInsets.symmetric(horizontal: 12),                  // отступы
          children: [                                                           // вкладки
            for (final c in [null, ...EventCategory.values])                    // «все» и каждая категория
              _CategoryTab(c, selected: c == current),                          // вкладка
          ],                                                                    // конец списка children
        ),                                                                      // конец ListView
        Align(                                                                  // линия под полосой
          alignment: Alignment.bottomCenter,                                    // снизу
          child: Opacity(                                                       // видна по мере прокрутки
            opacity: (shrink / 24).clamp(0, 1),                                 // без задержки, за пальцем
            child: const Divider(height: 1),                                    // тонкая линия
          ),                                                                    // конец Opacity
        ),                                                                      // конец Align
      ],                                                                        // конец списка children
    ),                                                                          // конец Stack
  );                                                                            // конец ClipRect
}                                                                               // конец класса _CategoryBar

class _CategoryTab extends StatelessWidget {                   // вкладка категории
  const _CategoryTab(this.category, {required this.selected}); // категория и выбрана ли
  final EventCategory? category;                               // категория или все
  final bool selected;                                         // выбрана ли

  @override                                                                                     // рисуем вкладку
  Widget build(BuildContext context) {                                                          // построение виджета
    final accent = category == null ? coral : context.readable(category!.color);                // цвет вкладки
    final color = selected ? context.colors.onSurface : context.soft;                           // цвет текста
    return Press(                                                                               // сжимается при нажатии
      onTap: () => context.read<EventsCubit>().filter(category),                                // применить фильтр
      child: Container(                                                                         // область нажатия
        constraints: const BoxConstraints(minWidth: 74),                                        // не уже
        padding: const EdgeInsets.symmetric(horizontal: 8),                                     // отступы
        color: Colors.transparent,                                                              // чтобы нажималась вся
        child: Column(                                                                          // сверху вниз
          mainAxisAlignment: MainAxisAlignment.center,                                          // по центру
          children: [                                                                           // элементы
            AnimatedScale(                                                                      // выбранный значок крупнее
              scale: selected ? 1.15 : 1,                                                       // масштаб
              duration: fast,                                                                   // быстро
              curve: Curves.easeOutBack,                                                        // с отскоком
              child: Icon(                                                                      // значок
                category?.icon ?? LucideIcons.layoutGrid,                                       // свой или общий
                size: 24,                                                                       // размер
                color: selected ? accent : context.soft,                                        // цвет
              ),                                                                                // конец Icon
            ),                                                                                  // конец AnimatedScale
            const SizedBox(height: 7),                                                          // отступ
            Text(                                                                               // название
              category?.label(context.t) ?? context.t.all,                                      // категория или «Все»
              style: TextStyle(                                                                 // стиль
                fontSize: 12.5,                                                                 // мелкий
                color: color,                                                                   // цвет
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,                       // жирность
              ),                                                                                // конец TextStyle
            ),                                                                                  // конец Text
            const SizedBox(height: 7),                                                          // отступ
            AnimatedContainer(                                                                  // черта под выбранной
              duration: fast,                                                                   // быстро
              curve: Curves.easeOut,                                                            // с замедлением
              width: selected ? 26 : 0,                                                         // вырастает из центра
              height: 3,                                                                        // толщина
              decoration: BoxDecoration(color: accent, borderRadius: BorderRadius.circular(3)), // цвет
            ),                                                                                  // конец AnimatedContainer
          ],                                                                                    // конец списка children
        ),                                                                                      // конец Column
      ),                                                                                        // конец Container
    );                                                                                          // конец Press
  }                                                                                             // конец build
}                                                                                               // конец класса _CategoryTab

class _Posters extends StatefulWidget {              // карусель больших афиш
  const _Posters({super.key, required this.events}); // какие мероприятия
  final List<Event> events;                          // мероприятия

  @override                                         // создаём состояние
  State<_Posters> createState() => _PostersState(); // хранит положение
}                                                   // конец класса _Posters

class _PostersState extends State<_Posters> {            // состояние карусели
  final _pages = PageController(viewportFraction: 0.86); // соседние афиши выглядывают

  double get _page =>                                                             // какая афиша по центру
      _pages.hasClients && _pages.position.haveDimensions ? _pages.page ?? 0 : 0; // сначала первая

  @override           // при удалении
  void dispose() {    // освобождаем ресурсы
    _pages.dispose(); // карусель
    super.dispose();  // стандартное завершение
  }                   // конец dispose

  @override                                                                                 // рисуем карусель
  Widget build(BuildContext context) => SizedBox(                                           // размер
    height: 420,                                                                            // высота афиши
    child: PageView.builder(                                                                // листается вбок
      controller: _pages,                                                                   // положение
      itemCount: widget.events.length,                                                      // сколько
      itemBuilder: (context, i) => AnimatedBuilder(                                         // реагирует на прокрутку
        animation: _pages,                                                                  // положение карусели
        builder: (context, _) {                                                             // рисуем кадр
          final shift = i - _page;                                                          // насколько афиша от центра
          final event = widget.events[i];                                                   // мероприятие
          return Transform.scale(                                                           // боковые чуть меньше
            scale: 1 - 0.05 * shift.abs().clamp(0, 1),                                      // масштаб
            child: Padding(                                                                 // отступ между афишами
              padding: const EdgeInsets.symmetric(horizontal: 5),                           // по бокам
              child: EventPoster(                                                           // афиша
                event: event,                                                               // мероприятие
                shift: shift,                                                               // для эффекта глубины
                onTap: () => shift.abs() > 0.5                                              // по центру ли
                    ? _pages.animateToPage(i, duration: smooth, curve: Curves.easeOutCubic) // сначала в центр
                    : openEvent(context, event.id, 'poster-${event.id}'),                   // подробности
              ),                                                                            // конец EventPoster
            ),                                                                              // конец Padding
          );                                                                                // конец scale
        },                                                                                  // конец builder
      ),                                                                                    // конец AnimatedBuilder
    ),                                                                                      // конец builder
  );                                                                                        // конец SizedBox
}                                                                                           // конец класса _PostersState

class _DayStrip extends StatelessWidget { // выбор дня
  const _DayStrip(this.state);            // состояние афиши
  final EventsState state;                // состояние

  @override                                                                                 // рисуем полосу
  Widget build(BuildContext context) {                                                      // построение виджета
    final now = DateTime.now();                                                             // сегодня
    final days = [for (var i = 0; i < 14; i++) DateTime(now.year, now.month, now.day + i)]; // две недели
    return Padding(                                                                         // отступы
      padding: const EdgeInsets.only(top: 30, bottom: 8),                                   // сверху и снизу
      child: Column(                                                                        // сверху вниз
        crossAxisAlignment: CrossAxisAlignment.start,                                       // по левому краю
        children: [                                                                         // элементы
          Padding(                                                                          // заголовок
            padding: const EdgeInsets.symmetric(horizontal: 20),                            // отступы
            child: Text(context.t.byDays, style: poster(26)),                               // «По дням»
          ),                                                                                // конец Padding
          const SizedBox(height: 12),                                                       // отступ
          SizedBox(                                                                         // полоса дней
            height: 74,                                                                     // высота
            child: ListView(                                                                // прокрутка вбок
              scrollDirection: Axis.horizontal,                                             // по горизонтали
              padding: const EdgeInsets.symmetric(horizontal: 16),                          // отступы
              children: [                                                                   // дни
                for (final d in [null, ...days])                                            // «все» и каждый день
                  _Day(                                                                     // плашка дня
                    day: d,                                                                 // дата
                    selected: d == state.day,                                               // выбран ли
                    busy: d != null && state.visible.any((e) => sameDay(e.startsAt, d)),    // есть ли события
                  ),                                                                        // конец _Day
              ],                                                                            // конец списка children
            ),                                                                              // конец ListView
          ),                                                                                // конец SizedBox
        ],                                                                                  // конец списка children
      ),                                                                                    // конец Column
    );                                                                                      // конец Padding
  }                                                                                         // конец build
}                                                                                           // конец класса _DayStrip

class _Day extends StatelessWidget {                                           // один день
  const _Day({required this.day, required this.selected, required this.busy}); // поля
  final DateTime? day;                                                         // дата или все
  final bool selected;                                                         // выбран ли
  final bool busy;                                                             // есть ли события

  @override                                                                                             // рисуем день
  Widget build(BuildContext context) {                                                                  // построение виджета
    final d = day;                                                                                      // короткое имя
    final open = d == null || busy;                                                                     // можно ли выбрать
    final color = selected ? context.colors.surface : context.colors.onSurface;                         // цвет текста
    return Press(                                                                                       // сжимается при нажатии
      onTap: () => open ? context.read<EventsCubit>().chooseDay(d) : null,                              // выбрать день
      child: AnimatedContainer(                                                                         // фон меняется плавно
        duration: fast,                                                                                 // быстро
        width: 56,                                                                                      // ширина
        margin: const EdgeInsets.symmetric(horizontal: 4),                                              // отступ между днями
        decoration: BoxDecoration(                                                                      // оформление
          color: selected ? context.colors.onSurface : context.card,                                    // выбранный контрастный
          borderRadius: BorderRadius.circular(18),                                                      // круглые углы
        ),                                                                                              // конец BoxDecoration
        child: Opacity(                                                                                 // пустые дни бледнее
          opacity: open ? 1 : 0.35,                                                                     // прозрачность
          child: Column(                                                                                // сверху вниз
            mainAxisAlignment: MainAxisAlignment.center,                                                // по центру
            children: d == null                                                                         // какой вид
                ? [Text(context.t.anyDay, style: TextStyle(color: color, fontWeight: FontWeight.w700))] // «Все»
                : [                                                                                     // день недели и число
                    Text(context.weekday(d), style: TextStyle(color: color, fontSize: 11)),             // «ПТ»
                    Text('${d.day}', style: poster(21, color: color)),                                  // «11»
                    const SizedBox(height: 4),                                                          // отступ
                    CircleAvatar(radius: 2.5, backgroundColor: busy ? coral : Colors.transparent),      // точка
                  ],                                                                                    // конец списка
          ),                                                                                            // конец Column
        ),                                                                                              // конец Opacity
      ),                                                                                                // конец AnimatedContainer
    );                                                                                                  // конец Press
  }                                                                                                     // конец build
}                                                                                                       // конец класса _Day
