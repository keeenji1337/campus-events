// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'l10n.dart';

// ignore_for_file: type=lint

/// The translations for Kazakh (`kk`).
class L10nKk extends L10n {
  L10nKk([String locale = 'kk']) : super(locale);

  @override
  String get start => 'Бастау';

  @override
  String get tabEvents => 'Афиша';

  @override
  String get tabMy => 'Билеттер';

  @override
  String get tabWeather => 'Ауа райы';

  @override
  String get tabProfile => 'Профиль';

  @override
  String get signIn => 'Кіру';

  @override
  String get signUp => 'Тіркелу';

  @override
  String get signInTitle => 'Қайта келдіңіз';

  @override
  String get signUpTitle => 'Танысайық';

  @override
  String get name => 'Аты';

  @override
  String get email => 'Электрондық пошта';

  @override
  String get password => 'Құпиясөз';

  @override
  String get needField => 'Өрісті толтырыңыз';

  @override
  String get needEmail => 'Дұрыс пошта енгізіңіз';

  @override
  String get needPassword => 'Кемінде 6 таңба';

  @override
  String get needTitle => '3-тен 100 таңбаға дейін';

  @override
  String needCapacity(int min) {
    return '$min-ден 1000-ға дейінгі сан';
  }

  @override
  String get search => 'Іс-шара іздеу';

  @override
  String get all => 'Барлығы';

  @override
  String get catIt => 'IT';

  @override
  String get catScience => 'Ғылым';

  @override
  String get catSport => 'Спорт';

  @override
  String get catArt => 'Шығармашылық';

  @override
  String get catCareer => 'Мансап';

  @override
  String get catOther => 'Басқа';

  @override
  String seats(int free, int total) {
    return 'Бос орын: $free / $total';
  }

  @override
  String get full => 'Орын жоқ';

  @override
  String get joined => 'Сіз жазылдыңыз';

  @override
  String get past => 'Аяқталды';

  @override
  String get join => 'Жазылу';

  @override
  String get leave => 'Жазылудан бас тарту';

  @override
  String get joinedMsg => 'Іс-шараға жазылдыңыз';

  @override
  String get leftMsg => 'Жазылу тоқтатылды';

  @override
  String get newEvent => 'Жаңа іс-шара';

  @override
  String get editEvent => 'Іс-шараны өзгерту';

  @override
  String get title => 'Атауы';

  @override
  String get description => 'Сипаттама';

  @override
  String get category => 'Санат';

  @override
  String get place => 'Өтетін орны';

  @override
  String get capacity => 'Орын саны';

  @override
  String get save => 'Сақтау';

  @override
  String get delete => 'Жою';

  @override
  String get cancel => 'Болдырмау';

  @override
  String get edit => 'Өзгерту';

  @override
  String get deleteTitle => 'Іс-шараны жою керек пе?';

  @override
  String get deleteText => 'Қатысушылардың жазбалары да жойылады.';

  @override
  String get savedMsg => 'Сақталды';

  @override
  String get deletedMsg => 'Іс-шара жойылды';

  @override
  String get organizer => 'Ұйымдастырушы';

  @override
  String participants(int count) {
    return 'Қатысушылар: $count';
  }

  @override
  String get noParticipants => 'Әзірге ешкім жазылған жоқ';

  @override
  String get emptyEvents => 'Әзірге іс-шара жоқ';

  @override
  String get emptyEventsText => 'Біріншісін құрыңыз немесе үлгілерді қосыңыз';

  @override
  String get addSamples => 'Үлгілерді қосу';

  @override
  String get emptySearch => 'Ештеңе табылмады';

  @override
  String get emptySearchText => 'Сұрауды немесе сүзгіні өзгертіңіз';

  @override
  String get reset => 'Тазарту';

  @override
  String get segCreated => 'Ұйымдастырамын';

  @override
  String get gone => 'Іс-шара қолжетімсіз';

  @override
  String get retry => 'Қайталау';

  @override
  String get errorTitle => 'Бірдеңе дұрыс болмады';

  @override
  String get errNetwork => 'Интернет байланысы жоқ';

  @override
  String get errTimeout => 'Сервер тым ұзақ жауап беруде';

  @override
  String get errPermission => 'Бұл әрекетке құқық жеткіліксіз';

  @override
  String get errNotFound => 'Деректер табылмады';

  @override
  String get errCredentials => 'Пошта немесе құпиясөз қате';

  @override
  String get errEmailInUse => 'Бұл пошта тіркелген';

  @override
  String get errTooMany => 'Әрекет тым көп, күте тұрыңыз';

  @override
  String get errServer => 'Сервер қатесі, кейінірек көріңіз';

  @override
  String get errUnknown => 'Белгісіз қате';

  @override
  String get cityHint => 'Қала атауы';

  @override
  String get emptyCity => 'Қала табылмады';

  @override
  String get emptyForecast => 'Болжам деректері жоқ';

  @override
  String get wClear => 'Ашық';

  @override
  String get wCloudy => 'Бұлтты';

  @override
  String get wFog => 'Тұман';

  @override
  String get wRain => 'Жаңбыр';

  @override
  String get wSnow => 'Қар';

  @override
  String get wStorm => 'Найзағай';

  @override
  String rain(int value) {
    return 'Жауын-шашын $value%';
  }

  @override
  String wind(int value) {
    return 'Жел $value км/сағ';
  }

  @override
  String get today => 'Бүгін';

  @override
  String get forecastDay => 'Іс-шара күнінің болжамы';

  @override
  String myEventsDay(int count) {
    return 'Сіздің іс-шараларыңыз: $count';
  }

  @override
  String get faculty => 'Факультет';

  @override
  String get group => 'Топ';

  @override
  String get editProfile => 'Профильді өңдеу';

  @override
  String get notSet => 'Көрсетілмеген';

  @override
  String get settings => 'Баптаулар';

  @override
  String get language => 'Тіл';

  @override
  String get themeSystem => 'Авто';

  @override
  String get themeLight => 'Жарық';

  @override
  String get themeDark => 'Қараңғы';

  @override
  String get push => 'Хабарландырулар';

  @override
  String get pushOn => 'Қосулы';

  @override
  String get pushOff => 'Өшірулі';

  @override
  String get pushDenied => 'Құрылғы баптауларында тыйым салынған';

  @override
  String get copyToken => 'Құрылғы токенін көшіру';

  @override
  String get copied => 'Көшірілді';

  @override
  String get signOut => 'Шығу';

  @override
  String get signOutTitle => 'Аккаунттан шығу керек пе?';

  @override
  String feedTitle(String name) {
    return 'Бүгін қайда, $name?';
  }

  @override
  String get byDays => 'Күндер бойынша';

  @override
  String get anyDay => 'Бәрі';

  @override
  String get tomorrow => 'Ертең';

  @override
  String going(int count) {
    return '$count қатысады';
  }

  @override
  String get browse => 'Не ұнайды?';

  @override
  String get onlyFree => 'Орын бар';

  @override
  String get thisWeek => 'Осы аптада';

  @override
  String found(int count) {
    return 'Табылды: $count';
  }

  @override
  String get emptyCategory => 'Мұнда әзірге бос';

  @override
  String get emptyCategoryText => 'Бірінші ұйымдастырушы болыңыз';

  @override
  String get upcoming => 'Алдағы';

  @override
  String get pastTab => 'Өткен';

  @override
  String get emptyTickets => 'Әзірге билет жоқ';

  @override
  String get emptyTicketsText =>
      'Афишадан іс-шара таңдаңыз, билет осында шығады';

  @override
  String get toFeed => 'Афишаны ашу';

  @override
  String get emptyPast => 'Сіз болған іс-шаралар осында шығады';

  @override
  String get when => 'Қашан';

  @override
  String get where => 'Қайда';

  @override
  String inDays(int count) {
    return '$count күннен кейін';
  }

  @override
  String inHours(int count) {
    return '$count сағаттан кейін';
  }

  @override
  String get soon => 'жақында';

  @override
  String get showTicket => 'Билетті көрсету';

  @override
  String get gotTicket => 'Билет сіздікі!';

  @override
  String get gotTicketText => 'Кіреберісте ұйымдастырушыға көрсетіңіз';

  @override
  String get great => 'Керемет';

  @override
  String get studentCard => 'Студент билеті';

  @override
  String get tapToFlip => 'Аудару үшін басыңыз';

  @override
  String get collection => 'Топтама';

  @override
  String collectionText(int count) {
    return 'Әр санаттағы іс-шараға қатысыңыз: $count / 6';
  }

  @override
  String get appearance => 'Безендіру';

  @override
  String get account => 'Аккаунт';

  @override
  String get tabSignIn => 'Кіру';

  @override
  String get tabSignUp => 'Тіркелу';

  @override
  String get yourName => 'Сіздің атыңыз';

  @override
  String get story1 => 'Кампус өмірге толы. Қосылыңыз';

  @override
  String get story2 => 'Әр кешке арналған афиша';

  @override
  String get story3 => 'Билет бір түртумен';

  @override
  String get cover => 'Мұқаба';

  @override
  String get dateLabel => 'Күні';

  @override
  String get timeLabel => 'Уақыты';

  @override
  String get createEvent => 'Іс-шара құру';

  @override
  String get about => 'Іс-шара туралы';

  @override
  String get seatsLeft => 'бос орын';

  @override
  String get feedTitleShort => 'Бүгін қайда?';
}
