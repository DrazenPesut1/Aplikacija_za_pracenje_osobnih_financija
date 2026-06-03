import 'package:app/core/app_font.dart';
import 'package:flutter/material.dart';

class MyNotificationCard extends StatefulWidget {
  final String title;
  final String body;
  final bool value;
  final ValueChanged<bool>? onChanged;

  const MyNotificationCard({
    super.key,
    required this.title,
    required this.body,
    required this.value,
    required this.onChanged,
  });

  @override
  State<MyNotificationCard> createState() => _MyNotificationCardState();
}

class _MyNotificationCardState extends State<MyNotificationCard> {
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4.0), 
      decoration: BoxDecoration(
        color: colors.surfaceContainer,
        borderRadius: BorderRadius.circular(16.0),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        title: Text(
          widget.title,
          style: TextStyle(
            fontFamily: AppFont.font,
            fontSize: 14.0,
            fontWeight: FontWeight.bold,
            color: colors.onSurface,
          ),
        ),
        subtitle: Text(
          widget.body,
          style: TextStyle(
            fontFamily: AppFont.font,
            fontSize: 12.0,
            color: colors.onSurfaceVariant,
            height: 1.3,
          ),
        ),
        trailing: Transform.scale(
          scale: 0.9,
          alignment: Alignment.centerRight,
          child: Switch(
            value: widget.value,
            onChanged: widget.onChanged,
            activeThumbColor: colors.onSurface,
            activeTrackColor: colors.primary,
            inactiveThumbColor: colors.onSurface,
            inactiveTrackColor: colors.onSurfaceVariant,
            trackOutlineColor: WidgetStateProperty.all(Colors.transparent), // Keeps layout flat & clean
          ),
        ),
      ),
    );
  }
}