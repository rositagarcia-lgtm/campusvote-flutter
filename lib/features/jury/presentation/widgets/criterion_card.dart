import 'package:flutter/material.dart';

import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/widgets/translatable_text.dart';
import '../../../settings/presentation/settings_copy.dart';
import '../../domain/rubric_levels.dart';
import 'level_option_tile.dart';

class CriterionCard extends StatelessWidget {
  const CriterionCard({
    super.key,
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
  final ValueChanged<RubricLevel> onSelected;

  bool _levelSelected(RubricLevel level) {
    if (selectedLevelId != null && level.id != null) {
      return selectedLevelId == level.id;
    }
    return sameRubricPoints(selectedPoints, level.points);
  }

  String _fmt(double value) {
    if (value % 1 == 0) return value.toStringAsFixed(0);
    var text = value.toStringAsFixed(2);
    text = text.replaceFirst(RegExp(r'0+$'), '');
    text = text.replaceFirst(RegExp(r'\.$'), '');
    return text;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final copy = SettingsCopy.of(context);
    final hasSelection = selectedPoints != null;
    final badgeLabel = hasSelection
        ? '${_fmt(selectedPoints!)} / ${_fmt(maxPoints)} ${copy.t('pts')}'
        : '${_fmt(maxPoints)} ${copy.t('pts')}';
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
      child: Card(
        elevation: 1,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        color: scheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.5)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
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
                  _ScoreBadge(label: badgeLabel, selected: hasSelection),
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
              DecoratedBox(
                decoration: BoxDecoration(
                  border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.5)),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Column(
                    children: [
                      for (var i = 0; i < orderedLevels.length; i++) ...[
                        LevelOptionTile(
                          level: orderedLevels[i],
                          selected: _levelSelected(orderedLevels[i]),
                          enabled: enabled,
                          onSelected: () => onSelected(orderedLevels[i]),
                        ),
                        if (i != orderedLevels.length - 1)
                          Divider(
                            height: 1,
                            thickness: 1,
                            color: scheme.outlineVariant.withValues(alpha: 0.4),
                          ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ScoreBadge extends StatelessWidget {
  const _ScoreBadge({required this.label, required this.selected});

  final String label;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: selected
            ? scheme.primary.withValues(alpha: 0.12)
            : scheme.surfaceContainerHighest.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: selected
              ? scheme.primary.withValues(alpha: 0.3)
              : scheme.outlineVariant,
        ),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: selected ? scheme.primary : scheme.onSurfaceVariant,
              fontWeight: FontWeight.w800,
            ),
      ),
    );
  }
}
