import 'dart:async';                             // подписки на потоки
import 'package:equatable/equatable.dart';       // сравнение состояний
import 'package:flutter/foundation.dart';        // проверка «это браузер?»
import 'package:flutter_bloc/flutter_bloc.dart'; // Cubit
import '../models/app_user.dart';                // пользователь
import '../models/push_message.dart';            // уведомление
import '../repositories/user_repository.dart';   // сохранение адреса
import '../services/prefs_service.dart';         // память устройства
import '../services/push_service.dart';          // работа с FCM
import '../utils/app_error.dart';                // единые ошибки

class PushState extends Equatable {                                                     // состояние уведомлений
  const PushState({this.status = PushStatus.off, this.token, this.shown, this.opened}); // поля
  final PushStatus status;                                                              // разрешены ли
  final String? token;                                                                  // адрес устройства
  final PushMessage? shown;                                                             // пришло при открытом приложении
  final PushMessage? opened;                                                            // на него нажали

  @override                                                                                      // два одинаковых push — разные события
  List<Object?> get props => [status, token, identityHashCode(shown), identityHashCode(opened)]; // различаем их
}                                                                                                // конец класса PushState

class PushCubit extends Cubit<PushState> {                                    // логика уведомлений
  PushCubit(this._push, this._users, this._prefs) : super(const PushState()); // сначала выключены
  final PushService? _push;                                                   // FCM, в тестах отсутствует
  final UserRepository _users;                                                // сохранение адреса
  final PrefsService _prefs;                                                  // память устройства
  final _subs = <StreamSubscription<Object?>>[];                              // все подписки
  String? _userId;                                                            // чьё это устройство
  bool _started = false;                                                      // запуск уже проверен

  Future<void> bind(AppUser? user) async {                            // вход или выход пользователя
    for (final s in _subs) {                                          // каждую подписку
      unawaited(s.cancel());                                          // отменяем
    }                                                                 // конец цикла
    _subs.clear();                                                    // список пуст
    _userId = user?.id;                                               // запоминаем пользователя
    final push = _push;                                               // короткое имя
    if (user == null || push == null) return emit(const PushState()); // вышел — выключаем
    _subs.addAll([                                                    // подписываемся заново
      push.foreground.listen((m) => _emit(shown: m)),                 // пришло сейчас
      push.opened.listen((m) => _emit(opened: m)),                    // нажали в фоне
      push.tokenChanges.listen(_saveToken),                           // адрес обновился
    ]);                                                               // конец addAll
    await attempt(() async {                                          // ошибки не мешают работе
      final start = _started ? null : await push.launchedBy();        // открыли через уведомление?
      _started = true;                                                // проверяем один раз
      if (start != null) _emit(opened: start);                        // откроем мероприятие
      if (_prefs.pushOff) return;                                     // пользователь выключил сам
      await _activate(await (kIsWeb ? push.status() : push.ask()));   // на телефоне спрашиваем сразу
    });                                                               // конец attempt
  }                                                                   // конец bind

  Future<AppError?> toggle(bool on) => attempt(() async { // переключатель в профиле
    final push = _push;                                   // короткое имя
    if (push == null) return;                             // FCM недоступен
    await _prefs.setPushOff(!on);                         // запоминаем выбор
    if (on) return _activate(await push.ask());           // включаем
    emit(const PushState());                              // выключаем сразу
    await _forgetToken();                                 // удаляем адрес
  });                                                     // конец attempt

  Future<void> signOut() async {                          // перед выходом из аккаунта
    if (state.token != null) await attempt(_forgetToken); // чужие push не придут
  }                                                       // конец signOut

  Future<void> _activate(PushStatus status) async { // разрешение получено
    _emit(status: status);                          // показываем статус
    if (status != PushStatus.on) return;            // не разрешили
    final token = await _push!.token();             // получаем адрес устройства
    if (token != null) await _saveToken(token);     // сохраняем в базе
  }                                                 // конец _activate

  Future<void> _saveToken(String token) async {                   // запоминаем адрес
    _emit(token: token);                                          // покажем в профиле
    if (_userId != null) await _users.saveToken(_userId!, token); // пишем в Firestore
  }                                                               // конец _saveToken

  Future<void> _forgetToken() async {                            // забываем адрес
    if (_userId != null) await _users.saveToken(_userId!, null); // стираем в Firestore
    await _push?.dropToken();                                    // отключаем в Firebase
  }                                                              // конец _forgetToken

  void _emit({PushStatus? status, String? token, PushMessage? shown, PushMessage? opened}) { // обновление
    if (isClosed) return;                                                                    // приложение закрыто
    emit(PushState(                                                                          // новое состояние
      status: status ?? state.status,                                                        // статус или прежний
      token: token ?? state.token,                                                           // адрес или прежний
      shown: shown ?? state.shown,                                                           // сообщение или прежнее
      opened: opened ?? state.opened,                                                        // нажатие или прежнее
    ));                                                                                      // конец emit
  }                                                                                          // конец _emit

  @override                  // при закрытии
  Future<void> close() {     // освобождаем ресурсы
    for (final s in _subs) { // каждую подписку
      s.cancel();            // отменяем
    }                        // конец цикла
    return super.close();    // закрываем Cubit
  }                          // конец close
}                            // конец класса PushCubit
