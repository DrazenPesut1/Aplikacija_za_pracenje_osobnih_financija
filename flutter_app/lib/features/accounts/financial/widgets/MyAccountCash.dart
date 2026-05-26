import 'package:app/core/app_font.dart';
import 'package:app/core/app_formatters.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

class MyAccountCash extends StatefulWidget {
  final String accountName;
  final double accountBalance;
  final FaIconData accountIcon;
  final Color accountColor;
  final Color textColor;

  const MyAccountCash({
    super.key,
    required this.accountName,
    required this.accountBalance,
    required this.accountIcon,
    required this.accountColor,
    required this.textColor
  });

  @override
  MyAccountCashState createState() => MyAccountCashState();
}

class MyAccountCashState extends State<MyAccountCash> {
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Container(
        padding: EdgeInsets.all(10),
        width: 300,
        decoration: BoxDecoration(
          color: widget.accountColor,
          borderRadius: BorderRadius.circular(12.0),
        ),
        child: Padding(
          padding: const EdgeInsets.all(10.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                widget.accountName,
                style: TextStyle(
                  fontFamily: AppFont.font,
                  fontSize: 12.0,
                  color: widget.textColor,
                ),
              ),
              Text(
                AppFormatters.currency(widget.accountBalance),
                style: TextStyle(
                  fontFamily: AppFont.font,
                  fontSize: 22.0,
                  fontWeight: FontWeight.bold,
                  color: widget.textColor,
                ),
              ),
              const SizedBox(
                height: 16.0,
              ),
              Icon(
                Iconsax.wallet_1,
                color: widget.textColor,
                size: 60.0,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
