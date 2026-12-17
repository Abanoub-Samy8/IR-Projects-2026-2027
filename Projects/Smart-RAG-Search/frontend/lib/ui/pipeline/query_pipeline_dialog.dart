import 'dart:async';
import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../../core/app_language.dart';
import '../../core/pipeline_models.dart';
import '../../core/search_mode.dart';
import '../../state/query_pipeline_controller.dart';
import '../../theme/app_theme.dart';
import 'pipeline_stepper.dart';

class QueryPipelineDialog extends StatefulWidget {
  const QueryPipelineDialog({
    super.key,
    required this.controller,
    required this.question,
    this.mode = SearchMode.hybrid,
  });

  final QueryPipelineController controller;
  final String question;
  final SearchMode mode;

  @override
  State<QueryPipelineDialog> createState() => _QueryPipelineDialogState();
}

class _QueryPipelineDialogState extends State<QueryPipelineDialog> {
  Timer? _ticker;

  List<PipelineStep> _localizedSteps(BuildContext context, SearchMode mode) =>
      <PipelineStep>[
    PipelineStep(
      id: 'query',
      title: AppStrings.of(context, 'Query received', 'تم استلام السؤال'),
      subtitle: AppStrings.of(
        context,
        'Normalize the user question',
        'تجهيز سؤال المستخدم',
      ),
      icon: Icons.chat_bubble_outline_rounded,
      detail: AppStrings.of(
        context,
        'Cleaning and preparing your question for retrieval.',
        'تنظيف السؤال وتجهيزه لعملية الاسترجاع.',
      ),
    ),
    PipelineStep(
      id: 'embed',
      title: AppStrings.of(
        context,
        'Query embedding / terms',
        'تمثيل السؤال / المصطلحات',
      ),
      subtitle: AppStrings.of(
        context,
        'Build a searchable representation',
        'بناء تمثيل قابل للبحث',
      ),
      icon: Icons.hub_outlined,
      detail: AppStrings.of(
        context,
        'Turning the question into TF-IDF/query terms.',
        'تحويل السؤال إلى مصطلحات/أوزان TF-IDF للبحث.',
      ),
    ),
    PipelineStep(
      id: 'retrieve',
      title: switch (mode) {
        SearchMode.hybrid => AppStrings.of(
            context,
            'Hybrid search (keyword + vectors)',
            'بحث هجين (كلمات + متجهات)',
          ),
        SearchMode.tfidf => AppStrings.of(
            context,
            'Keyword search (TF-IDF)',
            'بحث بالكلمات (TF-IDF)',
          ),
        SearchMode.semantic => AppStrings.of(
            context,
            'Semantic vector search',
            'بحث دلالي بالمتجهات',
          ),
      },
      subtitle: AppStrings.of(
        context,
        'Find relevant chunks',
        'إيجاد الأجزاء ذات الصلة',
      ),
      icon: Icons.manage_search_rounded,
      detail: switch (mode) {
        SearchMode.hybrid => AppStrings.of(
            context,
            'Combining TF-IDF cosine scores with vector similarity.',
            'دمج درجات TF-IDF الجيبية مع تشابه المتجهات.',
          ),
        SearchMode.tfidf => AppStrings.of(
            context,
            'Ranking chunks by boosted TF-IDF cosine similarity.',
            'ترتيب الأجزاء حسب تشابه TF-IDF الجيبي المعزز.',
          ),
        SearchMode.semantic => AppStrings.of(
            context,
            'Ranking chunks by nearest-neighbour embedding similarity.',
            'ترتيب الأجزاء حسب تشابه أقرب الجيران في المتجهات.',
          ),
      },
    ),
    PipelineStep(
      id: 'semantic',
      title: switch (mode) {
        SearchMode.hybrid => AppStrings.of(
            context,
            'Semantic ranking (vector DB)',
            'الترتيب الدلالي (قاعدة متجهات)',
          ),
        SearchMode.tfidf => AppStrings.of(
            context,
            'TF-IDF scoring',
            'حساب أوزان TF-IDF',
          ),
        SearchMode.semantic => AppStrings.of(
            context,
            'Nearest-neighbour ranking',
            'ترتيب أقرب الجيران',
          ),
      },
      subtitle: switch (mode) {
        SearchMode.hybrid => AppStrings.of(
            context,
            'Match meaning, not just keywords',
            'مطابقة المعنى وليس الكلمات فقط',
          ),
        SearchMode.tfidf => AppStrings.of(
            context,
            'Weight terms by frequency and rarity',
            'وزن المصطلحات بالتكرار والندرة',
          ),
        SearchMode.semantic => AppStrings.of(
            context,
            'Rank by embedding distance',
            'الترتيب حسب مسافة المتجهات',
          ),
      },
      icon: Icons.travel_explore_outlined,
      detail: switch (mode) {
        SearchMode.hybrid => AppStrings.of(
            context,
            'Nearest-neighbor lookup over the vector index to surface semantically close chunks.',
            'بحث أقرب الجيران في فهرس المتجهات لإبراز المقاطع الأقرب دلاليًا.',
          ),
        SearchMode.tfidf => AppStrings.of(
            context,
            'Applying the inverted-index TF-IDF weights and ranking boosts.',
            'تطبيق أوزان TF-IDF في الفهرس المعكوس وتعزيزات الترتيب.',
          ),
        SearchMode.semantic => AppStrings.of(
            context,
            'Using the vector index as the primary source of relevant chunks.',
            'استخدام فهرس المتجهات كمصدر أساسي للأجزاء ذات الصلة.',
          ),
      },
    ),
    PipelineStep(
      id: 'context',
      title: AppStrings.of(context, 'Context assembly', 'تجميع السياق'),
      subtitle: AppStrings.of(
        context,
        'Select grounded evidence',
        'اختيار الأدلة الداعمة',
      ),
      icon: Icons.inventory_2_outlined,
      detail: AppStrings.of(
        context,
        'Collecting top chunks and source metadata.',
        'جمع أفضل الأجزاء وبيانات المصادر.',
      ),
    ),
    PipelineStep(
      id: 'generate',
      title: AppStrings.of(context, 'LLM synthesis', 'توليد الإجابة بالنموذج'),
      subtitle: AppStrings.of(
        context,
        'Generate grounded answer',
        'توليد إجابة مدعومة بالسياق',
      ),
      icon: Icons.auto_awesome_rounded,
      detail: AppStrings.of(
        context,
        'The local model composes an answer from retrieved context.',
        'يقوم النموذج المحلي بصياغة الإجابة من السياق المسترجع.',
      ),
    ),
    PipelineStep(
      id: 'ready',
      title: AppStrings.of(context, 'Answer ready', 'الإجابة جاهزة'),
      subtitle: AppStrings.of(
        context,
        'Show answer and sources',
        'عرض الإجابة والمصادر',
      ),
      icon: Icons.check_circle_outline_rounded,
      detail: AppStrings.of(
        context,
        'Response is ready with citations.',
        'الاستجابة جاهزة مع الاستشهادات.',
      ),
    ),
  ];

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  String _elapsedLabel(Duration d) {
    final mm = d.inMinutes.toString().padLeft(2, '0');
    final ss = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$mm:$ss';
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final c = widget.controller;
        final steps = _localizedSteps(context, widget.mode);
        final active = c.completed
            ? steps.last
            : steps[c.currentIndex.clamp(0, steps.length - 1)];
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 20,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
              child: Container(
                constraints: const BoxConstraints(maxWidth: 820),
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: scheme.surface.withValues(alpha: 0.96),
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(
                    color: scheme.outlineVariant.withValues(alpha: 0.45),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: scheme.shadow.withValues(alpha: 0.12),
                      blurRadius: 40,
                      offset: const Offset(0, 16),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _header(context, scheme, c),
                    const SizedBox(height: 18),
                    _question(context, scheme),
                    const SizedBox(height: 18),
                    Flexible(
                      child: SingleChildScrollView(
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final wide = constraints.maxWidth >= 680;
                            final visual = _PipelineVisual(active: active);
                            final stepper = PipelineStepper(
                              steps: steps,
                              currentIndex: c.currentIndex,
                              completed: c.completed,
                            );
                            if (wide) {
                              return Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(child: visual),
                                  const SizedBox(width: 20),
                                  Expanded(child: stepper),
                                ],
                              );
                            }
                            return Column(
                              children: [
                                visual,
                                const SizedBox(height: 16),
                                stepper,
                              ],
                            );
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _footer(context, scheme, c),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _header(
    BuildContext context,
    ColorScheme scheme,
    QueryPipelineController c,
  ) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: scheme.primary.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(Icons.route_rounded, color: scheme.primary),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppStrings.of(
                  context,
                  'Query-to-Answer Pipeline',
                  'خط معالجة السؤال إلى الإجابة',
                ),
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                ),
              ),
              Text(
                c.completed
                    ? AppStrings.of(
                        context,
                        'Answer ready — grounded in retrieved sources',
                        'الإجابة جاهزة — مستندة إلى المصادر المسترجعة',
                      )
                    : c.failed
                    ? AppStrings.of(
                        context,
                        'Pipeline stopped',
                        'توقفت المعالجة',
                      )
                    : AppStrings.of(
                        context,
                        'Processing your question through the RAG pipeline',
                        'جارٍ معالجة سؤالك عبر خط RAG',
                      ),
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: scheme.onSurfaceVariant),
              ),
              const SizedBox(height: 4),
              Text(
                '${AppStrings.searchMode(context)}: ${widget.mode.label(context)}',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ],
          ),
        ),
        _StatusPill(controller: c),
      ],
    );
  }

  Widget _question(BuildContext context, ColorScheme scheme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        children: [
          Icon(Icons.psychology_alt_outlined, size: 18, color: scheme.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              widget.question,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _footer(
    BuildContext context,
    ColorScheme scheme,
    QueryPipelineController c,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 14,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            _Metric(
              icon: Icons.timer_outlined,
              label: AppStrings.of(
                context,
                'Elapsed ${_elapsedLabel(c.elapsed)}',
                'المدة ${_elapsedLabel(c.elapsed)}',
              ),
            ),
            if (c.sourceCount != null)
              _Metric(
                icon: Icons.source_outlined,
                label: AppStrings.of(
                  context,
                  '${c.sourceCount} sources',
                  '${c.sourceCount} مصدر',
                ),
              ),
            if (c.topScore != null)
              _Metric(
                icon: Icons.insights_rounded,
                label: AppStrings.of(
                  context,
                  'Top score ${(c.topScore! * 100).toStringAsFixed(0)}%',
                  'أعلى درجة ${(c.topScore! * 100).toStringAsFixed(0)}%',
                ),
              ),
          ],
        ),
        if (c.error != null) ...[
          const SizedBox(height: 10),
          Text(c.error!, style: TextStyle(color: scheme.error, fontSize: 12.5)),
        ],
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            if (c.failed)
              OutlinedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(AppStrings.of(context, 'Close', 'إغلاق')),
              )
            else
              FilledButton.icon(
                onPressed: c.completed
                    ? () => Navigator.of(context).pop()
                    : null,
                icon: Icon(
                  c.completed
                      ? Icons.visibility_rounded
                      : Icons.hourglass_top_rounded,
                  size: 18,
                ),
                label: Text(
                  c.completed
                      ? AppStrings.of(context, 'Show answer', 'عرض الإجابة')
                      : AppStrings.of(context, 'Processing…', 'جارٍ المعالجة…'),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.controller});
  final QueryPipelineController controller;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (label, color, icon) = controller.completed
        ? (
            AppStrings.of(context, 'Ready', 'جاهز'),
            scheme.secondary,
            Icons.check_circle_rounded,
          )
        : controller.failed
        ? (
            AppStrings.of(context, 'Failed', 'فشل'),
            scheme.error,
            Icons.error_rounded,
          )
        : (
            AppStrings.of(context, 'Running', 'قيد التشغيل'),
            scheme.primary,
            Icons.sync_rounded,
          );
    return AnimatedContainer(
      duration: AppMotion.fast,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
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

class _Metric extends StatelessWidget {
  const _Metric({required this.icon, required this.label});
  final IconData icon;
  final String label;
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: scheme.onSurfaceVariant),
        const SizedBox(width: 5),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: scheme.onSurfaceVariant),
        ),
      ],
    );
  }
}

class _PipelineVisual extends StatelessWidget {
  const _PipelineVisual({required this.active});
  final PipelineStep active;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            scheme.primary.withValues(alpha: 0.10),
            scheme.secondary.withValues(alpha: 0.06),
            scheme.surfaceContainerHighest.withValues(alpha: 0.35),
          ],
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.35),
        ),
      ),
      child: Column(
        children: [
          SizedBox(
            height: 190,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 170,
                  height: 170,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: scheme.primary.withValues(alpha: 0.12),
                      width: 1.5,
                    ),
                  ),
                ),
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: scheme.primary.withValues(alpha: 0.06),
                  ),
                ),
                TweenAnimationBuilder<double>(
                  key: ValueKey(active.id),
                  tween: Tween(begin: 0.92, end: 1.0),
                  duration: AppMotion.slow,
                  curve: AppMotion.ease,
                  builder: (context, value, child) =>
                      Transform.scale(scale: value, child: child),
                  child: Container(
                    width: 84,
                    height: 84,
                    decoration: BoxDecoration(
                      color: scheme.primary,
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: [
                        BoxShadow(
                          color: scheme.primary.withValues(alpha: 0.28),
                          blurRadius: 28,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Icon(active.icon, color: scheme.onPrimary, size: 36),
                  ),
                ),
                Positioned(
                  top: 8,
                  left: 18,
                  child: _orbitDot(context, Icons.description_outlined),
                ),
                Positioned(
                  top: 20,
                  right: 14,
                  child: _orbitDot(context, Icons.storage_rounded),
                ),
                Positioned(
                  bottom: 20,
                  left: 10,
                  child: _orbitDot(context, Icons.manage_search_rounded),
                ),
                Positioned(
                  bottom: 10,
                  right: 22,
                  child: _orbitDot(context, Icons.auto_awesome_rounded),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          AnimatedSwitcher(
            duration: AppMotion.medium,
            child: Text(
              active.detail ?? active.subtitle,
              key: ValueKey(active.id),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: scheme.onSurfaceVariant, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _orbitDot(BuildContext context, IconData icon) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: Icon(icon, size: 18, color: scheme.onSurfaceVariant),
    );
  }
}
