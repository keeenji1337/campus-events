import 'package:cloud_firestore/cloud_firestore.dart'; // база данных
import '../models/app_user.dart';                      // пользователь
import '../models/event.dart';                         // мероприятие
import '../models/registration.dart';                  // запись участника
import '../utils/app_error.dart';                      // единые ошибки

class EventRepository {                               // мероприятия и записи на них
  EventRepository(this._db);                          // получаем базу
  final FirebaseFirestore _db;                        // база данных
  late final _events = _db.collection('events');      // коллекция мероприятий
  late final _regs = _db.collection('registrations'); // коллекция записей

  DocumentReference<Map<String, dynamic>> _reg(String eventId, String userId) => // документ записи
      _regs.doc('${eventId}_$userId');                                           // один человек — одна запись

  Stream<List<Event>> watchAll() => _events            // следим за мероприятиями
      .orderBy('startsAt')                             // по дате начала
      .limitToLast(200)                                // не больше 200, экономим трафик
      .snapshots()                                     // обновления в реальном времени
      .map((s) => s.docs.map(Event.fromDoc).toList()); // превращаем в модели

  Stream<Set<String>> watchMine(String userId) => _regs               // мои записи
      .where('userId', isEqualTo: userId)                             // только свои
      .snapshots()                                                    // обновления в реальном времени
      .map((s) => s.docs.map((d) => d['eventId'] as String).toSet()); // номера мероприятий

  Stream<List<Registration>> watchParticipants(Event e) => _regs // участники мероприятия
      .where('eventId', isEqualTo: e.id)                         // этого мероприятия
      .where('authorId', isEqualTo: e.authorId)                  // доступно только автору
      .snapshots()                                               // обновления в реальном времени
      .map((s) => s.docs.map(Registration.fromDoc).toList());    // превращаем в модели

  Future<void> create(Event e) => _events.add({ // новое мероприятие
    ...e.toMap(),                               // поля из формы
    'registered': 0,                            // пока никто не записан
    'authorId': e.authorId,                     // кто создал
    'authorName': e.authorName,                 // имя организатора
    'createdAt': FieldValue.serverTimestamp(),  // дата создания
  });                                           // конец add

  Future<void> update(Event e) => _events.doc(e.id).update(e.toMap()); // изменение

  Future<void> delete(Event e) async {            // удаление
    final regs = await _regs                      // ищем записи участников
        .where('eventId', isEqualTo: e.id)        // этого мероприятия
        .where('authorId', isEqualTo: e.authorId) // доступные автору
        .get();                                   // читаем один раз
    final batch = _db.batch();                    // всё удалим одной операцией
    for (final d in regs.docs) {                  // каждую запись
      batch.delete(d.reference);                  // помечаем на удаление
    }                                             // конец цикла
    batch.delete(_events.doc(e.id));              // и само мероприятие
    await batch.commit();                         // удаляем всё сразу
  }                                               // конец delete

  Future<void> join(Event e, AppUser u) async {                    // запись на мероприятие
    final eventRef = _events.doc(e.id);                            // документ мероприятия
    final regRef = _reg(e.id, u.id);                               // документ записи
    final error = await _db.runTransaction<AppError?>((tx) async { // двое не займут одно место
      final doc = await tx.get(eventRef);                          // свежие данные мероприятия
      if (!doc.exists) return AppError.notFound;                   // его уже удалили
      final fresh = Event.fromDoc(doc);                            // текущее число мест
      if (fresh.isFull) return AppError.eventFull;                 // мест не осталось
      if ((await tx.get(regRef)).exists) return null;              // уже записан
      tx.update(eventRef, {'registered': fresh.registered + 1});   // занимаем место
      tx.set(regRef, {                                             // создаём запись
        'eventId': e.id,                                           // мероприятие
        'userId': u.id,                                            // участник
        'userName': u.name,                                        // имя участника
        'authorId': fresh.authorId,                                // организатор увидит запись
        'createdAt': FieldValue.serverTimestamp(),                 // время записи
      });                                                          // конец set
      return null;                                                 // всё получилось
    });                                                            // конец runTransaction
    if (error != null) throw error;                                // сообщаем причину отказа
  }                                                                // конец join

  Future<void> leave(Event e, AppUser u) => _db.runTransaction((tx) async {   // отмена записи
    final eventRef = _events.doc(e.id);                                       // документ мероприятия
    final regRef = _reg(e.id, u.id);                                          // документ записи
    final doc = await tx.get(eventRef);                                       // свежие данные мероприятия
    if (!(await tx.get(regRef)).exists) return;                               // записи уже нет
    if (doc.exists) {                                                         // мероприятие ещё существует
      tx.update(eventRef, {'registered': Event.fromDoc(doc).registered - 1}); // освобождаем место
    }                                                                         // конец условия
    tx.delete(regRef);                                                        // удаляем запись
  });                                                                         // конец runTransaction
}                                                                             // конец класса EventRepository
