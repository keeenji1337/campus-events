import 'package:cloud_firestore/cloud_firestore.dart'; // база данных
import 'package:firebase_auth/firebase_auth.dart';     // авторизация
import 'package:flutter/material.dart';                // базовые виджеты
import 'package:flutter_bloc/flutter_bloc.dart';       // BLoC
import 'bloc/auth_bloc.dart';                          // авторизация
import 'bloc/events_cubit.dart';                       // мероприятия
import 'bloc/profile_cubit.dart';                      // профиль
import 'bloc/push_cubit.dart';                         // уведомления
import 'bloc/registrations_cubit.dart';                // мои записи
import 'bloc/search_cubit.dart';                       // вкладки
import 'bloc/settings_cubit.dart';                     // настройки
import 'bloc/weather_cubit.dart';                      // погода
import 'l10n/l10n.dart';                               // переводы
import 'repositories/auth_repository.dart';            // работа с аккаунтом
import 'repositories/event_repository.dart';           // работа с мероприятиями
import 'repositories/user_repository.dart';            // работа с профилем
import 'repositories/weather_repository.dart';         // работа с погодой
import 'screens/auth_screen.dart';                     // экран входа
import 'screens/main_screen.dart';                     // главный экран
import 'screens/welcome_screen.dart';                  // приветствие
import 'services/prefs_service.dart';                  // память устройства
import 'services/push_service.dart';                   // работа с push
import 'services/weather_api.dart';                    // запросы погоды
import 'utils/app_theme.dart';                         // оформление
import 'widgets/appear.dart';                          // плавная смена экранов
import 'widgets/phone_frame.dart';                     // рамка телефона
import 'widgets/push_layer.dart';                      // показ уведомлений
import 'widgets/theme_fade.dart';                      // плавная смена темы

class CampusApp extends StatelessWidget { // корень приложения
  const CampusApp({                       // получаем готовые сервисы
    super.key,                            // ключ виджета
    required this.auth,                   // авторизация
    required this.db,                     // база данных
    required this.prefs,                  // память устройства
    this.push,                            // уведомления, в тестах их нет
    this.deviceLanguage = 'ru',           // язык устройства
  });                                     // конец CampusApp

  final FirebaseAuth auth;     // авторизация
  final FirebaseFirestore db;  // база данных
  final PrefsService prefs;    // память устройства
  final PushService? push;     // уведомления
  final String deviceLanguage; // язык устройства

  @override                                                                                        // собираем приложение
  Widget build(BuildContext context) => MultiRepositoryProvider(                                   // источники данных
    providers: [                                                                                   // доступны всем экранам
      RepositoryProvider(create: (_) => EventRepository(db)),                                      // мероприятия
      RepositoryProvider(create: (_) => UserRepository(db)),                                       // профили
      RepositoryProvider(create: (_) => WeatherRepository(WeatherApi(createDio()))),               // погода
    ],                                                                                             // конец списка providers
    child: MultiBlocProvider(                                                                      // логика приложения
      providers: [                                                                                 // доступна всем экранам
        BlocProvider(create: (_) => SettingsCubit(prefs, deviceLanguage)),                         // настройки
        BlocProvider(create: (_) => TabCubit()),                                                   // открытая вкладка
        BlocProvider(create: (_) => AuthBloc(AuthRepository(auth, db))..add(const AuthStarted())), // вход
        BlocProvider(create: (c) => EventsCubit(c.read<EventRepository>(), prefs)),                // мероприятия
        BlocProvider(create: (c) => RegistrationsCubit(c.read<EventRepository>())),                // записи
        BlocProvider(create: (c) => ProfileCubit(c.read<UserRepository>())),                       // профиль
        BlocProvider(create: (c) => WeatherCubit(c.read<WeatherRepository>(), prefs)..load()),     // погода
        BlocProvider(create: (c) => PushCubit(push, c.read<UserRepository>(), prefs)),             // уведомления
      ],                                                                                           // конец списка providers
      child: const _AppView(),                                                                     // внешний вид
    ),                                                                                             // конец MultiBlocProvider
  );                                                                                               // конец MultiRepositoryProvider
}                                                                                                  // конец класса CampusApp

class _AppView extends StatefulWidget { // внешний вид приложения
  const _AppView();                     // без параметров

  @override                                         // создаём состояние
  State<_AppView> createState() => _AppViewState(); // хранит навигатор
}                                                   // конец класса _AppView

class _AppViewState extends State<_AppView> {     // состояние приложения
  final _navigator = GlobalKey<NavigatorState>(); // управляет переходами

  void _onUser(BuildContext context, AuthState s) {                          // пользователь вошёл или вышел
    context.read<TabCubit>().open(0);                                        // начинаем с афиши
    context.read<EventsCubit>().bind(s.user);                                // подключаем мероприятия
    context.read<RegistrationsCubit>().bind(s.user);                         // подключаем записи
    context.read<ProfileCubit>().bind(s.user);                               // подключаем профиль
    context.read<PushCubit>().bind(s.user);                                  // подключаем уведомления
    if (s.user == null) _navigator.currentState?.popUntil((r) => r.isFirst); // закрываем лишние экраны
  }                                                                          // конец _onUser

  @override                                                                // рисуем приложение
  Widget build(BuildContext context) => BlocListener<AuthBloc, AuthState>( // следим за входом
    listenWhen: (a, b) => a.user?.id != b.user?.id,                        // только при смене пользователя
    listener: _onUser,                                                     // переключаем данные
    child: BlocBuilder<SettingsCubit, SettingsState>(                      // следим за настройками
      builder: (context, s) => MaterialApp(                                // основа приложения
        title: 'Campus Events',                                            // название
        debugShowCheckedModeBanner: false,                                 // без ленты DEBUG
        navigatorKey: _navigator,                                          // управление переходами
        theme: buildTheme(Brightness.light),                               // светлая тема
        darkTheme: buildTheme(Brightness.dark),                            // тёмная тема
        themeMode: s.theme,                                                // выбор пользователя
        scrollBehavior: const AppScroll(),                                 // листать можно и мышью
        themeAnimationDuration: Duration.zero,                             // тему плавно меняет ThemeFade
        locale: Locale(s.language),                                        // язык, меняется сразу
        supportedLocales: L10n.supportedLocales,                           // казахский, русский, английский
        localizationsDelegates: L10n.localizationsDelegates,               // откуда брать переводы
        builder: (_, child) => ThemeFade(                                  // плавная смена темы
          child: PhoneFrame(                                               // рамка на большом экране
            child: PushLayer(navigator: _navigator, child: child!),        // уведомления поверх
          ),                                                               // конец PhoneFrame
        ),                                                                 // конец PhoneFrame
        home: const _Gate(),                                               // выбор первого экрана
      ),                                                                   // конец MaterialApp
    ),                                                                     // конец BlocBuilder
  );                                                                       // конец BlocListener
}                                                                          // конец класса _AppViewState

class _Gate extends StatelessWidget { // решает, какой экран показать
  const _Gate();                      // без параметров

  @override                                                                                   // выбираем экран
  Widget build(BuildContext context) {                                                        // построение виджета
    final status = context.select((AuthBloc b) => b.state.status);                            // вошёл ли пользователь
    final welcomed = context.select((SettingsCubit c) => c.state.firstRunDone);               // видел ли приветствие
    final screen = switch (status) {                                                          // подбираем экран
      AuthStatus.unknown => const Scaffold(body: Center(child: CircularProgressIndicator())), // проверка
      AuthStatus.signedIn => const MainScreen(),                                              // уже вошёл
      AuthStatus.signedOut => welcomed ? const AuthScreen() : const WelcomeScreen(),          // вход или знакомство
    };                                                                                        // конец выбора
    return SmoothSwitch(grow: false, child: screen);                                          // плавная смена экранов
  }                                                                                           // конец build
}                                                                                             // конец класса _Gate
