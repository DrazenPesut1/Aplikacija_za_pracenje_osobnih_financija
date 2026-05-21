import 'package:app/core/app_font.dart';
import 'package:app/core/app_formatters.dart';
import 'package:flutter/material.dart';

class MyTransaction extends StatelessWidget {
  final String? description;
  final double amount;
  final String date;
  final String time;
  final String categoryName;
  final String categoryType;
  final IconData categoryIcon;
  final String accountName;

  const MyTransaction({
    super.key,
    this.description,
    required this.amount,
    required this.date,
    required this.time,
    required this.categoryName,
    required this.categoryType,
    required this.categoryIcon,
    required this.accountName,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(categoryIcon, size: 24),
      title: Text(
        description ?? categoryName,
        style: TextStyle(
          fontFamily: AppFont.font,
          fontSize: 14.0,
          color: Colors.grey.shade900,
        ),
      ),
      subtitle: Text("$accountName | $time", style: TextStyle(
        fontFamily: AppFont.font,
        fontSize: 10,
        fontWeight: FontWeight.bold
      ),),
      trailing: Text(
        categoryType == "expense"
            ? "- ${AppFormatters.currency(amount)}"
            : "+ ${AppFormatters.currency(amount)}",
        style: TextStyle(
          fontFamily: AppFont.font,
          fontSize: 14.0,
          fontWeight: FontWeight.bold,
          color: categoryType == "expense" ? Colors.red : Colors.green,
        ),
      ),
      tileColor: Colors.grey.shade200,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadiusGeometry.circular(16.0),
      ),
    );
  }
}
