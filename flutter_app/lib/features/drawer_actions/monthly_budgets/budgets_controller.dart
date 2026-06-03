import 'dart:convert';
import 'package:app/features/notifications/notifications_service.dart';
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
      debugPrint("GET monthly budget / SUCCESS"); // Changed to GET to match method
      
      final Map<String, dynamic> data = jsonDecode(response.body);

      final bool triggerAlert = data['trigger_alert'] ?? false;
      final double percentage = (data['percentage_used'] ?? 0.0).toDouble();

      if (triggerAlert) {
        // 👇 ADD THIS DELAY WRAPPER 👇
        // Change 'seconds: 3' to whatever delay you want!
        Future.delayed(const Duration(seconds: 3), () async {
          await NotificationsService().showNotification(
            id: 90,
            title: "⚠️ Budget Alert",
            body: "You have reached ${percentage.toStringAsFixed(0)}% of your monthly limit!",
          );
          debugPrint("⏰ Delayed budget notification fired successfully.");
        });
      }

      return data;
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

  Future<Map<String, dynamic>> getCategoryBudgetStatus({
    required String categoryId,
    required DateTime month,
  }) async {
    final Map<String, String> queryParams = {};
    queryParams['month'] = month.toIso8601String();
    
    // Generates: /budgets/categories/your-uuid-here/status
    final uri = Uri(
      path: "/budgets/categories/$categoryId/status",
      queryParameters: queryParams,
    ).toString();

    final response = await ApiClient.get(uri);

    if (response.statusCode != 200) {
      throw Exception(
        jsonDecode(response.body)['detail'] ?? 'Something went wrong',
      );
    } else {
      debugPrint("GET category budget status / SUCCESS");
      
      final Map<String, dynamic> data = jsonDecode(response.body);

      final bool triggerAlert = data['trigger_alert'] ?? false;
      final double percentage = (data['percentage_used'] ?? 0.0).toDouble();
      final String categoryName = data['category_name'] ?? "Category";

      if (triggerAlert) {
        // Apply our smooth, pure Dart background delay 
        Future.delayed(const Duration(seconds: 3), () async {
          await NotificationsService().showNotification(
            // Use a unique ID (e.g., 95) so category alerts don't overwrite global monthly alerts
            id: 95, 
            title: "⚠️ Category Alert: $categoryName",
            body: "You have used ${percentage.toStringAsFixed(0)}% of your $categoryName budget!",
          );
          debugPrint("⏰ Delayed category budget notification fired.");
        });
      }

      return data;
    }
  }
}