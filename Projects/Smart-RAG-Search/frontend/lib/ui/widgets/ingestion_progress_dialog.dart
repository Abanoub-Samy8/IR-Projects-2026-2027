import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../core/app_language.dart';
import '../../core/example_questions.dart';
import '../../data/models/library_models.dart';
import '../../state/library_controller.dart';
import 'ranking_insight_card.dart';

/// A visual walkthrough of the real backend ingestion pipeline.
///
/// The stage shown is driven by `GET /ingest/{job_id}`; the animation only
/// decorates that state, so it never claims a step finished before it did.
class IngestionProgressDialog extends StatefulWidget {
  const IngestionProgressDialog({
    super.key,
    required this.controller,
    required this.url,
    this.onExampleQuestion,
  });

  final LibraryController controller;
  final String url;
  final void Function(String question)? onExampleQuestion;

  @override
  State<IngestionProgressDialog> createState() =>
      _IngestionProgressDialogState();
}

enum _StageStatus { done, active, pending, failed }

class _Step {
  const _Step({
    required this.icon,
    required this.title,
    required this.detail,
    required this.color,
  });

  final IconData icon;
  final String title;
  final String detail;
  final Color color;
}

List<_Step> _steps(BuildContext context) => <_Step>[
  _Step(
    icon: Icons.hourglass_top_rounded,
    title: AppStrings.of(context, 'Queued', 'في الانتظار'),
    detail: AppStrings.of(
      context,
      'Preparing the ingestion job',
      'جارٍ تجهيز مهمة الإضافة',
    ),
    color: const Color(0xFF607D8B),
  ),
  _Step(
    icon: Icons.public_rounded,
    title: AppStrings.of(context, 'Crawling', 'الجلب'),
    detail: AppStrings.of(
      context,
      'Fetching the page politely',
      'جارٍ جلب الصفحة بشكل منظم',
    ),
    color: const Color(0xFF2979FF),
  ),
  _Step(
    icon: Icons.text_snippet_outlined,
    title: AppStrings.of(context, 'Extraction', 'الاستخراج'),
    detail: AppStrings.of(
      context,
      'Removing navigation and boilerplate',
      'إزالة عناصر التنقل والمحتوى المتكرر',
    ),
    color: const Color(0xFF00897B),
  ),
  _Step(
    icon: Icons.tune_rounded,
    title: AppStrings.of(context, 'Preprocessing', 'المعالجة المسبقة'),
    detail: AppStrings.of(
      context,
      'Deduplicating, cleaning and chunking',
      'إزالة التكرار والتنظيف والتقسيم',
    ),
    color: const Color(0xFF7B1FA2),
  ),
  _Step(
    icon: Icons.account_tree_outlined,
    title: AppStrings.of(context, 'Indexing', 'الفهرسة'),
    detail: AppStrings.of(
      context,
      'Building the TF-IDF search index',
      'بناء فهرس البحث TF-IDF',
    ),
    color: const Color(0xFFEF6C00),
  ),
  _Step(
    icon: Icons.travel_explore_outlined,
    title: AppStrings.of(context, 'Semantic / Vector Index', 'الفهرس الدلالي / المتجهي'),
    detail: AppStrings.of(
      context,
      'Storing chunk vectors for semantic similarity search',
      'تخزين متجهات المقاطع للبحث الدلالي بالتشابه',
    ),
    color: const Color(0xFF00A896),
  ),
];

int _stageIndex(String stage) {
  switch (stage) {
    case 'crawling':
      return 1;
    case 'extracting':
      return 2;
    case 'preprocessing':
      return 3;
    case 'indexing':
      return 4;
    case 'completed':
      return 5;
    default:
      return 0;
  }
}

class _IngestionProgressDialogState extends State<IngestionProgressDialog>
    with TickerProviderStateMixin {
  late final AnimationController _pulse;
  late final AnimationController _success;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat();
    _success = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    widget.controller.addListener(_onControllerChanged);
    _onControllerChanged();
  }

  void _onControllerChanged() {
    final job = widget.controller.job;
    if (job != null &&
        job.isDone &&
        _success.status != AnimationStatus.completed) {
      _success.forward(from: 0);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerChanged);
    _pulse.dispose();
    _success.dispose();
    super.dispose();
  }

  String get _host {
    final uri = Uri.tryParse(widget.url);
    return uri == null || uri.host.isEmpty ? widget.url : uri.host;
  }

  LibraryDocument? _readyDocument(IngestJob job) {
    for (final document in widget.controller.library?.documents ?? const []) {
      if (document.id == job.documentId) return document;
    }
    return null;
  }

  String _readyTitle(IngestJob job) =>
      _readyDocument(job)?.displayTitle ?? 'Document';

  void _useExample(String question) {
    Navigator.of(context).pop();
    widget.onExampleQuestion?.call(question);
  }

  @override
  Widget build(BuildContext context) {
    final steps = _steps(context);
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final job = widget.controller.job;
        final done = job?.isDone ?? false;
        final failed = job?.isFailed ?? false;
        final current = done
            ? steps.length
            : _stageIndex(job?.stage ?? 'queued');
        final scheme = Theme.of(context).colorScheme;
        final title = job == null ? 'Document' : _readyTitle(job);
        final doc = widget.controller.library?.documents
            .where((d) => d.url == widget.url || d.id == (job?.documentId ?? ''))
            .cast<LibraryDocument?>()
            .firstWhere((d) => d != null, orElse: () => null);
        final examples = doc != null
            ? ExampleQuestions.forDocument(doc)
            : ExampleQuestions.forDocument(
                LibraryDocument(
                  id: '',
                  url: widget.url,
                  title: title,
                  chunkCount: 0,
                  wordCount: 0,
                  sizeBytes: 0,
                  createdAt: '',
                  status: 'ready',
                ),
              );

        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Banner(
                    done: done,
                    failed: failed,
                    host: _host,
                    pulse: _pulse,
                    success: _success,
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 22, 24, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (done)
                          _ReadyPanel(
                            animation: _success,
                            title: job != null ? _readyTitle(job) : 'Document',
                            chunkCount: job == null
                                ? 0
                                : (_readyDocument(job)?.chunkCount ?? 0),
                            examples: examples,
                            onExampleSelected: _useExample,
                          )
                        else ...[
                          if (failed) ...[
                            _FailurePanel(message: job?.message ?? ''),
                            const SizedBox(height: 18),
                          ],
                          for (var i = 0; i < steps.length; i++)
                            _StepTile(
                              step: steps[i],
                              status: failed && i == current
                                  ? _StageStatus.failed
                                  : i < current
                                  ? _StageStatus.done
                                  : i == current
                                  ? _StageStatus.active
                                  : _StageStatus.pending,
                              pulse: _pulse,
                              isLast: i == steps.length - 1,
                            ),
                          if (!failed) ...[
                            const SizedBox(height: 6),
                            TweenAnimationBuilder<double>(
                              tween: Tween<double>(
                                begin: 0,
                                end: job?.progress ?? 0,
                              ),
                              duration: const Duration(milliseconds: 450),
                              curve: Curves.easeOutCubic,
                              builder: (context, value, _) =>
                                  LinearProgressIndicator(
                                    value: value,
                                    minHeight: 7,
                                    backgroundColor: scheme.primary.withValues(
                                      alpha: 0.12,
                                    ),
                                    color: scheme.primary,
                                  ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              job?.message ??
                                  AppStrings.of(
                                    context,
                                    'Starting ingestion…',
                                    'بدء الإضافة…',
                                  ),
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: scheme.onSurfaceVariant),
                            ),
                          ],
                        ],
                        const SizedBox(height: 18),
                        FilledButton(
                          onPressed: done || failed
                              ? () => Navigator.of(context).pop()
                              : null,
                          child: Text(
                            done || failed
                                ? AppStrings.of(context, 'Done', 'تم')
                                : AppStrings.of(
                                    context,
                                    'Preparing document…',
                                    'جارٍ تجهيز المستند…',
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({
    required this.done,
    required this.failed,
    required this.host,
    required this.pulse,
    required this.success,
  });

  final bool done;
  final bool failed;
  final String host;
  final Animation<double> pulse;
  final Animation<double> success;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 22, 24, 24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: failed
              ? <Color>[scheme.error, scheme.error.withValues(alpha: 0.72)]
              : <Color>[scheme.primary, scheme.tertiary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Row(
        children: [
          AnimatedBuilder(
            animation: Listenable.merge(<Listenable>[pulse, success]),
            builder: (context, child) {
              if (done) {
                return ScaleTransition(
                  scale: CurvedAnimation(
                    parent: success,
                    curve: Curves.elasticOut,
                  ),
                  child: child,
                );
              }
              return RotationTransition(turns: pulse, child: child);
            },
            child: Icon(
              done
                  ? Icons.check_circle_rounded
                  : failed
                  ? Icons.error_outline_rounded
                  : Icons.sync_rounded,
              color: Colors.white,
              size: 34,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  done
                      ? AppStrings.of(
                          context,
                          'Document is ready',
                          'المستند جاهز',
                        )
                      : failed
                      ? AppStrings.of(
                          context,
                          'Ingestion failed',
                          'فشلت الإضافة',
                        )
                      : AppStrings.of(
                          context,
                          'Adding to corpus',
                          'جارٍ الإضافة إلى المجموعة',
                        ),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  host,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StepTile extends StatelessWidget {
  const _StepTile({
    required this.step,
    required this.status,
    required this.pulse,
    required this.isLast,
  });

  final _Step step;
  final _StageStatus status;
  final Animation<double> pulse;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final complete = status == _StageStatus.done;
    final active = status == _StageStatus.active;
    final failed = status == _StageStatus.failed;
    final color = failed ? scheme.error : step.color;
    final labelColor = status == _StageStatus.pending
        ? scheme.onSurfaceVariant.withValues(alpha: 0.6)
        : failed
        ? scheme.error
        : scheme.onSurface;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 44,
          child: Column(
            children: [
              AnimatedBuilder(
                animation: pulse,
                builder: (context, child) {
                  final bounce = 0.5 + 0.5 * sin(pulse.value * 2 * pi);
                  return Transform.scale(
                    scale: active ? 1 + 0.09 * bounce : 1,
                    child: child,
                  );
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 350),
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: complete || failed
                        ? color
                        : color.withValues(alpha: active ? 0.18 : 0.07),
                    border: Border.all(
                      color: color,
                      width: active || failed ? 2 : 1,
                    ),
                  ),
                  child: Icon(
                    complete
                        ? Icons.check_rounded
                        : failed
                        ? Icons.close_rounded
                        : step.icon,
                    color: complete || failed ? Colors.white : color,
                    size: 18,
                  ),
                ),
              ),
              if (!isLast)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 350),
                  width: 2,
                  height: 30,
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  color: complete
                      ? color.withValues(alpha: 0.55)
                      : color.withValues(alpha: 0.16),
                ),
            ],
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 7, bottom: 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  step.title,
                  style: TextStyle(
                    color: labelColor,
                    fontWeight: active || complete || failed
                        ? FontWeight.w700
                        : FontWeight.w500,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  step.detail,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontSize: 11.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ReadyPanel extends StatelessWidget {
  const _ReadyPanel({
    required this.animation,
    required this.title,
    required this.chunkCount,
    required this.examples,
    required this.onExampleSelected,
  });

  final Animation<double> animation;
  final String title;
  final int chunkCount;
  final List<String> examples;
  final void Function(String question) onExampleSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ScaleTransition(
      scale: CurvedAnimation(parent: animation, curve: Curves.elasticOut),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: scheme.primary.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: scheme.primary.withValues(alpha: 0.25)),
        ),
        child: Column(
          children: [
            Icon(Icons.check_circle_rounded, color: scheme.primary, size: 38),
            const SizedBox(height: 10),
            Text(
              AppStrings.of(context, 'Document is ready', 'المستند جاهز'),
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: scheme.primary,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              AppStrings.of(
                context,
                '“$title” is indexed and can now be asked about in the Ask tab.',
                'تمت فهرسة “$title” ويمكنك الآن طرح الأسئلة عنه في تبويب اسأل.',
              ),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant, height: 1.5),
            ),
            const SizedBox(height: 14),
            RankingInsightCard(title: title, chunkCount: chunkCount),
            const SizedBox(height: 14),
            Text(
              AppStrings.of(context, 'Try asking', 'جرّب أن تسأل'),
              style: Theme.of(context).textTheme.labelLarge
                  ?.copyWith(color: scheme.primary),
            ),
            const SizedBox(height: 8),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final example in examples)
                  ActionChip(
                    label: Text(
                      example,
                      style: const TextStyle(fontSize: 11.5),
                    ),
                    onPressed: () => onExampleSelected(example),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _FailurePanel extends StatelessWidget {
  const _FailurePanel({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: scheme.error.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: scheme.error.withValues(alpha: 0.25)),
      ),
      child: Column(
        children: [
          Icon(Icons.error_outline_rounded, color: scheme.error, size: 34),
          const SizedBox(height: 10),
          Text(
            message.isEmpty
                ? AppStrings.of(
                    context,
                    'The ingestion job could not be completed.',
                    'تعذر إكمال مهمة الإضافة.',
                  )
                : message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: scheme.error),
          ),
        ],
      ),
    );
  }
}
