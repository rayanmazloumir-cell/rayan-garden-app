import 'dart:async';
import 'dart:convert';
import 'dart:io' show IOException;

import 'package:http/http.dart' as http;

import '../../core/config/app_config.dart';
import 'api_exception.dart';
import 'response_parsers.dart';

/// A successfully received (2xx) and JSON-decoded response.
class ApiResponse {
  const ApiResponse({required this.json, required this.rawBody, required this.statusCode});

  final dynamic json;
  final String rawBody; // truncated, for diagnostics only
  final int statusCode;
}

/// Thin HTTP + JSON layer. It knows nothing about services or bookings.
class ApiClient {
  ApiClient({http.Client? client, String? baseUrl, Duration? timeout})
      : _client = client ?? http.Client(),
        _base = baseUrl ?? AppConfig.apiBase,
        _timeout = timeout ?? AppConfig.requestTimeout;

  // The production Nginx/WAF currently returns 403 for User-Agent values
  // containing "RayanGarden". Let package:http use its normal Dart client
  // identity instead of sending a blocked custom identifier. Server-side
  // allow-listing should be added when production access is available.
  static const String _userAgent = 'Dart/3.0 (dart:io)';
  static const Map<String, String> _getHeaders = {
    'Accept': 'application/json',
    'User-Agent': _userAgent,
  };
  static const Map<String, String> _postHeaders = {
    'Accept': 'application/json',
    'Content-Type': 'application/json; charset=utf-8',
    'User-Agent': _userAgent,
  };

  final http.Client _client;
  final String _base;
  final Duration _timeout;

  Uri _uri(String path, [Map<String, String>? query]) {
    final uri = Uri.parse('$_base$path');
    return (query == null || query.isEmpty)
        ? uri
        : uri.replace(queryParameters: query);
  }

  Future<ApiResponse> get(String path, {Map<String, String>? query}) async {
    final response = await _send(() => _client.get(
          _uri(path, query),
          headers: _getHeaders,
        ));
    return _decode(response);
  }

  Future<ApiResponse> post(String path, Map<String, dynamic> body) async {
    final response = await _send(() => _client.post(
          _uri(path),
          headers: _postHeaders,
          body: jsonEncode(body),
        ));
    return _decode(response);
  }

  Future<http.Response> _send(Future<http.Response> Function() request) async {
    try {
      return await request().timeout(_timeout);
    } on TimeoutException {
      throw const ApiException(ApiErrorKind.timeout);
    } on http.ClientException {
      throw const ApiException(ApiErrorKind.network);
    } on IOException {
      // SocketException, HandshakeException, TlsException, ...
      throw const ApiException(ApiErrorKind.network);
    }
  }

  ApiResponse _decode(http.Response response) {
    var text = utf8.decode(response.bodyBytes, allowMalformed: true);
    if (text.startsWith('﻿')) text = text.substring(1);
    final status = response.statusCode;
    final snippet = text.length > 600 ? '${text.substring(0, 600)}…' : text;

    dynamic json;
    var parsed = true;
    try {
      json = jsonDecode(text);
    } on FormatException {
      parsed = false;
    }

    if (status < 200 || status >= 300) {
      // Keep the evidence (request, response headers, body) for troubleshooting.
      // A non-JSON body (e.g. an HTML 403 page) is NOT treated as JSON.
      final message = parsed ? extractServerMessage(json) : null;
      final evidence = StringBuffer()
        ..writeln('${response.request?.method} ${response.request?.url}');
      response.headers.forEach((k, v) {
        if (k.toLowerCase() != 'set-cookie') evidence.writeln('$k: $v');
      });
      evidence
        ..writeln()
        ..write(snippet);
      throw ApiException(
        message != null ? ApiErrorKind.rejected : ApiErrorKind.server,
        serverMessage: message,
        statusCode: status,
        rawBody: evidence.toString(),
      );
    }
    if (!parsed) {
      throw ApiException(ApiErrorKind.format, statusCode: status, rawBody: snippet);
    }
    return ApiResponse(json: json, rawBody: snippet, statusCode: status);
  }

  /// Read-only connection check used by the diagnostics-only build.
  /// It sends a few plain GET requests (redirects NOT followed) and never
  /// prints cookie/token values or an unsanitized response body.
  Future<String> diagnose(String path) async {
    final base = Uri.parse('$_base$path');
    final host = base.host;
    final altHost = host.startsWith('www.') ? host.substring(4) : 'www.$host';
    final probes = <_Probe>[
      _Probe('A) app request (UA $_userAgent)', base, _getHeaders),
      _Probe('B) library default headers', base, const <String, String>{}),
      _Probe('C) Accept */* only, app UA', base,
          const {'Accept': '*/*', 'User-Agent': _userAgent}),
      _Probe('D) other host ($altHost), app headers', base.replace(host: altHost),
          _getHeaders),
    ];
    final out = StringBuffer('RayanGardenApp connection check\n');
    for (final p in probes) {
      out.writeln('\n${p.label}\n  GET ${p.uri}');
      try {
        final stopwatch = Stopwatch()..start();
        final req = http.Request('GET', p.uri)..followRedirects = false;
        req.headers.addAll(p.headers);
        final streamed = await _client.send(req).timeout(_timeout);
        final res = await http.Response.fromStream(streamed);
        stopwatch.stop();
        out.writeln('  -> HTTP ${res.statusCode}');
        out.writeln('  response_ms: ${stopwatch.elapsedMilliseconds}');
        for (final k in ['content-type', 'server', 'location', 'via']) {
          out.writeln('  $k: ${res.headers[k] ?? '-'}');
        }
        final hasCookie = res.headers.keys.any((k) => k.toLowerCase() == 'set-cookie');
        out.writeln('  set-cookie-present: $hasCookie');
        final body = utf8.decode(res.bodyBytes, allowMalformed: true);
        out.writeln('  body-type: ${_diagnosticBodyType(res.headers['content-type'], body)}');
        out.writeln('  body-preview: ${_safeDiagnosticPreview(body)}');
      } on TimeoutException {
        out.writeln('  -> timeout');
      } catch (e) {
        out.writeln('  -> ${e.runtimeType}');
      }
    }
    return out.toString();
  }

  void close() => _client.close();
}

String _diagnosticBodyType(String? contentType, String body) {
  final trimmed = body.trim();
  if (trimmed.isEmpty) return 'empty';
  try {
    jsonDecode(trimmed);
    return 'json';
  } on FormatException {
    final type = contentType?.toLowerCase() ?? '';
    if (type.contains('text/html') || trimmed.toLowerCase().contains('<html')) {
      if (trimmed.contains('_dgjsc') || trimmed.contains('Redirecting')) {
        return 'html-javascript-cookie-challenge';
      }
      return 'html';
    }
    return 'text-or-other';
  }
}

String _safeDiagnosticPreview(String body) {
  var safe = body.replaceAll(RegExp(r'\s+'), ' ').trim();
  safe = safe.replaceAll(
      RegExp(r'''(hval|exp|_dgjsc)\s*[=:]\s*["']?[^"' ;,<>]+''',
          caseSensitive: false),
      r'$1=[REDACTED]');
  safe = safe.replaceAll(
      RegExp(
          r'''(["']?[^"'\s]*(?:token|secret|password|api[-_]?key|cookie)[^"']*["']?)\s*[:=]\s*["']?[^"' ;,<>]+''',
          caseSensitive: false),
      r'$1=[REDACTED]');
  if (safe.length > 240) safe = '${safe.substring(0, 240)}…';
  return safe.isEmpty ? '(empty)' : safe;
}

class _Probe {
  const _Probe(this.label, this.uri, this.headers);
  final String label;
  final Uri uri;
  final Map<String, String> headers;
}
