import 'package:flutter/material.dart';
import 'package:thuraya/core/theme/app_colors.dart';
import 'package:thuraya/core/theme/app_text_styles.dart';

class RestaurantFilterChoice extends StatelessWidget {
  const RestaurantFilterChoice({
    super.key,
    required this.selected,
    required this.label,
    required this.onSelected,
  });

  final bool selected;
  final Widget label;
  final ValueChanged<bool>? onSelected;

  @override
  Widget build(BuildContext context) => FilterChip(
    label: label,
    labelStyle: context.styles.homeCategory.copyWith(
      color: selected ? context.colors.primary : context.colors.textPrimary,
      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
    ),
    selected: selected,
    showCheckmark: false,
    materialTapTargetSize: MaterialTapTargetSize.padded,
    shape: const StadiumBorder(),
    selectedColor: context.colors.selection,
    backgroundColor: context.colors.panel,
    side: selected
        ? BorderSide(color: context.colors.primary)
        : BorderSide.none,
    onSelected: onSelected,
  );
}
