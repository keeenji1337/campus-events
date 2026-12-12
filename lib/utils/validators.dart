import '../l10n/l10n.dart'; // тексты подсказок

final _email = RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$'); // образец правильной почты

class Validators {          // проверки полей ввода
  const Validators(this.t); // нужен язык подсказок
  final L10n t;             // тексты ошибок

  String? filled(String? v) {                             // поле не должно быть пустым
    return (v ?? '').trim().isEmpty ? t.needField : null; // пусто — просим заполнить
  }                                                       // конец filled

  String? email(String? v) {                                       // проверка почты
    return _email.hasMatch((v ?? '').trim()) ? null : t.needEmail; // сверяем с образцом
  }                                                                // конец email

  String? password(String? v) {                          // проверка пароля
    return (v ?? '').length < 6 ? t.needPassword : null; // Firebase требует от 6 символов
  }                                                      // конец password

  String? title(String? v) {                                // проверка названия мероприятия
    final length = (v ?? '').trim().length;                 // длина без лишних пробелов
    return length < 3 || length > 100 ? t.needTitle : null; // от 3 до 100 символов
  }                                                         // конец title

  String? capacity(String? v, int min) {                     // проверка количества мест
    final n = int.tryParse((v ?? '').trim()) ?? 0;           // пробуем прочитать число
    return n < min || n > 1000 ? t.needCapacity(min) : null; // не меньше уже записанных
  }                                                          // конец capacity
}                                                            // конец класса Validators
