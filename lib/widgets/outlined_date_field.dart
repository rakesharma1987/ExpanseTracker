import 'package:flutter/material.dart';

/// A tappable field that looks like the app's other outlined form fields
/// (label + outline border) but opens a date picker instead of a keyboard.
/// Reuses the ambient [InputDecorationTheme] via [InputDecorator] so it
/// always matches whatever border style is set centrally in AppTheme.
class OutlinedDateField extends StatelessWidget {
  final String label;
  final String valueText;
  final VoidCallback onTap;
  final Widget? trailing;

  const OutlinedDateField({
    super.key,
    required this.label,
    required this.valueText,
    required this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          suffixIcon: trailing ?? const Icon(Icons.calendar_today_outlined),
        ),
        child: Text(valueText, style: Theme.of(context).textTheme.bodyLarge),
      ),
    );
  }
}
