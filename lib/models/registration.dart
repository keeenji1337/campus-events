import 'package:cloud_firestore/cloud_firestore.dart'; // документы Firestore
import 'package:equatable/equatable.dart';             // сравнение объектов по полям

class Registration extends Equatable { // запись участника на мероприятие
  const Registration({                 // создание записи
    required this.eventId,             // на какое мероприятие
    required this.userId,              // кто записался
    required this.userName,            // имя участника
  });                                  // конец Registration

  factory Registration.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) { // чтение из Firestore
    final d = doc.data() ?? const {};                                        // поля документа
    return Registration(                                                     // собираем объект
      eventId: d['eventId'] as String? ?? '',                                // номер мероприятия
      userId: d['userId'] as String? ?? '',                                  // номер участника
      userName: d['userName'] as String? ?? '',                              // имя участника
    );                                                                       // конец Registration
  }                                                                          // конец fromDoc

  final String eventId;  // номер мероприятия
  final String userId;   // номер участника
  final String userName; // имя участника

  @override                                               // переопределяем сравнение
  List<Object?> get props => [eventId, userId, userName]; // сравниваем все поля
}                                                         // конец класса Registration
