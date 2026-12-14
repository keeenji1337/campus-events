import 'package:equatable/equatable.dart';                   // сравнение объектов по полям
import 'package:firebase_messaging/firebase_messaging.dart'; // сообщения FCM

class PushMessage extends Equatable {                                 // push-уведомление
  const PushMessage({this.title = '', this.body = '', this.eventId}); // заголовок, текст, мероприятие

  factory PushMessage.from(RemoteMessage m) => PushMessage( // из сообщения Firebase
    title: m.notification?.title ?? '',                     // заголовок
    body: m.notification?.body ?? '',                       // текст
    eventId: m.data['eventId'] as String?,                  // какое мероприятие открыть
  );                                                        // конец PushMessage

  final String title;    // заголовок
  final String body;     // текст
  final String? eventId; // номер мероприятия, если есть

  @override                                          // переопределяем сравнение
  List<Object?> get props => [title, body, eventId]; // сравниваем все поля
}                                                    // конец класса PushMessage
