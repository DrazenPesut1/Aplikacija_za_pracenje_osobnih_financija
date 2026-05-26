import 'dart:convert';

import 'package:app/core/api_client.dart';
import 'package:flutter/material.dart';

class AnalyticsController {
  Future<List<dynamic>> getNetFlow({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final uri = Uri(
      path: "/analytics/net-flow",
      queryParameters: {
        'start_date': startDate.toIso8601String().split('T')[0],
        'end_date': endDate.toIso8601String().split('T')[0],
      },
    ).toString();

    final response = await ApiClient.get(uri);

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }

    throw Exception(
      jsonDecode(response.body)['detail'] ?? 'Something went wrong',
    );
  }

  Future<List<dynamic>> getCategoryBreakdown({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final uri = Uri(
      path: "/analytics/categories",
      queryParameters: {
        'start_date': startDate.toIso8601String().split('T')[0],
        'end_date': endDate.toIso8601String().split('T')[0],
      },
    ).toString();

    final response = await ApiClient.get(uri);

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }

    throw Exception(
      jsonDecode(response.body)['detail'] ?? 'Something went wrong',
    );
  }

  Future<List<dynamic>> getBudgetBreakdown({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final uri = Uri(
      path: "/analytics/budgets",
      queryParameters: {
        'start_date': startDate.toIso8601String().split('T')[0],
        'end_date': endDate.toIso8601String().split('T')[0],
      },
    ).toString();

    final response = await ApiClient.get(uri);

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }

    throw Exception(
      jsonDecode(response.body)['detail'] ?? 'Something went wrong',
    );
  }
}