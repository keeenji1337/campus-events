import 'dart:async';                             // подписки на потоки
import 'package:flutter_bloc/flutter_bloc.dart'; // Cubit
import '../models/app_user.dart';                // пользователь
import '../repositories/user_repository.dart';   // работа с профилем
import '../utils/app_error.dart';                // единые ошибки

class ProfileCubit extends Cubit<AppUser?> { // профиль текущего пользователя
  ProfileCubit(this._repo) : super(null);    // сначала никого
  final UserRepository _repo;                // работа с профилем
  StreamSubscription<AppUser?>? _sub;        // подписка на профиль

  void bind(AppUser? user) {                            // вход или выход пользователя
    _sub?.cancel();                                     // прошлая подписка не нужна
    emit(user);                                         // сразу показываем, что знаем
    if (user == null) return;                           // вышел — не загружаем
    _sub = _repo.watch(user.id).listen(                 // следим за профилем
      (profile) => emit(_merge(profile ?? user, user)), // пришли данные
      onError: (_) {},                                  // останутся данные входа
    );                                                  // конец listen
  }                                                     // конец bind

  AppUser _merge(AppUser p, AppUser auth) => AppUser( // соединяем профиль и аккаунт
    id: auth.id,                                      // номер из аккаунта
    email: auth.email,                                // почта из аккаунта
    name: p.name.isEmpty ? auth.name : p.name,        // имя из профиля важнее
    faculty: p.faculty,                               // факультет
    group: p.group,                                   // группа
  );                                                  // конец AppUser

  Future<AppError?> save(AppUser user) => attempt(() => _repo.save(user)); // сохранить изменения

  @override               // при закрытии
  Future<void> close() {  // освобождаем ресурсы
    _sub?.cancel();       // отменяем подписку
    return super.close(); // закрываем Cubit
  }                       // конец close
}                         // конец класса ProfileCubit
