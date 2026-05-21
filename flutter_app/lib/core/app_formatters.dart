import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';

class AppFormatters {
  //* Currency Format

  static String currency(
    double amount, {
    String locale = 'de_De',
    String symbol = "€",
  }) {
    return NumberFormat.currency(
      locale: locale,
      symbol: symbol,
      decimalDigits: 2,
    ).format(amount);
  }

  static String date(DateTime datetime) {
    return DateFormat.yMMMd('en_US').format(datetime.toLocal());
  }
}
