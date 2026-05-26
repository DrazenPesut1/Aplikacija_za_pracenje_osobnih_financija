import 'package:app/core/app_font.dart';
import 'package:app/core/app_formatters.dart';
import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

class MyDateDetails extends StatefulWidget {
  final DateTime date;
  final int transactionCount;

  const MyDateDetails({
    super.key,
    required this.date,
    required this.transactionCount,
  });

  @override
  State<MyDateDetails> createState() => _MyDateDetailsState();
}

class _MyDateDetailsState extends State<MyDateDetails> {
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: Row(
        children: [
          Container(
            width: 95.0,
            height: 20.0,
            decoration: BoxDecoration(
              color: colors.surfaceContainer,
              borderRadius: BorderRadius.circular(12.0),
            ),
            child: Center(
              child: Text(
                AppFormatters.date(widget.date),
                style: TextStyle(
                  fontFamily: AppFont.font,
                  fontSize: 12.0,
                  color: colors.onSurface
                ),
              ),
            ),
          ),
          Expanded(
            child: Divider(color: colors.surfaceContainer),
          ),
          Container(
            height: 20,
            width: 45,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(50.0),
              color: colors.surfaceContainer,
            ),
            child: Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "${widget.transactionCount}",
                    style: TextStyle(
                      color: colors.onSurface,
                      fontFamily: AppFont.font,
                      fontSize: 12.0
                    ),
                  ),
                  SizedBox(width: 3.0),
                  Icon(
                    Iconsax.receipt_2_1,
                    color: colors.onSurface,
                    size: 14,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
