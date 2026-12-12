import 'package:cloud_firestore/cloud_firestore.dart'; // база данных
import '../models/app_user.dart';                      // модель пользователя

class UserRepository {         // работа с профилем
  UserRepository(this._db);    // получаем базу
  final FirebaseFirestore _db; // база данных

  DocumentReference<Map<String, dynamic>> _doc(String id) => // документ пользователя
      _db.collection('users').doc(id);                       // в коллекции users

  Stream<AppUser?> watch(String id) => _doc(id).snapshots().map((d) { // следим за профилем
    final data = d.data();                                            // поля профиля
    return data == null ? null : AppUser.fromMap(id, data);           // профиля может ещё не быть
  });                                                                 // конец map

  Future<void> save(AppUser u) => _doc(u.id).set({ // сохраняем профиль
    'email': u.email,                              // почта
    'name': u.name,                                // имя
    'faculty': u.faculty,                          // факультет
    'group': u.group,                              // группа
  }, SetOptions(merge: true));                     // остальные поля не трогаем

  Future<void> saveToken(String id, String? token) =>             // сохраняем адрес для push
      _doc(id).set({'fcmToken': token}, SetOptions(merge: true)); // только одно поле
}                                                                 // конец класса UserRepository
