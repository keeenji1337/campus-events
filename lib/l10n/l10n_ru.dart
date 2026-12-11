// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'l10n.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class L10nRu extends L10n {
  L10nRu([String locale = 'ru']) : super(locale);

  @override
  String get start => 'Начать';

  @override
  String get tabEvents => 'Афиша';

  @override
  String get tabMy => 'Билеты';

  @override
  String get tabWeather => 'Погода';

  @override
  String get tabProfile => 'Профиль';

  @override
  String get signIn => 'Войти';

  @override
  String get signUp => 'Зарегистрироваться';

  @override
  String get signInTitle => 'С возвращением';

  @override
  String get signUpTitle => 'Будем знакомы';

  @override
  String get name => 'Имя';

  @override
  String get email => 'Электронная почта';

  @override
  String get password => 'Пароль';

  @override
  String get needField => 'Заполните поле';

  @override
  String get needEmail => 'Введите корректную почту';

  @override
  String get needPassword => 'Минимум 6 символов';

  @override
  String get needTitle => 'От 3 до 100 символов';

  @override
  String needCapacity(int min) {
    return 'Число от $min до 1000';
  }

  @override
  String get search => 'Поиск мероприятий';

  @override
  String get all => 'Все';

  @override
  String get catIt => 'IT';

  @override
  String get catScience => 'Наука';

  @override
  String get catSport => 'Спорт';

  @override
  String get catArt => 'Творчество';

  @override
  String get catCareer => 'Карьера';

  @override
  String get catOther => 'Другое';

  @override
  String seats(int free, int total) {
    return 'Свободно $free из $total';
  }

  @override
  String get full => 'Мест нет';

  @override
  String get joined => 'Вы записаны';

  @override
  String get past => 'Завершено';

  @override
  String get join => 'Записаться';

  @override
  String get leave => 'Отменить запись';

  @override
  String get joinedMsg => 'Вы записаны на мероприятие';

  @override
  String get leftMsg => 'Запись отменена';

  @override
  String get newEvent => 'Новое мероприятие';

  @override
  String get editEvent => 'Изменить мероприятие';

  @override
  String get title => 'Название';

  @override
  String get description => 'Описание';

  @override
  String get category => 'Категория';

  @override
  String get place => 'Место проведения';

  @override
  String get capacity => 'Количество мест';

  @override
  String get save => 'Сохранить';

  @override
  String get delete => 'Удалить';

  @override
  String get cancel => 'Отмена';

  @override
  String get edit => 'Изменить';

  @override
  String get deleteTitle => 'Удалить мероприятие?';

  @override
  String get deleteText => 'Записи участников тоже удалятся.';

  @override
  String get savedMsg => 'Сохранено';

  @override
  String get deletedMsg => 'Мероприятие удалено';

  @override
  String get organizer => 'Организатор';

  @override
  String participants(int count) {
    return 'Участники: $count';
  }

  @override
  String get noParticipants => 'Пока никто не записался';

  @override
  String get emptyEvents => 'Пока нет мероприятий';

  @override
  String get emptyEventsText => 'Создайте первое или добавьте примеры';

  @override
  String get addSamples => 'Добавить примеры';

  @override
  String get emptySearch => 'Ничего не найдено';

  @override
  String get emptySearchText => 'Измените запрос или фильтр';

  @override
  String get reset => 'Сбросить';

  @override
  String get segCreated => 'Организую';

  @override
  String get gone => 'Мероприятие недоступно';

  @override
  String get retry => 'Повторить';

  @override
  String get errorTitle => 'Что-то пошло не так';

  @override
  String get errNetwork => 'Нет соединения с интернетом';

  @override
  String get errTimeout => 'Сервер отвечает слишком долго';

  @override
  String get errPermission => 'Недостаточно прав для действия';

  @override
  String get errNotFound => 'Данные не найдены';

  @override
  String get errCredentials => 'Неверная почта или пароль';

  @override
  String get errEmailInUse => 'Эта почта уже зарегистрирована';

  @override
  String get errTooMany => 'Слишком много попыток, подождите';

  @override
  String get errServer => 'Ошибка сервера, попробуйте позже';

  @override
  String get errUnknown => 'Неизвестная ошибка';

  @override
  String get cityHint => 'Название города';

  @override
  String get emptyCity => 'Город не найден';

  @override
  String get emptyForecast => 'Нет данных прогноза';

  @override
  String get wClear => 'Ясно';

  @override
  String get wCloudy => 'Облачно';

  @override
  String get wFog => 'Туман';

  @override
  String get wRain => 'Дождь';

  @override
  String get wSnow => 'Снег';

  @override
  String get wStorm => 'Гроза';

  @override
  String rain(int value) {
    return 'Осадки $value%';
  }

  @override
  String wind(int value) {
    return 'Ветер $value км/ч';
  }

  @override
  String get today => 'Сегодня';

  @override
  String get forecastDay => 'Прогноз на день мероприятия';

  @override
  String myEventsDay(int count) {
    return 'Ваших мероприятий: $count';
  }

  @override
  String get faculty => 'Факультет';

  @override
  String get group => 'Группа';

  @override
  String get editProfile => 'Редактировать профиль';

  @override
  String get notSet => 'Не указано';

  @override
  String get settings => 'Настройки';

  @override
  String get language => 'Язык';

  @override
  String get themeSystem => 'Авто';

  @override
  String get themeLight => 'Светлая';

  @override
  String get themeDark => 'Тёмная';

  @override
  String get push => 'Уведомления';

  @override
  String get pushOn => 'Включены';

  @override
  String get pushOff => 'Выключены';

  @override
  String get pushDenied => 'Запрещены в настройках устройства';

  @override
  String get copyToken => 'Скопировать токен устройства';

  @override
  String get copied => 'Скопировано';

  @override
  String get signOut => 'Выйти';

  @override
  String get signOutTitle => 'Выйти из аккаунта?';

  @override
  String feedTitle(String name) {
    return 'Куда сегодня, $name?';
  }

  @override
  String get byDays => 'По дням';

  @override
  String get anyDay => 'Все';

  @override
  String get tomorrow => 'Завтра';

  @override
  String going(int count) {
    return 'Идут $count';
  }

  @override
  String get browse => 'Что по душе?';

  @override
  String get onlyFree => 'Есть места';

  @override
  String get thisWeek => 'На этой неделе';

  @override
  String found(int count) {
    return 'Нашлось: $count';
  }

  @override
  String get emptyCategory => 'Здесь пока пусто';

  @override
  String get emptyCategoryText => 'Станьте первым организатором';

  @override
  String get upcoming => 'Будущие';

  @override
  String get pastTab => 'Прошедшие';

  @override
  String get emptyTickets => 'Билетов пока нет';

  @override
  String get emptyTicketsText =>
      'Выберите событие в афише, и билет появится здесь';

  @override
  String get toFeed => 'Открыть афишу';

  @override
  String get emptyPast => 'Здесь появятся события, где вы побывали';

  @override
  String get when => 'Когда';

  @override
  String get where => 'Где';

  @override
  String inDays(int count) {
    return 'через $count дн.';
  }

  @override
  String inHours(int count) {
    return 'через $count ч';
  }

  @override
  String get soon => 'совсем скоро';

  @override
  String get showTicket => 'Показать билет';

  @override
  String get gotTicket => 'Билет ваш!';

  @override
  String get gotTicketText => 'Покажите его организатору на входе';

  @override
  String get great => 'Отлично';

  @override
  String get studentCard => 'Студенческий';

  @override
  String get tapToFlip => 'Нажмите, чтобы перевернуть';

  @override
  String get collection => 'Коллекция';

  @override
  String collectionText(int count) {
    return 'Сходите на событие каждой категории: $count из 6';
  }

  @override
  String get appearance => 'Оформление';

  @override
  String get account => 'Аккаунт';

  @override
  String get tabSignIn => 'Вход';

  @override
  String get tabSignUp => 'Регистрация';

  @override
  String get yourName => 'Ваше имя';

  @override
  String get story1 => 'Кампус живёт. Присоединяйтесь';

  @override
  String get story2 => 'Афиша на каждый вечер';

  @override
  String get story3 => 'Билет в одно касание';

  @override
  String get cover => 'Обложка';

  @override
  String get dateLabel => 'Дата';

  @override
  String get timeLabel => 'Время';

  @override
  String get createEvent => 'Создать мероприятие';

  @override
  String get about => 'О событии';

  @override
  String get seatsLeft => 'свободно мест';

  @override
  String get feedTitleShort => 'Куда сегодня?';
}
