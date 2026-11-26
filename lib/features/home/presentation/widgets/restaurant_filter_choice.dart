import 'package:flutter/material.dart';
import 'package:thuraya/core/theme/app_colors.dart';
import 'package:thuraya/core/theme/app_text_styles.dart';
import 'package:thuraya/features/home/presentation/widgets/home_design.dart';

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
    labelStyle: AppTextStyles.homeCategory.copyWith(
      color: selected ? AppColors.primary : AppColors.textPrimary,
      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
    ),
    selected: selected,
    showCheckmark: false,
    materialTapTargetSize: MaterialTapTargetSize.padded,
    shape: const StadiumBorder(),
    selectedColor: HomeDesign.selection,
    backgroundColor: AppColors.panel,
    side: selected
        ? const BorderSide(color: AppColors.primary)
        : BorderSide.none,
    onSelected: onSelected,
  );
}
