import 'package:flutter/material.dart';                  // базовые виджеты
import 'package:flutter_bloc/flutter_bloc.dart';         // чтение состояния
import 'package:lucide_icons_flutter/lucide_icons.dart'; // набор значков
import '../bloc/profile_cubit.dart';                     // профиль
import '../models/app_user.dart';                        // пользователь
import '../utils/helpers.dart';                          // тексты
import '../utils/validators.dart';                       // проверки полей
import '../widgets/app_field.dart';                      // поля и кнопка

class ProfileEditScreen extends StatefulWidget {            // редактирование профиля
  const ProfileEditScreen({super.key, required this.user}); // чей профиль
  final AppUser user;                                       // текущие данные

  @override                                                            // создаём состояние
  State<ProfileEditScreen> createState() => _ProfileEditScreenState(); // хранит поля формы
}                                                                      // конец класса ProfileEditScreen

class _ProfileEditScreenState extends State<ProfileEditScreen> {          // состояние формы
  final _form = GlobalKey<FormState>();                                   // доступ к проверке формы
  late final _name = TextEditingController(text: widget.user.name);       // имя
  late final _faculty = TextEditingController(text: widget.user.faculty); // факультет
  late final _group = TextEditingController(text: widget.user.group);     // группа
  bool _busy = false;                                                     // идёт сохранение

  @override             // при удалении
  void dispose() {      // освобождаем ресурсы
    _name.dispose();    // поле имени
    _faculty.dispose(); // поле факультета
    _group.dispose();   // поле группы
    super.dispose();    // стандартное завершение
  }                     // конец dispose

  Future<void> _save() async {                                     // сохранение
    if (!_form.currentState!.validate()) return;                   // есть ошибки — стоп
    setState(() => _busy = true);                                  // показываем загрузку
    final error = await context.read<ProfileCubit>().save(AppUser( // отправляем в базу
      id: widget.user.id,                                          // номер не меняется
      email: widget.user.email,                                    // почта не меняется
      name: _name.text.trim(),                                     // новое имя
      faculty: _faculty.text.trim(),                               // новый факультет
      group: _group.text.trim(),                                   // новая группа
    ));                                                            // конец save
    if (!mounted) return;                                          // экран закрыли
    setState(() => _busy = false);                                 // убираем загрузку
    context.showResult(error, context.t.savedMsg);                 // сообщаем итог
    if (error == null) Navigator.of(context).pop();                // возвращаемся назад
  }                                                                // конец _save

  @override                                                      // рисуем экран
  Widget build(BuildContext context) {                           // построение виджета
    final t = context.t;                                         // тексты
    return Scaffold(                                             // основа экрана
      appBar: AppBar(title: Text(t.editProfile)),                // заголовок
      body: Form(                                                // форма с проверкой
        key: _form,                                              // доступ к форме
        child: ListView(                                         // прокрутка
          padding: const EdgeInsets.all(20),                     // отступы
          children: [                                            // поля
            AppField(                                            // имя
              control: _name,                                    // текст
              label: t.name,                                     // подпись
              icon: LucideIcons.userRound,                       // значок
              check: Validators(t).filled,                       // не пустое
            ),                                                   // конец AppField
            AppField(                                            // факультет
              control: _faculty,                                 // текст
              label: t.faculty,                                  // подпись
              icon: LucideIcons.graduationCap,                   // значок
            ),                                                   // конец AppField
            AppField(                                            // группа
              control: _group,                                   // текст
              label: t.group,                                    // подпись
              icon: LucideIcons.users,                           // значок
              onDone: _save,                                     // сохранить по Enter
            ),                                                   // конец AppField
            const SizedBox(height: 8),                           // отступ
            BusyButton(text: t.save, busy: _busy, onTap: _save), // «Сохранить»
          ],                                                     // конец списка children
        ),                                                       // конец ListView
      ),                                                         // конец Form
    );                                                           // конец Scaffold
  }                                                              // конец build
}                                                                // конец класса _ProfileEditScreenState
