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

  const MyAccountCard({
    super.key,
    required this.accountName,
    required this.accountBalance,
    required this.accountIcon,
    required this.lastFourDigits,
    required this.accountColor
  });

  @override
  State<MyAccountCard> createState() => _MyAccountCardState();
}

class _MyAccountCardState extends State<MyAccountCard> {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: Container(
        padding: EdgeInsets.all(10),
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
                  color: Colors.grey.shade400,
                ),
              ),
              subtitle: Text(
                AppFormatters.currency(widget.accountBalance),
                style: TextStyle(
                  fontFamily: AppFont.font,
                  fontSize: 22.0,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              trailing: FaIcon(
                widget.accountIcon,
                color: Theme.of(context).colorScheme.secondary,
                size: 30.0,
              ),
            ),
            SizedBox(height: 15),
            Padding(
              padding: EdgeInsetsGeometry.all(10),
              child: Text(
                "....  ....  ....  ${widget.lastFourDigits}",
                style: TextStyle(
                  fontFamily: AppFont.font,
                  fontSize: 14.0,
                  color: Colors.grey.shade400,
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
