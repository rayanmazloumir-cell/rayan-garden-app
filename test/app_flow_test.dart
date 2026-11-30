import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rayan_garden/app.dart';
import 'package:rayan_garden/core/app_controller.dart';
import 'package:rayan_garden/core/jalali.dart';
import 'package:rayan_garden/data/api.dart';
import 'fakes.dart';

Future<AppController> pumpApp(WidgetTester t, FakeApi api) async {
  await t.binding.setSurfaceSize(const Size(420, 900));
  addTearDown(() => t.binding.setSurfaceSize(null));
  final app = AppController();
  await t.pumpWidget(RayanApp(api: api, controller: app));
  await t.pumpAndSettle();
  return app;
}

Future<void> tapKey(WidgetTester t, String key) async {
  final f = find.byKey(Key(key));
  expect(f, findsOneWidget, reason: 'widget with key $key');
  await t.ensureVisible(f);
  await t.pumpAndSettle();
  await t.tap(f);
  await t.pumpAndSettle();
}

void main() {
  testWidgets('app opens on the home page with brand, hero and CTAs', (t) async {
    await pumpApp(t, FakeApi());
    expect(find.textContaining('باغی میان جنگل'), findsWidgets);
    expect(find.byKey(const Key('hero-book')), findsOneWidget);
    expect(find.byKey(const Key('hero-services')), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('language toggle switches between Persian and English', (t) async {
    final app = await pumpApp(t, FakeApi());
    expect(app.isFa, isTrue);
    await tapKey(t, 'lang-toggle');
    expect(app.isFa, isFalse);
    expect(find.textContaining('A garden in the forest'), findsWidgets);
    await tapKey(t, 'lang-toggle');
    expect(app.isFa, isTrue);
  });

  testWidgets('hero "services" button opens the services tab', (t) async {
    final app = await pumpApp(t, FakeApi());
    await tapKey(t, 'hero-services');
    expect(app.tab, 1);
    expect(find.byKey(const Key('svc-book-wedding')), findsOneWidget);
  });

  testWidgets('hero "book" button opens the booking tab', (t) async {
    final app = await pumpApp(t, FakeApi());
    await tapKey(t, 'hero-book');
    expect(app.tab, 2);
    expect(find.byKey(const Key('svc-pick-wedding')), findsOneWidget);
  });

  testWidgets('a service card starts booking with that service already chosen', (t) async {
    final app = await pumpApp(t, FakeApi());
    app.goTab(1);
    await t.pumpAndSettle();
    await tapKey(t, 'svc-book-wedding');
    expect(app.tab, 2);
    expect(find.text('انتخاب روز و ساعت'), findsOneWidget);
  });

  testWidgets('services retry calls the API again', (t) async {
    final api = FakeApi(failServicesTimes: 1);
    final app = await pumpApp(t, api);
    app.goTab(1);
    await t.pumpAndSettle();
    expect(api.servicesCalls, 1);
    expect(find.byKey(const Key('retry')), findsOneWidget);
    await tapKey(t, 'retry');
    expect(api.servicesCalls, 2);
    expect(find.byKey(const Key('svc-book-wedding')), findsOneWidget);
  });

  testWidgets('VIP card opens, back works, and VIP start goes to booking', (t) async {
    final app = await pumpApp(t, FakeApi());
    await tapKey(t, 'vip-card');
    expect(find.byKey(const Key('vip-start')), findsOneWidget);
    await tapKey(t, 'vip-back');
    expect(find.byKey(const Key('vip-start')), findsNothing);
    expect(find.byKey(const Key('vip-card')), findsOneWidget);
    await tapKey(t, 'vip-card');
    await tapKey(t, 'vip-start');
    expect(find.byKey(const Key('vip-start')), findsNothing);
    expect(app.tab, 2);
    expect(find.byKey(const Key('svc-pick-wedding')), findsOneWidget);
  });

  testWidgets('choosing a day loads free times from the API (busy ones hidden)', (t) async {
    final api = FakeApi();
    final app = await pumpApp(t, api);
    app.startBooking(serviceId: 'wedding');
    await t.pumpAndSettle();
    await tapKey(t, 'day-${isoDate(DateTime.now())}');
    expect(api.slotsCalls, 1);
    expect(find.byKey(const Key('slot-10:00')), findsOneWidget);
    expect(find.byKey(const Key('slot-11:00')), findsOneWidget);
    expect(find.byKey(const Key('slot-10:30')), findsNothing);
  });

  testWidgets('full booking: submit locks, only one request, tracking code shown, tracking works', (t) async {
    final api = FakeApi();
    final gate = Completer<BookingResult>();
    api.bookGate = gate;
    final app = await pumpApp(t, api);
    app.startBooking(serviceId: 'wedding');
    await t.pumpAndSettle();
    await tapKey(t, 'day-${isoDate(DateTime.now())}');
    await tapKey(t, 'slot-10:00');
    await tapKey(t, 'next');
    await t.enterText(find.byKey(const Key('name')), 'علی رضایی');
    await t.enterText(find.byKey(const Key('phone')), '09123456789');
    await t.pumpAndSettle();
    await tapKey(t, 'next');
    final submit = find.byKey(const Key('submit'));
    expect(submit, findsOneWidget);
    await t.ensureVisible(submit);
    await t.pumpAndSettle();
    await t.tap(submit);
    await t.pump();
    expect(t.widget<FilledButton>(submit).onPressed, isNull, reason: 'button must lock while sending');
    await t.tap(submit, warnIfMissed: false);
    await t.pump();
    expect(api.bookCalls, 1);
    gate.complete(const BookingResult(ref: 'AB12CD', status: 'pending'));
    await t.pumpAndSettle();
    expect(t.widget<SelectableText>(find.byKey(const Key('ref-code'))).data, 'AB12CD');
    await tapKey(t, 'done-track');
    expect(app.tab, 3);
    expect(api.trackCalls, 1);
    expect(find.text('تأیید شده'), findsOneWidget);
  });

  testWidgets('tracking shows a clear error when the booking is not found', (t) async {
    final api = FakeApi();
    api.trackError = const ApiException(ApiErrorKind.notFound);
    final app = await pumpApp(t, api);
    app.goTab(3);
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const Key('track-ref')), 'ab12cd');
    await t.enterText(find.byKey(const Key('track-phone')), '09123456789');
    await tapKey(t, 'track-submit');
    expect(api.trackCalls, 1);
    expect(find.textContaining('پیدا نشد'), findsOneWidget);
  });

  testWidgets('taken time shows a message and returns to time selection', (t) async {
    final api = FakeApi();
    api.bookError = const ApiException(ApiErrorKind.taken);
    final app = await pumpApp(t, api);
    app.startBooking(serviceId: 'wedding');
    await t.pumpAndSettle();
    await tapKey(t, 'day-${isoDate(DateTime.now())}');
    await tapKey(t, 'slot-10:00');
    await tapKey(t, 'next');
    await t.enterText(find.byKey(const Key('name')), 'علی رضایی');
    await t.enterText(find.byKey(const Key('phone')), '09123456789');
    await t.pumpAndSettle();
    await tapKey(t, 'next');
    await tapKey(t, 'submit');
    expect(api.bookCalls, 1);
    expect(find.textContaining('همین حالا رزرو شد'), findsOneWidget);
    expect(find.text('انتخاب روز و ساعت'), findsOneWidget);
  });

  testWidgets('lost connection while sending warns that the request may have arrived and lets the user retry', (t) async {
    final api = FakeApi();
    api.bookError = const ApiException(ApiErrorKind.network);
    final app = await pumpApp(t, api);
    app.startBooking(serviceId: 'wedding');
    await t.pumpAndSettle();
    await tapKey(t, 'day-${isoDate(DateTime.now())}');
    await tapKey(t, 'slot-10:00');
    await tapKey(t, 'next');
    await t.enterText(find.byKey(const Key('name')), 'علی رضایی');
    await t.enterText(find.byKey(const Key('phone')), '09123456789');
    await t.pumpAndSettle();
    await tapKey(t, 'next');
    await tapKey(t, 'submit');
    expect(api.bookCalls, 1, reason: 'no automatic retry');
    expect(find.textContaining('ممکن است درخواست ثبت شده باشد'), findsOneWidget);
    expect(t.widget<FilledButton>(find.byKey(const Key('submit'))).onPressed, isNotNull);
  });

  Future<void> fillDetails(WidgetTester t, {String phone = '09123456789'}) async {
    await t.enterText(find.byKey(const Key('name')), 'علی رضایی');
    await t.enterText(find.byKey(const Key('phone')), phone);
    await t.pumpAndSettle();
  }

  testWidgets('gallery photo opens a zoom viewer and back closes it', (t) async {
    await pumpApp(t, FakeApi());
    await tapKey(t, 'gal-palms-left.jpg');
    expect(find.byType(InteractiveViewer), findsOneWidget);
    await t.pageBack();
    await t.pumpAndSettle();
    expect(find.byType(InteractiveViewer), findsNothing);
  });

  testWidgets('"all services" and the cafe button work', (t) async {
    final app = await pumpApp(t, FakeApi());
    await tapKey(t, 'home-all-services');
    expect(app.tab, 1);
    app.goTab(0);
    await t.pumpAndSettle();
    await tapKey(t, 'cafe-book');
    expect(app.tab, 2);
    expect(find.text('انتخاب روز و ساعت'), findsOneWidget);
  });

  testWidgets('home service cards come from the API and start booking with that service', (t) async {
    final app = await pumpApp(t, FakeApi());
    await tapKey(t, 'home-svc-wedding');
    expect(app.tab, 2);
    expect(find.text('انتخاب روز و ساعت'), findsOneWidget);
  });

  testWidgets('booking steps go back/forward and validate name and phone', (t) async {
    final app = await pumpApp(t, FakeApi());
    app.startBooking(serviceId: 'wedding');
    await t.pumpAndSettle();
    expect(find.text('انتخاب روز و ساعت'), findsOneWidget);
    await tapKey(t, 'back');
    expect(find.byKey(const Key('svc-pick-wedding')), findsOneWidget);
    await tapKey(t, 'next');
    await tapKey(t, 'day-${isoDate(DateTime.now())}');
    await tapKey(t, 'slot-10:00');
    await tapKey(t, 'next');
    await tapKey(t, 'next');
    expect(find.text('نام را وارد کنید.'), findsOneWidget);
    expect(find.byKey(const Key('submit')), findsNothing);
    await fillDetails(t, phone: '123');
    await tapKey(t, 'next');
    expect(find.textContaining('معتبر وارد کنید'), findsOneWidget);
    expect(find.byKey(const Key('submit')), findsNothing);
    await fillDetails(t);
    await tapKey(t, 'next');
    expect(find.byKey(const Key('submit')), findsOneWidget);
  });

  testWidgets('VIP booking marks the notes and "new booking" starts over', (t) async {
    final api = FakeApi();
    final app = await pumpApp(t, api);
    app.startBooking(serviceId: 'wedding', vip: true);
    await t.pumpAndSettle();
    await tapKey(t, 'day-${isoDate(DateTime.now())}');
    await tapKey(t, 'slot-10:00');
    await tapKey(t, 'next');
    expect(t.widget<TextField>(find.byKey(const Key('notes'))).controller!.text, startsWith('درخواست VIP'));
    await fillDetails(t);
    await tapKey(t, 'next');
    await tapKey(t, 'submit');
    expect(api.bookCalls, 1);
    expect(t.widget<SelectableText>(find.byKey(const Key('ref-code'))).data, 'AB12CD');
    await tapKey(t, 'done-new');
    expect(find.byKey(const Key('svc-pick-wedding')), findsOneWidget);
  });

  testWidgets('call and website buttons do not crash (snackbar when the link cannot open)', (t) async {
    // The real url_launcher plugin does not exist in `flutter test`: its platform-channel reply is
    // never delivered inside the fake-async test zone, so the app waits forever and no snackbar
    // appears. Answer the channel like a phone that cannot open the link ("false") and record
    // which links the app tried to open.
    final launched = <String>[];
    const channel = MethodChannel('plugins.flutter.io/url_launcher');
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (call) async {
      final args = call.arguments;
      if (args is Map && args['url'] is String) launched.add(args['url'] as String);
      return false;
    });
    addTearDown(() => t.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, null));

    final app = await pumpApp(t, FakeApi());
    app.goTab(4);
    await t.pumpAndSettle();
    await tapKey(t, 'c-call');
    expect(launched, ['tel:09126605578']);
    expect(find.text('باز کردن ممکن نشد.'), findsOneWidget);
    await tapKey(t, 'about-site');
    expect(launched.last, 'https://rayangarden.com');
    expect(find.byKey(const Key('about-site')), findsOneWidget);
  });
}
