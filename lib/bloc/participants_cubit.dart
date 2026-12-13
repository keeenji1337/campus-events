import 'dart:async';                             // подписки на потоки
import 'package:flutter_bloc/flutter_bloc.dart'; // Cubit
import '../models/event.dart';                   // мероприятие
import '../models/registration.dart';            // запись участника
import '../repositories/event_repository.dart';  // работа с базой

class ParticipantsCubit extends Cubit<List<Registration>> {                // участники одного мероприятия
  ParticipantsCubit(EventRepository repo, Event event) : super(const []) { // сначала пусто
    _sub = repo.watchParticipants(event).listen(emit, onError: (_) {});    // следим за списком
  }                                                                        // конец ParticipantsCubit

  late final StreamSubscription<List<Registration>> _sub; // подписка на базу

  @override               // при закрытии
  Future<void> close() {  // освобождаем ресурсы
    _sub.cancel();        // отменяем подписку
    return super.close(); // закрываем Cubit
  }                       // конец close
}                         // конец класса ParticipantsCubit
