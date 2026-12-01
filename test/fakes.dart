import 'dart:async';
import 'package:rayan_garden/data/api.dart';

/// In-memory stand-in for the website API (tests never touch the internet).
class FakeApi implements Api {
  FakeApi({this.failServicesTimes = 0});
  int failServicesTimes;
  int servicesCalls = 0, slotsCalls = 0, bookCalls = 0, trackCalls = 0;
  Completer<BookingResult>? bookGate;
  ApiException? bookError;
  ApiException? trackError;

  @override
  Future<List<Service>> services() async {
    servicesCalls++;
    if (servicesCalls <= failServicesTimes) throw const ApiException(ApiErrorKind.network);
    return const [
      Service(id: 'wedding', fa: 'عکاسی عروس و داماد', en: 'Bride & Groom Photography', dur: 180),
      Service(id: 'cafe', fa: 'کافه‌باغ', en: 'Garden Cafe', dur: 120),
    ];
  }

  @override
  Future<List<Slot>> slots(String date, String serviceId) async {
    slotsCalls++;
    return const [Slot('10:00', true), Slot('10:30', false), Slot('11:00', true)];
  }

  @override
  Future<BookingResult> book({
    required String service,
    required String date,
    required String time,
    required String name,
    required String phone,
    required String notes,
    required String lang,
    required int elapsedMs,
    String? idempotencyKey,
    String bookingType = 'standard',
    Map<String, dynamic>? vipDetails,
  }) {
    bookCalls++;
    final err = bookError;
    if (err != null) return Future.error(err);
    final gate = bookGate;
    if (gate != null) return gate.future;
    return Future.value(const BookingResult(ref: 'AB12CD', status: 'pending'));
  }

  @override
  Future<TrackResult> track(String ref, String phone) async {
    trackCalls++;
    final err = trackError;
    if (err != null) throw err;
    return TrackResult(ref: ref, serviceFa: 'عکاسی عروس و داماد', serviceEn: 'Wedding', date: '2026-12-01', jdate: '1405/09/10', start: '10:00', end: '13:00', status: 'confirmed');
  }
}
