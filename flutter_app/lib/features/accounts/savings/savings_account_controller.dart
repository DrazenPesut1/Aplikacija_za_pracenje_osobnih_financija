import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:app/core/api_client.dart';

class SavingsController {
  Future<void> createSavingsAccount({
    required String name,
    required double goal,
    double initialAmount = 0.0,
    String? accountId,
  }) async {
    final response = await ApiClient.post("/accounts/savings", {
      "name": name,
      "goal": goal,
      "initial_amount": initialAmount,
      "account_id": accountId,
    });

    if (response.statusCode != 200) {
      throw Exception(
        jsonDecode(response.body)['detail'] ?? 'Something went wrong',
      );
    }
  }

  Future<List<dynamic>> getSavingsAccounts() async {
    final response = await ApiClient.get("/accounts/savings");

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }

    throw Exception(
      jsonDecode(response.body)['detail'] ?? 'Something went wrong',
    );
  }

  Future<void> depositToSavings({
    required String savingsId,
    required String accountId,
    required double amount,
  }) async {
    final response = await ApiClient.post("/accounts/savings/$savingsId/deposit", {
      "account_id": accountId,
      "amount": amount,
    });

    if (response.statusCode != 200) {
      throw Exception(
        jsonDecode(response.body)['detail'] ?? 'Something went wrong',
      );
    }
  }

  Future<void> deleteSavingsAccount({
    required String savingsId,
    required String accountId,
  }) async {
    final response = await ApiClient.delete("/accounts/savings/$savingsId?account_id=$accountId");

    if (response.statusCode != 200) {
      throw Exception(
        jsonDecode(response.body)['detail'] ?? 'Something went wrong',
      );
    }
  }
}