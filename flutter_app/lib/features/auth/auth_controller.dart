import 'dart:convert';
import 'package:app/core/api_client.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthController {
  final _secureStorage = const FlutterSecureStorage();

  //* Create Account

  Future<Map<String, dynamic>> createAccount({
    required String email,
    required String password,
    required String username,
  }) async {
    final response = await ApiClient.post("/auth/register", {
      'email': email,
      'password': password,
      'username': username,
    });

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      await _secureStorage.write(
        key: "access_token",
        value: data["access_token"],
      );

      await _secureStorage.write(
        key: "refresh_token",
        value: data["refresh_token"],
      );

      return data;
    } else {
      throw Exception(data['detail'] ?? 'Error');
    }
  }

  //* Is User Authenticated

  Future<bool> isAuthenticated() async {
    final accessToken = await _secureStorage.read(key: "access_token");
    // ignore: unnecessary_null_comparison
    return accessToken != null;
  }

  //* Sign In

  Future<void> signIn({required String email, required String password}) async {
    final response = await ApiClient.post("/auth/signin", {
      'email': email,
      'password': password,
    });

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      await _secureStorage.write(
        key: "access_token",
        value: data["access_token"],
      );

      await _secureStorage.write(
        key: "refresh_token",
        value: data["refresh_token"],
      );
    } else {
      throw Exception(data['detail'] ?? 'Something went wrong');
    }
  }

  //* Sign Out

  Future<void> signOut() async {
    final accessToken = await _secureStorage.read(key: "access_token");

    try {
      await ApiClient.post("/auth/signout", {"access_token": accessToken});
    } finally {
      await _secureStorage.delete(key: "access_token");
      await _secureStorage.delete(key: "refresh_token");
    }
  }

  Future<Map<String, dynamic>> getUserData() async {
    final response = await ApiClient.get('/auth/me');

    if (response.statusCode != 200) {
      throw Exception(
        jsonDecode(response.body)['detail'] ?? 'Something went wrong',
      );
    } else {
      debugPrint("GET auth/me / SUCCESS");
      return jsonDecode(response.body);
    }
  }

  Future<bool> refreshUserToken() async {
    final refreshToken = await _secureStorage.read(key: "refresh_token");
    
    if (refreshToken == null) return false;

    try {
      final response = await ApiClient.post("/auth/refresh_user?refresh_token=$refreshToken", {});
      
      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        await _secureStorage.write(key: "access_token", value: data["access_token"]);
        await _secureStorage.write(key: "refresh_token", value: data["refresh_token"]);

        return true;
      }
    } catch (e) {
      debugPrint("Token refresh failed: $e");
    }

    await _secureStorage.delete(key: "access_token");
    await _secureStorage.delete(key: "refresh_token");
    return false;
  }
}
