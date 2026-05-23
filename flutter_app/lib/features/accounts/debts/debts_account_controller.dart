import 'dart:convert';
import 'package:app/core/api_client.dart';
import 'package:flutter/material.dart';

class DebtController {
  Future<void> createDebt({
    required String name,
    required double amount,
    double initialPaidOff = 0.0,
    String? accountId,
  }) async {
    final response = await ApiClient.post("/accounts/debts", {
      "name": name,
      "amount": amount,
      "initial_paid_off": initialPaidOff,
      "account_id": accountId,
    });

    if (response.statusCode != 200) {
      throw Exception(
        jsonDecode(response.body)['detail'] ?? 'Something went wrong',
      );
    }
  }

  Future<List<dynamic>> getDebts() async {
    final response = await ApiClient.get("/accounts/debts");

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }

    throw Exception(
      jsonDecode(response.body)['detail'] ?? 'Something went wrong',
    );
  }

  Future<void> payDebt({
    required String debtId,
    required String accountId,
    required double amount,
  }) async {
    final response = await ApiClient.post("/accounts/debts/$debtId/pay", {
      "account_id": accountId,
      "amount": amount,
    });

    if (response.statusCode != 200) {
      throw Exception(
        jsonDecode(response.body)['detail'] ?? 'Something went wrong',
      );
    }
  }

  Future<void> deleteDebt(String debtId) async {
    final response = await ApiClient.delete("/accounts/debts/$debtId");

    if (response.statusCode != 200) {
      throw Exception(
        jsonDecode(response.body)['detail'] ?? 'Something went wrong',
      );
    }
  }
}