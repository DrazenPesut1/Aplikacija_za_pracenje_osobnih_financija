import 'package:app/core/app_font.dart';
import 'package:app/core/app_formatters.dart';
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

class MyCategory extends StatefulWidget {
  final String name;
  final IconData icon;
  final String categoryType;

  const MyCategory({
    super.key,
    required this.name,
    required this.icon,
    required this.categoryType,
  });

  @override
  MyCategoryState createState() => MyCategoryState();
}

class MyCategoryState extends State<MyCategory> {
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5.0),
      child: ListTile(
        leading: Icon(widget.icon, size: 24, color: colors.onSurfaceVariant,),
        title: Text(
          widget.name,
          style: TextStyle(
            fontFamily: AppFont.font,
            fontSize: 16.0,
            color: colors.onSurface,
          ),
        ),
        trailing: Icon(
          Iconsax.arrow_square_left,
          color: colors.primary,
          size: 24,
        ),
        tileColor: colors.surfaceContainer,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadiusGeometry.circular(16.0),
        ),
      ),
    );
  }
}
