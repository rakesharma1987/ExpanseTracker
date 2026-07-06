import 'package:flutter/material.dart';
import '../core/constants/app_icons.dart';

/// A small circular colored icon used throughout the app to represent a
/// category or account (list tiles, pickers, chart legends).
class CategoryIconAvatar extends StatelessWidget {
  final String iconKey;
  final int colorValue;
  final double size;

  const CategoryIconAvatar({
    super.key,
    required this.iconKey,
    required this.colorValue,
    this.size = 42,
  });

  @override
  Widget build(BuildContext context) {
    final color = Color(colorValue);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        shape: BoxShape.circle,
      ),
      child: Icon(AppIcons.resolve(iconKey), color: color, size: size * 0.5),
    );
  }
}
