import 'package:app/core/app_font.dart';
import 'package:app/core/app_formatters.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class MyAccountCard extends StatefulWidget {
  final String accountName;
  final double accountBalance;
  final FaIconData accountIcon;
  final String lastFourDigits;
  final Color accountColor;
  final Color textColor;

  const MyAccountCard({
    super.key,
    required this.accountName,
    required this.accountBalance,
    required this.accountIcon,
    required this.lastFourDigits,
    required this.accountColor,
    required this.textColor,
  });

  @override
  State<MyAccountCard> createState() => _MyAccountCardState();
}

class _MyAccountCardState extends State<MyAccountCard> {
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 6.0),
      child: Container(
        padding: EdgeInsets.all(10.0),
        width: 300,
        decoration: BoxDecoration(
          color: widget.accountColor,
          borderRadius: BorderRadius.circular(12.0), 
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ListTile(
              contentPadding: EdgeInsets.all(10),
              title: Text(
                widget.accountName,
                style: TextStyle(
                  fontFamily: AppFont.font,
                  fontSize: 12.0,
                  color: widget.textColor,
                ),
              ),
              subtitle: Text(
                AppFormatters.currency(widget.accountBalance),
                style: TextStyle(
                  fontFamily: AppFont.font,
                  fontSize: 22.0,
                  fontWeight: FontWeight.bold,
                  color: widget.textColor,
                ),
              ),
              trailing: FaIcon(
                widget.accountIcon,
                color: widget.textColor,
                size: 30.0,
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: EdgeInsetsGeometry.all(10),
              child: Text(
                "····  ····  ····  ${widget.lastFourDigits}",
                style: TextStyle(
                  fontFamily: AppFont.font,
                  fontSize: 14.0,
                  color: widget.textColor,
                  letterSpacing: 2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
