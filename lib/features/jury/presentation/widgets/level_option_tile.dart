import 'package:flutter/material.dart';

import '../../../../core/feedback/app_haptics.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/widgets/app_motion.dart';
import '../../../../core/widgets/translatable_text.dart';
import '../../../settings/presentation/settings_copy.dart';
import '../../domain/rubric_levels.dart';

String _fmtPts(double value) {
  if (value % 1 == 0) return value.toStringAsFixed(0);
  var text = value.toStringAsFixed(2);
  text = text.replaceFirst(RegExp(r'0+$'), '');
  text = text.replaceFirst(RegExp(r'\.$'), '');
  return text;
}

String levelRangeLabel(RubricLevel level) {
  if (level.minThreshold != null) {
    return 'Rango: ${_fmtPts(level.minThreshold!)} - ${_fmtPts(level.points)} pts';
  }
  if (level.points > 0) {
    return 'Rango: 0 - ${_fmtPts(level.points)} pts';
  }
  return 'Puntaje fijo: 0 pts';
}

class LevelOptionTile extends StatelessWidget {
  const LevelOptionTile({
    super.key,
    required this.level,
    required this.selected,
    required this.enabled,
    required this.onSelected,
  });

  final RubricLevel level;
  final bool selected;
  final bool enabled;
  final VoidCallback? onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final copy = SettingsCopy.of(context);
    final label = level.label.isEmpty ? level.heading : level.label;
    final pointsPill = '${_fmtPts(level.points)} ${copy.t('pts')}';

    return Semantics(
      selected: selected,
      button: true,
      enabled: enabled,
      label: '$label, $pointsPill',
      hint: level.text,
      excludeSemantics: true,
      child: Material(
        color: selected
            ? scheme.primary.withValues(alpha: 0.08)
            : scheme.surface,
        child: InkWell(
          onTap: enabled
              ? () {
                  AppHaptics.selection();
                  onSelected?.call();
                }
              : null,
          child: AnimatedContainer(
            duration:
                AppMotion.reduced(context) ? Duration.zero : AppMotion.quick,
            curve: AppMotion.emphasized,
            constraints: const BoxConstraints(minHeight: 56),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.m,
              vertical: AppSpacing.m,
            ),
            decoration: BoxDecoration(
              border: Border(
                left: BorderSide(
                  color: selected ? scheme.primary : Colors.transparent,
                  width: 3,
                ),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: _RadioIndicator(
                        selected: selected,
                        enabled: enabled,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: TranslatableText(
                                  label,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: selected ? scheme.primary : null,
                                  ),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.s),
                              _PointsPill(
                                label: pointsPill,
                                selected: selected,
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            levelRangeLabel(level),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (level.text.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.s),
                  Padding(
                    padding: const EdgeInsets.only(left: 32),
                    child: TranslatableText(
                      level.text,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurface,
                        height: 1.45,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RadioIndicator extends StatelessWidget {
  const _RadioIndicator({required this.selected, required this.enabled});

  final bool selected;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final borderColor = selected
        ? scheme.primary
        : enabled
            ? scheme.outline
            : scheme.outlineVariant;
    return AnimatedContainer(
      duration: AppMotion.reduced(context) ? Duration.zero : AppMotion.quick,
      width: 22,
      height: 22,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: borderColor, width: 2),
      ),
      child: AnimatedContainer(
        duration: AppMotion.reduced(context) ? Duration.zero : AppMotion.quick,
        width: selected ? 10 : 0,
        height: selected ? 10 : 0,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: scheme.primary,
        ),
      ),
    );
  }
}

class _PointsPill extends StatelessWidget {
  const _PointsPill({required this.label, required this.selected});

  final String label;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: selected
            ? scheme.primary
            : scheme.surfaceContainerHighest.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: selected ? scheme.onPrimary : scheme.onSurfaceVariant,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}
