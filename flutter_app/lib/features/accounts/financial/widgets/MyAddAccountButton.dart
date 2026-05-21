import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

class MyAddAccountButton extends StatelessWidget {
  final Function onTap;

  const MyAddAccountButton({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onTap(),
      child: Container(
        height: 32,
        width: 32,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primary,
          borderRadius: BorderRadius.circular(50.0),
        ),
        child: Icon(
          Iconsax.card_add,
          size: 20,
          color: Theme.of(context).colorScheme.surface,
        ),
      ),
    );
  }
}
