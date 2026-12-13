import 'package:flutter/widgets.dart';                   // цвета и значки
import 'package:lucide_icons_flutter/lucide_icons.dart'; // набор значков Lucide
import '../l10n/l10n.dart';                              // переводы
import '../models/event.dart';                           // категории мероприятий

extension CategoryStyle on EventCategory {             // внешний вид категории
  IconData get icon => switch (this) {                 // значок категории
    EventCategory.it => LucideIcons.codeXml,           // IT — код
    EventCategory.science => LucideIcons.flaskConical, // наука — колба
    EventCategory.sport => LucideIcons.volleyball,     // спорт — мяч
    EventCategory.art => LucideIcons.palette,          // творчество — палитра
    EventCategory.career => LucideIcons.briefcase,     // карьера — портфель
    EventCategory.other => LucideIcons.partyPopper,    // другое — хлопушка
  };                                                   // конец выбора

  Color get color => switch (this) {                  // цвет категории
    EventCategory.it => const Color(0xFF6C8CFF),      // синий
    EventCategory.science => const Color(0xFF2CC3A0), // мятный
    EventCategory.sport => const Color(0xFFFF8A4C),   // оранжевый
    EventCategory.art => const Color(0xFFF2588A),     // розовый
    EventCategory.career => const Color(0xFFE3B341),  // золотой
    EventCategory.other => const Color(0xFFA98BF5),   // сиреневый
  };                                                  // конец выбора

  String label(L10n t) => switch (this) {  // название на языке пользователя
    EventCategory.it => t.catIt,           // IT
    EventCategory.science => t.catScience, // наука
    EventCategory.sport => t.catSport,     // спорт
    EventCategory.art => t.catArt,         // творчество
    EventCategory.career => t.catCareer,   // карьера
    EventCategory.other => t.catOther,     // другое
  };                                       // конец выбора
}                                          // конец расширения CategoryStyle
