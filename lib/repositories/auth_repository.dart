import 'package:cloud_firestore/cloud_firestore.dart'; // база данных
import 'package:firebase_auth/firebase_auth.dart';     // вход и регистрация
import '../models/app_user.dart';                      // модель пользователя

class AuthRepository {                        // работа с аккаунтом
  const AuthRepository(this._auth, this._db); // получаем сервисы Firebase
  final FirebaseAuth _auth;                   // авторизация
  final FirebaseFirestore _db;                // база данных

  Stream<AppUser?> get user => _auth.authStateChanges().map(_convert); // кто сейчас вошёл

  AppUser? _convert(User? u) => u == null                                    // если никто не вошёл
      ? null                                                                 // пользователя нет
      : AppUser(id: u.uid, email: u.email ?? '', name: u.displayName ?? ''); // наша модель

  Future<void> signIn(String email, String password) =>                   // вход
      _auth.signInWithEmailAndPassword(email: email, password: password); // проверка в Firebase

  Future<void> signUp(String name, String email, String password) async { // регистрация
    final result = await _auth.createUserWithEmailAndPassword(            // создаём аккаунт
      email: email,                                                       // почта
      password: password,                                                 // пароль хранит Firebase
    );                                                                    // конец createUserWithEmailAndPassword
    final user = result.user!;                                            // новый пользователь
    await user.updateDisplayName(name);                                   // запоминаем имя
    await _db.collection('users').doc(user.uid).set({                     // создаём профиль в базе
      'email': email,                                                     // почта
      'name': name,                                                       // имя
      'createdAt': FieldValue.serverTimestamp(),                          // дата регистрации
    }, SetOptions(merge: true));                                          // не стирая другие поля
  }                                                                       // конец signUp

  Future<void> signOut() => _auth.signOut(); // выход из аккаунта
}                                            // конец класса AuthRepository
