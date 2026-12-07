import 'package:flutter/material.dart';
import 'package:thuraya/core/theme/app_colors.dart';
import 'package:thuraya/core/theme/app_text_styles.dart';
import 'package:thuraya/core/theme/thuraya_motion.dart';

/// [child] inherits its text and icon color from the selected state.
typedef AccountChoice<T> = ({T value, String id, String label, Widget child});

/// An account preference with a short set of choices on one line.
class AccountChoiceRow<T> extends StatelessWidget {
  const AccountChoiceRow({
    super.key,
    required this.icon,
    required this.title,
    required this.choices,
    required this.selected,
    required this.onSelected,
    this.subtitle,
    this.choicesDirection,
    this.choiceWidth = 50,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final List<AccountChoice<T>> choices;
  final T? selected;
  final ValueChanged<T> onSelected;

  /// Keeps the choices in a fixed order regardless of the app's direction.
  final TextDirection? choicesDirection;
  final double choiceWidth;

  @override
  Widget build(BuildContext context) {
    final duration = ThurayaMotion.duration(context, ThurayaMotion.selection);
    final selectedIndex = choices.indexWhere((c) => c.value == selected);
    return Material(
      color: context.colors.surface,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 6, 8, 6),
        child: Row(
          children: [
            Icon(icon, size: 22, color: context.colors.textSecondary),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: context.styles.homeCardTitle),
                  if (subtitle case final subtitle?)
                    Text(subtitle, style: context.styles.homeCategory),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Directionality(
              textDirection: choicesDirection ?? Directionality.of(context),
              child: SizedBox(
                width: choiceWidth * choices.length,
                child: Material(
                  color: context.colors.panel,
                  clipBehavior: Clip.antiAlias,
                  borderRadius: BorderRadius.circular(14),
                  child: Stack(
                    children: [
                      if (selectedIndex >= 0)
                        Positioned.fill(
                          child: Padding(
                            padding: const EdgeInsets.all(3),
                            child: AnimatedAlign(
                              duration: duration,
                              curve: Curves.easeOutCubic,
                              alignment: AlignmentDirectional(
                                2 * selectedIndex / (choices.length - 1) - 1,
                                0,
                              ),
                              child: FractionallySizedBox(
                                widthFactor: 1 / choices.length,
                                heightFactor: 1,
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: context.colors.selection,
                                    borderRadius: BorderRadius.circular(11),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      Row(
                        children: [
                          for (final choice in choices)
                            Expanded(
                              child: _Choice(
                                choice: choice,
                                selected: choice.value == selected,
                                duration: duration,
                                onTap: () => onSelected(choice.value),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({
    required this.choice,
    required this.selected,
    required this.duration,
    required this.onTap,
  });

  final AccountChoice<Object?> choice;
  final bool selected;
  final Duration duration;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected
        ? context.colors.primary
        : context.colors.textSecondary;
    return Semantics(
      button: true,
      selected: selected,
      label: choice.label,
      child: InkWell(
        key: ValueKey(choice.id),
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: ExcludeSemantics(
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Center(
              child: IconTheme.merge(
                data: IconThemeData(color: color, size: 21),
                child: AnimatedDefaultTextStyle(
                  duration: duration,
                  curve: Curves.easeOutCubic,
                  style: context.styles.homeCategory.copyWith(
                    fontFamily: AppTextStyles.fontFamily,
                    color: color,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                  child: choice.child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
