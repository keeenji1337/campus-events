import 'dart:async';                             // подписки на потоки
import 'package:equatable/equatable.dart';       // сравнение состояний
import 'package:flutter_bloc/flutter_bloc.dart'; // Cubit
import '../models/app_user.dart';                // пользователь
import '../models/event.dart';                   // мероприятие
import '../repositories/event_repository.dart';  // работа с базой
import '../services/prefs_service.dart';         // память устройства
import '../utils/app_error.dart';                // единые ошибки
import '../utils/helpers.dart';                  // сравнение дат
import '../utils/samples.dart';                  // готовые примеры

class EventsState extends Equatable { // состояние афиши
  const EventsState({                 // создание состояния
    this.loading = true,              // сначала загрузка
    this.all = const [],              // все мероприятия
    this.visible = const [],          // выбранная категория
    this.list = const [],             // категория и день
    this.category,                    // выбранная категория
    this.day,                         // выбранный день
    this.error,                       // ошибка загрузки
  });                                 // конец EventsState

  final bool loading;            // идёт загрузка
  final List<Event> all;         // все мероприятия
  final List<Event> visible;     // будущие в категории, для афиш
  final List<Event> list;        // они же за выбранный день
  final EventCategory? category; // категория или все
  final DateTime? day;           // день или все
  final AppError? error;         // причина ошибки

  Event? byId(String id) {      // поиск по номеру
    for (final e in all) {      // перебираем список
      if (e.id == id) return e; // нашли
    }                           // конец цикла
    return null;                // такого нет
  }                             // конец byId

  @override                                                        // переопределяем сравнение
  List<Object?> get props => [loading, all, category, day, error]; // списки зависят от них
}                                                                  // конец класса EventsState

class EventsCubit extends Cubit<EventsState> {                                           // логика мероприятий
  EventsCubit(this._repo, this._prefs)                                                   // база и память
      : super(EventsState(category: EventCategory.values.asNameMap()[_prefs.category])); // прошлый фильтр

  final EventRepository _repo;           // работа с базой
  final PrefsService _prefs;             // память устройства
  StreamSubscription<List<Event>>? _sub; // подписка на список

  void bind(AppUser? user) {                                   // вход или выход пользователя
    _sub?.cancel();                                            // прошлая подписка не нужна
    _update(loading: true, all: const []);                     // показываем загрузку
    if (user == null) return;                                  // вышел — не загружаем
    _sub = _repo.watchAll().listen(                            // следим за базой
      (list) => _update(all: list),                            // пришли данные
      onError: (Object e) => _update(error: AppError.from(e)), // пришла ошибка
    );                                                         // конец listen
  }                                                            // конец bind

  void filter(EventCategory? category) {                // выбор категории
    _prefs.setCategory(category?.name);                 // запоминаем выбор
    _update(category: () => category, day: () => null); // новая категория — снова все дни
  }                                                     // конец filter

  void chooseDay(DateTime? day) => _update(day: () => day); // выбор дня

  Future<AppError?> save(Event e) =>                                   // создать или изменить
      attempt(() => e.id.isEmpty ? _repo.create(e) : _repo.update(e)); // нет номера — новое

  Future<AppError?> remove(Event e) => attempt(() => _repo.delete(e)); // удалить

  Future<AppError?> addSamples(AppUser user) => attempt(        // добавить примеры
      () => Future.wait(sampleEvents(user).map(_repo.create))); // все сразу

  void _update({                                                                                   // единое обновление состояния
    bool loading = false,                                                                          // по умолчанию загрузка окончена
    List<Event>? all,                                                                              // новый список
    EventCategory? Function()? category,                                                           // новая категория, может быть null
    DateTime? Function()? day,                                                                     // новый день, может быть null
    AppError? error,                                                                               // ошибка
  }) {                                                                                             // собираем состояние
    final events = all ?? state.all;                                                               // список или прежний
    final cat = category == null ? state.category : category();                                    // категория или прежняя
    final date = day == null ? state.day : day();                                                  // день или прежний
    final visible = events.where((e) => !e.isPast && (cat == null || e.category == cat)).toList(); // афиши
    emit(EventsState(                                                                              // сообщаем экрану
      loading: loading,                                                                            // загрузка
      all: events,                                                                                 // все мероприятия
      visible: visible,                                                                            // считаем один раз, не при рисовании
      list: date == null ? visible : visible.where((e) => sameDay(e.startsAt, date)).toList(),     // за день
      category: cat,                                                                               // категория
      day: date,                                                                                   // день
      error: error,                                                                                // ошибка
    ));                                                                                            // конец emit
  }                                                                                                // конец блока

  @override               // при закрытии
  Future<void> close() {  // освобождаем ресурсы
    _sub?.cancel();       // отменяем подписку
    return super.close(); // закрываем Cubit
  }                       // конец close
}                         // конец класса EventsCubit
