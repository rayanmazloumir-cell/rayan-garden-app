import 'package:flutter_test/flutter_test.dart';
import 'package:rayan_garden/app.dart';

void main() {
  testWidgets('Rayan Garden shows the redesigned home shell', (tester) async {
    await tester.pumpWidget(const RayanGardenApp());
    expect(find.text('رایان گاردن'), findsOneWidget);
    expect(find.text('رزرو آنلاین'), findsWidgets);
    expect(find.text('پیگیری'), findsOneWidget);
  });
}
