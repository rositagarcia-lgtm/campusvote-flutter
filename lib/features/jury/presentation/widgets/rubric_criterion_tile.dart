import 'package:flutter/material.dart';

import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_motion.dart';
import '../../../../core/widgets/translatable_text.dart';
import '../../../settings/presentation/settings_copy.dart';
import '../../domain/rubric_levels.dart';

/// Criterio de la rúbrica. Si la descripción trae los cuatro niveles, el jurado
/// elige uno. Si es un texto suelto, sigue siendo una casilla.
class RubricCriterionTile extends StatelessWidget {
  const RubricCriterionTile({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
    this.description,
    this.enabled = true,
    this.position,
    this.points,
    this.levels,
    this.selectedPoints,
    this.selectedLevelId,
    this.onSelected,
  });

  final String title;
  final String? description;
  final bool value;
  final int? position;
  final double? points;
  final List<RubricLevel>? levels;
  final double? selectedPoints;
  final String? selectedLevelId;
  final ValueChanged<RubricLevel>? onSelected;

  /// `false` cuando la hoja ya se finalizó: el backend responde 409.
  final bool enabled;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final duration =
        AppMotion.reduced(context) ? Duration.zero : AppMotion.medium;
    final levels = this.levels;
    if (levels != null) {
      return _LevelCriterion(
        title: title,
        maxPoints: points ?? 0,
        levels: levels,
        selectedPoints: selectedPoints,
        selectedLevelId: selectedLevelId,
        enabled: enabled,
        onSelected: onSelected,
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s),
      child: Semantics(
        checked: value,
        enabled: enabled,
        label: position != null ? '$position. $title' : title,
        hint: description,
        onTap: enabled ? () => onChanged(!value) : null,
        excludeSemantics: true,
        child: Pressable(
          onTap: enabled ? () => onChanged(!value) : null,
          child: AnimatedContainer(
            duration: duration,
            curve: AppMotion.emphasized,
            padding: const EdgeInsets.all(AppSpacing.m),
            decoration: BoxDecoration(
              color: value
                  ? Color.alphaBlend(
                      scheme.primary.withValues(alpha: 0.08),
                      scheme.surface,
                    )
                  : scheme.surface,
              borderRadius: AppRadii.rLarge,
              border: Border.all(
                color: value ? scheme.primary : scheme.outlineVariant,
                width: value ? 1.6 : 1,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _CheckBubble(
                  checked: value,
                  position: position,
                  enabled: enabled,
                  duration: duration,
                ),
                const SizedBox(width: AppSpacing.m),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TranslatableText(
                        title,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (points != null) ...[
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          '${points!.toStringAsFixed(points! % 1 == 0 ? 0 : 2)} ${SettingsCopy.of(context).t('puntos')}',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: scheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                      if (description != null && description!.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.xs),
                        TranslatableText(description!, style: theme.textTheme.bodySmall),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Número del criterio que se convierte en check al marcarlo.
class _CheckBubble extends StatelessWidget {
  const _CheckBubble({
    required this.checked,
    required this.position,
    required this.enabled,
    required this.duration,
  });

  final bool checked;
  final int? position;
  final bool enabled;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return AnimatedContainer(
      duration: duration,
      curve: AppMotion.emphasized,
      width: 32,
      height: 32,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: checked ? scheme.primary : scheme.surface,
        border: Border.all(
          color: checked
              ? scheme.primary
              : enabled
                  ? scheme.outline
                  : scheme.outlineVariant,
          width: 1.6,
        ),
      ),
      child: AnimatedSwitcher(
        duration: duration,
        transitionBuilder: (child, anim) => ScaleTransition(
          scale: CurvedAnimation(parent: anim, curve: Curves.easeOutBack),
          child: child,
        ),
        child: checked
            ? Icon(
                PhosphorIconsBold.check,
                key: const ValueKey('on'),
                size: 16,
                color: scheme.onPrimary,
              )
            : Text(
                position?.toString() ?? '',
                key: const ValueKey('off'),
                style: theme.textTheme.labelLarge?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
              ),
      ),
    );
  }
}

class _LevelCriterion extends StatelessWidget {
  const _LevelCriterion({
    required this.title,
    required this.maxPoints,
    required this.levels,
    required this.selectedPoints,
    required this.selectedLevelId,
    required this.enabled,
    required this.onSelected,
  });

  final String title;
  final double maxPoints;
  final List<RubricLevel> levels;
  final double? selectedPoints;
  final String? selectedLevelId;
  final bool enabled;
  final ValueChanged<RubricLevel>? onSelected;

  bool _levelSelected(RubricLevel level) {
    if (selectedLevelId != null && level.id != null) {
      return selectedLevelId == level.id;
    }
    return sameRubricPoints(selectedPoints, level.points);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: scheme.surface,
          borderRadius: AppRadii.rLarge,
          border: Border.all(color: scheme.outlineVariant),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.m),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TranslatableText(
                title,
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (levels.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  '${SettingsCopy.of(context).t('Máximo')} ${formatRubricPoints(maxPoints)}',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.s),
              for (final level in levels) ...[
                _LevelOption(
                  level: level,
                  selected: _levelSelected(level),
                  enabled: enabled,
                  onTap: enabled ? () => onSelected?.call(level) : null,
                ),
                if (level != levels.last) const SizedBox(height: AppSpacing.xs),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _LevelOption extends StatelessWidget {
  const _LevelOption({
    required this.level,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final RubricLevel level;
  final bool selected;
  final bool enabled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final points = '${formatRubricPoints(level.points)} pts';
    return Semantics(
      selected: selected,
      button: true,
      enabled: enabled,
      label: '${level.label}, $points',
      excludeSemantics: true,
      child: Pressable(
        onTap: onTap,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: selected
                ? scheme.primary.withValues(alpha: 0.08)
                : scheme.surface,
            borderRadius: AppRadii.rMedium,
            border: Border.all(
              color: selected ? scheme.primary : scheme.outlineVariant,
              width: selected ? 1.6 : 1,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.m,
              vertical: AppSpacing.s,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _LevelRadio(selected: selected, enabled: enabled),
                const SizedBox(width: AppSpacing.s),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TranslatableText(
                        level.heading,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: selected ? scheme.primary : null,
                        ),
                      ),
                      if (level.text.isNotEmpty)
                        TranslatableText(
                          level.text,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LevelRadio extends StatelessWidget {
  const _LevelRadio({required this.selected, required this.enabled});

  final bool selected;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 2),
      child: Container(
        width: 20,
        height: 20,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: selected
                ? scheme.primary
                : enabled
                    ? scheme.outline
                    : scheme.outlineVariant,
            width: 1.6,
          ),
        ),
        child: selected
            ? Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: scheme.primary,
                ),
              )
            : null,
      ),
    );
  }
}
