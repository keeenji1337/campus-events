import 'dart:async';                             // подписки на потоки
import 'package:equatable/equatable.dart';       // сравнение состояний
import 'package:flutter_bloc/flutter_bloc.dart'; // Cubit
import '../models/app_user.dart';                // пользователь
import '../models/event.dart';                   // мероприятие
import '../repositories/event_repository.dart';  // работа с базой
import '../utils/app_error.dart';                // единые ошибки

class RegistrationsState extends Equatable {                             // мои записи
  const RegistrationsState({this.ids = const {}, this.busy = const {}}); // сначала пусто
  final Set<String> ids;                                                 // куда записан
  final Set<String> busy;                                                // где идёт запрос

  @override                               // переопределяем сравнение
  List<Object?> get props => [ids, busy]; // сравниваем все поля
}                                         // конец класса RegistrationsState

class RegistrationsCubit extends Cubit<RegistrationsState> {          // логика записи
  RegistrationsCubit(this._repo) : super(const RegistrationsState()); // сначала пусто
  final EventRepository _repo;                                        // работа с базой
  StreamSubscription<Set<String>>? _sub;                              // подписка на записи

  void bind(AppUser? user) {                                         // вход или выход пользователя
    _sub?.cancel();                                                  // прошлая подписка не нужна
    emit(const RegistrationsState());                                // очищаем список
    if (user == null) return;                                        // вышел — не загружаем
    _sub = _repo.watchMine(user.id).listen(                          // следим за своими записями
      (ids) => emit(RegistrationsState(ids: ids, busy: state.busy)), // пришли данные
      onError: (_) {},                                               // об ошибке сообщит лента
    );                                                               // конец listen
  }                                                                  // конец bind

  Future<AppError?> toggle(Event e, AppUser user) async {                                   // записаться или отменить
    if (state.busy.contains(e.id)) return null;                                             // защита от двойного нажатия
    final joined = state.ids.contains(e.id);                                                // записан ли сейчас
    emit(RegistrationsState(ids: state.ids, busy: {...state.busy, e.id}));                  // кнопка крутится
    final error = await attempt(() => joined ? _repo.leave(e, user) : _repo.join(e, user)); // запрос
    final ids = {...state.ids};                                                             // копия списка
    if (error == null) joined ? ids.remove(e.id) : ids.add(e.id);                           // обновляем список
    emit(RegistrationsState(ids: ids, busy: {...state.busy}..remove(e.id)));                // кнопка свободна
    return error;                                                                           // итог для экрана
  }                                                                                         // конец toggle

  @override               // при закрытии
  Future<void> close() {  // освобождаем ресурсы
    _sub?.cancel();       // отменяем подписку
    return super.close(); // закрываем Cubit
  }                       // конец close
}                         // конец класса RegistrationsCubit
