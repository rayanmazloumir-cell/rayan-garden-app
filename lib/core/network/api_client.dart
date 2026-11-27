import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../models/service.dart';

class RgApiException implements Exception {
  final String code;
  const RgApiException(this.code);
  String get message => switch (code) {
        'taken' => 'این ساعت همین الان رزرو شد. لطفاً ساعت دیگری انتخاب کنید.',
        'rate' => 'تعداد درخواست‌ها زیاد است. کمی بعد دوباره امتحان کنید.',
        'notfound' => 'رزروی با این کد و شماره پیدا نشد.',
        _ => 'ارتباط با سرور برقرار نشد. لطفاً دوباره تلاش کنید.',
      };
}

class RgApiClient {
  RgApiClient({http.Client? client}) : _client = client ?? http.Client();
  final http.Client _client;
  static const base = 'https://rayangarden.com/api';

  Future<List<RgService>> services() async {
    final response = await _client.get(Uri.parse('$base/services.php'));
    final data = _decode(response);
    if (data['ok'] != true) throw RgApiException('${data['error'] ?? 'server'}');
    return (data['services'] as List<dynamic>? ?? [])
        .map((item) => RgService.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<List<RgSlot>> availability({required String date, required String service}) async {
    final uri = Uri.parse('$base/availability.php').replace(queryParameters: {
      'date': date,
      'service': service,
    });
    final data = _decode(await _client.get(uri));
    if (data['ok'] != true) throw RgApiException('${data['error'] ?? 'server'}');
    return (data['slots'] as List<dynamic>? ?? [])
        .map((item) => RgSlot.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<Map<String, dynamic>> book({
    required String service,
    required String date,
    required String time,
    required String name,
    required String phone,
    String notes = '',
    required String lang,
    required int elapsed,
  }) async {
    final data = _decode(await _client.post(
      Uri.parse('$base/book.php'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'service': service,
        'date': date,
        'time': time,
        'name': name,
        'phone': _normalizePhone(phone),
        'notes': notes,
        'lang': lang,
        'website': '',
        'elapsed': elapsed,
      }),
    ));
    if (data['ok'] != true) throw RgApiException('${data['error'] ?? 'server'}');
    return data;
  }

  Future<Map<String, dynamic>> track({required String ref, required String phone}) async {
    final data = _decode(await _client.post(
      Uri.parse('$base/track.php'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'ref': ref.trim().toUpperCase(), 'phone': _normalizePhone(phone)}),
    ));
    if (data['ok'] != true) throw RgApiException('${data['error'] ?? 'notfound'}');
    return data;
  }

  Map<String, dynamic> _decode(http.Response response) {
    try {
      final data = jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
      if (response.statusCode >= 400 && data['ok'] != true) {
        throw RgApiException('${data['error'] ?? 'server'}');
      }
      return data;
    } catch (error) {
      if (error is RgApiException) rethrow;
      throw const RgApiException('server');
    }
  }

  String _normalizePhone(String value) {
    var phone = value.replaceAll(RegExp(r'[^0-9+]'), '');
    phone = phone.replaceAll('+98', '0');
    if (phone.startsWith('98')) phone = '0${phone.substring(2)}';
    if (phone.startsWith('0098')) phone = '0${phone.substring(4)}';
    return phone;
  }
}
