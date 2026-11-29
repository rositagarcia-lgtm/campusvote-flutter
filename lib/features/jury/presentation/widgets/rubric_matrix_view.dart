import 'package:flutter/material.dart';

import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_motion.dart';
import '../../../../core/widgets/translatable_text.dart';
import '../../../settings/presentation/settings_copy.dart';
import '../../data/models/jury_models.dart';
import '../../domain/rubric_levels.dart';
import '../providers/jury_providers.dart';
import '../state/rubric_state.dart';
import 'criterion_card.dart';

/// Lista de criterios en formato matriz (Canvas-like).
/// Usa CriterionCard para criterios con niveles y fallback legacy para los demás.
class RubricMatrixView extends StatelessWidget {
  const RubricMatrixView({
    super.key,
    required this.state,
    required this.controller,
  });

  final RubricFormState state;
  final RubricFormController controller;

  @override
  Widget build(BuildContext context) {
    final evaluation = state.evaluation!;
    final criteria = evaluation.rubric.criteria;

    return Column(
      children: [
        for (var i = 0; i < criteria.length; i++)
          AppMotion.reveal(
            i + 1,
            _buildCriterion(context, criteria[i]),
          ),
      ],
    );
  }

  Widget _buildCriterion(BuildContext context, RubricCriterionModel criterion) {
    final levels = criterion.choice;
    if (levels != null && levels.isNotEmpty) {
      return CriterionCard(
        title: criterion.name,
        description: criterion.description,
        maxPoints: criterion.points,
        levels: levels,
        selectedPoints: state.answers[criterion.id],
        selectedLevelId: state.levelIds[criterion.id],
        enabled: !state.locked,
        onSelected: (level) => controller.selectLevel(criterion.id, level),
      );
    }

    // Fallback legacy: criterio sin niveles estructurados.
    final selected = (state.answers[criterion.id] ?? 0) > 0;
    return _LegacyCriterionTile(
      position: criterion.position,
      title: criterion.name,
      description: criterion.description,
      points: criterion.points,
      value: selected,
      enabled: !state.locked,
      onChanged: (_) => controller.select(
        criterion.id,
        selected ? 0 : criterion.points,
      ),
    );
  }
}

class _LegacyCriterionTile extends StatelessWidget {
  const _LegacyCriterionTile({
    required this.position,
    required this.title,
    required this.description,
    required this.points,
    required this.value,
    required this.enabled,
    required this.onChanged,
  });

  final int position;
  final String title;
  final String? description;
  final double points;
  final bool value;
  final bool enabled;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final duration =
        AppMotion.reduced(context) ? Duration.zero : AppMotion.medium;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s),
      child: Semantics(
        checked: value,
        enabled: enabled,
        label: '$position. $title',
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
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        '${formatRubricPoints(points)} ${SettingsCopy.of(context).t('puntos')}',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: scheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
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

class _CheckBubble extends StatelessWidget {
  const _CheckBubble({
    required this.checked,
    required this.position,
    required this.enabled,
    required this.duration,
  });

  final bool checked;
  final int position;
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
                position.toString(),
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
