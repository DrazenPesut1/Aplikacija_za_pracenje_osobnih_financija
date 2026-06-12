// lib/core/api_client.dart
import 'dart:convert';
import 'package:app/features/auth/auth_controller.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

class ApiClient {
  static const String baseUrl = 'http://192.168.197.3:8000';

  static const _secureStorage = FlutterSecureStorage();

  static Future<Map<String, String>> _setHeaders() async {
    final token = await _secureStorage.read(key: 'access_token');
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  static Future<http.Response> post(
    String path,
    Map<String, dynamic> body,
  ) async {
    var response = await http.post(
      Uri.parse('$baseUrl$path'),
      headers: await _setHeaders(),
      body: jsonEncode(body),
    );

    if (response.statusCode == 401 && !path.startsWith('/auth')) {
      final isRefreshed = await AuthController().refreshUserToken();
      if (isRefreshed) {
        response = await http.post(
          Uri.parse('$baseUrl$path'),
          headers: await _setHeaders(),
          body: jsonEncode(body),
        );
      }
    }
    return response;
  }

  static Future<http.Response> get(String path) async {
    var response = await http.get(Uri.parse('$baseUrl$path'), headers: await _setHeaders());

    if (response.statusCode == 401 && !path.startsWith('/auth')) {
      final isRefreshed = await AuthController().refreshUserToken();
      if (isRefreshed) {
        response = await http.get(Uri.parse('$baseUrl$path'), headers: await _setHeaders());
      }
    }
    return response;
  }

  static Future<http.Response> delete(String path) async {
    var response = await http.delete(Uri.parse('$baseUrl$path'), headers: await _setHeaders());

    if (response.statusCode == 401 && !path.startsWith('/auth')) {
      final isRefreshed = await AuthController().refreshUserToken();
      if (isRefreshed) {
        response = await http.delete(Uri.parse('$baseUrl$path'), headers: await _setHeaders());
      }
    }
    return response;
  }

  static Future<http.Response> put(
    String path,
    Map<String, dynamic> body,
  ) async {
    var response = await http.put(
      Uri.parse('$baseUrl$path'),
      headers: await _setHeaders(),
      body: jsonEncode(body),
    );

    if (response.statusCode == 401 && !path.startsWith('/auth')) {
      final isRefreshed = await AuthController().refreshUserToken();
      if (isRefreshed) {
        response = await http.put(
          Uri.parse('$baseUrl$path'),
          headers: await _setHeaders(),
          body: jsonEncode(body),
        );
      }
    }
    return response;
  }
}
