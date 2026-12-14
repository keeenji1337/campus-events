import 'dart:async';                                     // таймер
import 'package:flutter/material.dart';                  // базовые виджеты
import 'package:flutter_bloc/flutter_bloc.dart';         // чтение состояния
import 'package:lucide_icons_flutter/lucide_icons.dart'; // набор значков
import '../bloc/push_cubit.dart';                        // уведомления
import '../models/push_message.dart';                    // уведомление
import '../screens/event_details_screen.dart';           // экран мероприятия
import '../utils/app_theme.dart';                        // длительность анимаций
import '../utils/helpers.dart';                          // цвета и стили

class PushLayer extends StatefulWidget {                                      // уведомления поверх экранов
  const PushLayer({super.key, required this.navigator, required this.child}); // навигатор и экраны
  final GlobalKey<NavigatorState> navigator;                                  // управляет переходами
  final Widget child;                                                         // всё приложение

  @override                                            // создаём состояние
  State<PushLayer> createState() => _PushLayerState(); // помнит показанное
}                                                      // конец класса PushLayer

class _PushLayerState extends State<PushLayer> { // состояние слоя
  PushMessage? _message;                         // что показано сейчас
  Timer? _timer;                                 // когда спрятать

  void _show(PushMessage m) {                          // показать уведомление
    _timer?.cancel();                                  // сбрасываем прошлый таймер
    setState(() => _message = m);                      // рисуем плашку
    _timer = Timer(const Duration(seconds: 6), _hide); // спрячем через 6 секунд
  }                                                    // конец _show

  void _hide() {                                  // спрятать уведомление
    if (mounted) setState(() => _message = null); // убираем плашку
  }                                               // конец _hide

  void _open(PushMessage m) {                                                  // нажали на уведомление
    _hide();                                                                   // прячем плашку
    final id = m.eventId;                                                      // номер мероприятия
    if (id == null || id.isEmpty) return;                                      // переходить некуда
    final screen = EventDetailsScreen(id: id, tag: 'push-$id');                // нужный экран
    widget.navigator.currentState?.push(AppRoute<void>(screen, slide: false)); // открываем
  }                                                                            // конец _open

  @override           // при удалении
  void dispose() {    // освобождаем ресурсы
    _timer?.cancel(); // останавливаем таймер
    super.dispose();  // стандартное завершение
  }                   // конец dispose

  @override                                                                         // рисуем слой
  Widget build(BuildContext context) {                                              // построение виджета
    final m = _message;                                                             // текущее уведомление
    return MultiBlocListener(                                                       // слушаем два события
      listeners: [                                                                  // список слушателей
        BlocListener<PushCubit, PushState>(                                         // пришло при открытом приложении
          listenWhen: (a, b) => b.shown != null && !identical(a.shown, b.shown),    // только новое
          listener: (_, s) => _show(s.shown!),                                      // показываем плашку
        ),                                                                          // конец BlocListener
        BlocListener<PushCubit, PushState>(                                         // нажали на системное
          listenWhen: (a, b) => b.opened != null && !identical(a.opened, b.opened), // только новое
          listener: (_, s) => _open(s.opened!),                                     // открываем мероприятие
        ),                                                                          // конец BlocListener
      ],                                                                            // конец списка listeners
      child: Stack(                                                                 // слои друг на друге
        children: [                                                                 // слои
          widget.child,                                                             // приложение снизу
          AnimatedPositioned(                                                       // плашка выезжает сверху
            duration: smooth,                                                       // плавно
            curve: Curves.easeOutCubic,                                             // с замедлением
            top: m == null ? -160 : MediaQuery.paddingOf(context).top + 12,         // спрятана или видна
            left: 12,                                                               // отступ слева
            right: 12,                                                              // отступ справа
            child: m == null ? const SizedBox(height: 90) : _card(context, m),      // содержимое
          ),                                                                        // конец AnimatedPositioned
        ],                                                                          // конец списка children
      ),                                                                            // конец Stack
    );                                                                              // конец MultiBlocListener
  }                                                                                 // конец build

  Widget _card(BuildContext context, PushMessage m) => Material(                               // сама плашка
    color: context.colors.inverseSurface,                                                      // контрастный фон
    elevation: 6,                                                                              // лёгкая тень
    borderRadius: BorderRadius.circular(18),                                                   // круглые углы
    clipBehavior: Clip.antiAlias,                                                              // обрезаем по углам
    child: ListTile(                                                                           // значок и тексты
      onTap: () => _open(m),                                                                   // открыть мероприятие
      leading: Icon(LucideIcons.bellRing, color: context.colors.inversePrimary),               // колокольчик
      title: Text(                                                                             // заголовок
        m.title,                                                                               // текст заголовка
        style: TextStyle(color: context.colors.onInverseSurface, fontWeight: FontWeight.w700), // жирный
      ),                                                                                       // конец Text
      subtitle: Text(m.body, style: TextStyle(color: context.colors.onInverseSurface)),        // текст
    ),                                                                                         // конец ListTile
  );                                                                                           // конец Material
}                                                                                              // конец класса _PushLayerState
