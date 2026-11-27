import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:rayan_garden/app.dart';
import 'package:rayan_garden/core/network/api_client.dart';
import 'package:rayan_garden/models/service.dart';

class _FakeApi extends RgApiClient {
  @override
  Future<List<RgService>> services() async => const [
        RgService(id: 'family', fa: 'خانوادگی', en: 'Family', duration: 60),
      ];

  @override
  Future<List<RgSlot>> availability({required String date, required String service}) async => const [];

  @override
  Future<Map<String, dynamic>> book({
    required String service,
    required String date,
    required String time,
    required String name,
    required String phone,
    String notes = '',
    required String lang,
    required int elapsed,
  }) async => {'ok': true};

  @override
  Future<Map<String, dynamic>> track({required String ref, required String phone}) async => {'ok': true};
}

void main() {
  testWidgets('Rayan Garden shows the redesigned home shell', (tester) async {
    await tester.pumpWidget(RayanGardenApp(api: _FakeApi()));
    await tester.pumpAndSettle();
    expect(find.text('رایان گاردن'), findsOneWidget);
    expect(find.text('رزرو آنلاین'), findsWidgets);
    expect(find.text('پیگیری'), findsOneWidget);

    await tester.drag(find.byType(ListView).first, const Offset(0, -500));
    await tester.pumpAndSettle();
    await tester.tap(find.text('باشگاه VIP رایان گاردن'));
    await tester.pumpAndSettle();
    expect(find.text('تجربه‌ای خاص‌تر در رایان گاردن'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();

    await tester.tap(find.text('خدمات').first);
    await tester.pumpAndSettle();
    expect(find.text('خدمات رایان گاردن'), findsOneWidget);
  });
}
