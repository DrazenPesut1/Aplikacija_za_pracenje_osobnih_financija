import 'dart:convert';
import 'package:app/core/api_client.dart';
import 'package:flutter/material.dart';

class TransactionsController {
  Future<void> addTransaction({
    required double amount,
    required String description,
    required DateTime date,
    required String categoryId,
    required String accountId
  }) async {
    final response = await ApiClient.post("/transactions", {
      "amount" : amount,
      "description" : description,
      "date" : date.toIso8601String(),
      "category_id" : categoryId,
      "account_id" : accountId
    });

    if (response.statusCode != 200) {
      throw Exception(jsonDecode(response.body)['detail'] ?? 'Something went wrong');
    } else {
      debugPrint("POST transaction / SUCCESS");
    }
  }

  Future<List<Map<String, dynamic>>> getTransactions() async {
    final response = await ApiClient.get("/transactions");

    if (response.statusCode != 200) {
      throw Exception(jsonDecode(response.body)['detail'] ?? 'Something went wrong');
    } else {
      debugPrint("GET transactions / SUCCESS");
      return List<Map<String, dynamic>>.from(jsonDecode(response.body));
    }
  }

  Future<void> deleteTransaction({required String id}) async {
    final response = await ApiClient.delete('/transactions/$id');

    if(response.statusCode != 200) {
      throw Exception(jsonDecode(response.body)['detail'] ?? 'Something went wrong');
    } else {
      debugPrint("DELETE transaction $id / SUCCESS");
    }
  }
}