import 'dart:convert';
import 'package:app/core/api_client.dart';
import 'package:flutter/material.dart';

class CategoriesController {
  Future<void> addCategory({
    required String name,
    required String icon,
    required String categoryType,
  }) async {
    final response = await ApiClient.post("/categories", {
      "name": name,
      "icon": icon,
      "budget": 0.0,
      "category_type": categoryType,
    });

    if (response.statusCode != 200) {
      throw Exception(
        jsonDecode(response.body)['detail'] ?? 'Something went wrong',
      );
    }
  }

  Future<List<Map<String, dynamic>>> getCategories() async {
    final response = await ApiClient.get("/categories");

    if (response.statusCode != 200) {
      throw Exception(
        jsonDecode(response.body)['detail'] ?? 'Something went wrong',
      );
    } else {
      return List<Map<String, dynamic>>.from(jsonDecode(response.body));
    }
  }

  Future<Map<String, dynamic>> getCategory(String id) async {
    final response = await ApiClient.get("/categories/$id");

    if (response.statusCode != 200) {
      throw Exception(
        jsonDecode(response.body)['detail'] ?? 'Something went wrong',
      );
    } else {
      return jsonDecode(response.body);
    }
  }

  Future<void> updateCategory({
    required String id,
    required String name,
    required String icon,
  }) async {
    final response = await ApiClient.put("/categories/$id", {
      "name" : name,
      "icon" : icon
    });

    if (response.statusCode != 200) {
      throw Exception(
        jsonDecode(response.body)['detail'] ?? 'Something went wrong',
      );
    }
  }

  Future<Map<String, dynamic>> getCategoryAmountSummary({
    required DateTime startDate,
    required DateTime endDate,
    required String categoryId,
  }) async {
    final Map<String, String> queryParams = {};

    queryParams['start_date'] = startDate.toIso8601String().split('T')[0];
    queryParams['end_date'] = endDate.toIso8601String().split('T')[0];

    final uri = Uri(
      path: "/categories/summary/$categoryId",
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

  Future<void> deleteCategory({required String id}) async {
    final response = await ApiClient.delete('/categories/$id');

    if (response.statusCode != 200) {
      throw Exception(
        jsonDecode(response.body)['detail'] ?? 'Something went wrong',
      );
    }
  }
}
