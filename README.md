# Campus Events

Приложение университетских мероприятий и регистрации участников.

**Авторы:** Абрамов Даниил, Ким Артем
**Группа:** 23.314 Digital-маркетинг

Студент видит афишу событий кампуса, записывается в одно касание и получает именной билет. Организатор создаёт мероприятия и видит список участников с номерами билетов.

## Скриншоты

| Афиша | Мероприятие | Билеты | Профиль |
|---|---|---|---|
| ![Афиша](docs/screenshots/afisha.jpg) | ![Мероприятие](docs/screenshots/event.jpg) | ![Билеты](docs/screenshots/tickets.jpg) | ![Профиль](docs/screenshots/profile.jpg) |

| Погода | Поиск | Создание | Регистрация |
|---|---|---|---|
| ![Погода](docs/screenshots/weather.jpg) | ![Поиск](docs/screenshots/search.jpg) | ![Создание](docs/screenshots/form.jpg) | ![Регистрация](docs/screenshots/signup.jpg) |

| Светлая тема | Настройки | Приветствие |
|---|---|---|
| ![Светлая тема](docs/screenshots/afisha_light.jpg) | ![Настройки](docs/screenshots/settings_light.jpg) | ![Приветствие](docs/screenshots/welcome.jpg) |

## Возможности

- **Вход:** регистрация по почте и паролю, проверка полей, понятные ошибки, сохранение сессии.
- **Афиша:** фильтр по категориям и дням, поиск с фильтрами, большие обложки.
- **Мероприятия:** создание, просмотр, изменение и удаление. Менять может только автор.
- **Запись:** место занимается транзакцией, поэтому двое не займут одно и то же. После записи выдаётся билет с номером.
- **Погода:** прогноз на 14 дней, поиск города, прогноз в карточке мероприятия.
- **Профиль:** студенческий билет, редактирование имени, факультета и группы, коллекция категорий.
- **Уведомления:** push при открытом приложении и в фоне, переход к мероприятию по нажатию.
- **Настройки:** три языка (казахский, русский, английский) и тема меняются без перезапуска.

## Стек

| Задача | Технология |
|---|---|
| Интерфейс | Flutter, Dart |
| Состояние | flutter_bloc: `AuthBloc` и Cubit |
| Вход | Firebase Authentication |
| База данных | Cloud Firestore |
| Уведомления | Firebase Cloud Messaging |
| Сеть | Dio, Retrofit, json_serializable |
| Настройки | SharedPreferences |
| Переводы | flutter_localizations, intl |

## Структура

```
lib/
├── main.dart        запуск: Firebase, настройки
├── app.dart         сборка приложения и выбор первого экрана
├── bloc/            логика и состояния
├── models/          модели данных
├── repositories/    работа с Firebase и погодой
├── services/        Retrofit, FCM, SharedPreferences
├── screens/         экраны
├── widgets/         переиспользуемые элементы
├── utils/           тема, ошибки, проверки полей
└── l10n/            переводы
```

Экран обращается к Cubit, Cubit к репозиторию, репозиторий к Firebase или API. Все ошибки сводятся к одному перечислению `AppError` и показываются на языке пользователя.

## Запуск

Нужен [Flutter](https://docs.flutter.dev/get-started/install) с Dart 3.13 или новее.

```bash
flutter pub get
flutter run -d chrome --web-port 5000
```

На Windows можно проще: двойной клик по `run_web.bat`. Он соберёт приложение и откроет `http://localhost:5000`. Пересборка после изменений: `run_web.bat rebuild`.

На Android: запустите эмулятор в Android Studio (Device Manager) и выполните `flutter run`. Собрать APK: `flutter build apk --release`, файл появится в `build/app/outputs/flutter-apk`.

Тесты:

```bash
flutter test
```

## Настройка Firebase

Проект уже подключён к Firebase, для запуска ничего менять не нужно. Ключи в `lib/firebase_options.dart` публичные, данные защищены правилами из `firestore.rules`. Чтобы подключить свой проект:

1. Создайте проект в [консоли Firebase](https://console.firebase.google.com) и добавьте Web-приложение.
2. Включите **Authentication → Email/Password**.
3. Создайте базу **Firestore** и вставьте правила из `firestore.rules`.
4. В **Cloud Messaging** создайте ключ Web Push.
5. Впишите свои значения в `lib/firebase_options.dart` и `web/firebase-messaging-sw.js`.

### Коллекции Firestore

| Коллекция | Поля |
|---|---|
| `users/{uid}` | email, name, faculty, group, fcmToken, createdAt |
| `events/{id}` | title, description, category, location, startsAt, capacity, registered, cover, authorId, authorName, createdAt |
| `registrations/{eventId_uid}` | eventId, userId, userName, authorId, createdAt |

### Отправка уведомления

Консоль Firebase → **Messaging** → новая кампания. Чтобы нажатие открывало мероприятие, добавьте в дополнительных параметрах ключ `eventId` с номером документа из коллекции `events`.

## API погоды

[Open-Meteo](https://open-meteo.com): бесплатно для некоммерческого использования, ключ не нужен.

- `GET https://api.open-meteo.com/v1/forecast` — прогноз
- `GET https://geocoding-api.open-meteo.com/v1/search` — поиск города

## Известные ограничения

- Проверено в браузере Chrome и в эмуляторе Android 17. На iOS и физических телефонах не проверялось.
- Push требует разрешения в браузере и включённых уведомлений в системе.
- Уведомления отправляются вручную из консоли Firebase.
- Нет восстановления пароля.
- Обложка выбирается из готового набора.

## Источники

- Документация [Flutter](https://docs.flutter.dev), [Firebase](https://firebase.google.com/docs), [bloc](https://bloclibrary.dev)
- Погода: [Open-Meteo](https://open-meteo.com), лицензия CC BY 4.0
- Фотографии: [Unsplash](https://unsplash.com/license), список в `assets/images/CREDITS.md`
- Шрифты: Oswald и Onest, лицензия SIL Open Font License
- Значки: [Lucide](https://lucide.dev)
