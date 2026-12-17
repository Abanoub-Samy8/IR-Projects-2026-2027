import 'package:material_ui/material_ui.dart';

import '../core/app_language.dart';
import '../core/example_questions.dart';
import '../data/models/library_models.dart';
import '../state/ask_controller.dart';
import '../state/library_controller.dart';
import '../state/query_pipeline_controller.dart';
import 'pipeline/query_pipeline_dialog.dart';
import 'widgets/bottom_padding.dart';
import 'widgets/health_badge.dart';
import 'widgets/question_composer.dart';
import 'widgets/result_panel.dart';
import 'widgets/search_mode_selector.dart';

class AskScreen extends StatefulWidget {
  const AskScreen({
    super.key,
    required this.controller,
    required this.libraryController,
  });

  final AskController controller;
  final LibraryController libraryController;

  @override
  State<AskScreen> createState() => _AskScreenState();
}

class _AskScreenState extends State<AskScreen> {
  final QueryPipelineController _pipeline = QueryPipelineController();

  @override
  void dispose() {
    _pipeline.dispose();
    super.dispose();
  }

  Future<void> _ask(String question) async {
    _pipeline.start();
    final dialogFuture = showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) =>
          QueryPipelineDialog(
            controller: _pipeline,
            question: question,
            mode: widget.controller.searchMode,
          ),
    );
    await widget.controller.ask(question);
    if (!mounted) return;
    final response = widget.controller.response;
    if (widget.controller.state == AskState.success ||
        widget.controller.state == AskState.refusal) {
      _pipeline.markCompleted(
        sourceCount: response?.sources.length ?? 0,
        topScore: response?.sources.isNotEmpty == true
            ? response!.sources.first.score
            : null,
      );
    } else {
      _pipeline.markFailed(
        widget.controller.errorMessage ?? 'The request did not complete.',
      );
    }
    await dialogFuture;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge(<Listenable>[
        widget.controller,
        widget.libraryController,
      ]),
      builder: (context, _) {
        final controller = widget.controller;
        final scheme = Theme.of(context).colorScheme;
        final suggestions = ExampleQuestions.forLibrary(
          widget.libraryController.library?.documents ?? const <LibraryDocument>[],
        );
        return LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 980;
            final body = wide
                ? _wide(context, controller, suggestions)
                : _narrow(context, controller, suggestions);
            return Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    scheme.primary.withValues(alpha: 0.04),
                    scheme.surface,
                  ],
                  stops: const [0, 0.3],
                ),
              ),
              child: body,
            );
          },
        );
      },
    );
  }

  Widget _wide(
    BuildContext context,
    AskController controller,
    List<String> suggestions,
  ) {
    return SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.fromLTRB(
        24,
        20,
        24,
        BottomPadding.of(context, minimum: 96),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1320),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 5,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _hero(context, controller),
                    const SizedBox(height: 16),
                    QuestionComposer(
                      onSubmit: _ask,
                      isLoading: controller.isLoading,
                      recentQuestions: controller.recentQuestions,
                      suggestions: suggestions,
                      pendingQuestion: controller.pendingQuestion,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                flex: 6,
                child: ResultPanel(
                  controller: controller,
                  onSuggestionTap: _ask,
                  onRetry: controller.refreshHealth,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _narrow(
    BuildContext context,
    AskController controller,
    List<String> suggestions,
  ) {
    return SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        BottomPadding.of(context, minimum: 96),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _hero(context, controller),
              const SizedBox(height: 14),
              QuestionComposer(
                onSubmit: _ask,
                isLoading: controller.isLoading,
                recentQuestions: controller.recentQuestions,
                suggestions: suggestions,
                pendingQuestion: controller.pendingQuestion,
              ),
              const SizedBox(height: 20),
              ResultPanel(
                controller: controller,
                onSuggestionTap: _ask,
                onRetry: controller.refreshHealth,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _hero(BuildContext context, AskController controller) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            scheme.primary.withValues(alpha: 0.14),
            scheme.secondary.withValues(alpha: 0.08),
            scheme.surfaceContainerLow,
          ],
        ),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _pill(
                context,
                Icons.auto_awesome_rounded,
                AppStrings.of(context, 'Grounded RAG', 'RAG مدعوم بالمصادر'),
                scheme.primary,
              ),
              HealthBadge(
                controller: controller,
                onRefresh: controller.refreshHealth,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            AppStrings.of(
              context,
              'Ask your indexed corpus.\nGet grounded answers.',
              'اسأل مستنداتك المفهرسة.\nواحصل على إجابات مدعومة بالمصادر.',
            ),
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              height: 1.2,
              letterSpacing: -0.6,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            AppStrings.of(
              context,
              'Questions are answered from indexed documents only. Every response includes source evidence, or a clear refusal when context is missing.',
              'تُجاب الأسئلة من المستندات المفهرسة فقط. كل إجابة تتضمن أدلة من المصادر، أو رفضًا واضحًا عند غياب السياق.',
            ),
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: scheme.onSurfaceVariant, height: 1.6),
          ),
          const SizedBox(height: 18),
          SearchModeSelector(
            mode: controller.searchMode,
            enabled: !controller.isLoading,
            onChanged: controller.setSearchMode,
          ),
        ],
      ),
    );
  }

  Widget _pill(BuildContext context, IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
