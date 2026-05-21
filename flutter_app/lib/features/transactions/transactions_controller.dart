import 'dart:convert';
import 'package:app/core/api_client.dart';
import 'package:flutter/material.dart';

class TransactionsController {
  Future<void> addTransaction({
    required double amount,
    required String description,
    required DateTime date,
    required String categoryId,
    required String accountId,
  }) async {
    final response = await ApiClient.post("/transactions", {
      "amount": amount,
      "description": description,
      "date": date.toUtc().toIso8601String(),
      "category_id": categoryId,
      "account_id": accountId,
    });

    if (response.statusCode != 200) {
      throw Exception(
        jsonDecode(response.body)['detail'] ?? 'Something went wrong',
      );
    } else {
      debugPrint("POST transaction / SUCCESS");
    }
  }

  Future<List<Map<String, dynamic>>> getTransactionsByCategory({
    required DateTime startDate,
    required DateTime endDate,
    String? categoryId,
  }) async {
    final Map<String, String> queryParams = {};

    queryParams['start_date'] = startDate.toIso8601String().split('T')[0];
    queryParams['end_date'] = endDate.toIso8601String().split('T')[0];

    if (categoryId != null) {
      queryParams['category_id'] = categoryId;
    }
    
    final uri = Uri(
      path: "/transactions/categories",
      queryParameters: queryParams,
    ).toString();

    final response = await ApiClient.get(uri);

    if (response.statusCode != 200) {
      throw Exception(
        jsonDecode(response.body)['detail'] ?? 'Something went wrong',
      );
    } else {
      debugPrint("GET transactions / SUCCESS for range: $uri");
      return List<Map<String, dynamic>>.from(jsonDecode(response.body));
    }
  }

  Future<List<Map<String, dynamic>>> getTransactionsByAccount({
    required String accountId,
  }) async {
    final Map<String, String> queryParams = {};

    queryParams['account_id'] = accountId;
    
    final uri = Uri(
      path: "/transactions/accounts",
      queryParameters: queryParams,
    ).toString();

    final response = await ApiClient.get(uri);

    if (response.statusCode != 200) {
      throw Exception(
        jsonDecode(response.body)['detail'] ?? 'Something went wrong',
      );
    } else {
      return List<Map<String, dynamic>>.from(jsonDecode(response.body));
    }
  }

  Future<Map<String, dynamic>> getFinancialSummary({
    required DateTime startDate,
    required DateTime endDate, 
  }) async {
    final Map<String, String> queryParams = {};

    queryParams['start_date'] = startDate.toIso8601String().split('T')[0];
    queryParams['end_date'] = endDate.toIso8601String().split('T')[0];
    
    final uri = Uri(
      path: "/transactions/summary",
      queryParameters: queryParams,
    ).toString();

    final response = await ApiClient.get(uri);

    if (response.statusCode != 200) {
      throw Exception(
        jsonDecode(response.body)['detail'] ?? 'Something went wrong',
      );
    } else {
      debugPrint("GET summary / SUCCESS: $uri");
      return jsonDecode(response.body);
    }
  }

  Future<void> deleteTransaction({required String id}) async {
    final response = await ApiClient.delete('/transactions/$id');

    if (response.statusCode != 200) {
      throw Exception(
        jsonDecode(response.body)['detail'] ?? 'Something went wrong',
      );
    } else {
      debugPrint("DELETE transaction $id / SUCCESS");
    }
  }
}
