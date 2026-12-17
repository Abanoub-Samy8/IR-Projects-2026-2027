import 'package:material_ui/material_ui.dart';

import '../../core/app_language.dart';
import '../../data/models/ask_response.dart';
import '../../state/ask_controller.dart';
import '../../theme/app_theme.dart';
import 'answer_card.dart';
import 'refusal_card.dart';
import 'sources_section.dart';

class ResultPanel extends StatelessWidget {
  const ResultPanel({
    super.key,
    required this.controller,
    required this.onSuggestionTap,
    required this.onRetry,
  });

  final AskController controller;
  final ValueChanged<String> onSuggestionTap;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: AppMotion.medium,
      switchInCurve: AppMotion.ease,
      child: switch (controller.state) {
        AskState.loading => const _PendingView(key: ValueKey('loading')),
        AskState.success => _SuccessView(
          key: const ValueKey('success'),
          response: controller.response!,
        ),
        AskState.refusal => RefusalCard(
          key: const ValueKey('refusal'),
          onSuggestionTap: onSuggestionTap,
        ),
        AskState.error => _ErrorView(
          key: const ValueKey('error'),
          message:
              controller.errorMessage ??
              AppStrings.of(context, 'Something went wrong.', 'حدث خطأ ما.'),
          onRetry: onRetry,
        ),
        AskState.idle => const _IdleView(key: ValueKey('idle')),
      },
    );
  }
}

class _SuccessView extends StatelessWidget {
  const _SuccessView({super.key, required this.response});
  final AskResponse response;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      AnswerCard(response: response),
      const SizedBox(height: 14),
      SourcesSection(sources: response.sources),
    ],
  );
}

class _IdleView extends StatelessWidget {
  const _IdleView({super.key});
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 44),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: scheme.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.manage_search_rounded,
                size: 34,
                color: scheme.primary,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Ready for a grounded question',
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Text(
              'Ask something covered by your indexed corpus. I will answer from retrieved evidence and show the sources behind it.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: scheme.onSurfaceVariant, height: 1.6),
            ),
          ],
        ),
      ),
    );
  }
}

class _PendingView extends StatelessWidget {
  const _PendingView({super.key});
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          children: [
            const SizedBox(height: 8),
            SizedBox(
              width: 52,
              height: 52,
              child: CircularProgressIndicator(
                strokeWidth: 4,
                color: scheme.primary,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Tracing the RAG pipeline…',
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              'The live query dialog shows retrieval, context assembly, and grounded generation.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({super.key, required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      color: scheme.errorContainer.withValues(alpha: 0.25),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.error_outline_rounded, color: scheme.error),
                const SizedBox(width: 10),
                Text(
                  'Could not reach the backend',
                  style: TextStyle(
                    color: scheme.error,
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              message,
              style: TextStyle(color: scheme.onErrorContainer, height: 1.5),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Retry connection'),
            ),
          ],
        ),
      ),
    );
  }
}
