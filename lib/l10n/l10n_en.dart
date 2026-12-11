// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'l10n.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class L10nEn extends L10n {
  L10nEn([String locale = 'en']) : super(locale);

  @override
  String get start => 'Get started';

  @override
  String get tabEvents => 'Explore';

  @override
  String get tabMy => 'Tickets';

  @override
  String get tabWeather => 'Weather';

  @override
  String get tabProfile => 'Profile';

  @override
  String get signIn => 'Sign in';

  @override
  String get signUp => 'Sign up';

  @override
  String get signInTitle => 'Welcome back';

  @override
  String get signUpTitle => 'Nice to meet you';

  @override
  String get name => 'Name';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get needField => 'Fill in this field';

  @override
  String get needEmail => 'Enter a valid email';

  @override
  String get needPassword => 'At least 6 characters';

  @override
  String get needTitle => '3 to 100 characters';

  @override
  String needCapacity(int min) {
    return 'Number from $min to 1000';
  }

  @override
  String get search => 'Search events';

  @override
  String get all => 'All';

  @override
  String get catIt => 'IT';

  @override
  String get catScience => 'Science';

  @override
  String get catSport => 'Sport';

  @override
  String get catArt => 'Art';

  @override
  String get catCareer => 'Career';

  @override
  String get catOther => 'Other';

  @override
  String seats(int free, int total) {
    return '$free of $total seats left';
  }

  @override
  String get full => 'Fully booked';

  @override
  String get joined => 'You\'re going';

  @override
  String get past => 'Finished';

  @override
  String get join => 'Join';

  @override
  String get leave => 'Cancel registration';

  @override
  String get joinedMsg => 'You have joined the event';

  @override
  String get leftMsg => 'Registration cancelled';

  @override
  String get newEvent => 'New event';

  @override
  String get editEvent => 'Edit event';

  @override
  String get title => 'Title';

  @override
  String get description => 'Description';

  @override
  String get category => 'Category';

  @override
  String get place => 'Location';

  @override
  String get capacity => 'Number of seats';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get cancel => 'Cancel';

  @override
  String get edit => 'Edit';

  @override
  String get deleteTitle => 'Delete this event?';

  @override
  String get deleteText => 'Participant registrations will be deleted too.';

  @override
  String get savedMsg => 'Saved';

  @override
  String get deletedMsg => 'Event deleted';

  @override
  String get organizer => 'Organizer';

  @override
  String participants(int count) {
    return 'Participants: $count';
  }

  @override
  String get noParticipants => 'No one has joined yet';

  @override
  String get emptyEvents => 'No events yet';

  @override
  String get emptyEventsText => 'Create the first one or add samples';

  @override
  String get addSamples => 'Add samples';

  @override
  String get emptySearch => 'Nothing found';

  @override
  String get emptySearchText => 'Try another query or filter';

  @override
  String get reset => 'Reset';

  @override
  String get segCreated => 'Hosting';

  @override
  String get gone => 'Event is unavailable';

  @override
  String get retry => 'Retry';

  @override
  String get errorTitle => 'Something went wrong';

  @override
  String get errNetwork => 'No internet connection';

  @override
  String get errTimeout => 'The server is taking too long';

  @override
  String get errPermission => 'You don\'t have permission';

  @override
  String get errNotFound => 'Data not found';

  @override
  String get errCredentials => 'Wrong email or password';

  @override
  String get errEmailInUse => 'This email is already registered';

  @override
  String get errTooMany => 'Too many attempts, please wait';

  @override
  String get errServer => 'Server error, try again later';

  @override
  String get errUnknown => 'Unknown error';

  @override
  String get cityHint => 'City name';

  @override
  String get emptyCity => 'City not found';

  @override
  String get emptyForecast => 'No forecast data';

  @override
  String get wClear => 'Clear';

  @override
  String get wCloudy => 'Cloudy';

  @override
  String get wFog => 'Fog';

  @override
  String get wRain => 'Rain';

  @override
  String get wSnow => 'Snow';

  @override
  String get wStorm => 'Thunderstorm';

  @override
  String rain(int value) {
    return 'Rain $value%';
  }

  @override
  String wind(int value) {
    return 'Wind $value km/h';
  }

  @override
  String get today => 'Today';

  @override
  String get forecastDay => 'Forecast for the event day';

  @override
  String myEventsDay(int count) {
    return 'Your events: $count';
  }

  @override
  String get faculty => 'Faculty';

  @override
  String get group => 'Group';

  @override
  String get editProfile => 'Edit profile';

  @override
  String get notSet => 'Not set';

  @override
  String get settings => 'Settings';

  @override
  String get language => 'Language';

  @override
  String get themeSystem => 'Auto';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get push => 'Notifications';

  @override
  String get pushOn => 'On';

  @override
  String get pushOff => 'Off';

  @override
  String get pushDenied => 'Blocked in device settings';

  @override
  String get copyToken => 'Copy device token';

  @override
  String get copied => 'Copied';

  @override
  String get signOut => 'Sign out';

  @override
  String get signOutTitle => 'Sign out of your account?';

  @override
  String feedTitle(String name) {
    return 'Where to, $name?';
  }

  @override
  String get byDays => 'By day';

  @override
  String get anyDay => 'All';

  @override
  String get tomorrow => 'Tomorrow';

  @override
  String going(int count) {
    return '$count going';
  }

  @override
  String get browse => 'What are you into?';

  @override
  String get onlyFree => 'Seats left';

  @override
  String get thisWeek => 'This week';

  @override
  String found(int count) {
    return 'Found: $count';
  }

  @override
  String get emptyCategory => 'Nothing here yet';

  @override
  String get emptyCategoryText => 'Be the first to host';

  @override
  String get upcoming => 'Upcoming';

  @override
  String get pastTab => 'Past';

  @override
  String get emptyTickets => 'No tickets yet';

  @override
  String get emptyTicketsText =>
      'Pick an event and your ticket will show up here';

  @override
  String get toFeed => 'Browse events';

  @override
  String get emptyPast => 'Events you have been to will appear here';

  @override
  String get when => 'When';

  @override
  String get where => 'Where';

  @override
  String inDays(int count) {
    return 'in $count d';
  }

  @override
  String inHours(int count) {
    return 'in $count h';
  }

  @override
  String get soon => 'very soon';

  @override
  String get showTicket => 'Show ticket';

  @override
  String get gotTicket => 'You\'re in!';

  @override
  String get gotTicketText => 'Show it to the host at the door';

  @override
  String get great => 'Great';

  @override
  String get studentCard => 'Student ID';

  @override
  String get tapToFlip => 'Tap to flip';

  @override
  String get collection => 'Collection';

  @override
  String collectionText(int count) {
    return 'Join an event in every category: $count of 6';
  }

  @override
  String get appearance => 'Appearance';

  @override
  String get account => 'Account';

  @override
  String get tabSignIn => 'Sign in';

  @override
  String get tabSignUp => 'Sign up';

  @override
  String get yourName => 'Your name';

  @override
  String get story1 => 'Campus is alive. Jump in';

  @override
  String get story2 => 'Something on every night';

  @override
  String get story3 => 'A ticket in one tap';

  @override
  String get cover => 'Cover';

  @override
  String get dateLabel => 'Date';

  @override
  String get timeLabel => 'Time';

  @override
  String get createEvent => 'Create an event';

  @override
  String get about => 'About';

  @override
  String get seatsLeft => 'seats left';

  @override
  String get feedTitleShort => 'Where to?';
}
