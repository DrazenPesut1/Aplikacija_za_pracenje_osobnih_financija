import 'dart:convert';
import 'package:app/core/api_client.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

class AuthController {
  static const String baseUrl = 'http://172.19.234.196:8000';
  final _secureStorage = const FlutterSecureStorage();

  //* Create Account

  Future<Map<String, dynamic>> createAccount({required String email,required String password,required String username}) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
        'password': password,
        'username': username,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      await _secureStorage.write(key: "access_token", value: data["access_token"]);
      return data;
    } else {
      throw Exception(data['detail'] ?? 'Something went wrong');
    }
  }

  //* Is User Authenticated

  Future<bool> isAuthenticated() async {
    final accessToken =  await _secureStorage.read(key: "access_token");
    // ignore: unnecessary_null_comparison
    return accessToken != null;
  }

  //* Sign In

  Future<void> signIn({required String email, required String password}) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/signin'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
        'password': password,
      }));

    final data = jsonDecode(response.body);

    if(response.statusCode == 200){
      await _secureStorage.write(key: "access_token", value: data["access_token"]);
    } else {
      throw Exception(data['detail'] ?? 'Something went wrong');
    }
  }

  //* Sign Out

  Future<void> signOut() async {
    final accessToken = await _secureStorage.read(key: "access_token");

    try {
      await http.post(
      Uri.parse('$baseUrl/auth/signout'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        "access_token" : accessToken
      })
    );

    } finally {
      await _secureStorage.delete(key: "access_token");
    }
  }

  Future<Map<String, dynamic>> getUserData() async {
    final response = await ApiClient.get('/auth/me');

    if(response.statusCode != 200) {
      throw Exception(jsonDecode(response.body)['detail'] ?? 'Something went wrong');
    } else {
      debugPrint("GET auth/me / SUCCESS");
      return jsonDecode(response.body);
    }
  }
}
