import 'package:material_ui/material_ui.dart';

import '../../core/pipeline_models.dart';
import '../../theme/app_theme.dart';

class PipelineStepper extends StatelessWidget {
  const PipelineStepper({
    super.key,
    required this.steps,
    required this.currentIndex,
    required this.completed,
    this.compact = false,
  });

  final List<PipelineStep> steps;
  final int currentIndex;
  final bool completed;
  final bool compact;

  PipelineStepState _stateFor(int index) {
    if (completed || index < currentIndex) return PipelineStepState.completed;
    if (index == currentIndex) return PipelineStepState.active;
    return PipelineStepState.pending;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < steps.length; i++)
          _StepTile(
            step: steps[i],
            state: _stateFor(i),
            isLast: i == steps.length - 1,
            compact: compact,
          ),
      ],
    );
  }
}

class _StepTile extends StatelessWidget {
  const _StepTile({
    required this.step,
    required this.state,
    required this.isLast,
    required this.compact,
  });

  final PipelineStep step;
  final PipelineStepState state;
  final bool isLast;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final active = state == PipelineStepState.active;
    final done = state == PipelineStepState.completed;
    final color = done
        ? scheme.secondary
        : active
        ? scheme.primary
        : scheme.outlineVariant;
    final bg = done
        ? scheme.secondary.withValues(alpha: 0.14)
        : active
        ? scheme.primary.withValues(alpha: 0.12)
        : scheme.surfaceContainerHighest.withValues(alpha: 0.35);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 42,
            child: Column(
              children: [
                AnimatedContainer(
                  duration: AppMotion.medium,
                  curve: AppMotion.ease,
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: color.withValues(alpha: done || active ? 1 : 0.6),
                      width: active ? 1.8 : 1,
                    ),
                  ),
                  child: Icon(
                    done ? Icons.check_rounded : step.icon,
                    size: 17,
                    color: done || active ? color : scheme.onSurfaceVariant,
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      decoration: BoxDecoration(
                        color: done
                            ? scheme.secondary.withValues(alpha: 0.4)
                            : scheme.outlineVariant.withValues(alpha: 0.35),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(top: 4, bottom: isLast ? 0 : 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          step.title,
                          style: TextStyle(
                            fontWeight: active || done
                                ? FontWeight.w700
                                : FontWeight.w500,
                            fontSize: 13.5,
                            color: done || active
                                ? scheme.onSurface
                                : scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      if (step.metric != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            step.metric!,
                            style: TextStyle(
                              fontSize: 10.5,
                              color: color,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    active ? (step.detail ?? step.subtitle) : step.subtitle,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontSize: 11.5,
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
