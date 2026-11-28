/// Gregorian <-> Jalali (Persian) conversion. Same algorithm as api/lib.php on the server.

List<int> gToJ(int gy, int gm, int gd) {
  const g = [0, 31, 59, 90, 120, 151, 181, 212, 243, 273, 304, 334];
  final gy2 = gm > 2 ? gy + 1 : gy;
  var days = 355666 + 365 * gy + (gy2 + 3) ~/ 4 - (gy2 + 99) ~/ 100 + (gy2 + 399) ~/ 400 + gd + g[gm - 1];
  var jy = -1595 + 33 * (days ~/ 12053);
  days %= 12053;
  jy += 4 * (days ~/ 1461);
  days %= 1461;
  if (days > 365) {
    jy += (days - 1) ~/ 365;
    days = (days - 1) % 365;
  }
  final jm = days < 186 ? 1 + days ~/ 31 : 7 + (days - 186) ~/ 30;
  final jd = 1 + (days < 186 ? days % 31 : (days - 186) % 30);
  return [jy, jm, jd];
}

List<int> jToG(int jy, int jm, int jd) {
  final y = jy + 1595;
  var days = -355668 + 365 * y + (y ~/ 33) * 8 + (y % 33 + 3) ~/ 4 + jd + (jm < 7 ? (jm - 1) * 31 : (jm - 7) * 30 + 186);
  var gy = 400 * (days ~/ 146097);
  days %= 146097;
  if (days > 36524) {
    days -= 1;
    gy += 100 * (days ~/ 36524);
    days %= 36524;
    if (days >= 365) days += 1;
  }
  gy += 4 * (days ~/ 1461);
  days %= 1461;
  if (days > 365) {
    gy += (days - 1) ~/ 365;
    days = (days - 1) % 365;
  }
  var gd = days + 1;
  final leap = (gy % 4 == 0 && gy % 100 != 0) || gy % 400 == 0;
  final sal = [0, 31, leap ? 29 : 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31];
  var gm = 0;
  while (gm < 13 && gd > sal[gm]) {
    gd -= sal[gm];
    gm++;
  }
  return [gy, gm, gd];
}

int jMonthLength(int jy, int jm) {
  if (jm <= 6) return 31;
  if (jm <= 11) return 30;
  final g = jToG(jy, 12, 30);
  final back = gToJ(g[0], g[1], g[2]);
  return (back[0] == jy && back[1] == 12 && back[2] == 30) ? 30 : 29;
}

const jMonthsFa = ['فروردین', 'اردیبهشت', 'خرداد', 'تیر', 'مرداد', 'شهریور', 'مهر', 'آبان', 'آذر', 'دی', 'بهمن', 'اسفند'];
const jMonthsEn = ['Farvardin', 'Ordibehesht', 'Khordad', 'Tir', 'Mordad', 'Shahrivar', 'Mehr', 'Aban', 'Azar', 'Dey', 'Bahman', 'Esfand'];
const jWeekdaysFa = ['ش', 'ی', 'د', 'س', 'چ', 'پ', 'ج'];
const jWeekdaysEn = ['Sat', 'Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri'];

String isoDate(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

bool sameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

String jalaliText(DateTime d) {
  final j = gToJ(d.year, d.month, d.day);
  return '${j[0]}/${j[1].toString().padLeft(2, '0')}/${j[2].toString().padLeft(2, '0')}';
}

const _faDigits = ['۰', '۱', '۲', '۳', '۴', '۵', '۶', '۷', '۸', '۹'];

/// Show digits as Persian digits when [fa] is true.
String digits(String s, bool fa) {
  if (!fa) return s;
  final b = StringBuffer();
  for (final ch in s.split('')) {
    final i = '0123456789'.indexOf(ch);
    b.write(i >= 0 ? _faDigits[i] : ch);
  }
  return b.toString();
}

/// Persian / Arabic-Indic digits -> ASCII digits.
String toLatinDigits(String s) {
  const fa = '۰۱۲۳۴۵۶۷۸۹';
  const ar = '٠١٢٣٤٥٦٧٨٩';
  final b = StringBuffer();
  for (final ch in s.split('')) {
    var i = fa.indexOf(ch);
    if (i < 0) i = ar.indexOf(ch);
    b.write(i >= 0 ? '$i' : ch);
  }
  return b.toString();
}

/// Mobile number -> "09xxxxxxxxx" or null if it is not a valid Iranian mobile.
String? normalizePhone(String raw) {
  var s = toLatinDigits(raw).replaceAll(RegExp(r'\D'), '');
  if (s.startsWith('0098')) {
    s = s.substring(4);
  } else if (s.startsWith('98')) {
    s = s.substring(2);
  }
  if (s.length == 10 && s.startsWith('9')) s = '0$s';
  return RegExp(r'^09\d{9}$').hasMatch(s) ? s : null;
}
