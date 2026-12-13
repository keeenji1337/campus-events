import 'package:equatable/equatable.dart';       // сравнение состояний
import 'package:flutter_bloc/flutter_bloc.dart'; // Cubit
import '../models/event.dart';                   // мероприятие

class SearchState extends Equatable {                                                                              // состояние поиска
  const SearchState({this.text = '', this.category, this.free = false, this.week = false, this.found = const []}); // поля
  final String text;                                                                                               // что ищем
  final EventCategory? category;                                                                                   // категория
  final bool free;                                                                                                 // только со свободными местами
  final bool week;                                                                                                 // только на этой неделе
  final List<Event> found;                                                                                         // что нашли

  bool get active => text.isNotEmpty || category != null || free || week; // начат ли поиск

  @override                                                       // переопределяем сравнение
  List<Object?> get props => [text, category, free, week, found]; // сравниваем все поля
}                                                                 // конец класса SearchState

class SearchCubit extends Cubit<SearchState> {         // логика поиска
  SearchCubit(this._all) : super(const SearchState()); // сначала пусто
  final List<Event> _all;                              // где ищем

  void type(String text) => _find(text: text.trim().toLowerCase()); // ввод текста
  void pick(EventCategory? c) => _find(category: () => c);          // выбор категории
  void toggleFree() => _find(free: !state.free);                    // «есть места»
  void toggleWeek() => _find(week: !state.week);                    // «на этой неделе»

  void _find({String? text, EventCategory? Function()? category, bool? free, bool? week}) {      // сам поиск
    final q = text ?? state.text;                                                                // текст или прежний
    final c = category == null ? state.category : category();                                    // категория или прежняя
    final f = free ?? state.free;                                                                // места или прежнее
    final w = week ?? state.week;                                                                // неделя или прежнее
    final limit = DateTime.now().add(const Duration(days: 7));                                   // через неделю
    bool fits(Event e) =>                                                                        // подходит ли мероприятие
        !e.isPast &&                                                                             // ещё не прошло
        (c == null || e.category == c) &&                                                        // нужная категория
        (!f || !e.isFull) &&                                                                     // есть места
        (!w || e.startsAt.isBefore(limit)) &&                                                    // на этой неделе
        '${e.title} ${e.location} ${e.authorName}'.toLowerCase().contains(q);                    // есть текст
    emit(SearchState(text: q, category: c, free: f, week: w, found: _all.where(fits).toList())); // результат
  }                                                                                              // конец _find
}                                                                                                // конец класса SearchCubit

class TabCubit extends Cubit<int> { // открытая вкладка главного экрана
  TabCubit() : super(0);            // сначала афиша
  void open(int tab) => emit(tab);  // переключить
}                                   // конец класса TabCubit
