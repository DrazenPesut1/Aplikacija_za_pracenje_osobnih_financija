import 'package:app/core/app_font.dart';
import 'package:flutter/material.dart';

class MyDrawerButton extends StatefulWidget {
  final String label;
  final IconData icon;
  final void Function()? onTap;

  const MyDrawerButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
  });

  @override
  MyDrawerButtonState createState() => MyDrawerButtonState();
}

class MyDrawerButtonState extends State<MyDrawerButton> {
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5.0),
      child: InkWell(
        onTap: widget.onTap,
        child: ListTile(
          leading: Icon(
            widget.icon,
            color: colors.onSurface,
            size: 24,
          ),
          title: Text(
            widget.label,
            style: TextStyle(
              fontFamily: AppFont.font,
              fontSize: 16.0,
              color: colors.onSurface
            ),
          ),
          tileColor: colors.surfaceContainerHigh,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadiusGeometry.circular(16.0),
          ),
        ),
      ),
    );
  }
}
