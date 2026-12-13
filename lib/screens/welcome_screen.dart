import 'package:flutter/material.dart';          // базовые виджеты
import 'package:flutter_bloc/flutter_bloc.dart'; // чтение состояния
import '../bloc/settings_cubit.dart';            // настройки
import '../utils/app_theme.dart';                // шрифт и длительность
import '../utils/helpers.dart';                  // тексты
import '../widgets/language_picker.dart';        // выбор языка
import '../widgets/photo.dart';                  // фото и затемнение

class WelcomeScreen extends StatefulWidget { // приветствие в виде историй
  const WelcomeScreen({super.key});          // без параметров

  @override                                                    // создаём состояние
  State<WelcomeScreen> createState() => _WelcomeScreenState(); // хранит историю
}                                                              // конец класса WelcomeScreen

class _WelcomeScreenState extends State<WelcomeScreen> with SingleTickerProviderStateMixin { // с анимацией
  late final _time = AnimationController(                                                    // время одной истории
    vsync: this,                                                                             // синхронно с экраном
    duration: const Duration(seconds: 5),                                                    // пять секунд
  );                                                                                         // запускаем ниже
  int _page = 0;                                                                             // какая история

  @override                                       // при появлении
  void initState() {                              // запуск
    super.initState();                            // стандартная подготовка
    _time.addStatusListener((s) {                 // следим за временем
      if (s == AnimationStatus.completed) _go(1); // закончилась — следующая
    });                                           // конец addStatusListener
    _time.forward();                              // начинаем
  }                                               // конец initState

  @override          // при удалении
  void dispose() {   // освобождаем ресурсы
    _time.dispose(); // останавливаем
    super.dispose(); // стандартное завершение
  }                  // конец dispose

  void _go(int step) {                          // перелистывание
    setState(() => _page = (_page + step) % 3); // по кругу
    _time.forward(from: 0);                     // время сначала
  }                                             // конец _go

  @override                                                                                          // рисуем экран
  Widget build(BuildContext context) {                                                               // построение виджета
    final t = context.t;                                                                             // тексты
    final text = [t.story1, t.story2, t.story3][_page];                                              // текст истории
    return Scaffold(                                                                                 // основа экрана
      backgroundColor: ink,                                                                          // тёмный фон
      body: Stack(                                                                                   // слои
        fit: StackFit.expand,                                                                        // на весь экран
        children: [                                                                                  // слои
          AnimatedSwitcher(                                                                          // фото сменяются плавно
            duration: const Duration(milliseconds: 700),                                             // не спеша
            child: SizedBox.expand(                                                                  // на весь экран
              key: ValueKey(_page),                                                                  // новая история
              child: ScaleTransition(                                                                // медленно приближается
                scale: _time.drive(Tween(begin: 1.0, end: 1.08)),                                    // до 108%
                child: Shaded('welcome_$_page'),                                                     // фото с затемнением
              ),                                                                                     // конец ScaleTransition
            ),                                                                                       // конец expand
          ),                                                                                         // конец AnimatedSwitcher
          Row(                                                                                       // зоны нажатия
            children: [                                                                              // лево и право
              Expanded(                                                                              // левая часть
                child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: () => _go(2)),       // назад
              ),                                                                                     // конец Expanded
              Expanded(                                                                              // правая часть
                flex: 2,                                                                             // шире
                child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: () => _go(1)),       // вперёд
              ),                                                                                     // конец Expanded
            ],                                                                                       // конец списка children
          ),                                                                                         // конец Row
          SafeArea(                                                                                  // не залезаем под вырезы
            child: Padding(                                                                          // отступы
              padding: const EdgeInsets.fromLTRB(22, 14, 22, 24),                                    // по краям
              child: Column(                                                                         // сверху вниз
                crossAxisAlignment: CrossAxisAlignment.start,                                        // по левому краю
                children: [                                                                          // элементы
                  Row(children: [for (var i = 0; i < 3; i++) _bar(i)]),                              // полоски историй
                  const SizedBox(height: 12),                                                        // отступ
                  const Align(alignment: Alignment.centerRight, child: LanguagePicker(light: true)), // язык
                  const Spacer(),                                                                    // свободное место
                  IgnorePointer(                                                                     // не мешает нажимать
                    child: AnimatedSwitcher(                                                         // текст сменяется плавно
                      duration: smooth,                                                              // плавно
                      layoutBuilder: (now, old) => Stack(children: [...old, ?now]),                  // по левому краю
                      child: Text(                                                                   // сам текст
                        text,                                                                        // мысль истории
                        key: ValueKey(text),                                                         // новая история
                        style: poster(48, color: Colors.white),                                      // очень крупно
                      ),                                                                             // конец Text
                    ),                                                                               // конец AnimatedSwitcher
                  ),                                                                                 // конец IgnorePointer
                  const SizedBox(height: 26),                                                        // отступ
                  FilledButton(                                                                      // главная кнопка
                    onPressed: context.read<SettingsCubit>().finishFirstRun,                         // ко входу
                    child: Text(t.start),                                                            // «Начать»
                  ),                                                                                 // конец FilledButton
                ],                                                                                   // конец списка children
              ),                                                                                     // конец Column
            ),                                                                                       // конец Padding
          ),                                                                                         // конец SafeArea
        ],                                                                                           // конец списка children
      ),                                                                                             // конец Stack
    );                                                                                               // конец Scaffold
  }                                                                                                  // конец build

  Widget _bar(int i) => Expanded(                              // полоска одной истории
    child: Padding(                                            // отступ между полосками
      padding: const EdgeInsets.symmetric(horizontal: 3),      // по бокам
      child: AnimatedBuilder(                                  // заполняется со временем
        animation: _time,                                      // время истории
        builder: (_, _) => LinearProgressIndicator(            // сама полоска
          value: i < _page ? 1 : i == _page ? _time.value : 0, // прошла, идёт или впереди
          minHeight: 3,                                        // толщина
          color: Colors.white,                                 // белая
          backgroundColor: Colors.white30,                     // полупрозрачный фон
          borderRadius: BorderRadius.circular(3),              // круглые концы
        ),                                                     // конец LinearProgressIndicator
      ),                                                       // конец AnimatedBuilder
    ),                                                         // конец Padding
  );                                                           // конец Expanded
}                                                              // конец класса _WelcomeScreenState
