import 'package:flutter/material.dart';
import '../../../app/theme.dart';

class CalibrationToggle extends StatelessWidget {
  final String label;
  final List<String> options;
  final String selectedOption;
  final Function(String) onSelect;

  const CalibrationToggle({
    super.key,
    required this.label,
    required this.options,
    required this.selectedOption,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: const TextStyle(
            color: AppTheme.textSecondaryDark,
            fontSize: 10,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          height: 44,
          decoration: BoxDecoration(
            color: AppTheme.surfaceSecondaryDark,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: options.map((option) {
              final isSelected = option == selectedOption;
              return Expanded(
                child: GestureDetector(
                  onTap: () => onSelect(option),
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isSelected ? AppTheme.accent : Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      option,
                      style: TextStyle(
                        color: isSelected ? AppTheme.surfacePrimaryDark : AppTheme.textPrimaryDark,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}
