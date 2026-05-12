import 'package:app/core/app_font.dart';
import 'package:app/core/app_formatters.dart';
import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

class MyDateDetails extends StatefulWidget {
  final DateTime date;

  const MyDateDetails({
    super.key,
    required this.date,
  });

  @override
  State<MyDateDetails> createState() => _MyDateDetailsState();
}

class _MyDateDetailsState extends State<MyDateDetails> {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: Theme.of(context).colorScheme.surface,
      child: Row(
        children: [
          Container(
            width: 95,
            height: 20,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                AppFormatters.date(widget.date),
                style: TextStyle(
                  fontFamily: AppFont.font,
                  fontSize: 12.0,
                  color: Theme.of(context).colorScheme.surface,
                ),
              ),
            ),
          ),
          Expanded(
            child: Divider(color: Theme.of(context).colorScheme.primary),
          ),
          Container(
            height: 20,
            width: 20,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(50.0),
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
        ],
      ),
    );
  }
}
