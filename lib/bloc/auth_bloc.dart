import 'package:equatable/equatable.dart';       // сравнение состояний
import 'package:flutter_bloc/flutter_bloc.dart'; // BLoC
import '../models/app_user.dart';                // пользователь
import '../repositories/auth_repository.dart';   // работа с аккаунтом
import '../utils/app_error.dart';                // единые ошибки

sealed class AuthEvent { // что может произойти
  const AuthEvent();     // общий предок событий
}                        // конец класса AuthEvent

class AuthStarted extends AuthEvent { // приложение запустилось
  const AuthStarted();                // без данных
}                                     // конец класса AuthStarted

class SignInPressed extends AuthEvent {           // нажали «Войти»
  const SignInPressed(this.email, this.password); // данные формы
  final String email;                             // почта
  final String password;                          // пароль
}                                                 // конец класса SignInPressed

class SignUpPressed extends AuthEvent {                      // нажали «Зарегистрироваться»
  const SignUpPressed(this.name, this.email, this.password); // данные формы
  final String name;                                         // имя
  final String email;                                        // почта
  final String password;                                     // пароль
}                                                            // конец класса SignUpPressed

class SignOutPressed extends AuthEvent { // нажали «Выйти»
  const SignOutPressed();                // без данных
}                                        // конец класса SignOutPressed

enum AuthStatus { unknown, signedOut, signedIn } // проверяем, не вошёл, вошёл

class AuthState extends Equatable {                                                              // состояние авторизации
  const AuthState({this.status = AuthStatus.unknown, this.user, this.busy = false, this.error}); // поля
  final AuthStatus status;                                                                       // вошёл ли пользователь
  final AppUser? user;                                                                           // кто вошёл
  final bool busy;                                                                               // идёт запрос
  final AppError? error;                                                                         // ошибка входа

  @override                                               // переопределяем сравнение
  List<Object?> get props => [status, user, busy, error]; // сравниваем все поля
}                                                         // конец класса AuthState

class AuthBloc extends Bloc<AuthEvent, AuthState> {                                              // логика авторизации
  AuthBloc(this._repo) : super(const AuthState()) {                                              // сначала статус неизвестен
    on<AuthStarted>((_, emit) => emit.forEach<AppUser?>(                                         // следим за сессией Firebase
      _repo.user,                                                                                // поток пользователя
      onData: (u) => AuthState(                                                                  // сессия изменилась
        status: u == null ? AuthStatus.signedOut : AuthStatus.signedIn,                          // вошёл или нет
        user: u,                                                                                 // кто именно
      ),                                                                                         // конец AuthState
      onError: (e, _) => AuthState(status: AuthStatus.signedOut, error: AppError.from(e)),       // сбой сессии
    ));                                                                                          // конец on
    on<SignInPressed>((e, emit) => _run(emit, () => _repo.signIn(e.email, e.password)));         // вход
    on<SignUpPressed>((e, emit) => _run(emit, () => _repo.signUp(e.name, e.email, e.password))); // регистрация
    on<SignOutPressed>((e, emit) => _run(emit, _repo.signOut));                                  // выход
  }                                                                                              // конец AuthBloc

  final AuthRepository _repo; // работа с аккаунтом

  Future<void> _run(Emitter<AuthState> emit, Future<void> Function() action) async { // общий ход запроса
    emit(AuthState(status: state.status, user: state.user, busy: true));             // показываем загрузку
    final error = await attempt(action);                                             // выполняем действие
    emit(AuthState(status: state.status, user: state.user, error: error));           // убираем загрузку
  }                                                                                  // конец _run
}                                                                                    // конец класса AuthBloc
