import 'package:flutter/material.dart';                  // базовые виджеты
import 'package:flutter_bloc/flutter_bloc.dart';         // чтение состояния
import 'package:lucide_icons_flutter/lucide_icons.dart'; // набор значков
import '../bloc/events_cubit.dart';                      // мероприятия
import '../bloc/profile_cubit.dart';                     // профиль
import '../bloc/registrations_cubit.dart';               // мои записи
import '../models/event.dart';                           // категории
import '../utils/app_theme.dart';                        // шрифт и цвета
import '../utils/category_style.dart';                   // вид категорий
import '../utils/helpers.dart';                          // тексты
import '../widgets/app_field.dart';                      // круглая кнопка
import '../widgets/appear.dart';                         // плавное появление
import '../widgets/photo.dart';                          // фотографии
import '../widgets/student_card.dart';                   // студенческий
import '../widgets/ticket.dart';                         // чёрно-белый фильтр
import 'profile_edit_screen.dart';                       // редактирование
import 'settings_screen.dart';                           // настройки

class ProfileScreen extends StatelessWidget { // профиль студента
  const ProfileScreen({super.key});           // без параметров

  @override                                                                   // рисуем экран
  Widget build(BuildContext context) {                                        // построение виджета
    final t = context.t;                                                      // тексты
    final user = context.watch<ProfileCubit>().state;                         // данные пользователя
    if (user == null) return const SizedBox.shrink();                         // вышел — пусто
    return ListView(                                                          // прокрутка
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),                     // отступы
      children: [                                                             // блоки
        Row(                                                                  // заголовок и кнопки
          children: [                                                         // элементы
            Expanded(child: Text(t.tabProfile, style: poster(38))),           // «Профиль»
            RoundButton(                                                      // изменить профиль
              LucideIcons.pencil,                                             // карандаш
              hint: t.editProfile,                                            // подсказка
              onTap: () => context.open<void>(ProfileEditScreen(user: user)), // открыть форму
            ),                                                                // конец RoundButton
            const SizedBox(width: 6),                                         // отступ
            RoundButton(                                                      // настройки
              LucideIcons.settings2,                                          // ползунки
              hint: t.settings,                                               // подсказка
              onTap: () => context.open<void>(const SettingsScreen()),        // открыть настройки
            ),                                                                // конец RoundButton
          ],                                                                  // конец списка children
        ),                                                                    // конец Row
        const SizedBox(height: 18),                                           // отступ
        Appear(child: StudentCard(user)),                                     // студенческий билет
        const SizedBox(height: 10),                                           // отступ
        Text(                                                                 // подсказка
          t.tapToFlip,                                                        // «Нажмите, чтобы перевернуть»
          textAlign: TextAlign.center,                                        // по центру
          style: TextStyle(color: context.soft, fontSize: 12.5),              // приглушённо
        ),                                                                    // конец Text
        const SizedBox(height: 26),                                           // отступ
        const _Collection(),                                                  // коллекция категорий
      ],                                                                      // конец списка children
    );                                                                        // конец ListView
  }                                                                           // конец build
}                                                                             // конец класса ProfileScreen

class _Collection extends StatelessWidget { // собранные категории
  const _Collection();                      // без параметров

  @override                                                                        // рисуем коллекцию
  Widget build(BuildContext context) {                                             // построение виджета
    final t = context.t;                                                           // тексты
    final ids = context.select((RegistrationsCubit c) => c.state.ids);             // куда записан
    final all = context.select((EventsCubit c) => c.state.all);                    // все мероприятия
    final got = {for (final e in all) if (ids.contains(e.id)) e.category};         // какие категории собраны
    return Column(                                                                 // сверху вниз
      crossAxisAlignment: CrossAxisAlignment.start,                                // по левому краю
      children: [                                                                  // элементы
        Text(t.collection, style: poster(26)),                                     // «Коллекция»
        const SizedBox(height: 2),                                                 // отступ
        Text(t.collectionText(got.length), style: TextStyle(color: context.soft)), // сколько собрано
        const SizedBox(height: 16),                                                // отступ
        GridView.count(                                                            // сетка
          crossAxisCount: 3,                                                       // три в ряд
          shrinkWrap: true,                                                        // по размеру содержимого
          physics: const NeverScrollableScrollPhysics(),                           // крутится весь экран
          mainAxisSpacing: 12,                                                     // отступ по вертикали
          crossAxisSpacing: 12,                                                    // отступ по горизонтали
          childAspectRatio: 0.82,                                                  // пропорции
          children: [                                                              // значки
            for (final (i, c) in EventCategory.values.indexed)                     // каждая категория
              Appear(index: i, child: _Stamp(c, got: got.contains(c))),            // появляется волной
          ],                                                                       // конец списка children
        ),                                                                         // конец count
      ],                                                                           // конец списка children
    );                                                                             // конец Column
  }                                                                                // конец build
}                                                                                  // конец класса _Collection

class _Stamp extends StatelessWidget {              // значок категории
  const _Stamp(this.category, {required this.got}); // категория и собрана ли
  final EventCategory category;                     // категория
  final bool got;                                   // собрана ли

  @override                                                                                              // рисуем значок
  Widget build(BuildContext context) {                                                                   // построение виджета
    final photo = Cover(                                                                                 // фото с названием
      '${category.name}_0',                                                                              // фото категории
      radius: 18,                                                                                        // круглые углы
      overlay: Stack(                                                                                    // слои
        fit: StackFit.expand,                                                                            // на всё место
        children: [                                                                                      // слои
          Positioned(                                                                                    // название
            left: 10,                                                                                    // слева
            right: 6,                                                                                    // справа
            bottom: 8,                                                                                   // снизу
            child: Text(                                                                                 // сам текст
              category.label(context.t),                                                                 // категория
              maxLines: 1,                                                                               // одна строка
              overflow: TextOverflow.ellipsis,                                                           // лишнее — многоточие
              style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700),    // белый
            ),                                                                                           // конец Text
          ),                                                                                             // конец Positioned
        ],                                                                                               // конец списка children
      ),                                                                                                 // конец Stack
    );                                                                                                   // конец Cover
    return Stack(                                                                                        // слои
      fit: StackFit.expand,                                                                              // на всё место
      children: [                                                                                        // слои
        got ? photo : Opacity(opacity: 0.6, child: ColorFiltered(colorFilter: grayscale, child: photo)), // цвет
        Positioned(                                                                                      // отметка
          right: 8,                                                                                      // справа
          top: 8,                                                                                        // сверху
          child: CircleAvatar(                                                                           // кружок
            radius: 13,                                                                                  // размер
            backgroundColor: got ? sun : const Color(0x80000000),                                        // солнечный или тёмный
            child: Icon(                                                                                 // значок
              got ? LucideIcons.check : LucideIcons.lock,                                                // галочка или замок
              size: 14,                                                                                  // размер
              color: got ? ink : Colors.white70,                                                         // цвет
            ),                                                                                           // конец Icon
          ),                                                                                             // конец CircleAvatar
        ),                                                                                               // конец Positioned
      ],                                                                                                 // конец списка children
    );                                                                                                   // конец Stack
  }                                                                                                      // конец build
}                                                                                                        // конец класса _Stamp
