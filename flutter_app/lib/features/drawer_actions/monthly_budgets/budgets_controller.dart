import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:app/core/api_client.dart';

class BudgetsController {
  Future<void> addMonthlyBudget({
    required double limit,
    required DateTime month,
  }) async {
    final response = await ApiClient.post("/budgets/monthly", {
      "limit" : limit,
      "month" : month.toIso8601String()
    });

    if (response.statusCode != 200) {
      throw Exception(
        jsonDecode(response.body)['detail'] ?? 'Something went wrong',
      );
    } else {
      debugPrint("POST monthly budget / SUCCESS");
    }
  }

  Future<Map<String, dynamic>> getMonthlyBudget({
    required DateTime month
  }) async {
    final Map<String, String> queryParams = {};

    queryParams['month'] = month.toIso8601String();
    
    final uri = Uri(
      path: "/budgets/monthly",
      queryParameters: queryParams,
    ).toString();

    final response = await ApiClient.get(uri);

    if (response.statusCode != 200) {
      throw Exception(
        jsonDecode(response.body)['detail'] ?? 'Something went wrong',
      );
    } else {
      debugPrint("POST monthly budget / SUCCESS");
      return jsonDecode(response.body);
    }
  }

  Future<void> addCategoryBudget({
    required String categoryId,
    required double limit
  }) async {
    final response = await ApiClient.put("/budgets/categories/$categoryId", {
      "limit" : limit
    });

    if (response.statusCode != 200) {
      throw Exception(
        jsonDecode(response.body)['detail'] ?? 'Something went wrong',
      );
    } else {
      debugPrint("PUT category budget successfully");
    }
  }
}