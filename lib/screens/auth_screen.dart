import 'package:flutter/material.dart';                  // базовые виджеты
import 'package:flutter_bloc/flutter_bloc.dart';         // чтение состояния
import 'package:lucide_icons_flutter/lucide_icons.dart'; // набор значков
import '../bloc/auth_bloc.dart';                         // авторизация
import '../models/app_user.dart';                        // пользователь
import '../utils/app_theme.dart';                        // шрифт и длительность
import '../utils/helpers.dart';                          // тексты
import '../utils/validators.dart';                       // проверки полей
import '../widgets/app_field.dart';                      // поля и кнопка
import '../widgets/appear.dart';                         // плавная смена
import '../widgets/language_picker.dart';                // выбор языка
import '../widgets/moving_photo.dart';                   // живое фото
import '../widgets/slide_tabs.dart';                     // переключатель
import '../widgets/student_card.dart';                   // студенческий

class AuthScreen extends StatefulWidget { // вход и регистрация
  const AuthScreen({super.key});          // без параметров

  @override                                              // создаём состояние
  State<AuthScreen> createState() => _AuthScreenState(); // хранит поля формы
}                                                        // конец класса AuthScreen

class _AuthScreenState extends State<AuthScreen> { // состояние формы
  final _form = GlobalKey<FormState>();            // доступ к проверке формы
  final _name = TextEditingController();           // имя
  final _email = TextEditingController();          // почта
  final _password = TextEditingController();       // пароль
  bool _isNew = false;                             // регистрация или вход

  @override              // при удалении
  void dispose() {       // освобождаем ресурсы
    _name.dispose();     // поле имени
    _email.dispose();    // поле почты
    _password.dispose(); // поле пароля
    super.dispose();     // стандартное завершение
  }                      // конец dispose

  void _send() {                                                                                   // отправка формы
    if (!_form.currentState!.validate()) return;                                                   // есть ошибки — стоп
    final email = _email.text.trim();                                                              // почта без пробелов
    final pass = _password.text;                                                                   // пароль
    final bloc = context.read<AuthBloc>();                                                         // логика входа
    bloc.add(_isNew ? SignUpPressed(_name.text.trim(), email, pass) : SignInPressed(email, pass)); // событие
  }                                                                                                // конец _send

  @override                                                                                                 // рисуем экран
  Widget build(BuildContext context) => Scaffold(                                                           // основа экрана
    backgroundColor: ink,                                                                                   // тёмный фон под фото
    body: BlocListener<AuthBloc, AuthState>(                                                                // следим за ошибками
      listenWhen: (a, b) => b.error != null && a.error != b.error,                                          // только новая ошибка
      listener: (context, s) => context.toast(s.error!.text(context.t), error: true),                       // показываем её
      child: Stack(                                                                                         // слои
        fit: StackFit.expand,                                                                               // на весь экран
        children: [                                                                                         // слои
          const MovingPhoto('welcome_2'),                                                                   // студенты на фоне
          const ColoredBox(color: Color(0x73061214)),                                                       // лёгкое затемнение
          SafeArea(                                                                                         // не залезаем под вырезы
            bottom: false,                                                                                  // панель до самого низа
            child: CustomScrollView(                                                                        // прокрутка при клавиатуре
              slivers: [                                                                                    // одна часть
                SliverFillRemaining(                                                                        // на всю высоту
                  hasScrollBody: false,                                                                     // растягиваем содержимое
                  child: Column(                                                                            // сверху вниз
                    children: [                                                                             // части
                      const Padding(                                                                        // верхняя строка
                        padding: EdgeInsets.fromLTRB(24, 14, 18, 0),                                        // отступы
                        child: Align(alignment: Alignment.centerRight, child: LanguagePicker(light: true)), // язык
                      ),                                                                                    // конец Padding
                      Expanded(child: _top(context)),                                                       // заголовок или студенческий
                      _panel(context),                                                                      // форма
                    ],                                                                                      // конец списка children
                  ),                                                                                        // конец Column
                ),                                                                                          // конец SliverFillRemaining
              ],                                                                                            // конец списка slivers
            ),                                                                                              // конец CustomScrollView
          ),                                                                                                // конец SafeArea
        ],                                                                                                  // конец списка children
      ),                                                                                                    // конец Stack
    ),                                                                                                      // конец BlocListener
  );                                                                                                        // конец Scaffold

  Widget _top(BuildContext context) => SmoothSwitch(                                      // верх меняется плавно
    child: !_isNew                                                                        // какой режим
        ? Align(                                                                          // вход — крупный заголовок
            key: const ValueKey('in'),                                                    // отличаем для анимации
            alignment: Alignment.bottomLeft,                                              // слева внизу
            child: Padding(                                                               // отступы
              padding: const EdgeInsets.fromLTRB(24, 30, 24, 24),                         // по краям
              child: Text(context.t.signInTitle, style: poster(46, color: Colors.white)), // «С возвращением»
            ),                                                                            // конец Padding
          )                                                                               // конец Align
        : Padding(                                                                        // регистрация — студенческий
            key: const ValueKey('up'),                                                    // отличаем для анимации
            padding: const EdgeInsets.fromLTRB(34, 18, 34, 22),                           // отступы
            child: Center(                                                                // по центру
              child: ConstrainedBox(                                                      // не слишком большой
                constraints: const BoxConstraints(maxWidth: 330, minHeight: 170),         // размеры
                child: Transform.rotate(                                                  // слегка наклонён
                  angle: -0.05,                                                           // наклон
                  child: ListenableBuilder(                                               // обновляется при вводе
                    listenable: Listenable.merge([_name, _email]),                        // имя и почта
                    builder: (_, _) => StudentCard(                                       // будущий студенческий
                      AppUser(id: '', email: _email.text, name: _name.text),              // что уже ввели
                      flip: false,                                                        // без переворота
                    ),                                                                    // конец StudentCard
                  ),                                                                      // конец ListenableBuilder
                ),                                                                        // конец rotate
              ),                                                                          // конец ConstrainedBox
            ),                                                                            // конец Center
          ),                                                                              // конец Padding
  );                                                                                      // конец AnimatedSwitcher

  Widget _panel(BuildContext context) {                                               // панель с формой
    final t = context.t;                                                              // тексты
    final check = Validators(t);                                                      // проверки
    final busy = context.select((AuthBloc b) => b.state.busy);                        // идёт ли запрос
    return Container(                                                                 // панель снизу
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 26),                             // отступы
      decoration: BoxDecoration(                                                      // оформление
        color: context.colors.surface,                                                // цвет фона
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),          // круглый верх
      ),                                                                              // конец BoxDecoration
      child: Form(                                                                    // форма с проверкой
        key: _form,                                                                   // доступ к форме
        child: Column(                                                                // сверху вниз
          crossAxisAlignment: CrossAxisAlignment.stretch,                             // на всю ширину
          children: [                                                                 // элементы
            SlideTabs(                                                                // вход или регистрация
              labels: [t.tabSignIn, t.tabSignUp],                                     // надписи
              index: _isNew ? 1 : 0,                                                  // выбранная
              onTap: (i) => setState(() => _isNew = i == 1),                          // переключить
            ),                                                                        // конец SlideTabs
            const SizedBox(height: 16),                                               // отступ
            AnimatedSize(                                                             // поле имени раскрывается
              duration: fast,                                                         // быстро
              curve: Curves.easeOut,                                                  // с замедлением
              child: !_isNew                                                          // какой режим
                  ? const SizedBox(width: double.infinity)                            // вход — поля нет
                  : AppField(                                                         // регистрация — имя
                      control: _name,                                                 // текст
                      label: t.name,                                                  // подпись
                      icon: LucideIcons.userRound,                                    // значок
                      check: check.filled,                                            // не пустое
                    ),                                                                // конец AppField
            ),                                                                        // конец AnimatedSize
            AppField(                                                                 // почта
              control: _email,                                                        // текст
              label: t.email,                                                         // подпись
              icon: LucideIcons.mail,                                                 // значок
              check: check.email,                                                     // правильный формат
              type: TextInputType.emailAddress,                                       // клавиатура с @
            ),                                                                        // конец AppField
            AppField(                                                                 // пароль
              control: _password,                                                     // текст
              label: t.password,                                                      // подпись
              icon: LucideIcons.lock,                                                 // значок
              check: check.password,                                                  // от 6 символов
              secret: true,                                                           // скрываем ввод
              onDone: _send,                                                          // отправка по Enter
            ),                                                                        // конец AppField
            const SizedBox(height: 4),                                                // отступ
            BusyButton(text: _isNew ? t.signUp : t.signIn, busy: busy, onTap: _send), // кнопка
          ],                                                                          // конец списка children
        ),                                                                            // конец Column
      ),                                                                              // конец Form
    );                                                                                // конец Container
  }                                                                                   // конец _panel
}                                                                                     // конец класса _AuthScreenState
