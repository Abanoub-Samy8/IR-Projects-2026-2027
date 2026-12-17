import 'package:material_ui/material_ui.dart';

import '../../core/app_language.dart';
import '../../core/pipeline_models.dart';
import '../../theme/app_theme.dart';
import '../widgets/bottom_padding.dart';

class DataflowScreen extends StatefulWidget {
  const DataflowScreen({super.key});

  @override
  State<DataflowScreen> createState() => _DataflowScreenState();
}

class _DataflowScreenState extends State<DataflowScreen> {
  int _selected = 0;

  static const String _sample =
      'Python is an easy to learn, powerful programming language. '
      'It has efficient high-level data structures and a simple but effective approach to object-oriented programming!';

  List<_StageInfo> _stages(BuildContext context) => <_StageInfo>[
    _StageInfo(
      step: PipelineStep(
        id: 'source',
        title: AppStrings.of(context, 'Document Source', 'مصدر المستند'),
        subtitle: AppStrings.of(
          context,
          'Raw corpus input',
          'إدخال خام من مجموعة المستندات',
        ),
        icon: Icons.description_outlined,
        detail: AppStrings.of(
          context,
          'Raw documents are collected from URLs/files and extracted as text.',
          'يتم جمع المستندات الخام من الروابط/الملفات واستخراج نصها.',
        ),
      ),
      inputLabel: AppStrings.of(context, 'Source', 'المصدر'),
      outputLabel: AppStrings.of(context, 'Extracted text', 'النص المستخرج'),
      input: 'URL: https://docs.python.org/3/tutorial/\nContent-Type: text/html\nStatus: 200 OK',
      output: _sample,
      counts: [
        AppStrings.of(context, '1 document', 'مستند واحد'),
        AppStrings.of(context, '153 chars', '153 حرفًا'),
      ],
      color: const Color(0xFF1A73B8),
    ),
    _StageInfo(
      step: PipelineStep(
        id: 'chunk',
        title: AppStrings.of(context, 'Chunking', 'التقسيم إلى أجزاء'),
        subtitle: AppStrings.of(
          context,
          'Split into retrieval units',
          'تقسيم النص إلى وحدات للاسترجاع',
        ),
        icon: Icons.view_module_outlined,
        detail: AppStrings.of(
          context,
          'Large documents are split into overlapping or section-aware chunks for precise retrieval.',
          'يتم تقسيم المستندات الكبيرة إلى أجزاء متداخلة أو حسب الأقسام لتحسين دقة الاسترجاع.',
        ),
      ),
      inputLabel: AppStrings.of(context, 'Full text', 'النص الكامل'),
      outputLabel: AppStrings.of(context, 'Chunks', 'الأجزاء'),
      input: _sample,
      output: '[c001] Python is an easy to learn, powerful programming language.\n\n[c002] It has efficient high-level data structures and a simple but effective approach to object-oriented programming!',
      counts: [
        AppStrings.of(context, '2 chunks', 'جزآن'),
        AppStrings.of(context, '~20 words/chunk', '~20 كلمة/جزء'),
      ],
      color: const Color(0xFF00897B),
    ),
    _StageInfo(
      step: PipelineStep(
        id: 'tokenize',
        title: AppStrings.of(context, 'Tokenization', 'التجزئة الرمزية'),
        subtitle: AppStrings.of(
          context,
          'Break text into tokens',
          'تقسيم النص إلى رموز',
        ),
        icon: Icons.text_fields_rounded,
        detail: AppStrings.of(
          context,
          'Text is normalized and split into tokens while handling punctuation and case.',
          'يتم تطبيع النص وتقسيمه إلى رموز مع معالجة علامات الترقيم وحالة الأحرف.',
        ),
      ),
      inputLabel: AppStrings.of(context, 'Chunk text', 'نص الجزء'),
      outputLabel: AppStrings.of(context, 'Tokens', 'الرموز'),
      input: 'Python is an easy to learn, powerful programming language.',
      output:
          '[python, is, an, easy, to, learn, powerful, programming, language]',
      counts: [
        AppStrings.of(context, '9 tokens', '9 رموز'),
        AppStrings.of(context, 'normalized', 'مُطبَّع'),
      ],
      color: const Color(0xFF5C6BC0),
    ),
    _StageInfo(
      step: PipelineStep(
        id: 'stopwords',
        title: AppStrings.of(
          context,
          'Stop-Word Removal',
          'إزالة كلمات التوقف',
        ),
        subtitle: AppStrings.of(
          context,
          'Drop low-information words',
          'حذف الكلمات قليلة الدلالة',
        ),
        icon: Icons.filter_alt_outlined,
        detail: AppStrings.of(
          context,
          'Common function words with little retrieval value are removed.',
          'تُزال الكلمات الشائعة ذات القيمة المنخفضة في الاسترجاع.',
        ),
      ),
      inputLabel: AppStrings.of(context, 'Tokens', 'الرموز'),
      outputLabel: AppStrings.of(
        context,
        'Filtered tokens',
        'الرموز بعد التصفية',
      ),
      input:
          '[python, is, an, easy, to, learn, powerful, programming, language]',
      output: '[python, easy, learn, powerful, programming, language]',
      counts: [
        AppStrings.of(context, '6 tokens', '6 رموز'),
        AppStrings.of(context, '-3 stop words', '-3 كلمات توقف'),
      ],
      color: const Color(0xFFEF6C00),
    ),
    _StageInfo(
      step: PipelineStep(
        id: 'stem',
        title: AppStrings.of(
          context,
          'Stemming / Lemmatization',
          'التجذير / الاشتقاق',
        ),
        subtitle: AppStrings.of(
          context,
          'Normalize word forms',
          'توحيد صيغ الكلمات',
        ),
        icon: Icons.auto_fix_high_rounded,
        detail: AppStrings.of(
          context,
          'Word variants are reduced to a shared form so queries match related document terms.',
          'تُرجع صيغ الكلمات المختلفة إلى أصل مشترك لتطابق الاستعلامات مصطلحات المستندات.',
        ),
      ),
      inputLabel: AppStrings.of(
        context,
        'Filtered tokens',
        'الرموز بعد التصفية',
      ),
      outputLabel: AppStrings.of(
        context,
        'Normalized terms',
        'المصطلحات المطبعة',
      ),
      input: '[python, easy, learn, powerful, programming, language]',
      output: '[python, easi, learn, power, program, languag]',
      counts: [
        AppStrings.of(context, '6 stems', '6 جذوع'),
        AppStrings.of(context, 'form-normalized', 'صيغ موحدة'),
      ],
      color: const Color(0xFF8E24AA),
    ),
    _StageInfo(
      step: PipelineStep(
        id: 'vector',
        title: AppStrings.of(
          context,
          'Embeddings & Vector Store',
          'التمثيل المتجهي ومخزن المتجهات',
        ),
        subtitle: AppStrings.of(
          context,
          'Index for similarity search',
          'فهرسة للبحث بالتشابه',
        ),
        icon: Icons.storage_rounded,
        detail: AppStrings.of(
          context,
          'Each chunk is represented as a vector (TF-IDF/embeddings) and stored in a vector index for fast similarity retrieval.',
          'يُمثَّل كل جزء كمتجه (TF-IDF/تمثيلات متجهية) ويُخزَّن في فهرس متجهات لاسترجاع سريع بالتشابه.',
        ),
      ),
      inputLabel: AppStrings.of(
        context,
        'Normalized terms',
        'المصطلحات المطبعة',
      ),
      outputLabel: AppStrings.of(context, 'Indexed vector', 'المتجه المفهرس'),
      input: '[python, easi, learn, power, program, languag]',
      output:
          'chunk_id: c001\nvector: {python:0.42, learn:0.31, program:0.38, ...}\nnorm: 1.00\nindex: data/index/index.json (vector DB)\nstatus: searchable',
      counts: [
        AppStrings.of(context, 'TF-IDF vector', 'متجه TF-IDF'),
        AppStrings.of(context, 'searchable', 'قابل للبحث'),
      ],
      color: const Color(0xFF039BE5),
    ),
    _StageInfo(
      step: PipelineStep(
        id: 'semantic',
        title: AppStrings.of(
          context,
          'Semantic Search & Ranking',
          'البحث الدلالي والترتيب',
        ),
        subtitle: AppStrings.of(
          context,
          'Retrieve by meaning, not just keywords',
          'استرجاع بالمعنى وليس بالكلمات فقط',
        ),
        icon: Icons.travel_explore_outlined,
        detail: AppStrings.of(
          context,
          'A query is embedded into the same vector space and the vector DB returns the nearest chunks by cosine similarity (semantic match).',
          'يُحوَّل السؤال إلى المتجه نفسه في فضاء المتجهات، وتعيد قاعدة المتجهات أقرب الأجزاء حسب تشابه الجيب (مطابقة دلالية).',
        ),
      ),
      inputLabel: AppStrings.of(context, 'Query vector', 'متجه السؤال'),
      outputLabel: AppStrings.of(context, 'Top matches', 'أقرب النتائج'),
      input:
          'query: "How do I start learning Python?"\nvector(q): {start:0.33, learn:0.52, python:0.41, ...}',
      output:
          '1) c014  score=0.91  "Getting started with the Python tutorial..."\n2) c001  score=0.84  "Python is an easy to learn..."\n3) c022  score=0.62  "Installing Python..."',
      counts: [
        AppStrings.of(context, 'cosine similarity', 'تشابه جيبي'),
        AppStrings.of(context, 'top-k chunks', 'أعلى k مقاطع'),
      ],
      color: const Color(0xFF00A896),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final stages = _stages(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 1040;
        final selected = stages[_selected.clamp(0, stages.length - 1)];
        return SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: wide ? 24 : 16,
          ).copyWith(top: 16, bottom: BottomPadding.of(context, minimum: 96)),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1280),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _header(context, scheme),
                  const SizedBox(height: 18),
                  _pipelineStrip(context, scheme, stages),
                  const SizedBox(height: 18),
                  if (wide)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(width: 340, child: _stageList(scheme, stages)),
                        const SizedBox(width: 16),
                        Expanded(child: _StageDetail(stage: selected)),
                      ],
                    )
                  else ...[
                    _stageList(scheme, stages),
                    const SizedBox(height: 14),
                    _StageDetail(stage: selected),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _header(BuildContext context, ColorScheme scheme) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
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
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: scheme.primary.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(Icons.hub_rounded, color: scheme.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.of(
                        context,
                        'Document-to-Vector Dataflow',
                        'تدفق البيانات من المستند إلى المتجه',
                      ),
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      AppStrings.of(
                        context,
                        'Interactive view of how raw documents become searchable retrieval evidence.',
                        'عرض تفاعلي يوضح كيف تتحول المستندات الخام إلى أدلة قابلة للبحث والاسترجاع.',
                      ),
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _pipelineStrip(
    BuildContext context,
    ColorScheme scheme,
    List<_StageInfo> stages,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (var i = 0; i < stages.length; i++) ...[
                InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => setState(() => _selected = i),
                  child: AnimatedContainer(
                    duration: AppMotion.fast,
                    curve: AppMotion.ease,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: i == _selected
                          ? stages[i].color.withValues(alpha: 0.12)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: i == _selected
                            ? stages[i].color.withValues(alpha: 0.3)
                            : Colors.transparent,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          stages[i].step.icon,
                          size: 16,
                          color: i == _selected
                              ? stages[i].color
                              : scheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          stages[i].step.title,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: i == _selected
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: i == _selected
                                ? scheme.onSurface
                                : scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (i < stages.length - 1)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Icon(
                      Icons.arrow_forward_rounded,
                      size: 16,
                      color: scheme.outlineVariant,
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _stageList(ColorScheme scheme, List<_StageInfo> stages) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            for (var i = 0; i < stages.length; i++)
              _StageListTile(
                stage: stages[i],
                selected: i == _selected,
                isLast: i == stages.length - 1,
                onTap: () => setState(() => _selected = i),
              ),
          ],
        ),
      ),
    );
  }
}

class _StageInfo {
  const _StageInfo({
    required this.step,
    required this.inputLabel,
    required this.outputLabel,
    required this.input,
    required this.output,
    required this.counts,
    required this.color,
  });
  final PipelineStep step;
  final String inputLabel;
  final String outputLabel;
  final String input;
  final String output;
  final List<String> counts;
  final Color color;
}

class _StageListTile extends StatelessWidget {
  const _StageListTile({
    required this.stage,
    required this.selected,
    required this.isLast,
    required this.onTap,
  });
  final _StageInfo stage;
  final bool selected;
  final bool isLast;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppMotion.fast,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? stage.color.withValues(alpha: 0.08)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                AnimatedContainer(
                  duration: AppMotion.fast,
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: selected
                        ? stage.color
                        : scheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(
                    stage.step.icon,
                    size: 17,
                    color: selected ? Colors.white : scheme.onSurfaceVariant,
                  ),
                ),
                if (!isLast)
                  Container(
                    width: 2,
                    height: 20,
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    color: scheme.outlineVariant.withValues(alpha: 0.4),
                  ),
              ],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      stage.step.title,
                      style: TextStyle(
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: selected
                            ? scheme.onSurface
                            : scheme.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      stage.step.subtitle,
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
        ),
      ),
    );
  }
}

class _StageDetail extends StatelessWidget {
  const _StageDetail({required this.stage});
  final _StageInfo stage;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: stage.color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(stage.step.icon, color: stage.color),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        stage.step.title,
                        style: Theme.of(context).textTheme.titleLarge
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      Text(
                        stage.step.detail ?? stage.step.subtitle,
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final c in stage.counts)
                  Chip(
                    label: Text(
                      c,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    visualDensity: VisualDensity.compact,
                  ),
              ],
            ),
            const SizedBox(height: 18),
            LayoutBuilder(
              builder: (context, constraints) {
                final wide = constraints.maxWidth >= 700;
                final before = _Panel(
                  label: stage.inputLabel,
                  text: stage.input,
                  color: scheme.surfaceContainerHighest.withValues(alpha: 0.4),
                );
                final after = _Panel(
                  label: stage.outputLabel,
                  text: stage.output,
                  color: stage.color.withValues(alpha: 0.06),
                  accent: stage.color,
                );
                if (wide) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: before),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 48,
                        ),
                        child: Icon(
                          Icons.arrow_forward_rounded,
                          color: stage.color,
                        ),
                      ),
                      Expanded(child: after),
                    ],
                  );
                }
                return Column(
                  children: [
                    before,
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Icon(
                        Icons.arrow_downward_rounded,
                        color: stage.color,
                      ),
                    ),
                    after,
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({
    required this.label,
    required this.text,
    required this.color,
    this.accent,
  });
  final String label;
  final String text;
  final Color color;
  final Color? accent;
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final a = accent ?? scheme.primary;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.35),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: a, shape: BoxShape.circle),
              ),
              const SizedBox(width: 8),
              Text(
                label.toUpperCase(),
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: a,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SelectableText(
            text,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontFamily: 'monospace',
              height: 1.6,
              color: scheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
