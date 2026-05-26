import 'package:app/core/app_font.dart';
import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

class MyAddAccountButton extends StatelessWidget {
  final Function onTap;

  const MyAddAccountButton({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return InkWell(
      onTap: () => onTap(),
      child: Container(
        height: 30,
        width: 150,
        decoration: BoxDecoration(
          color: colors.surfaceContainer,
          borderRadius: BorderRadius.circular(40.0),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Iconsax.card_add,
              size: 20,
              color: colors.onSurfaceVariant,
            ),
            const SizedBox(width: 5.0,),
            Text("Add Account", style: TextStyle(
              fontFamily: AppFont.font,
              fontSize: 14.0
            ),),
          ],
        ),
      ),
    );
  }
}
