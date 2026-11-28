import 'package:flutter_test/flutter_test.dart';
import 'package:rayan_garden/core/jalali.dart';

void main() {
  test('Gregorian -> Jalali known dates', () {
    expect(gToJ(2026, 11, 9), [1405, 8, 18]);
    expect(gToJ(2026, 3, 21), [1405, 1, 1]);
    expect(gToJ(2027, 3, 21), [1406, 1, 1]);
  });

  test('Jalali -> Gregorian known dates', () {
    expect(jToG(1405, 1, 1), [2026, 3, 21]);
    expect(jToG(1405, 8, 18), [2026, 11, 9]);
    expect(jToG(1406, 1, 1), [2027, 3, 21]);
  });

  test('round trip over 3 years', () {
    var d = DateTime(2024, 1, 1);
    for (var i = 0; i < 1100; i++) {
      final j = gToJ(d.year, d.month, d.day);
      expect(jToG(j[0], j[1], j[2]), [d.year, d.month, d.day]);
      d = DateTime(d.year, d.month, d.day + 1);
    }
  });

  test('month lengths (leap year 1403 and 1408)', () {
    expect(jMonthLength(1405, 1), 31);
    expect(jMonthLength(1405, 7), 30);
    expect(jMonthLength(1403, 12), 30);
    expect(jMonthLength(1404, 12), 29);
    expect(jMonthLength(1405, 12), 29);
    expect(jMonthLength(1408, 12), 30);
  });

  test('digits and phone normalisation', () {
    expect(digits('10:30', true), '۱۰:۳۰');
    expect(digits('10:30', false), '10:30');
    expect(toLatinDigits('۰۹۱۲۳۴۵۶۷۸۹'), '09123456789');
    expect(normalizePhone('09123456789'), '09123456789');
    expect(normalizePhone('۰۹۱۲۳۴۵۶۷۸۹'), '09123456789');
    expect(normalizePhone('+98 912 345 6789'), '09123456789');
    expect(normalizePhone('9123456789'), '09123456789');
    expect(normalizePhone('0912345'), isNull);
    expect(normalizePhone('02112345678'), isNull);
  });

  test('isoDate and sameDay', () {
    expect(isoDate(DateTime(2026, 1, 5)), '2026-01-05');
    expect(sameDay(DateTime(2026, 1, 5, 9), DateTime(2026, 1, 5, 23)), isTrue);
    expect(sameDay(DateTime(2026, 1, 5), DateTime(2026, 1, 6)), isFalse);
  });
}
