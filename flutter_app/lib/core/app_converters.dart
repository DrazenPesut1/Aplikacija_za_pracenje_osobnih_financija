import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

const Map<String, FaIconData> iconMap = {
  'credit_card': FontAwesomeIcons.creditCard,
  'wallet': FontAwesomeIcons.wallet,
  'cc_visa': FontAwesomeIcons.ccVisa,
  'cc_mastercard': FontAwesomeIcons.ccMastercard,
  'cc_paypal': FontAwesomeIcons.ccPaypal,
};

class AppConverters {
  //* Color Convert

  static String colorToHex(Color color) {
    final r = (color.r * 255).toInt().toRadixString(16).padLeft(2, '0');
    final g = (color.g * 255).toInt().toRadixString(16).padLeft(2, '0');
    final b = (color.b * 255).toInt().toRadixString(16).padLeft(2, '0');
    return '#$r$g$b';
  }

  static Color hexToColor(String hex) {
    return Color(int.parse(hex.replaceFirst('#', '0xFF')));
  }

  //* Icon Format

  static FaIconData iconFromString(String name) {
    return iconMap[name] ?? FontAwesomeIcons.creditCard;
  }

  static String iconToString(FaIconData icon) {
    return iconMap.entries.firstWhere((e) => e.value == icon).key;
  }
}
