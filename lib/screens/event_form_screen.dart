import 'package:flutter/material.dart';                  // базовые виджеты
import 'package:flutter_bloc/flutter_bloc.dart';         // чтение состояния
import 'package:lucide_icons_flutter/lucide_icons.dart'; // набор значков
import '../bloc/events_cubit.dart';                      // мероприятия
import '../bloc/profile_cubit.dart';                     // профиль
import '../models/event.dart';                           // мероприятие
import '../utils/app_theme.dart';                        // шрифт и цвета
import '../utils/category_style.dart';                   // вид категорий
import '../utils/helpers.dart';                          // тексты и даты
import '../utils/validators.dart';                       // проверки полей
import '../widgets/app_field.dart';                      // поля и кнопки
import '../widgets/appear.dart';                         // сжатие при нажатии
import '../widgets/event_tiles.dart';                    // листок календаря
import '../widgets/photo.dart';                          // фотографии

class EventFormScreen extends StatefulWidget {    // создание и изменение
  const EventFormScreen({super.key, this.event}); // без мероприятия — создание
  final Event? event;                             // что меняем

  @override                                                        // создаём состояние
  State<EventFormScreen> createState() => _EventFormScreenState(); // хранит поля формы
}                                                                  // конец класса EventFormScreen

class _EventFormScreenState extends State<EventFormScreen> {                  // состояние формы
  final _form = GlobalKey<FormState>();                                       // доступ к проверке формы
  late final _old = widget.event;                                             // прежние данные
  late final _title = TextEditingController(text: _old?.title);               // название
  late final _text = TextEditingController(text: _old?.description);          // описание
  late final _place = TextEditingController(text: _old?.location);            // место
  late final _seats = TextEditingController(text: '${_old?.capacity ?? 30}'); // количество мест
  late EventCategory _category = _old?.category ?? EventCategory.it;          // категория
  late String _cover = _old?.photo ?? '${_category.name}_0';                  // обложка
  late DateTime _date = _old?.startsAt ?? _tomorrow();                        // дата и время
  bool _busy = false;                                                         // идёт сохранение

  int get _min => (_old?.registered ?? 0).clamp(1, 1000); // мест не меньше, чем записалось

  DateTime _tomorrow() {                                   // завтра в полдень
    final now = DateTime.now();                            // сегодня
    return DateTime(now.year, now.month, now.day + 1, 12); // следующий день, 12:00
  }                                                        // конец _tomorrow

  @override                                            // при удалении
  void dispose() {                                     // освобождаем ресурсы
    for (final c in [_title, _text, _place, _seats]) { // каждое поле
      c.dispose();                                     // освобождаем
    }                                                  // конец цикла
    super.dispose();                                   // стандартное завершение
  }                                                    // конец dispose

  Future<void> _pickDay() async {                                                             // выбор даты
    final now = DateTime.now();                                                               // сегодня
    final day = await showDatePicker(                                                         // календарь
      context: context,                                                                       // где показать
      initialDate: _date.isBefore(now) ? now : _date,                                         // что выбрано
      firstDate: now,                                                                         // прошлое недоступно
      lastDate: DateTime(now.year + 2),                                                       // не дальше двух лет
    );                                                                                        // конец showDatePicker
    if (day == null || !mounted) return;                                                      // отменили
    setState(() => _date = DateTime(day.year, day.month, day.day, _date.hour, _date.minute)); // запоминаем
  }                                                                                           // конец _pickDay

  Future<void> _pickTime() async {                                                                // выбор времени
    final time = await showTimePicker(                                                            // часы
      context: context,                                                                           // где показать
      initialTime: TimeOfDay.fromDateTime(_date),                                                 // что выбрано
    );                                                                                            // конец showTimePicker
    if (time == null || !mounted) return;                                                         // отменили
    setState(() => _date = DateTime(_date.year, _date.month, _date.day, time.hour, time.minute)); // запоминаем
  }                                                                                               // конец _pickTime

  void _pickCategory(EventCategory c) => setState(() { // выбор категории
    _category = c;                                     // новая категория
    _cover = '${c.name}_0';                            // первая её обложка
  });                                                  // конец setState

  void _changeSeats(int step) {                        // больше или меньше мест
    final now = int.tryParse(_seats.text) ?? 30;       // сейчас
    _seats.text = '${(now + step).clamp(_min, 1000)}'; // в допустимых пределах
  }                                                    // конец _changeSeats

  Future<void> _save() async {                                   // сохранение
    final user = context.read<ProfileCubit>().state;             // автор
    if (user == null || !_form.currentState!.validate()) return; // есть ошибки — стоп
    setState(() => _busy = true);                                // показываем загрузку
    final error = await context.read<EventsCubit>().save(Event(  // отправляем в базу
      id: _old?.id ?? '',                                        // пустой номер — новое
      title: _title.text.trim(),                                 // название
      description: _text.text.trim(),                            // описание
      category: _category,                                       // категория
      location: _place.text.trim(),                              // место
      startsAt: _date,                                           // когда
      capacity: int.parse(_seats.text.trim()),                   // сколько мест
      authorId: _old?.authorId ?? user.id,                       // автор
      authorName: _old?.authorName ?? user.name,                 // имя автора
      cover: _cover,                                             // обложка
    ));                                                          // конец save
    if (!mounted) return;                                        // экран закрыли
    setState(() => _busy = false);                               // убираем загрузку
    context.showResult(error, context.t.savedMsg);               // сообщаем итог
    if (error == null) Navigator.of(context).pop();              // возвращаемся назад
  }                                                              // конец _save

  @override                                                                          // рисуем экран
  Widget build(BuildContext context) {                                               // построение виджета
    final t = context.t;                                                             // тексты
    final check = Validators(t);                                                     // проверки
    return Scaffold(                                                                 // основа экрана
      appBar: AppBar(title: Text(_old == null ? t.newEvent : t.editEvent)),          // заголовок
      body: Form(                                                                    // форма с проверкой
        key: _form,                                                                  // доступ к форме
        child: ListView(                                                             // прокрутка
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),                         // отступы
          children: [                                                                // поля
            SizedBox(height: 230, child: _preview(context)),                         // живая афиша
            const SizedBox(height: 14),                                              // отступ
            _categories(context),                                                    // выбор категории
            const SizedBox(height: 14),                                              // отступ
            _covers(),                                                               // выбор обложки
            const SizedBox(height: 18),                                              // отступ
            AppField(                                                                // название
              control: _title,                                                       // текст
              label: t.title,                                                        // подпись
              icon: LucideIcons.type,                                                // значок
              check: check.title,                                                    // от 3 до 100 символов
            ),                                                                       // конец AppField
            AppField(                                                                // место
              control: _place,                                                       // текст
              label: t.place,                                                        // подпись
              icon: LucideIcons.mapPin,                                              // значок
              check: check.filled,                                                   // не пустое
            ),                                                                       // конец AppField
            AppField(                                                                // описание
              control: _text,                                                        // текст
              label: t.description,                                                  // подпись
              icon: LucideIcons.alignLeft,                                           // значок
              lines: 4,                                                              // повыше
            ),                                                                       // конец AppField
            Row(                                                                     // дата и время
              children: [                                                            // две плитки
                Expanded(child: _Tile(t.dateLabel, context.date(_date), _pickDay)),  // дата
                const SizedBox(width: 12),                                           // отступ
                Expanded(child: _Tile(t.timeLabel, context.time(_date), _pickTime)), // время
              ],                                                                     // конец списка children
            ),                                                                       // конец Row
            const SizedBox(height: 12),                                              // отступ
            _seatsRow(context, check),                                               // количество мест
            const SizedBox(height: 20),                                              // отступ
            BusyButton(text: t.save, busy: _busy, onTap: _save),                     // «Сохранить»
          ],                                                                         // конец списка children
        ),                                                                           // конец ListView
      ),                                                                             // конец Form
    );                                                                               // конец Scaffold
  }                                                                                  // конец build

  Widget _preview(BuildContext context) => AnimatedSwitcher(         // афиша меняется плавно
    duration: smooth,                                                // плавно
    child: Cover(                                                    // фото с надписями
      _cover,                                                        // выбранная обложка
      key: ValueKey(_cover),                                         // новая обложка — новая анимация
      radius: 26,                                                    // круглые углы
      overlay: Stack(                                                // слои
        fit: StackFit.expand,                                        // на всё место
        children: [                                                  // слои
          Positioned(left: 14, top: 14, child: DateBlock(_date)),    // листок календаря
          Positioned(                                                // название
            left: 18,                                                // слева
            right: 18,                                               // справа
            bottom: 14,                                              // снизу
            child: ListenableBuilder(                                // обновляется при вводе
              listenable: _title,                                    // за каким полем следим
              builder: (context, _) => Text(                         // сам текст
                _title.text.isEmpty ? context.t.title : _title.text, // название или подсказка
                maxLines: 2,                                         // не больше двух строк
                overflow: TextOverflow.ellipsis,                     // лишнее — многоточие
                style: poster(28, color: Colors.white),              // плакатный шрифт
              ),                                                     // конец Text
            ),                                                       // конец ListenableBuilder
          ),                                                         // конец Positioned
        ],                                                           // конец списка children
      ),                                                             // конец Stack
    ),                                                               // конец Cover
  );                                                                 // конец AnimatedSwitcher

  Widget _categories(BuildContext context) => SizedBox(                                                // полоса категорий
    height: 44,                                                                                        // высота
    child: ListView(                                                                                   // прокрутка вбок
      scrollDirection: Axis.horizontal,                                                                // по горизонтали
      children: [                                                                                      // кнопки
        for (final c in EventCategory.values)                                                          // каждая категория
          Press(                                                                                       // сжимается при нажатии
            onTap: () => _pickCategory(c),                                                             // выбрать
            child: AnimatedContainer(                                                                  // фон меняется плавно
              duration: fast,                                                                          // быстро
              margin: const EdgeInsets.only(right: 8),                                                 // отступ между кнопками
              padding: const EdgeInsets.symmetric(horizontal: 14),                                     // отступы внутри
              decoration: BoxDecoration(                                                               // оформление
                color: c == _category ? c.color : context.card,                                        // выбранная — своим цветом
                borderRadius: BorderRadius.circular(14),                                               // круглые углы
              ),                                                                                       // конец BoxDecoration
              child: Row(                                                                              // в строку
                children: [                                                                            // элементы
                  Icon(c.icon, size: 17, color: c == _category ? ink : c.color),                       // значок
                  const SizedBox(width: 8),                                                            // отступ
                  Text(                                                                                // название
                    c.label(context.t),                                                                // текст
                    style: TextStyle(fontWeight: FontWeight.w500, color: c == _category ? ink : null), // цвет
                  ),                                                                                   // конец Text
                ],                                                                                     // конец списка children
              ),                                                                                       // конец Row
            ),                                                                                         // конец AnimatedContainer
          ),                                                                                           // конец Press
      ],                                                                                               // конец списка children
    ),                                                                                                 // конец ListView
  );                                                                                                   // конец SizedBox

  Widget _covers() => Row(                                                              // три обложки категории
    children: [                                                                         // миниатюры
      for (var i = 0; i < 3; i++)                                                       // каждая обложка
        Expanded(                                                                       // равная ширина
          child: Press(                                                                 // сжимается при нажатии
            onTap: () => setState(() => _cover = '${_category.name}_$i'),               // выбрать
            child: AnimatedContainer(                                                   // рамка меняется плавно
              duration: fast,                                                           // быстро
              height: 74,                                                               // высота
              margin: EdgeInsets.only(right: i < 2 ? 10 : 0),                           // отступ между ними
              padding: const EdgeInsets.all(3),                                         // место под рамку
              decoration: BoxDecoration(                                                // оформление
                borderRadius: BorderRadius.circular(18),                                // круглые углы
                border: Border.all(                                                     // рамка
                  color: _cover == '${_category.name}_$i' ? coral : Colors.transparent, // у выбранной
                  width: 2,                                                             // толщина
                ),                                                                      // конец all
              ),                                                                        // конец BoxDecoration
              child: Cover('${_category.name}_$i', radius: 13),                         // фото
            ),                                                                          // конец AnimatedContainer
          ),                                                                            // конец Press
        ),                                                                              // конец Expanded
    ],                                                                                  // конец списка children
  );                                                                                    // конец Row

  Widget _seatsRow(BuildContext context, Validators check) => Row(               // количество мест
    crossAxisAlignment: CrossAxisAlignment.start,                                // по верху
    children: [                                                                  // элементы
      Expanded(                                                                  // поле занимает остаток
        child: AppField(                                                         // поле с числом
          control: _seats,                                                       // текст
          label: context.t.capacity,                                             // подпись
          icon: LucideIcons.armchair,                                            // значок
          check: (v) => check.capacity(v, _min),                                 // допустимое число
          type: TextInputType.number,                                            // цифровая клавиатура
        ),                                                                       // конец AppField
      ),                                                                         // конец Expanded
      const SizedBox(width: 10),                                                 // отступ
      RoundButton(LucideIcons.minus, hint: '−5', onTap: () => _changeSeats(-5)), // меньше
      const SizedBox(width: 6),                                                  // отступ
      RoundButton(LucideIcons.plus, hint: '+5', onTap: () => _changeSeats(5)),   // больше
    ],                                                                           // конец списка children
  );                                                                             // конец Row
}                                                                                // конец класса _EventFormScreenState

class _Tile extends StatelessWidget {              // плитка с выбором
  const _Tile(this.label, this.value, this.onTap); // подпись, значение, действие
  final String label;                              // подпись
  final String value;                              // значение
  final VoidCallback onTap;                        // действие

  @override                                                                                    // рисуем плитку
  Widget build(BuildContext context) => Press(                                                 // сжимается при нажатии
    onTap: onTap,                                                                              // выбрать
    child: Container(                                                                          // фон
      padding: const EdgeInsets.all(16),                                                       // отступы
      decoration: BoxDecoration(color: context.card, borderRadius: BorderRadius.circular(16)), // оформление
      child: Column(                                                                           // сверху вниз
        crossAxisAlignment: CrossAxisAlignment.start,                                          // по левому краю
        children: [                                                                            // строки
          Text(label, style: TextStyle(color: context.soft, fontSize: 12)),                    // подпись
          const SizedBox(height: 3),                                                           // отступ
          Text(value, maxLines: 1, style: const TextStyle(fontWeight: FontWeight.w700)),       // значение
        ],                                                                                     // конец списка children
      ),                                                                                       // конец Column
    ),                                                                                         // конец Container
  );                                                                                           // конец Press
}                                                                                              // конец класса _Tile
