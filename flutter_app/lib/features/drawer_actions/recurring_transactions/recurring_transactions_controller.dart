import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:app/core/api_client.dart';

class RecurringTransactionsController {
  Future<void> addRecurringTransaction({
    required double amount,
    required String description,
    required String frequency,
    required String categoryId,
    required String accountId,
    required DateTime startDate,
  }) async {
    final response = await ApiClient.post("/transactions/recurring", {
      "amount": amount,
      "description": description,
      "frequency": frequency,
      "category_id": categoryId,
      "account_id": accountId,
      "start_date": startDate.toUtc().toIso8601String(),
    });

    if (response.statusCode != 200) {
      throw Exception(
        jsonDecode(response.body)['detail'] ?? 'Something went wrong',
      );
    }
  }

  Future<List<Map<String, dynamic>>> getRecurringTransactions() async {
    final response = await ApiClient.get("/transactions/recurring");

    if (response.statusCode != 200) {
      throw Exception(
        jsonDecode(response.body)['detail'] ?? 'Something went wrong',
      );
    } else {
      return List<Map<String, dynamic>>.from(jsonDecode(response.body));
    }
  }

  Future<void> deleteRecurringTransaction(String id) async {
    final response = await ApiClient.delete("/transactions/recurring/$id");

    if (response.statusCode != 200) {
      throw Exception(
        jsonDecode(response.body)['detail'] ?? 'Something went wrong',
      );
    }
  }

  Future<void> toggleRecurringTransaction(String id) async {
    final response = await ApiClient.put("/transactions/recurring/$id/toggle", {});

    if (response.statusCode != 200) {
      throw Exception(
        jsonDecode(response.body)['detail'] ?? 'Something went wrong',
      );
    }
  }

  Future<void> processRecurringTransactions() async {
    final response = await ApiClient.post("/transactions/recurring/process", {});

    if (response.statusCode != 200) {
      throw Exception(
        jsonDecode(response.body)['detail'] ?? 'Something went wrong',
      );
    }
  }
}
