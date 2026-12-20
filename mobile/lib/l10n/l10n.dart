import 'package:flutter/widgets.dart';

/// Every UI string is declared once, next to its use, in both languages:
/// `context.tr('الرئيسية', 'Home')`. A missing translation is a compile error.
extension Tr on BuildContext {
  bool get isAr => Localizations.localeOf(this).languageCode == 'ar';
  String tr(String ar, String en) => isAr ? ar : en;
}

const hijriMonthsAr = ['محرم', 'صفر', 'ربيع الأول', 'ربيع الآخر', 'جمادى الأولى', 'جمادى الآخرة', 'رجب', 'شعبان', 'رمضان', 'شوال', 'ذو القعدة', 'ذو الحجة'];
const hijriMonthsEn = ['Muharram', 'Safar', 'Rabi al-Awwal', 'Rabi al-Thani', 'Jumada al-Ula', 'Jumada al-Akhirah', 'Rajab', 'Shaban', 'Ramadan', 'Shawwal', 'Dhu al-Qadah', 'Dhu al-Hijjah'];

/// Arabic counted noun: 1 دقيقة, 2 دقيقتان, 3-10 دقائق, 11+ دقيقة.
String minutesAr(int n) => switch (n) {
      1 => 'دقيقة واحدة',
      2 => 'دقيقتان',
      _ => '$n ${n % 100 >= 3 && n % 100 <= 10 ? 'دقائق' : 'دقيقة'}',
    };
