import '../models/app_user.dart'; // автор примеров
import '../models/event.dart';    // модель мероприятия

List<Event> sampleEvents(AppUser author) {                                                             // готовые примеры для показа
  final now = DateTime.now();                                                                          // отсчёт от сегодня
  Event make(int day, int hour, EventCategory c, String title, String place, int seats, String text) { // сборка одного примера
    return Event(                                                                                      // новое мероприятие
      title: title,                                                                                    // название
      description: text,                                                                               // описание
      category: c,                                                                                     // категория
      location: place,                                                                                 // место
      startsAt: DateTime(now.year, now.month, now.day + day, hour),                                    // день и час начала
      capacity: seats,                                                                                 // количество мест
      authorId: author.id,                                                                             // кто создал
      authorName: author.name,                                                                         // имя организатора
      cover: '${c.name}_0',                                                                            // обложка категории
    );                                                                                                 // конец Event
  }                                                                                                    // конец make

  return [                                                                                          // список примеров
    make(1, 10, EventCategory.it, 'Хакатон Campus Code', 'Главный корпус, 304', 30,                 // пример про IT
        'Командная разработка сервисов для студентов. Наставники, пицца и призы лучшим проектам.'), // описание хакатона
    make(2, 15, EventCategory.science, 'Конференция «Шаг в науку»', 'Актовый зал', 80,              // пример про науку
        'Доклады студентов, обсуждение исследований и советы по научным грантам.'),                 // описание конференции
    make(3, 17, EventCategory.sport, 'Турнир по баскетболу 3×3', 'Спортивный зал', 24,              // пример про спорт
        'Играют сборные факультетов. Соберите команду из трёх человек и приходите.'),               // описание турнира
    make(5, 16, EventCategory.art, 'Мастер-класс по фотографии', 'Медиацентр', 15,                  // пример про творчество
        'Разберём свет, композицию и обработку. Подойдёт камера телефона.'),                        // описание мастер-класса
    make(7, 12, EventCategory.career, 'Ярмарка вакансий', 'Холл 2 этажа', 120,                      // пример про карьеру
        'Компании города, стажировки и быстрые собеседования. Возьмите резюме.'),                   // описание ярмарки
  ];                                                                                                // конец списка
}                                                                                                   // конец sampleEvents
