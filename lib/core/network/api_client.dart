import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart' show MediaType;

import 'api_config.dart';
import 'api_exception.dart';

/// Thin JSON client for the backend: adds the base URL and bearer token, and
/// turns the standard error body into [ApiException].
class ApiClient {
  final String baseUrl;
  final http.Client _http;
  final Duration timeout;

  String? _token;

  /// Called when the server rejects the current token (401) so the app can
  /// return to the login screen.
  void Function()? onUnauthorized;

  ApiClient({
    String? baseUrl,
    http.Client? httpClient,
    this.timeout = const Duration(seconds: 20),
  }) : baseUrl = _trimSlash(baseUrl ?? ApiConfig.baseUrl),
       _http = httpClient ?? http.Client();

  static String _trimSlash(String url) =>
      url.endsWith('/') ? url.substring(0, url.length - 1) : url;

  String? get token => _token;

  void setToken(String? token) => _token = token;

  /// Resolves a server-relative media path (e.g. `/media/abc.jpg`).
  String? mediaUrl(String? path) {
    if (path == null || path.isEmpty) return null;
    if (path.startsWith('http://') || path.startsWith('https://')) return path;
    return '$baseUrl$path';
  }

  Uri _uri(String path, [Map<String, dynamic>? query]) {
    final params = <String, String>{};
    query?.forEach((key, value) {
      if (value != null) params[key] = value.toString();
    });
    final uri = Uri.parse('$baseUrl${ApiConfig.apiPrefix}$path');
    return params.isEmpty ? uri : uri.replace(queryParameters: params);
  }

  Map<String, String> get _headers => {
    'Accept': 'application/json',
    if (_token != null) 'Authorization': 'Bearer $_token',
  };

  Future<dynamic> get(String path, {Map<String, dynamic>? query}) =>
      _send(() => _http.get(_uri(path, query), headers: _headers));

  Future<dynamic> post(String path, {Object? body}) => _send(
    () => _http.post(
      _uri(path),
      headers: {..._headers, 'Content-Type': 'application/json'},
      body: body == null ? null : jsonEncode(body),
    ),
  );

  Future<dynamic> patch(String path, {Object? body}) => _send(
    () => _http.patch(
      _uri(path),
      headers: {..._headers, 'Content-Type': 'application/json'},
      body: body == null ? null : jsonEncode(body),
    ),
  );

  /// Uploads one file as multipart form data (used for report photos).
  Future<dynamic> postFile(
    String path, {
    required String field,
    required String filePath,
  }) {
    return _send(() async {
      final lower = filePath.toLowerCase();
      final subtype = lower.endsWith('.png')
          ? 'png'
          : lower.endsWith('.webp')
          ? 'webp'
          : 'jpeg';
      final request = http.MultipartRequest('POST', _uri(path))
        ..headers.addAll(_headers)
        ..files.add(
          await http.MultipartFile.fromPath(
            field,
            filePath,
            contentType: MediaType('image', subtype),
          ),
        );
      return http.Response.fromStream(await _http.send(request));
    });
  }

  Future<dynamic> _send(Future<http.Response> Function() request) async {
    final http.Response response;
    try {
      response = await request().timeout(timeout);
    } on TimeoutException {
      throw const ApiException(
        message: 'The server took too long to respond. Please try again.',
      );
    } on http.ClientException {
      throw const ApiException(
        message: 'Could not reach the server. Check your connection.',
      );
    } on Exception {
      throw const ApiException(
        message: 'Could not reach the server. Check your connection.',
      );
    }
    return _decode(response);
  }

  dynamic _decode(http.Response response) {
    dynamic body;
    if (response.bodyBytes.isNotEmpty) {
      try {
        body = jsonDecode(utf8.decode(response.bodyBytes));
      } on FormatException {
        body = null;
      }
    }
    if (response.statusCode >= 200 && response.statusCode < 300) return body;

    final error = body is Map<String, dynamic> ? body['error'] : null;
    final code = error is Map ? error['code']?.toString() : null;
    var message = error is Map ? error['message']?.toString() : null;
    if (error is Map && error['code'] == 'VALIDATION_ERROR') {
      message = _validationMessage(error['details']) ?? message;
    }
    if (response.statusCode == 401) onUnauthorized?.call();
    throw ApiException(
      statusCode: response.statusCode,
      code: code ?? 'HTTP_${response.statusCode}',
      message: message ?? 'Something went wrong (${response.statusCode}).',
    );
  }

  /// Turns FastAPI's validation `details` into one readable sentence.
  String? _validationMessage(dynamic details) {
    if (details is! List || details.isEmpty) return null;
    final first = details.first;
    if (first is! Map) return null;
    final msg = first['msg']?.toString().replaceFirst('Value error, ', '');
    final loc = first['loc'];
    final field = loc is List && loc.length > 1 ? loc.last.toString() : null;
    if (msg == null) return null;
    return field == null ? msg : '${_humanize(field)}: $msg';
  }

  String _humanize(String field) {
    final spaced = field.replaceAll('_', ' ');
    return spaced[0].toUpperCase() + spaced.substring(1);
  }

  void close() => _http.close();
}
