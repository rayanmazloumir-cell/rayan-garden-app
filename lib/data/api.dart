import 'dart:convert';
import 'package:http/http.dart' as http;

enum ApiErrorKind { network, taken, rate, invalid, conflict, notFound, server }

class ApiException implements Exception {
  const ApiException(this.kind);
  final ApiErrorKind kind;
  @override
  String toString() => 'ApiException($kind)';
}

class Service {
  const Service({required this.id, required this.fa, required this.en, this.hintFa = '', this.hintEn = '', this.dur = 60, this.price = 0, this.deposit = 0});
  final String id, fa, en, hintFa, hintEn;
  final int dur, price, deposit;

  factory Service.fromJson(Map<String, dynamic> j) => Service(
        id: '${j['id']}',
        fa: '${j['fa'] ?? j['id']}',
        en: '${j['en'] ?? j['id']}',
        hintFa: '${j['hint_fa'] ?? ''}',
        hintEn: '${j['hint_en'] ?? ''}',
        dur: (j['dur'] as num?)?.toInt() ?? 60,
        price: (j['price'] as num?)?.toInt() ?? 0,
        deposit: (j['deposit'] as num?)?.toInt() ?? 0,
      );
}

class Slot {
  const Slot(this.time, this.free);
  final String time;
  final bool free;
}

class BookingResult {
  const BookingResult({required this.ref, required this.status, this.deposit = 0, this.payUrl});
  final String ref, status;
  final int deposit;
  final String? payUrl;
}

class TrackResult {
  const TrackResult({required this.ref, required this.serviceFa, required this.serviceEn, required this.date, required this.jdate, required this.start, required this.end, required this.status, this.depositAmount = 0, this.bookingType = 'standard', this.vipDetails});
  final String ref, serviceFa, serviceEn, date, jdate, start, end, status;
  final int depositAmount;
  final String bookingType;
  final Map<String, dynamic>? vipDetails;
}

/// The only way the app talks to the website. Production uses [HttpApi]; tests use a fake.
abstract class Api {
  Future<List<Service>> services();
  Future<List<Slot>> slots(String date, String serviceId);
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
  });
  Future<TrackResult> track(String ref, String phone);
}

class HttpApi implements Api {
  HttpApi({http.Client? client, this.base = 'https://rayangarden.com/api'}) : _client = client ?? http.Client();
  final http.Client _client;
  final String base;

  // A normal browser-style User-Agent: some hosting firewalls answer 403 to the bare default "Dart/x.y" agent.
  static const _headers = {
    'User-Agent': 'Mozilla/5.0 (Linux; Android 14) RayanGardenApp/1.3.0',
    'Accept': 'application/json',
  };

  Future<Map<String, dynamic>> _send(Future<http.Response> Function() call) async {
    http.Response r;
    try {
      r = await call().timeout(const Duration(seconds: 20));
    } catch (_) {
      throw const ApiException(ApiErrorKind.network);
    }
    Map<String, dynamic>? j;
    try {
      final d = jsonDecode(utf8.decode(r.bodyBytes));
      if (d is Map<String, dynamic>) j = d;
    } catch (_) {}
    if (r.statusCode == 200 && j != null && j['ok'] == true) return j;
    final e = j == null ? null : j['error'];
    if (e == 'idempotency_conflict') throw const ApiException(ApiErrorKind.conflict);
    if (r.statusCode == 409 || e == 'taken') throw const ApiException(ApiErrorKind.taken);
    if (r.statusCode == 429 || e == 'rate') throw const ApiException(ApiErrorKind.rate);
    if (r.statusCode == 404 || e == 'notfound') throw const ApiException(ApiErrorKind.notFound);
    if (r.statusCode == 400 || e == 'bad') throw const ApiException(ApiErrorKind.invalid);
    throw const ApiException(ApiErrorKind.server);
  }

  @override
  Future<List<Service>> services() async {
    final j = await _send(() => _client.get(Uri.parse('$base/services.php'), headers: _headers));
    final list = j['services'];
    if (list is! List) throw const ApiException(ApiErrorKind.server);
    return list.whereType<Map<String, dynamic>>().map(Service.fromJson).toList();
  }

  @override
  Future<List<Slot>> slots(String date, String serviceId) async {
    final uri = Uri.parse('$base/availability.php').replace(queryParameters: {'date': date, 'service': serviceId});
    final j = await _send(() => _client.get(uri, headers: _headers));
    final list = j['slots'];
    if (list is! List) throw const ApiException(ApiErrorKind.server);
    final out = <Slot>[];
    for (final s in list) {
      if (s is Map) {
        out.add(Slot('${s['t']}', s['free'] == true));
      } else if (s is String) {
        out.add(Slot(s, true));
      }
    }
    return out;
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
  }) async {
    final body = jsonEncode({
      'service': service, 'date': date, 'time': time, 'name': name, 'phone': phone,
      'notes': notes, 'lang': lang, 'website': '', 'elapsed': elapsedMs,
      'idempotency_key': idempotencyKey, 'booking_type': bookingType, 'vip_details': vipDetails,
    });
    final j = await _send(() => _client.post(Uri.parse('$base/book.php'), headers: {..._headers, 'Content-Type': 'application/json'}, body: body));
    final pay = j['pay_url'];
    return BookingResult(
      ref: '${j['ref']}',
      status: '${j['status'] ?? 'pending'}',
      deposit: (j['deposit'] as num?)?.toInt() ?? 0,
      payUrl: pay is String && pay.isNotEmpty ? pay : null,
    );
  }

  @override
  Future<TrackResult> track(String ref, String phone) async {
    final body = jsonEncode({'ref': ref, 'phone': phone});
    final j = await _send(() => _client.post(Uri.parse('$base/track.php'), headers: {..._headers, 'Content-Type': 'application/json'}, body: body));
    final svc = j['service'] is Map ? j['service'] as Map : const {};
    return TrackResult(
      ref: '${j['ref']}',
      serviceFa: '${svc['fa'] ?? ''}',
      serviceEn: '${svc['en'] ?? ''}',
      date: '${j['date'] ?? ''}',
      jdate: '${j['jdate'] ?? ''}',
      start: '${j['start'] ?? ''}',
      end: '${j['end'] ?? ''}',
      status: '${j['status'] ?? ''}',
      depositAmount: (j['deposit_amount'] as num?)?.toInt() ?? 0,
      bookingType: '${j['booking_type'] ?? 'standard'}',
      vipDetails: j['vip_details'] is Map ? Map<String, dynamic>.from(j['vip_details'] as Map) : null,
    );
  }
}
