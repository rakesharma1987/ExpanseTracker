import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';
import '../core/constants/app_icons.dart';

/// A compact grid picker for choosing an icon key + a color value when
/// creating/editing a category or account.
class IconColorPicker extends StatelessWidget {
  final List<String> iconKeys;
  final String selectedIconKey;
  final int selectedColorValue;
  final ValueChanged<String> onIconSelected;
  final ValueChanged<int> onColorSelected;

  const IconColorPicker({
    super.key,
    required this.iconKeys,
    required this.selectedIconKey,
    required this.selectedColorValue,
    required this.onIconSelected,
    required this.onColorSelected,
  });

  @override
  Widget build(BuildContext context) {
    final selectedColor = Color(selectedColorValue);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Icon', style: TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: iconKeys.map((key) {
            final isSelected = key == selectedIconKey;
            return InkWell(
              borderRadius: BorderRadius.circular(24),
              onTap: () => onIconSelected(key),
              child: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isSelected
                      ? selectedColor.withOpacity(0.2)
                      : Colors.grey.shade100,
                  border: isSelected
                      ? Border.all(color: selectedColor, width: 2)
                      : null,
                ),
                child: Icon(
                  AppIcons.resolve(key),
                  color: isSelected ? selectedColor : AppColors.textSecondary,
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 20),
        const Text('Color', style: TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: AppColors.palette.map((color) {
            final isSelected = color.value == selectedColorValue;
            return InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () => onColorSelected(color.value),
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  border: isSelected
                      ? Border.all(color: Colors.black87, width: 2)
                      : null,
                ),
                child: isSelected
                    ? const Icon(Icons.check, color: Colors.white, size: 18)
                    : null,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
