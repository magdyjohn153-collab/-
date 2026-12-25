import 'package:intl/intl.dart';

import '../core/app_store.dart';

bool get isEn => AppStore.instance.languageCode == 'en';

String get activeLocaleTag => isEn ? 'en' : 'ar';

/// Returns English text when `languageCode == 'en'`, otherwise Arabic.
String tr(String ar, String en) => isEn ? en : ar;

String formatLocalizedDate(DateTime date, {String pattern = 'yMMMd'}) {
  return DateFormat(pattern, activeLocaleTag).format(date);
}

String formatLocalizedWeekday(DateTime date) {
  return DateFormat('EEEE', activeLocaleTag).format(date);
}

String formatLocalizedMonthYear(DateTime date) {
  return DateFormat('MMMM y', activeLocaleTag).format(date);
}
