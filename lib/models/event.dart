import 'package:cloud_firestore/cloud_firestore.dart'; // документы Firestore
import 'package:equatable/equatable.dart';             // сравнение объектов по полям
import '../utils/helpers.dart';                        // число из текста

enum EventCategory { it, science, sport, art, career, other } // виды мероприятий

class Event extends Equatable { // мероприятие — главная сущность
  const Event({                 // создание мероприятия
    this.id = '',               // у нового номера ещё нет
    required this.title,        // название обязательно
    required this.description,  // описание обязательно
    required this.category,     // категория обязательна
    required this.location,     // место обязательно
    required this.startsAt,     // время обязательно
    required this.capacity,     // число мест обязательно
    this.registered = 0,        // сначала никто не записан
    required this.authorId,     // автор обязателен
    required this.authorName,   // имя автора обязательно
    this.cover = '',            // обложка, если выбрана
  });                           // конец Event

  factory Event.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {                   // чтение из Firestore
    final d = doc.data() ?? const {};                                                   // поля документа
    return Event(                                                                       // собираем объект
      id: doc.id,                                                                       // номер документа
      title: d['title'] as String? ?? '',                                               // название или пусто
      description: d['description'] as String? ?? '',                                   // описание или пусто
      category: EventCategory.values.asNameMap()[d['category']] ?? EventCategory.other, // категория по имени
      location: d['location'] as String? ?? '',                                         // место или пусто
      startsAt: (d['startsAt'] as Timestamp?)?.toDate() ?? DateTime(2000),              // время начала
      capacity: (d['capacity'] as num?)?.toInt() ?? 0,                                  // всего мест
      registered: (d['registered'] as num?)?.toInt() ?? 0,                              // занято мест
      authorId: d['authorId'] as String? ?? '',                                         // номер автора
      authorName: d['authorName'] as String? ?? '',                                     // имя автора
      cover: d['cover'] as String? ?? '',                                               // обложка или пусто
    );                                                                                  // конец Event
  }                                                                                     // конец fromDoc

  final String id;              // номер документа
  final String title;           // название
  final String description;     // описание
  final EventCategory category; // категория
  final String location;        // место проведения
  final DateTime startsAt;      // дата и время начала
  final int capacity;           // всего мест
  final int registered;         // сколько записалось
  final String authorId;        // номер организатора
  final String authorName;      // имя организатора
  final String cover;           // имя файла обложки

  int get free => (capacity - registered).clamp(0, capacity);                            // свободные места
  String get photo => cover.isNotEmpty ? cover : '${category.name}_${textHash(id) % 3}'; // фото события
  bool get isFull => free == 0;                                                          // мест не осталось
  bool get isPast => startsAt.isBefore(DateTime.now());                                  // уже прошло
  double get fill => capacity == 0 ? 1 : registered / capacity;                          // доля занятых мест

  Map<String, dynamic> toMap() => {           // поля, которые меняет автор
    'title': title,                           // название
    'description': description,               // описание
    'category': category.name,                // категория текстом
    'location': location,                     // место
    'startsAt': Timestamp.fromDate(startsAt), // время в формате Firestore
    'capacity': capacity,                     // количество мест
    'cover': cover,                           // обложка
  };                                          // конец блока

  @override                                                                                                      // переопределяем сравнение
  List<Object?> get props =>                                                                                     // одинаковы, если совпали все поля
      [id, title, description, category, location, startsAt, capacity, registered, authorId, authorName, cover]; // список полей
}                                                                                                                // конец класса Event
