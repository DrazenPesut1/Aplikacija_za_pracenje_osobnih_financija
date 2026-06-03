import 'package:app/core/app_font.dart';
import 'package:app/core/app_formatters.dart';
import 'package:app/core/app_themes.dart';
import 'package:flutter/material.dart';

class MyRecurringTransaction extends StatefulWidget {
  final String id;
  final String description;
  final String frequency;
  final String categoryName;
  final String categoryType;
  final String accountName;
  final double amount;
  final DateTime? lastPayment;
  final DateTime nextPayment;
  final bool isActive;
  final VoidCallback onToggle;

  const MyRecurringTransaction({
    super.key,
    required this.id,
    required this.description,
    required this.frequency,
    required this.categoryName,
    required this.categoryType,
    required this.accountName,
    required this.amount,
    required this.lastPayment,
    required this.nextPayment,
    required this.isActive,
    required this.onToggle,
  });

  @override
  State<MyRecurringTransaction> createState() => _MyRecurringTransactionState();
}

class _MyRecurringTransactionState extends State<MyRecurringTransaction> {
  late bool isActiveToggle;

  @override
  void initState() {
    super.initState();
    isActiveToggle = widget.isActive;
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16.0),
        color: colors.surfaceContainer,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                widget.description.toUpperCase(),
                style: TextStyle(
                  fontFamily: AppFont.font,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: colors.onSurface
                ),
              ),
              Text(
                widget.frequency.toUpperCase(),
                style: TextStyle(
                  fontFamily: AppFont.font,
                  fontSize: 18,
                  fontStyle: FontStyle.italic,
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 5.0),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "${widget.categoryName} | ${widget.accountName}",
                style: TextStyle(
                  fontFamily: AppFont.font,
                  fontSize: 14,
                  color: colors.onSurfaceVariant,
                ),
              ),
              Text(
                widget.categoryType == "expense"
                    ? "- ${AppFormatters.currency(widget.amount)}"
                    : "+ ${AppFormatters.currency(widget.amount)}",
                style: TextStyle(
                  fontFamily: AppFont.font,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: widget.categoryType == "expense"
                      ? IndicatorColors.negativeFlowColor
                      : IndicatorColors.positiveFlowColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10.0),
          Text(
            widget.lastPayment != null
                ? "Last Payment: ${widget.lastPayment!.day}-${widget.lastPayment!.month}-${widget.lastPayment!.year}"
                : "Last Payment: First Payment",
            style: TextStyle(
              fontFamily: AppFont.font,
              fontSize: 14,
              color: colors.onSurfaceVariant,
            ),
          ),
          Text(
            "Next Payment: ${widget.nextPayment.day}-${widget.nextPayment.month}-${widget.nextPayment.year}",
            style: TextStyle(
              fontFamily: AppFont.font,
              fontSize: 14,
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 10.0),
          Divider(thickness: 1, height: 5, color: colors.surfaceContainerHigh),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Status: ${isActiveToggle ? "ACTIVE" : "INACTIVE"}",
                style: TextStyle(
                  fontFamily: AppFont.font,
                  fontSize: 14,
                  color: colors.onSurface,
                ),
              ),
              Transform.scale(
                scale: 0.9,
                child: Switch(
                  value: isActiveToggle,
                  onChanged: (value) {
                    setState(() => isActiveToggle = value);
                    widget.onToggle();
                  },
                  activeThumbColor: colors.onSurface,
                  activeTrackColor: colors.primary,
                  inactiveThumbColor: colors.onSurface,
                  inactiveTrackColor: colors.onSurfaceVariant,
                  trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
