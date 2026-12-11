import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'l10n_en.dart';
import 'l10n_kk.dart';
import 'l10n_ru.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of L10n
/// returned by `L10n.of(context)`.
///
/// Applications need to include `L10n.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/l10n.dart';
///
/// return MaterialApp(
///   localizationsDelegates: L10n.localizationsDelegates,
///   supportedLocales: L10n.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the L10n.supportedLocales
/// property.
abstract class L10n {
  L10n(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static L10n of(BuildContext context) {
    return Localizations.of<L10n>(context, L10n)!;
  }

  static const LocalizationsDelegate<L10n> delegate = _L10nDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('kk'),
    Locale('ru'),
  ];

  /// No description provided for @start.
  ///
  /// In ru, this message translates to:
  /// **'Начать'**
  String get start;

  /// No description provided for @tabEvents.
  ///
  /// In ru, this message translates to:
  /// **'Афиша'**
  String get tabEvents;

  /// No description provided for @tabMy.
  ///
  /// In ru, this message translates to:
  /// **'Билеты'**
  String get tabMy;

  /// No description provided for @tabWeather.
  ///
  /// In ru, this message translates to:
  /// **'Погода'**
  String get tabWeather;

  /// No description provided for @tabProfile.
  ///
  /// In ru, this message translates to:
  /// **'Профиль'**
  String get tabProfile;

  /// No description provided for @signIn.
  ///
  /// In ru, this message translates to:
  /// **'Войти'**
  String get signIn;

  /// No description provided for @signUp.
  ///
  /// In ru, this message translates to:
  /// **'Зарегистрироваться'**
  String get signUp;

  /// No description provided for @signInTitle.
  ///
  /// In ru, this message translates to:
  /// **'С возвращением'**
  String get signInTitle;

  /// No description provided for @signUpTitle.
  ///
  /// In ru, this message translates to:
  /// **'Будем знакомы'**
  String get signUpTitle;

  /// No description provided for @name.
  ///
  /// In ru, this message translates to:
  /// **'Имя'**
  String get name;

  /// No description provided for @email.
  ///
  /// In ru, this message translates to:
  /// **'Электронная почта'**
  String get email;

  /// No description provided for @password.
  ///
  /// In ru, this message translates to:
  /// **'Пароль'**
  String get password;

  /// No description provided for @needField.
  ///
  /// In ru, this message translates to:
  /// **'Заполните поле'**
  String get needField;

  /// No description provided for @needEmail.
  ///
  /// In ru, this message translates to:
  /// **'Введите корректную почту'**
  String get needEmail;

  /// No description provided for @needPassword.
  ///
  /// In ru, this message translates to:
  /// **'Минимум 6 символов'**
  String get needPassword;

  /// No description provided for @needTitle.
  ///
  /// In ru, this message translates to:
  /// **'От 3 до 100 символов'**
  String get needTitle;

  /// No description provided for @needCapacity.
  ///
  /// In ru, this message translates to:
  /// **'Число от {min} до 1000'**
  String needCapacity(int min);

  /// No description provided for @search.
  ///
  /// In ru, this message translates to:
  /// **'Поиск мероприятий'**
  String get search;

  /// No description provided for @all.
  ///
  /// In ru, this message translates to:
  /// **'Все'**
  String get all;

  /// No description provided for @catIt.
  ///
  /// In ru, this message translates to:
  /// **'IT'**
  String get catIt;

  /// No description provided for @catScience.
  ///
  /// In ru, this message translates to:
  /// **'Наука'**
  String get catScience;

  /// No description provided for @catSport.
  ///
  /// In ru, this message translates to:
  /// **'Спорт'**
  String get catSport;

  /// No description provided for @catArt.
  ///
  /// In ru, this message translates to:
  /// **'Творчество'**
  String get catArt;

  /// No description provided for @catCareer.
  ///
  /// In ru, this message translates to:
  /// **'Карьера'**
  String get catCareer;

  /// No description provided for @catOther.
  ///
  /// In ru, this message translates to:
  /// **'Другое'**
  String get catOther;

  /// No description provided for @seats.
  ///
  /// In ru, this message translates to:
  /// **'Свободно {free} из {total}'**
  String seats(int free, int total);

  /// No description provided for @full.
  ///
  /// In ru, this message translates to:
  /// **'Мест нет'**
  String get full;

  /// No description provided for @joined.
  ///
  /// In ru, this message translates to:
  /// **'Вы записаны'**
  String get joined;

  /// No description provided for @past.
  ///
  /// In ru, this message translates to:
  /// **'Завершено'**
  String get past;

  /// No description provided for @join.
  ///
  /// In ru, this message translates to:
  /// **'Записаться'**
  String get join;

  /// No description provided for @leave.
  ///
  /// In ru, this message translates to:
  /// **'Отменить запись'**
  String get leave;

  /// No description provided for @joinedMsg.
  ///
  /// In ru, this message translates to:
  /// **'Вы записаны на мероприятие'**
  String get joinedMsg;

  /// No description provided for @leftMsg.
  ///
  /// In ru, this message translates to:
  /// **'Запись отменена'**
  String get leftMsg;

  /// No description provided for @newEvent.
  ///
  /// In ru, this message translates to:
  /// **'Новое мероприятие'**
  String get newEvent;

  /// No description provided for @editEvent.
  ///
  /// In ru, this message translates to:
  /// **'Изменить мероприятие'**
  String get editEvent;

  /// No description provided for @title.
  ///
  /// In ru, this message translates to:
  /// **'Название'**
  String get title;

  /// No description provided for @description.
  ///
  /// In ru, this message translates to:
  /// **'Описание'**
  String get description;

  /// No description provided for @category.
  ///
  /// In ru, this message translates to:
  /// **'Категория'**
  String get category;

  /// No description provided for @place.
  ///
  /// In ru, this message translates to:
  /// **'Место проведения'**
  String get place;

  /// No description provided for @capacity.
  ///
  /// In ru, this message translates to:
  /// **'Количество мест'**
  String get capacity;

  /// No description provided for @save.
  ///
  /// In ru, this message translates to:
  /// **'Сохранить'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In ru, this message translates to:
  /// **'Удалить'**
  String get delete;

  /// No description provided for @cancel.
  ///
  /// In ru, this message translates to:
  /// **'Отмена'**
  String get cancel;

  /// No description provided for @edit.
  ///
  /// In ru, this message translates to:
  /// **'Изменить'**
  String get edit;

  /// No description provided for @deleteTitle.
  ///
  /// In ru, this message translates to:
  /// **'Удалить мероприятие?'**
  String get deleteTitle;

  /// No description provided for @deleteText.
  ///
  /// In ru, this message translates to:
  /// **'Записи участников тоже удалятся.'**
  String get deleteText;

  /// No description provided for @savedMsg.
  ///
  /// In ru, this message translates to:
  /// **'Сохранено'**
  String get savedMsg;

  /// No description provided for @deletedMsg.
  ///
  /// In ru, this message translates to:
  /// **'Мероприятие удалено'**
  String get deletedMsg;

  /// No description provided for @organizer.
  ///
  /// In ru, this message translates to:
  /// **'Организатор'**
  String get organizer;

  /// No description provided for @participants.
  ///
  /// In ru, this message translates to:
  /// **'Участники: {count}'**
  String participants(int count);

  /// No description provided for @noParticipants.
  ///
  /// In ru, this message translates to:
  /// **'Пока никто не записался'**
  String get noParticipants;

  /// No description provided for @emptyEvents.
  ///
  /// In ru, this message translates to:
  /// **'Пока нет мероприятий'**
  String get emptyEvents;

  /// No description provided for @emptyEventsText.
  ///
  /// In ru, this message translates to:
  /// **'Создайте первое или добавьте примеры'**
  String get emptyEventsText;

  /// No description provided for @addSamples.
  ///
  /// In ru, this message translates to:
  /// **'Добавить примеры'**
  String get addSamples;

  /// No description provided for @emptySearch.
  ///
  /// In ru, this message translates to:
  /// **'Ничего не найдено'**
  String get emptySearch;

  /// No description provided for @emptySearchText.
  ///
  /// In ru, this message translates to:
  /// **'Измените запрос или фильтр'**
  String get emptySearchText;

  /// No description provided for @reset.
  ///
  /// In ru, this message translates to:
  /// **'Сбросить'**
  String get reset;

  /// No description provided for @segCreated.
  ///
  /// In ru, this message translates to:
  /// **'Организую'**
  String get segCreated;

  /// No description provided for @gone.
  ///
  /// In ru, this message translates to:
  /// **'Мероприятие недоступно'**
  String get gone;

  /// No description provided for @retry.
  ///
  /// In ru, this message translates to:
  /// **'Повторить'**
  String get retry;

  /// No description provided for @errorTitle.
  ///
  /// In ru, this message translates to:
  /// **'Что-то пошло не так'**
  String get errorTitle;

  /// No description provided for @errNetwork.
  ///
  /// In ru, this message translates to:
  /// **'Нет соединения с интернетом'**
  String get errNetwork;

  /// No description provided for @errTimeout.
  ///
  /// In ru, this message translates to:
  /// **'Сервер отвечает слишком долго'**
  String get errTimeout;

  /// No description provided for @errPermission.
  ///
  /// In ru, this message translates to:
  /// **'Недостаточно прав для действия'**
  String get errPermission;

  /// No description provided for @errNotFound.
  ///
  /// In ru, this message translates to:
  /// **'Данные не найдены'**
  String get errNotFound;

  /// No description provided for @errCredentials.
  ///
  /// In ru, this message translates to:
  /// **'Неверная почта или пароль'**
  String get errCredentials;

  /// No description provided for @errEmailInUse.
  ///
  /// In ru, this message translates to:
  /// **'Эта почта уже зарегистрирована'**
  String get errEmailInUse;

  /// No description provided for @errTooMany.
  ///
  /// In ru, this message translates to:
  /// **'Слишком много попыток, подождите'**
  String get errTooMany;

  /// No description provided for @errServer.
  ///
  /// In ru, this message translates to:
  /// **'Ошибка сервера, попробуйте позже'**
  String get errServer;

  /// No description provided for @errUnknown.
  ///
  /// In ru, this message translates to:
  /// **'Неизвестная ошибка'**
  String get errUnknown;

  /// No description provided for @cityHint.
  ///
  /// In ru, this message translates to:
  /// **'Название города'**
  String get cityHint;

  /// No description provided for @emptyCity.
  ///
  /// In ru, this message translates to:
  /// **'Город не найден'**
  String get emptyCity;

  /// No description provided for @emptyForecast.
  ///
  /// In ru, this message translates to:
  /// **'Нет данных прогноза'**
  String get emptyForecast;

  /// No description provided for @wClear.
  ///
  /// In ru, this message translates to:
  /// **'Ясно'**
  String get wClear;

  /// No description provided for @wCloudy.
  ///
  /// In ru, this message translates to:
  /// **'Облачно'**
  String get wCloudy;

  /// No description provided for @wFog.
  ///
  /// In ru, this message translates to:
  /// **'Туман'**
  String get wFog;

  /// No description provided for @wRain.
  ///
  /// In ru, this message translates to:
  /// **'Дождь'**
  String get wRain;

  /// No description provided for @wSnow.
  ///
  /// In ru, this message translates to:
  /// **'Снег'**
  String get wSnow;

  /// No description provided for @wStorm.
  ///
  /// In ru, this message translates to:
  /// **'Гроза'**
  String get wStorm;

  /// No description provided for @rain.
  ///
  /// In ru, this message translates to:
  /// **'Осадки {value}%'**
  String rain(int value);

  /// No description provided for @wind.
  ///
  /// In ru, this message translates to:
  /// **'Ветер {value} км/ч'**
  String wind(int value);

  /// No description provided for @today.
  ///
  /// In ru, this message translates to:
  /// **'Сегодня'**
  String get today;

  /// No description provided for @forecastDay.
  ///
  /// In ru, this message translates to:
  /// **'Прогноз на день мероприятия'**
  String get forecastDay;

  /// No description provided for @myEventsDay.
  ///
  /// In ru, this message translates to:
  /// **'Ваших мероприятий: {count}'**
  String myEventsDay(int count);

  /// No description provided for @faculty.
  ///
  /// In ru, this message translates to:
  /// **'Факультет'**
  String get faculty;

  /// No description provided for @group.
  ///
  /// In ru, this message translates to:
  /// **'Группа'**
  String get group;

  /// No description provided for @editProfile.
  ///
  /// In ru, this message translates to:
  /// **'Редактировать профиль'**
  String get editProfile;

  /// No description provided for @notSet.
  ///
  /// In ru, this message translates to:
  /// **'Не указано'**
  String get notSet;

  /// No description provided for @settings.
  ///
  /// In ru, this message translates to:
  /// **'Настройки'**
  String get settings;

  /// No description provided for @language.
  ///
  /// In ru, this message translates to:
  /// **'Язык'**
  String get language;

  /// No description provided for @themeSystem.
  ///
  /// In ru, this message translates to:
  /// **'Авто'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In ru, this message translates to:
  /// **'Светлая'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In ru, this message translates to:
  /// **'Тёмная'**
  String get themeDark;

  /// No description provided for @push.
  ///
  /// In ru, this message translates to:
  /// **'Уведомления'**
  String get push;

  /// No description provided for @pushOn.
  ///
  /// In ru, this message translates to:
  /// **'Включены'**
  String get pushOn;

  /// No description provided for @pushOff.
  ///
  /// In ru, this message translates to:
  /// **'Выключены'**
  String get pushOff;

  /// No description provided for @pushDenied.
  ///
  /// In ru, this message translates to:
  /// **'Запрещены в настройках устройства'**
  String get pushDenied;

  /// No description provided for @copyToken.
  ///
  /// In ru, this message translates to:
  /// **'Скопировать токен устройства'**
  String get copyToken;

  /// No description provided for @copied.
  ///
  /// In ru, this message translates to:
  /// **'Скопировано'**
  String get copied;

  /// No description provided for @signOut.
  ///
  /// In ru, this message translates to:
  /// **'Выйти'**
  String get signOut;

  /// No description provided for @signOutTitle.
  ///
  /// In ru, this message translates to:
  /// **'Выйти из аккаунта?'**
  String get signOutTitle;

  /// No description provided for @feedTitle.
  ///
  /// In ru, this message translates to:
  /// **'Куда сегодня, {name}?'**
  String feedTitle(String name);

  /// No description provided for @byDays.
  ///
  /// In ru, this message translates to:
  /// **'По дням'**
  String get byDays;

  /// No description provided for @anyDay.
  ///
  /// In ru, this message translates to:
  /// **'Все'**
  String get anyDay;

  /// No description provided for @tomorrow.
  ///
  /// In ru, this message translates to:
  /// **'Завтра'**
  String get tomorrow;

  /// No description provided for @going.
  ///
  /// In ru, this message translates to:
  /// **'Идут {count}'**
  String going(int count);

  /// No description provided for @browse.
  ///
  /// In ru, this message translates to:
  /// **'Что по душе?'**
  String get browse;

  /// No description provided for @onlyFree.
  ///
  /// In ru, this message translates to:
  /// **'Есть места'**
  String get onlyFree;

  /// No description provided for @thisWeek.
  ///
  /// In ru, this message translates to:
  /// **'На этой неделе'**
  String get thisWeek;

  /// No description provided for @found.
  ///
  /// In ru, this message translates to:
  /// **'Нашлось: {count}'**
  String found(int count);

  /// No description provided for @emptyCategory.
  ///
  /// In ru, this message translates to:
  /// **'Здесь пока пусто'**
  String get emptyCategory;

  /// No description provided for @emptyCategoryText.
  ///
  /// In ru, this message translates to:
  /// **'Станьте первым организатором'**
  String get emptyCategoryText;

  /// No description provided for @upcoming.
  ///
  /// In ru, this message translates to:
  /// **'Будущие'**
  String get upcoming;

  /// No description provided for @pastTab.
  ///
  /// In ru, this message translates to:
  /// **'Прошедшие'**
  String get pastTab;

  /// No description provided for @emptyTickets.
  ///
  /// In ru, this message translates to:
  /// **'Билетов пока нет'**
  String get emptyTickets;

  /// No description provided for @emptyTicketsText.
  ///
  /// In ru, this message translates to:
  /// **'Выберите событие в афише, и билет появится здесь'**
  String get emptyTicketsText;

  /// No description provided for @toFeed.
  ///
  /// In ru, this message translates to:
  /// **'Открыть афишу'**
  String get toFeed;

  /// No description provided for @emptyPast.
  ///
  /// In ru, this message translates to:
  /// **'Здесь появятся события, где вы побывали'**
  String get emptyPast;

  /// No description provided for @when.
  ///
  /// In ru, this message translates to:
  /// **'Когда'**
  String get when;

  /// No description provided for @where.
  ///
  /// In ru, this message translates to:
  /// **'Где'**
  String get where;

  /// No description provided for @inDays.
  ///
  /// In ru, this message translates to:
  /// **'через {count} дн.'**
  String inDays(int count);

  /// No description provided for @inHours.
  ///
  /// In ru, this message translates to:
  /// **'через {count} ч'**
  String inHours(int count);

  /// No description provided for @soon.
  ///
  /// In ru, this message translates to:
  /// **'совсем скоро'**
  String get soon;

  /// No description provided for @showTicket.
  ///
  /// In ru, this message translates to:
  /// **'Показать билет'**
  String get showTicket;

  /// No description provided for @gotTicket.
  ///
  /// In ru, this message translates to:
  /// **'Билет ваш!'**
  String get gotTicket;

  /// No description provided for @gotTicketText.
  ///
  /// In ru, this message translates to:
  /// **'Покажите его организатору на входе'**
  String get gotTicketText;

  /// No description provided for @great.
  ///
  /// In ru, this message translates to:
  /// **'Отлично'**
  String get great;

  /// No description provided for @studentCard.
  ///
  /// In ru, this message translates to:
  /// **'Студенческий'**
  String get studentCard;

  /// No description provided for @tapToFlip.
  ///
  /// In ru, this message translates to:
  /// **'Нажмите, чтобы перевернуть'**
  String get tapToFlip;

  /// No description provided for @collection.
  ///
  /// In ru, this message translates to:
  /// **'Коллекция'**
  String get collection;

  /// No description provided for @collectionText.
  ///
  /// In ru, this message translates to:
  /// **'Сходите на событие каждой категории: {count} из 6'**
  String collectionText(int count);

  /// No description provided for @appearance.
  ///
  /// In ru, this message translates to:
  /// **'Оформление'**
  String get appearance;

  /// No description provided for @account.
  ///
  /// In ru, this message translates to:
  /// **'Аккаунт'**
  String get account;

  /// No description provided for @tabSignIn.
  ///
  /// In ru, this message translates to:
  /// **'Вход'**
  String get tabSignIn;

  /// No description provided for @tabSignUp.
  ///
  /// In ru, this message translates to:
  /// **'Регистрация'**
  String get tabSignUp;

  /// No description provided for @yourName.
  ///
  /// In ru, this message translates to:
  /// **'Ваше имя'**
  String get yourName;

  /// No description provided for @story1.
  ///
  /// In ru, this message translates to:
  /// **'Кампус живёт. Присоединяйтесь'**
  String get story1;

  /// No description provided for @story2.
  ///
  /// In ru, this message translates to:
  /// **'Афиша на каждый вечер'**
  String get story2;

  /// No description provided for @story3.
  ///
  /// In ru, this message translates to:
  /// **'Билет в одно касание'**
  String get story3;

  /// No description provided for @cover.
  ///
  /// In ru, this message translates to:
  /// **'Обложка'**
  String get cover;

  /// No description provided for @dateLabel.
  ///
  /// In ru, this message translates to:
  /// **'Дата'**
  String get dateLabel;

  /// No description provided for @timeLabel.
  ///
  /// In ru, this message translates to:
  /// **'Время'**
  String get timeLabel;

  /// No description provided for @createEvent.
  ///
  /// In ru, this message translates to:
  /// **'Создать мероприятие'**
  String get createEvent;

  /// No description provided for @about.
  ///
  /// In ru, this message translates to:
  /// **'О событии'**
  String get about;

  /// No description provided for @seatsLeft.
  ///
  /// In ru, this message translates to:
  /// **'свободно мест'**
  String get seatsLeft;

  /// No description provided for @feedTitleShort.
  ///
  /// In ru, this message translates to:
  /// **'Куда сегодня?'**
  String get feedTitleShort;
}

class _L10nDelegate extends LocalizationsDelegate<L10n> {
  const _L10nDelegate();

  @override
  Future<L10n> load(Locale locale) {
    return SynchronousFuture<L10n>(lookupL10n(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'kk', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_L10nDelegate old) => false;
}

L10n lookupL10n(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return L10nEn();
    case 'kk':
      return L10nKk();
    case 'ru':
      return L10nRu();
  }

  throw FlutterError(
    'L10n.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
