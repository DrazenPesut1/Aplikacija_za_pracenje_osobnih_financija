import 'package:app/core/app_font.dart';
import 'package:flutter/material.dart';

class MyActionButton extends StatelessWidget {
final VoidCallback onTap;
final IconData icon;
final String label;

const MyActionButton({ super.key, required this.onTap, required this.icon, required this.label });

  @override
  Widget build(BuildContext context){
    return GestureDetector(
    onTap: onTap,
    child: Column(
      children: [
        Icon(icon, size: 28, color: Theme.of(context).colorScheme.primary),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(fontSize: 12, fontFamily: AppFont.font)),
      ],
    ),
  );
  }
}