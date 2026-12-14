import 'package:flutter/material.dart';                  // базовые виджеты
import 'package:flutter/services.dart';                  // буфер обмена
import 'package:flutter_bloc/flutter_bloc.dart';         // чтение состояния
import 'package:lucide_icons_flutter/lucide_icons.dart'; // набор значков
import '../bloc/auth_bloc.dart';                         // авторизация
import '../bloc/profile_cubit.dart';                     // профиль
import '../bloc/push_cubit.dart';                        // уведомления
import '../bloc/settings_cubit.dart';                    // настройки
import '../services/push_service.dart';                  // статус уведомлений
import '../utils/app_theme.dart';                        // шрифт и цвета
import '../utils/helpers.dart';                          // тексты
import '../widgets/appear.dart';                         // сжатие при нажатии
import '../widgets/theme_fade.dart';                     // плавная смена темы

class SettingsScreen extends StatelessWidget { // экран настроек
  const SettingsScreen({super.key});           // без параметров

  Future<void> _signOut(BuildContext context) async {              // выход
    final t = context.t;                                           // тексты
    if (!await context.confirm(t.signOutTitle, t.signOut)) return; // переспросили
    if (!context.mounted) return;                                  // экран закрыли
    final auth = context.read<AuthBloc>();                         // логика входа
    final push = context.read<PushCubit>();                        // логика уведомлений
    Navigator.of(context).popUntil((r) => r.isFirst);              // сначала спокойно закрываем настройки
    await push.signOut();                                          // отключаем уведомления
    auth.add(const SignOutPressed());                              // выходим из аккаунта
  }                                                                // конец _signOut

  @override                                                                          // рисуем экран
  Widget build(BuildContext context) {                                               // построение виджета
    final t = context.t;                                                             // тексты
    final s = context.watch<SettingsCubit>().state;                                  // текущие настройки
    final email = context.read<ProfileCubit>().state?.email ?? '';                   // почта, при выходе не мигает
    return Scaffold(                                                                 // основа экрана
      appBar: AppBar(title: Text(t.settings)),                                       // заголовок
      body: ListView(                                                                // прокрутка
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),                           // отступы
        children: [                                                                  // блоки
          _Group(t.appearance),                                                      // «Оформление»
          Row(                                                                       // три мини-экрана
            children: [                                                              // варианты темы
              for (final (mode, label) in [                                          // режим и название
                (ThemeMode.system, t.themeSystem),                                   // авто
                (ThemeMode.light, t.themeLight),                                     // светлая
                (ThemeMode.dark, t.themeDark),                                       // тёмная
              ])                                                                     // каждый вариант
                Expanded(child: _ThemeCard(mode, label, selected: s.theme == mode)), // карточка
            ],                                                                       // конец списка children
          ),                                                                         // конец Row
          _Group(t.language),                                                        // «Язык»
          for (final e in languages.entries)                                         // каждый язык
            _Row(                                                                    // строка
              icon: LucideIcons.languages,                                           // значок
              title: e.value,                                                        // название языка
              onTap: () => context.read<SettingsCubit>().setLanguage(e.key),         // выбрать
              trailing: AnimatedOpacity(                                             // галочка
                duration: fast,                                                      // быстро
                opacity: s.language == e.key ? 1 : 0,                                // только у выбранного
                child: const Icon(LucideIcons.check, color: coral, size: 21),        // галочка
              ),                                                                     // конец AnimatedOpacity
            ),                                                                       // конец _Row
          _Group(t.push),                                                            // «Уведомления»
          const _Push(),                                                             // настройка уведомлений
          _Group(t.account),                                                         // «Аккаунт»
          _Row(icon: LucideIcons.mail, title: email),                                // почта
          _Row(                                                                      // выход
            icon: LucideIcons.logOut,                                                // значок
            title: t.signOut,                                                        // «Выйти»
            color: context.colors.error,                                             // красный
            onTap: () => _signOut(context),                                          // выйти
          ),                                                                         // конец _Row
        ],                                                                           // конец списка children
      ),                                                                             // конец ListView
    );                                                                               // конец Scaffold
  }                                                                                  // конец build
}                                                                                    // конец класса SettingsScreen

class _Group extends StatelessWidget { // заголовок группы
  const _Group(this.text);             // текст
  final String text;                   // текст

  @override                                              // рисуем заголовок
  Widget build(BuildContext context) => Padding(         // отступы
    padding: const EdgeInsets.only(top: 22, bottom: 10), // сверху и снизу
    child: Text(text, style: poster(20)),                // плакатный шрифт
  );                                                     // конец Padding
}                                                        // конец класса _Group

class _Row extends StatelessWidget {                                                                       // строка настройки
  const _Row({required this.icon, required this.title, this.note, this.trailing, this.onTap, this.color}); // поля
  final IconData icon;                                                                                     // значок
  final String title;                                                                                      // название
  final String? note;                                                                                      // пояснение
  final Widget? trailing;                                                                                  // что справа
  final VoidCallback? onTap;                                                                               // действие
  final Color? color;                                                                                      // цвет

  @override                                                                             // рисуем строку
  Widget build(BuildContext context) => ListTile(                                       // строка
    contentPadding: EdgeInsets.zero,                                                    // отступы задаёт экран
    minVerticalPadding: 12,                                                             // высота
    onTap: onTap,                                                                       // действие
    leading: Icon(icon, size: 21, color: color ?? context.soft),                        // значок
    title: Text(title, style: TextStyle(color: color, fontWeight: FontWeight.w500)),    // название
    subtitle: note == null ? null : Text(note!, style: TextStyle(color: context.soft)), // пояснение
    trailing: trailing,                                                                 // справа
  );                                                                                    // конец ListTile
}                                                                                       // конец класса _Row

class _ThemeCard extends StatelessWidget {                           // мини-экран с темой
  const _ThemeCard(this.mode, this.label, {required this.selected}); // поля
  final ThemeMode mode;                                              // режим
  final String label;                                                // название
  final bool selected;                                               // выбран ли

  @override                                                                                                     // рисуем карточку
  Widget build(BuildContext context) => Press(                                                                  // сжимается при нажатии
    onTap: () => ThemeFade.run(context, () => context.read<SettingsCubit>().setTheme(mode)),                    // применить
    child: Column(                                                                                              // сверху вниз
      children: [                                                                                               // элементы
        AnimatedContainer(                                                                                      // рамка
          duration: fast,                                                                                       // быстро
          height: 112,                                                                                          // высота
          margin: const EdgeInsets.symmetric(horizontal: 5),                                                    // отступы
          padding: const EdgeInsets.all(3),                                                                     // место под рамку
          decoration: BoxDecoration(                                                                            // оформление
            borderRadius: BorderRadius.circular(20),                                                            // круглые углы
            border: Border.all(color: selected ? coral : context.colors.outlineVariant, width: 2),              // рамка
          ),                                                                                                    // конец BoxDecoration
          child: ClipRRect(                                                                                     // обрезаем углы
            borderRadius: BorderRadius.circular(15),                                                            // радиус
            child: Row(                                                                                         // половины экрана
              children: [                                                                                       // светлая и тёмная
                if (mode != ThemeMode.dark) const Expanded(child: _Mini(Color(0xFFF1F3F2), Color(0xFFC5CFCE))), // светлая
                if (mode != ThemeMode.light) const Expanded(child: _Mini(ink, Color(0xFF344446))),              // тёмная
              ],                                                                                                // конец списка children
            ),                                                                                                  // конец Row
          ),                                                                                                    // конец ClipRRect
        ),                                                                                                      // конец AnimatedContainer
        const SizedBox(height: 8),                                                                              // отступ
        Text(                                                                                                   // название
          label,                                                                                                // текст
          style: TextStyle(                                                                                     // стиль
            color: selected ? null : context.soft,                                                              // выбранный ярче
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,                                           // и жирнее
          ),                                                                                                    // конец TextStyle
        ),                                                                                                      // конец Text
      ],                                                                                                        // конец списка children
    ),                                                                                                          // конец Column
  );                                                                                                            // конец Press
}                                                                                                               // конец класса _ThemeCard

class _Mini extends StatelessWidget { // нарисованный экран
  const _Mini(this.back, this.line);  // фон и линии
  final Color back;                   // фон
  final Color line;                   // линии

  @override                                                                                  // рисуем экран
  Widget build(BuildContext context) => Container(                                           // фон
    color: back,                                                                             // цвет
    padding: const EdgeInsets.all(10),                                                       // отступы
    child: Column(                                                                           // сверху вниз
      crossAxisAlignment: CrossAxisAlignment.stretch,                                        // на всю ширину
      children: [                                                                            // полоски
        Expanded(                                                                            // картинка
          child: DecoratedBox(                                                               // прямоугольник
            decoration: BoxDecoration(color: coral, borderRadius: BorderRadius.circular(8)), // коралловый
          ),                                                                                 // конец DecoratedBox
        ),                                                                                   // конец Expanded
        for (var i = 0; i < 2; i++)                                                          // две строки текста
          Container(                                                                         // полоска
            height: 7,                                                                       // толщина
            margin: const EdgeInsets.only(top: 7),                                           // отступ
            decoration: BoxDecoration(color: line, borderRadius: BorderRadius.circular(4)),  // цвет
          ),                                                                                 // конец Container
      ],                                                                                     // конец списка children
    ),                                                                                       // конец Column
  );                                                                                         // конец Container
}                                                                                            // конец класса _Mini

class _Push extends StatelessWidget { // настройка уведомлений
  const _Push();                      // без параметров

  Future<void> _toggle(BuildContext context, bool on) async {                                // включить или выключить
    final error = await context.read<PushCubit>().toggle(on);                                // меняем
    if (error != null && context.mounted) context.toast(error.text(context.t), error: true); // ошибка
  }                                                                                          // конец _toggle

  Future<void> _copy(BuildContext context, String token) async { // копирование адреса
    await Clipboard.setData(ClipboardData(text: token));         // в буфер обмена
    if (context.mounted) context.toast(context.t.copied);        // сообщаем
  }                                                              // конец _copy

  @override                                        // рисуем настройку
  Widget build(BuildContext context) {             // построение виджета
    final t = context.t;                           // тексты
    final s = context.watch<PushCubit>().state;    // состояние уведомлений
    final token = s.token;                         // адрес устройства
    return Column(                                 // сверху вниз
      children: [                                  // строки
        _Row(                                      // переключатель
          icon: LucideIcons.bell,                  // колокольчик
          title: t.push,                           // «Уведомления»
          note: switch (s.status) {                // пояснение
            PushStatus.on => t.pushOn,             // включены
            PushStatus.off => t.pushOff,           // выключены
            PushStatus.denied => t.pushDenied,     // запрещены
          },                                       // конец выбора
          trailing: Switch(                        // тумблер
            value: s.status == PushStatus.on,      // положение
            onChanged: (v) => _toggle(context, v), // переключить
          ),                                       // конец Switch
        ),                                         // конец _Row
        if (token != null)                         // адрес получен
          _Row(                                    // копирование
            icon: LucideIcons.key,                 // ключ
            title: t.copyToken,                    // «Скопировать токен»
            onTap: () => _copy(context, token),    // скопировать
          ),                                       // конец _Row
      ],                                           // конец списка children
    );                                             // конец Column
  }                                                // конец build
}                                                  // конец класса _Push
