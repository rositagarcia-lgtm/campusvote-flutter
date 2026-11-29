import 'package:flutter/material.dart';

import '../../../../core/feedback/app_haptics.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_motion.dart';
import '../../../../core/widgets/translatable_text.dart';
import '../../../settings/presentation/settings_copy.dart';
import '../../domain/rubric_levels.dart';

/// Criterio de la rúbrica. Si trae niveles, el jurado elige una tarjeta;
/// si no, sigue siendo una casilla.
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
        description: description,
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
                          '${formatRubricPoints(points!)} ${SettingsCopy.of(context).t('puntos')}',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: scheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                      if (description != null && description!.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.xs),
                        TranslatableText(description!,
                            style: theme.textTheme.bodySmall),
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
    required this.description,
    required this.maxPoints,
    required this.levels,
    required this.selectedPoints,
    required this.selectedLevelId,
    required this.enabled,
    required this.onSelected,
  });

  final String title;
  final String? description;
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
    final copy = SettingsCopy.of(context);
    final selected = selectedPoints != null;
    final badgeLabel = selected
        ? '${formatRubricPoints(selectedPoints!)} / ${formatRubricPoints(maxPoints)} ${copy.t('pts')}'
        : '${formatRubricPoints(maxPoints)} ${copy.t('pts')}';
    final showGeneralDescription = description != null &&
        description!.trim().isNotEmpty &&
        parseRubricLevels(description, maxPoints) == null;
    final orderedLevels = [...levels]
      ..sort((a, b) {
        final byPosition = a.position.compareTo(b.position);
        if (byPosition != 0) return byPosition;
        return b.points.compareTo(a.points);
      });

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.m),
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
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TranslatableText(
                      title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s),
                  _PointsBadge(label: badgeLabel, selected: selected),
                ],
              ),
              if (showGeneralDescription) ...[
                const SizedBox(height: AppSpacing.xs),
                TranslatableText(
                  description!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    height: 1.35,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.m),
              for (final level in orderedLevels) ...[
                _LevelOption(
                  level: level,
                  selected: _levelSelected(level),
                  enabled: enabled,
                  onTap: enabled
                      ? () {
                          AppHaptics.selection();
                          onSelected?.call(level);
                        }
                      : null,
                ),
                if (level != orderedLevels.last)
                  const SizedBox(height: AppSpacing.s),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _PointsBadge extends StatelessWidget {
  const _PointsBadge({required this.label, required this.selected});

  final String label;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final bg = selected
        ? scheme.primary.withValues(alpha: 0.12)
        : scheme.surfaceContainerHighest.withValues(alpha: 0.65);
    final fg = selected ? scheme.primary : scheme.onSurfaceVariant;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: selected
              ? scheme.primary.withValues(alpha: 0.28)
              : scheme.outlineVariant,
        ),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: fg,
              fontWeight: FontWeight.w800,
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
    final copy = SettingsCopy.of(context);
    final pointsLabel = StringBuffer(formatRubricPoints(level.points))
      ..write(' ')
      ..write(copy.t('pts'));
    if (level.minThreshold != null) {
      pointsLabel
        ..write(' (>')
        ..write(formatRubricPoints(level.minThreshold!))
        ..write(')');
    }
    final semanticLabel = '${level.label}, ${pointsLabel.toString()}';

    return Semantics(
      selected: selected,
      button: true,
      enabled: enabled,
      label: semanticLabel,
      hint: level.text,
      excludeSemantics: true,
      child: Pressable(
        onTap: onTap,
        child: AnimatedContainer(
          duration:
              AppMotion.reduced(context) ? Duration.zero : AppMotion.quick,
          curve: AppMotion.emphasized,
          constraints: const BoxConstraints(minHeight: 56),
          decoration: BoxDecoration(
            color: selected
                ? Color.alphaBlend(
                    scheme.primary.withValues(alpha: 0.10),
                    scheme.surface,
                  )
                : scheme.surfaceContainerLowest,
            borderRadius: AppRadii.rMedium,
            border: Border.all(
              color: selected ? scheme.primary : scheme.outlineVariant,
              width: selected ? 1.8 : 1,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.m),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _LevelSelectionIndicator(
                      selected: selected,
                      enabled: enabled,
                    ),
                    const SizedBox(width: AppSpacing.s),
                    Expanded(
                      child: Wrap(
                        spacing: AppSpacing.s,
                        runSpacing: AppSpacing.xs,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          TranslatableText(
                            level.label.isEmpty ? level.heading : level.label,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: selected ? scheme.primary : null,
                            ),
                          ),
                          _LevelPointsPill(
                            label: pointsLabel.toString(),
                            selected: selected,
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
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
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

class _LevelPointsPill extends StatelessWidget {
  const _LevelPointsPill({required this.label, required this.selected});

  final String label;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: selected
            ? scheme.primary.withValues(alpha: 0.12)
            : scheme.surfaceContainerHighest.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: selected ? scheme.primary : scheme.onSurfaceVariant,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}

class _LevelSelectionIndicator extends StatelessWidget {
  const _LevelSelectionIndicator({
    required this.selected,
    required this.enabled,
  });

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
    return Padding(
      padding: const EdgeInsets.only(top: 1),
      child: AnimatedContainer(
        duration: AppMotion.reduced(context) ? Duration.zero : AppMotion.quick,
        width: 24,
        height: 24,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: selected ? scheme.primary : Colors.transparent,
          border: Border.all(color: borderColor, width: 1.8),
        ),
        child: selected
            ? Icon(
                PhosphorIconsBold.check,
                size: 14,
                color: scheme.onPrimary,
              )
            : null,
      ),
    );
  }
}
