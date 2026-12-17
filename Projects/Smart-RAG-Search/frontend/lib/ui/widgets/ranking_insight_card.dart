import 'package:material_ui/material_ui.dart';

import '../../core/app_language.dart';

/// Teaches the Section 6&7 concept: how an indexed document becomes a ranked
/// answer source when the user asks a question.
class RankingInsightCard extends StatefulWidget {
  const RankingInsightCard({
    super.key,
    required this.title,
    required this.chunkCount,
  });

  final String title;
  final int chunkCount;

  @override
  State<RankingInsightCard> createState() => _RankingInsightCardState();
}

class _RankingInsightCardState extends State<RankingInsightCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final chunksLabel = widget.chunkCount > 0
        ? AppStrings.of(
            context,
            '${widget.chunkCount} searchable chunks',
            '${widget.chunkCount} أجزاء قابلة للبحث',
          )
        : AppStrings.of(context, 'searchable chunks', 'أجزاء قابلة للبحث');

    return Container(
      decoration: BoxDecoration(
        color: scheme.surface.withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => setState(() => _expanded = !_expanded),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Icon(Icons.school_rounded, size: 18, color: scheme.secondary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppStrings.of(
                            context,
                            'How ranking works',
                            'كيف يعمل الترتيب',
                          ),
                          style: Theme.of(context).textTheme.labelLarge
                              ?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: scheme.onSurface,
                              ),
                        ),
                        Text(
                          AppStrings.of(
                            context,
                            'Section 6&7 · TF-IDF + Cosine',
                            'القسم 6 و7 · TF-IDF + Cosine',
                          ),
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: scheme.onSurfaceVariant,
                                fontSize: 11.5,
                              ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    _expanded
                        ? AppStrings.of(context, 'Hide', 'إخفاء')
                        : AppStrings.of(context, 'Learn more', 'اعرف المزيد'),
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 2),
                  AnimatedRotation(
                    turns: _expanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 180),
                    child: Icon(
                      Icons.expand_more_rounded,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
          AnimatedCrossFade(
            firstChild: const SizedBox.shrink(),
            secondChild: Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Divider(
                    height: 1,
                    color: scheme.outlineVariant.withValues(alpha: 0.35),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    AppStrings.of(
                      context,
                      'How “${widget.title}” becomes answerable',
                      'كيف تصبح “${widget.title}” قابلة للإجابة',
                    ),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _InsightStep(
                    icon: Icons.view_module_rounded,
                    color: scheme.primary,
                    title: AppStrings.of(context, 'Chunked', 'تم تقسيمها'),
                    detail: AppStrings.of(
                      context,
                      'This page was split into $chunksLabel so the system can retrieve only the relevant parts.',
                      'تم تقسيم هذه الصفحة إلى $chunksLabel حتى يسترجع النظام الأجزاء ذات الصلة فقط.',
                    ),
                  ),
                  _InsightStep(
                    icon: Icons.tune_rounded,
                    color: scheme.secondary,
                    title: AppStrings.of(context, 'Weighted', 'تم ترجيحها'),
                    detail: AppStrings.of(
                      context,
                      'Each chunk gets TF-IDF weights: rare, meaningful terms matter more than common ones.',
                      'يحصل كل جزء على أوزان TF-IDF: المصطلحات النادرة والمهمة تأثيرها أكبر من الشائعة.',
                    ),
                  ),
                  _InsightStep(
                    icon: Icons.manage_search_rounded,
                    color: scheme.tertiary,
                    title: AppStrings.of(context, 'Ranked', 'تم ترتيبها'),
                    detail: AppStrings.of(
                      context,
                      'Your question becomes a TF-IDF vector; cosine similarity picks the closest chunks for the answer.',
                      'يتحول سؤالك إلى متجه TF-IDF؛ ثم يختار تشابه جيب التمام أقرب الأجزاء للإجابة.',
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHighest.withValues(
                        alpha: 0.35,
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.functions_rounded,
                          size: 15,
                          color: scheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'score = cosine(query_tfidf, chunk_tfidf)',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  fontFamily: 'monospace',
                                  color: scheme.onSurfaceVariant,
                                  fontSize: 11,
                                ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            crossFadeState: _expanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 180),
          ),
        ],
      ),
    );
  }
}

class _InsightStep extends StatelessWidget {
  const _InsightStep({
    required this.icon,
    required this.color,
    required this.title,
    required this.detail,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 15, color: color),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: scheme.onSurface,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  detail,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    height: 1.4,
                    fontSize: 11.5,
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
