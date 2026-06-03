import 'dart:convert';
import 'package:app/core/api_client.dart';
import 'package:flutter/material.dart';

class FinancialAccountController {

  Future<void> addFinancialAccount({
    required String accountName,
    required double balance,
    String? lastFourDigits,
    required String icon,
    required String color,
    required String type,
  }) async {
    final response = await ApiClient.post('/accounts/financial', {
      'name': accountName,
      'balance': balance,
      'icon': icon,
      'color': color,
      'account_type': type,
      'last_four_digits': ?lastFourDigits,
    });

    if (response.statusCode != 200) {
      throw Exception(jsonDecode(response.body)['detail'] ?? 'Something went wrong');
    } else {
      debugPrint("POST financial account / SUCCESS");
    }
  }

  Future<List<Map<String, dynamic>>> getFinancialAccounts() async {
    final response = await ApiClient.get('/accounts/financial');

    if(response.statusCode != 200) {
      throw Exception(jsonDecode(response.body)['detail'] ?? 'Something went wrong');
    } else {
      debugPrint("GET financial accounts / SUCCESS");
      return List<Map<String, dynamic>>.from(jsonDecode(response.body));
    }
  }

  Future<void> transferFunds({
    required String fromAccountId,
    required String toAccountId,
    required double amount,
  }) async {
    final response = await ApiClient.post('/accounts/financial/transfer', {
      "from_account_id" : fromAccountId,
      "to_account_id" : toAccountId,
      "amount" : amount,
    });

    if(response.statusCode != 200){
      throw Exception(jsonDecode(response.body)['detail']?? 'Something went wrong');
    }
  }

  Future<void> deleteFinancialAccounts({required String id}) async {
    final response = await ApiClient.delete('/accounts/financial/$id');

    if(response.statusCode != 200) {
      throw Exception(jsonDecode(response.body)['detail'] ?? 'Something went wrong');
    } else {
      debugPrint("DELETE financial account $id / SUCCESS");
    }
  }

  Future<void> editFinancialAccount({
  required String id,
  required String accountName,
  required double balance,
  required String icon,
  required String color,
  required String type,
  String? lastFourDigits,
}) async {
  final response = await ApiClient.put('/accounts/financial/$id', {
    'name': accountName,
    'balance': balance,
    'icon': icon,
    'color': color,
    'account_type': type,
    'last_four_digits': ?lastFourDigits,
  });

  if(response.statusCode != 200) {
      throw Exception(jsonDecode(response.body)['detail'] ?? 'Something went wrong');
    } else {
      debugPrint("PUT financial account $id / SUCCESS");
    }
}
}