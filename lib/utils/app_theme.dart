import 'dart:ui';                       // виды указателей: палец, мышь
import 'package:flutter/material.dart'; // инструменты оформления

const petrol = Color(0xFF0A3F45);           // глубокий морской — цвет бренда
const coral = Color(0xFFF2542D);            // коралловый — главные кнопки
const sun = Color(0xFFFFC53D);              // солнечный — акценты и награды
const ink = Color(0xFF0C1314);              // почти чёрный
const fast = Duration(milliseconds: 220);   // быстрая анимация
const smooth = Duration(milliseconds: 420); // плавная анимация

TextStyle poster(double size, {Color? color}) => TextStyle( // крупный шрифт как на афише
  fontFamily: 'Oswald',                                     // узкий плакатный шрифт
  fontSize: size,                                           // размер
  height: 1.15,                                             // плотные строки
  fontWeight: FontWeight.w600,                              // жирность
  color: color,                                             // цвет
);                                                          // конец TextStyle

ThemeData buildTheme(Brightness brightness) {                                              // собираем тему приложения
  final dark = brightness == Brightness.dark;                                              // включена ли тёмная тема
  final back = dark ? ink : const Color(0xFFF1F3F2);                                       // цвет фона
  final card = dark ? const Color(0xFF172022) : Colors.white;                              // цвет карточек
  final text = dark ? const Color(0xFFF2F4F3) : ink;                                       // цвет текста
  final soft = dark ? const Color(0xFF9BA8A9) : const Color(0xFF5C6A6B);                   // приглушённый текст
  final scheme = ColorScheme.fromSeed(seedColor: petrol, brightness: brightness).copyWith( // палитра
    primary: coral,                                                                        // главный цвет
    onPrimary: Colors.white,                                                               // текст на главном
    primaryContainer: dark ? const Color(0xFF4A2419) : const Color(0xFFFFE1D7),            // выбранное в часах
    onPrimaryContainer: dark ? const Color(0xFFFFD3C5) : const Color(0xFF7A260F),          // текст на нём
    surfaceContainerHighest: dark ? const Color(0xFF223032) : const Color(0xFFE6EBEA),     // циферблат
    secondary: dark ? const Color(0xFF7FD1CF) : petrol,                                    // второй цвет
    tertiary: sun,                                                                         // цвет наград
    surface: back,                                                                         // фон
    surfaceContainerHigh: card,                                                            // фон окон
    surfaceContainerLow: card,                                                             // фон карточек
    onSurface: text,                                                                       // основной текст
    onSurfaceVariant: soft,                                                                // приглушённый текст
    outlineVariant: dark ? const Color(0xFF2A3638) : const Color(0xFFDCE2E1),              // тонкие линии
  );                                                                                       // конец copyWith
  final base = ThemeData(brightness: brightness, fontFamily: 'Onest');                     // основа со шрифтом
  final round = RoundedRectangleBorder(borderRadius: BorderRadius.circular(16));           // скругление
  final border = UnderlineInputBorder(                                                     // рамка полей ввода
    borderRadius: BorderRadius.circular(16),                                               // скругление поля
    borderSide: BorderSide.none,                                                           // без видимой линии
  );                                                                                       // конец UnderlineInputBorder
  return base.copyWith(                                                                    // готовая тема
    colorScheme: scheme,                                                                   // применяем палитру
    scaffoldBackgroundColor: back,                                                         // фон всех экранов
    textTheme: base.textTheme.apply(bodyColor: text, displayColor: text),                  // цвет текста
    splashFactory: InkSparkle.splashFactory,                                               // мягкий отклик на нажатие
    dividerTheme: DividerThemeData(color: scheme.outlineVariant, space: 1, thickness: 1),  // линии
    cardTheme: CardThemeData(                                                              // вид карточек
      color: card,                                                                         // фон карточки
      elevation: 0,                                                                        // без тени, рисуется быстрее
      margin: EdgeInsets.zero,                                                             // отступы задаём сами
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),              // круглые углы
      clipBehavior: Clip.antiAlias,                                                        // обрезаем содержимое по углам
    ),                                                                                     // конец CardThemeData
    appBarTheme: AppBarTheme(                                                              // вид верхней панели
      backgroundColor: back,                                                               // сливается с фоном
      foregroundColor: text,                                                               // цвет значков
      surfaceTintColor: Colors.transparent,                                                // без оттенка при прокрутке
      centerTitle: false,                                                                  // заголовок слева
      titleTextStyle: poster(22, color: text),                                             // плакатный заголовок
    ),                                                                                     // конец AppBarTheme
    inputDecorationTheme: InputDecorationTheme(                                            // вид полей ввода
      filled: true,                                                                        // поле с заливкой
      fillColor: card,                                                                     // цвет заливки
      border: border,                                                                      // рамка по умолчанию
      enabledBorder: border,                                                               // рамка без фокуса
      focusedBorder: border.copyWith(                                                      // рамка при вводе
        borderSide: const BorderSide(color: coral, width: 1.6),                            // цветная линия
      ),                                                                                   // конец copyWith
      labelStyle: TextStyle(color: soft),                                                  // подпись поля
      hintStyle: TextStyle(color: soft),                                                   // подсказка поля
      prefixIconColor: soft,                                                               // значок поля
    ),                                                                                     // конец InputDecorationTheme
    filledButtonTheme: FilledButtonThemeData(                                              // вид главных кнопок
      style: FilledButton.styleFrom(                                                       // настройки кнопки
        minimumSize: const Size.fromHeight(54),                                            // удобная высота для пальца
        shape: round,                                                                      // круглые углы
        textStyle: const TextStyle(                                                        // текст кнопки
          fontFamily: 'Onest',                                                             // основной шрифт
          fontSize: 16,                                                                    // размер текста
          fontWeight: FontWeight.w700,                                                     // жирность
        ),                                                                                 // конец TextStyle
      ),                                                                                   // конец styleFrom
    ),                                                                                     // конец FilledButtonThemeData
    navigationBarTheme: NavigationBarThemeData(                                            // вид нижнего меню
      backgroundColor: back,                                                               // сливается с фоном
      indicatorColor: Colors.transparent,                                                  // без стандартной подсветки
      overlayColor: const WidgetStatePropertyAll(Colors.transparent),                      // без пятна при наведении
      surfaceTintColor: Colors.transparent,                                                // без оттенка
      height: 66,                                                                          // высота меню
      iconTheme: WidgetStateProperty.resolveWith((s) => IconThemeData(                     // значки
        size: 23,                                                                          // размер
        color: s.contains(WidgetState.selected) ? coral : soft,                            // выбранный коралловый
      )),                                                                                  // конец resolveWith
      labelTextStyle: WidgetStateProperty.resolveWith((s) => TextStyle(                    // подписи
        fontSize: 11.5,                                                                    // мелкий текст
        fontWeight: s.contains(WidgetState.selected) ? FontWeight.w700 : FontWeight.w500,  // жирность
        color: s.contains(WidgetState.selected) ? text : soft,                             // выбранная ярче
      )),                                                                                  // конец resolveWith
    ),                                                                                     // конец NavigationBarThemeData
    snackBarTheme: SnackBarThemeData(                                                      // вид коротких сообщений
      behavior: SnackBarBehavior.floating,                                                 // парит над экраном
      shape: round,                                                                        // круглые углы
    ),                                                                                     // конец SnackBarThemeData
    switchTheme: SwitchThemeData(                                                          // вид переключателей
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),                 // без обводки
      thumbColor: const WidgetStatePropertyAll(Colors.white),                              // белый кружок
      trackColor: WidgetStateProperty.resolveWith(                                         // цвет дорожки
        (s) => s.contains(WidgetState.selected) ? coral : scheme.outlineVariant,           // включён — коралл
      ),                                                                                   // конец resolveWith
    ),                                                                                     // конец SwitchThemeData
  );                                                                                       // конец copyWith
}                                                                                          // конец buildTheme

class AppScroll extends MaterialScrollBehavior { // поведение прокрутки
  const AppScroll();                             // без параметров

  @override                                                                   // чем можно листать
  Set<PointerDeviceKind> get dragDevices => PointerDeviceKind.values.toSet(); // и мышью тоже

  @override                                                                                      // полоса прокрутки
  Widget buildScrollbar(BuildContext context, Widget child, ScrollableDetails details) => child; // не нужна
}                                                                                                // конец класса AppScroll

class AppRoute<T> extends PageRouteBuilder<T> {                                                             // переход между экранами
  AppRoute(Widget screen, {bool slide = true})                                                              // экран и нужен ли сдвиг
      : super(                                                                                              // настройки перехода
          transitionDuration: const Duration(milliseconds: 460),                                            // открытие
          reverseTransitionDuration: const Duration(milliseconds: 400),                                     // закрытие чуть быстрее
          pageBuilder: (_, _, _) => screen,                                                                 // что показать
          transitionsBuilder: (context, animation, _, child) {                                              // как показать
            final back = CurvedAnimation(                                                                   // фон закрывает старый экран
              parent: animation,                                                                            // ход перехода
              curve: const Interval(0, 0.45, curve: Curves.easeOut),                                        // сначала, при открытии
              reverseCurve: const Interval(0, 0.6, curve: Curves.easeIn),                                   // потом, при закрытии
            );                                                                                              // конец CurvedAnimation
            final page = CurvedAnimation(                                                                   // новый экран проявляется
              parent: animation,                                                                            // ход перехода
              curve: const Interval(0.4, 1, curve: Curves.easeOut),                                         // когда старый уже скрыт
              reverseCurve: const Interval(0.6, 1, curve: Curves.easeIn),                                   // исчезает до появления старого
            );                                                                                              // конец CurvedAnimation
            final move = Tween(begin: Offset(0, slide ? 0.04 : 0), end: Offset.zero);                       // сдвиг снизу
            return Stack(                                                                                   // слои: тексты двух экранов не накладываются
              fit: StackFit.expand,                                                                         // на весь экран
              children: [                                                                                   // слои
                FadeTransition(                                                                             // сплошной фон
                  opacity: back,                                                                            // прозрачность
                  child: ColoredBox(color: Theme.of(context).colorScheme.surface),                          // цвет темы
                ),                                                                                          // конец FadeTransition
                FadeTransition(                                                                             // сам экран
                  opacity: page,                                                                            // прозрачность
                  child: SlideTransition(                                                                   // и сдвиг
                    position: move.animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)), // мягко
                    child: child,                                                                           // экран
                  ),                                                                                        // конец SlideTransition
                ),                                                                                          // конец FadeTransition
              ],                                                                                            // конец списка children
            );                                                                                              // конец Stack
          },                                                                                                // конец transitionsBuilder
        );                                                                                                  // конец super
}                                                                                                           // конец класса AppRoute
