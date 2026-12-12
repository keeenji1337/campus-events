import 'package:equatable/equatable.dart'; // сравнение объектов по полям

class AppUser extends Equatable { // пользователь приложения
  const AppUser({                 // создание пользователя
    required this.id,             // номер из Firebase
    required this.email,          // почта для входа
    this.name = '',               // имя можно задать позже
    this.faculty = '',            // факультет заполняется в профиле
    this.group = '',              // группа заполняется в профиле
  });                             // конец AppUser

  factory AppUser.fromMap(String id, Map<String, dynamic> d) => AppUser( // чтение из Firestore
    id: id,                                                              // номер пользователя
    email: d['email'] as String? ?? '',                                  // почта
    name: d['name'] as String? ?? '',                                    // имя
    faculty: d['faculty'] as String? ?? '',                              // факультет
    group: d['group'] as String? ?? '',                                  // группа
  );                                                                     // конец AppUser

  final String id;      // номер пользователя
  final String email;   // почта
  final String name;    // имя
  final String faculty; // факультет
  final String group;   // учебная группа

  String get initials {                                                           // буквы для аватара
    final source = name.isEmpty ? email : name;                                   // имя или почта
    final parts = source.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty); // делим на слова
    return parts.take(2).map((p) => p[0].toUpperCase()).join();                   // первые буквы двух слов
  }                                                                               // конец initials

  @override                                                     // переопределяем сравнение
  List<Object?> get props => [id, email, name, faculty, group]; // сравниваем все поля
}                                                               // конец класса AppUser
