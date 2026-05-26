import 'package:app/core/app_font.dart';
import 'package:app/core/app_formatters.dart';
import 'package:app/core/app_themes.dart';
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
    final colors = Theme.of(context).colorScheme;
    return ListTile(
      leading: Container(
        height: 38,
        width: 38,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12.0),
          color: colors.surfaceContainerHigh,
        ),
        child: Center(
          child: Icon(categoryIcon, size: 24.0, color: colors.onSurface),
        ),
      ),
      title: Text(
        description ?? categoryName,
        style: TextStyle(
          fontFamily: AppFont.font,
          fontSize: 16.0,
          color: colors.onSurface,
        ),
      ),
      subtitle: Text(
        "$accountName | $time",
        style: TextStyle(
          fontFamily: AppFont.font,
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: colors.onSurfaceVariant,
        ),
      ),
      trailing: Text(
        categoryType == "expense"
            ? "- ${AppFormatters.currency(amount)}"
            : "+ ${AppFormatters.currency(amount)}",
        style: TextStyle(
          fontFamily: AppFont.font,
          fontSize: 16.0,
          fontWeight: FontWeight.bold,
          color: categoryType == "expense"
              ? IndicatorColors.negativeFlowColor
              : IndicatorColors.positiveFlowColor,
        ),
      ),
      tileColor: colors.surfaceContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadiusGeometry.circular(16.0),
      ),
    );
  }
}
