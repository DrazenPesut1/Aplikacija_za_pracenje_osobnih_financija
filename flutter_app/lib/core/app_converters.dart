import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

const Map<String, FaIconData> brandIconMap = {
  'credit_card': FontAwesomeIcons.creditCard,
  'wallet': FontAwesomeIcons.wallet,
  'cc_visa': FontAwesomeIcons.ccVisa,
  'cc_mastercard': FontAwesomeIcons.ccMastercard,
  'cc_paypal': FontAwesomeIcons.ccPaypal,
  'cc_dinersclub' : FontAwesomeIcons.ccDinersClub,
  'google_pay': FontAwesomeIcons.googlePay,
  'apple_pay' : FontAwesomeIcons.applePay,
  'amazon_pay' : FontAwesomeIcons.amazonPay,
  'cc_amex' : FontAwesomeIcons.ccAmex,
  'cc_stripe' : FontAwesomeIcons.ccStripe,
  'cc_discover' : FontAwesomeIcons.ccDiscover,
  'cc_jcb' : FontAwesomeIcons.ccJcb
};

final List<IconData> categoryIcons = [
  //* Expense Categories
  Iconsax.coffee,
  Iconsax.car,
  Iconsax.health,
  Iconsax.bill,
  Iconsax.shopping_cart,
  Iconsax.game,
  Iconsax.bag,
  Iconsax.people,
  Iconsax.pet,
  Iconsax.bus,

  //* Income Categoriese
  Iconsax.money_recive,
  Iconsax.people,
  Iconsax.gift,
  Iconsax.receipt_discount,
];

final Map<String, IconData> categoryIconMap = {
  for (var icon in categoryIcons) icon.codePoint.toString(): icon,
};

class AppConverters {
  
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

  static FaIconData brandIconFromString(String name) {
    return brandIconMap[name] ?? FontAwesomeIcons.creditCard;
  }

  static String brandIconToString(FaIconData icon) {
    return brandIconMap.entries.firstWhere((e) => e.value == icon).key;
  }

  static IconData categoryIconFromString(String name) {
    return categoryIconMap[name] ?? Iconsax.card;
  }

  static String categoryIconToString(IconData icon) {
    return categoryIconMap.entries.firstWhere((e) => e.value == icon).key;
  }
}
