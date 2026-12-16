import 'package:campus_events/widgets/ticket.dart';      // билет
import 'package:flutter/material.dart';                  // виджеты
import 'package:flutter_test/flutter_test.dart';         // инструменты тестов
import 'package:lucide_icons_flutter/lucide_icons.dart'; // значки кнопок
import 'fakes.dart';                                     // поддельные сервисы

void main() {                                                      // проверки экранов
  testWidgets('вход не пропускает пустую форму', (tester) async {  // валидация
    await openApp(tester, signedIn: false);                        // экран входа
    await tester.tap(find.text('Войти'));                          // пробуем войти
    await wait(tester);                                            // ждём проверку
    expect(find.text('Введите корректную почту'), findsOneWidget); // подсказка про почту
    expect(find.text('Минимум 6 символов'), findsOneWidget);       // подсказка про пароль
  });                                                              // конец testWidgets

  testWidgets('регистрация, запись на мероприятие и билет', (tester) async {         // главный сценарий
    await openApp(tester, signedIn: false);                                          // экран входа
    await tester.tap(find.text('Регистрация'));                                      // к регистрации
    await wait(tester);                                                              // ждём анимацию
    await tester.enterText(find.byType(TextFormField).at(0), 'Даниил');              // имя
    await tester.enterText(find.byType(TextFormField).at(1), 'student@campus.test'); // почта
    await tester.enterText(find.byType(TextFormField).at(2), 'secret1');             // пароль
    await tester.tap(find.text('Зарегистрироваться'));                               // создаём аккаунт
    await wait(tester, 20);                                                          // ждём вход
    expect(find.text('Куда сегодня, Даниил?'), findsOneWidget);                      // вошли
    await tester.tap(find.text('Добавить примеры'));                                 // наполняем афишу
    await wait(tester, 50);                                                          // ждём базу
    await tester.tap(find.text('Хакатон Campus Code').first);                        // открываем мероприятие
    await wait(tester, 20);                                                          // ждём переход
    await tester.tap(find.text('Записаться'));                                       // записываемся
    await wait(tester, 20);                                                          // ждём базу
    expect(find.text('Билет ваш!'), findsOneWidget);                                 // окно с билетом
    await tester.tap(find.text('Отлично'));                                          // закрываем
    await wait(tester, 20);                                                          // ждём анимацию
    expect(find.text('Показать билет'), findsOneWidget);                             // кнопка сменилась
    expect(find.text('Свободно 29 из 30'), findsOneWidget);                          // место занято
    await tester.tap(find.byIcon(LucideIcons.arrowLeft));                            // назад
    await wait(tester, 20);                                                          // ждём переход
    await tester.tap(find.text('Билеты'));                                           // вкладка билетов
    await wait(tester);                                                              // ждём анимацию
    expect(find.byType(Ticket), findsOneWidget);                                     // билет на месте
  });                                                                                // конец testWidgets

  testWidgets('фильтр по категории меняет афишу', (tester) async { // фильтры
    await openApp(tester);                                         // уже вошли
    await tester.tap(find.text('Добавить примеры'));               // наполняем афишу
    await wait(tester, 50);                                        // ждём базу
    await tester.tap(find.text('Спорт').first);                    // выбираем спорт
    await wait(tester, 20);                                        // ждём анимацию
    expect(find.text('Турнир по баскетболу 3×3'), findsWidgets);   // спорт виден
    expect(find.text('Хакатон Campus Code'), findsNothing);        // остальное скрыто
  });                                                              // конец testWidgets

  testWidgets('четыре вкладки и смена языка без перезапуска', (tester) async { // навигация и перевод
    await openApp(tester);                                                     // уже вошли
    for (final tab in ['Билеты', 'Погода', 'Профиль']) {                       // каждая вкладка
      await tester.tap(find.text(tab).last);                                   // открываем
      await wait(tester);                                                      // ждём анимацию
    }                                                                          // конец цикла
    await tester.tap(find.byIcon(LucideIcons.settings2));                      // настройки
    await wait(tester);                                                        // ждём переход
    await tester.tap(find.text('English'));                                    // меняем язык
    await wait(tester);                                                        // ждём обновление
    expect(find.text('Settings'), findsOneWidget);                             // экран на английском
    await tester.tap(find.text('Қазақша'));                                    // казахский
    await wait(tester);                                                        // ждём обновление
    expect(find.text('Баптаулар'), findsOneWidget);                            // экран на казахском
  });                                                                          // конец testWidgets

  testWidgets('редактирование профиля и выход', (tester) async {               // профиль
    await openApp(tester);                                                     // уже вошли
    await tester.tap(find.text('Профиль'));                                    // вкладка профиля
    await wait(tester);                                                        // ждём анимацию
    await tester.tap(find.byIcon(LucideIcons.pencil));                         // открываем форму
    await wait(tester);                                                        // ждём переход
    await tester.enterText(find.byType(TextFormField).at(1), 'Экономический'); // факультет
    await tester.enterText(find.byType(TextFormField).at(2), '23.314');        // группа
    await tester.tap(find.text('Сохранить'));                                  // сохраняем
    await wait(tester, 60);                                                    // ждём базу и сообщение
    expect(find.text('Экономический · 23.314'), findsOneWidget);               // видно на студенческом
    await tester.tap(find.byIcon(LucideIcons.settings2));                      // настройки
    await wait(tester);                                                        // ждём переход
    await tester.ensureVisible(find.text('Выйти'));                            // докручиваем
    await tester.tap(find.text('Выйти'));                                      // выходим
    await wait(tester);                                                        // ждём вопрос
    await tester.tap(find.text('Выйти').last);                                 // подтверждаем
    await wait(tester, 20);                                                    // ждём выход
    expect(find.text('С возвращением'), findsOneWidget);                       // снова экран входа
  });                                                                          // конец testWidgets
}                                                                              // конец main
