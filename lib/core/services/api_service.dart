import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../constants/api_constants.dart';
import 'api_exception.dart';
import 'storage_service.dart';

class ApiService {
  static const _timeout = Duration(seconds: 20);

  final http.Client _client;
  final StorageService _storage;

  ApiService(this._client, this._storage);

  Future<dynamic> get(
    String path, {
    Map<String, String>? query,
  }) {
    return _send('GET', path, query: query);
  }

  Future<dynamic> post(
    String path, {
    Object? body,
    Map<String, String>? query,
    Map<String, String>? extraHeaders,
  }) {
    return _send('POST', path,
        body: body, query: query, extraHeaders: extraHeaders);
  }

  Future<dynamic> patch(
    String path, {
    Object? body,
    Map<String, String>? query,
    Map<String, String>? extraHeaders,
  }) {
    return _send('PATCH', path,
        body: body, query: query, extraHeaders: extraHeaders);
  }

  Future<dynamic> delete(
    String path, {
    Map<String, String>? query,
  }) {
    return _send('DELETE', path, query: query);
  }

  Future<dynamic> _send(
    String method,
    String path, {
    Object? body,
    Map<String, String>? query,
    Map<String, String>? extraHeaders,
  }) async {
    final uri =
        Uri.parse('${ApiConstants.baseUrl}$path').replace(queryParameters: query);

    final headers = await _buildHeaders(extraHeaders);
    final request = http.Request(method, uri)..headers.addAll(headers);
    if (body != null) request.body = jsonEncode(body);

    try {
      final streamed = await _client.send(request).timeout(_timeout);
      final response = await http.Response.fromStream(streamed);
      return _handleResponse(response);
    } on SocketException {
      throw const ApiException('No internet connection');
    } on TimeoutException {
      throw const ApiException('The request timed out, please try again');
    } on http.ClientException {
      throw const ApiException('Could not reach the server');
    }
  }

  Future<Map<String, String>> _buildHeaders(
    Map<String, String>? extraHeaders,
  ) async {
    final headers = <String, String>{
      'apikey': ApiConstants.anonKey,
      'Content-Type': 'application/json',
    };

    final token = await _storage.getAccessToken();
    if (token != null) headers['Authorization'] = 'Bearer $token';

    if (extraHeaders != null) headers.addAll(extraHeaders);
    return headers;
  }

  dynamic _handleResponse(http.Response response) {
    final text = utf8.decode(response.bodyBytes);
    final data = text.isEmpty ? null : jsonDecode(text);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return data;
    }

    throw ApiException(
      _extractMessage(data) ?? 'Something went wrong',
      statusCode: response.statusCode,
    );
  }

  String? _extractMessage(dynamic data) {
    if (data is Map<String, dynamic>) {
      for (final key in ['message', 'msg', 'error_description', 'error']) {
        final value = data[key];
        if (value is String && value.isNotEmpty) return value;
      }
    }
    return null;
  }
}