import 'package:material_ui/material_ui.dart';

import '../../core/app_language.dart';
import '../../core/course_sections.dart';
import '../widgets/bottom_padding.dart';

class CourseSectionScreen extends StatelessWidget {
  const CourseSectionScreen({
    super.key,
    required this.sectionId,
    required this.onOpenTab,
  });

  final CourseSectionId sectionId;
  final ValueChanged<int> onOpenTab;

  @override
  Widget build(BuildContext context) {
    final section = CourseSections.byId(sectionId);
    final lang = AppStrings.languageOf(context);
    final scheme = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 980;
        final body = <Widget>[
          _Hero(section: section, lang: lang),
          const SizedBox(height: 16),
          if (wide)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _InfoCard(
                    icon: Icons.school_outlined,
                    title: AppStrings.conceptOverview(context),
                    child: _BodyText(section.overview(lang)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _InfoCard(
                    icon: Icons.lightbulb_outline_rounded,
                    title: AppStrings.whyItMatters(context),
                    child: _BodyText(section.whyItMatters(lang)),
                  ),
                ),
              ],
            )
          else ...[
            _InfoCard(
              icon: Icons.school_outlined,
              title: AppStrings.conceptOverview(context),
              child: _BodyText(section.overview(lang)),
            ),
            const SizedBox(height: 12),
            _InfoCard(
              icon: Icons.lightbulb_outline_rounded,
              title: AppStrings.whyItMatters(context),
              child: _BodyText(section.whyItMatters(lang)),
            ),
          ],
          const SizedBox(height: 12),
          _InfoCard(
            icon: Icons.account_tree_outlined,
            title: AppStrings.keyMechanics(context),
            child: Column(
              children: [
                for (var i = 0; i < section.mechanics(lang).length; i++)
                  Padding(
                    padding: EdgeInsets.only(
                      bottom: i == section.mechanics(lang).length - 1 ? 0 : 10,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 24,
                          height: 24,
                          margin: const EdgeInsets.only(top: 1),
                          decoration: BoxDecoration(
                            color: scheme.primary.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Center(
                            child: Text(
                              '${i + 1}',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: scheme.primary,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(child: _BodyText(section.mechanics(lang)[i])),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _InfoCard(
            icon: Icons.code_rounded,
            title: section.exampleTitle(lang),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: scheme.outlineVariant.withValues(alpha: 0.4),
                ),
              ),
              child: SelectableText(
                section.example,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontFamily: 'monospace',
                  height: 1.6,
                  color: scheme.onSurface,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (section.id == CourseSectionId.projectFlow) ...[
            const _ProjectFlowVisual(),
            const SizedBox(height: 12),
          ],
          _InfoCard(
            icon: Icons.route_rounded,
            title: AppStrings.connectedAppFlow(context),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _BodyText(section.appFlow(lang)),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    FilledButton.icon(
                      onPressed: () => onOpenTab(section.appLink.tabIndex),
                      icon: Icon(section.appLink.icon, size: 18),
                      label: Text(section.appLink.label(lang)),
                    ),
                    Text(
                      section.appLink.description(lang),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(height: BottomPadding.of(context, minimum: 96)),
        ];

        return SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: wide ? 24 : 16)
              .copyWith(top: 16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1040),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: body,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.section, required this.lang});
  final CourseSection section;
  final AppLanguage lang;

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
            scheme.primary.withValues(alpha: 0.16),
            scheme.secondary.withValues(alpha: 0.08),
            scheme.surfaceContainerLow,
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: scheme.primary,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: scheme.primary.withValues(alpha: 0.25),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Icon(section.icon, color: scheme.onPrimary, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _Badge(label: section.lectureTag(lang), color: scheme.primary),
                    _Badge(
                      label: AppStrings.courseDoc(context),
                      color: scheme.secondary,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  section.title(lang),
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  section.subtitle(lang),
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: scheme.onSurfaceVariant,
                    height: 1.45,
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

class _Badge extends StatelessWidget {
  const _Badge({required this.label, required this.color});
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.8,
          color: color,
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.icon,
    required this.title,
    required this.child,
  });
  final IconData icon;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: scheme.primary),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _BodyText extends StatelessWidget {
  const _BodyText(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return SelectableText(
      text,
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
        height: 1.7,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    );
  }
}

class _ProjectFlowVisual extends StatelessWidget {
  const _ProjectFlowVisual();

  @override
  Widget build(BuildContext context) {
    final lang = AppStrings.languageOf(context);
    final scheme = Theme.of(context).colorScheme;
    final ingest = <_FlowNodeData>[
      _FlowNodeData(Icons.link_rounded, lang.isArabic ? 'رابط من المستخدم' : 'User URL',
          lang.isArabic ? 'تبويب المكتبة (Flutter)' : 'Corpus tab (Flutter)'),
      _FlowNodeData(Icons.cloud_upload_outlined, lang.isArabic ? 'طلب API' : 'API request',
          'POST /ingest/url'),
      _FlowNodeData(Icons.travel_explore_rounded, lang.isArabic ? 'زحف + استخراج' : 'Crawl + extract',
          'crawler.py / extract.py'),
      _FlowNodeData(Icons.tune_rounded, lang.isArabic ? 'تنظيف + تقسيم' : 'Clean + chunk',
          'preprocess.py / chunking.py'),
      _FlowNodeData(Icons.hub_outlined, lang.isArabic ? 'فهرس TF-IDF/متجهات' : 'TF-IDF / vector index',
          'indexer.py -> index.json'),
      _FlowNodeData(Icons.storage_rounded, lang.isArabic ? 'تخزين جاهز للبحث' : 'Searchable store',
          'data/raw clean index meta'),
    ];
    final query = <_FlowNodeData>[
      _FlowNodeData(Icons.help_outline_rounded, lang.isArabic ? 'سؤال المستخدم' : 'User question',
          lang.isArabic ? 'تبويب اسأل' : 'Ask tab'),
      _FlowNodeData(Icons.calculate_outlined, lang.isArabic ? 'تمثيل السؤال' : 'Embed query',
          lang.isArabic ? 'نفس المُحلل' : 'same analyzer'),
      _FlowNodeData(Icons.manage_search_rounded, lang.isArabic ? 'بحث دلالي/متجهي' : 'Semantic/vector search',
          'cosine top-k chunks'),
      _FlowNodeData(Icons.auto_awesome_rounded, lang.isArabic ? 'توليد مُؤسَّس' : 'Grounded generation',
          'prompt + local LLM'),
      _FlowNodeData(Icons.verified_outlined, lang.isArabic ? 'إجابة + مصادر' : 'Answer + sources',
          lang.isArabic ? 'مع الاستشهاد' : 'with citations'),
    ];
    final folders = <_FolderData>[
      _FolderData('data/raw/', lang.isArabic ? 'صفحات محزوفة خام + meta' : 'raw crawled pages + meta'),
      _FolderData('data/clean/', lang.isArabic ? 'نص منظف لكل مستند' : 'cleaned text per doc'),
      _FolderData('data/index/', lang.isArabic ? 'index.json (فهرس TF-IDF/متجهات)' : 'index.json (TF-IDF/vector index)'),
      _FolderData('data/meta/', lang.isArabic ? 'سجل المستندات/الصفحات/التقارير' : 'documents/pages/reports registry'),
      _FolderData('data/jobs/', lang.isArabic ? 'حالة مهام الإدخال' : 'ingestion job state'),
      _FolderData('data/models/', lang.isArabic ? 'نموذج GGUF المحلي' : 'local GGUF model'),
    ];

    Widget sectionTitle(IconData icon, String title) => Row(
          children: [
            Icon(icon, size: 18, color: scheme.primary),
            const SizedBox(width: 8),
            Expanded(
              child: Text(title,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: scheme.onSurface,
                      )),
            ),
          ],
        );

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          sectionTitle(Icons.account_tree_rounded,
              lang.isArabic ? 'تدفق الإدخال: من الرابط إلى الفهرس' : 'Ingestion flow: URL to searchable index'),
          const SizedBox(height: 12),
          _FlowStrip(nodes: ingest),
          const SizedBox(height: 18),
          Divider(color: scheme.outlineVariant.withValues(alpha: 0.4)),
          const SizedBox(height: 14),
          sectionTitle(Icons.bolt_rounded,
              lang.isArabic ? 'تدفق السؤال: من الاستعلام إلى إجابة موثقة' : 'Query flow: question to grounded answer'),
          const SizedBox(height: 12),
          _FlowStrip(nodes: query),
          const SizedBox(height: 18),
          Divider(color: scheme.outlineVariant.withValues(alpha: 0.4)),
          const SizedBox(height: 14),
          sectionTitle(Icons.folder_open_rounded,
              lang.isArabic ? 'بنية مجلدات الخادم (ماذا يُخزَّن أين)' : 'Backend folder structure (what lives where)'),
          const SizedBox(height: 12),
          LayoutBuilder(builder: (context, c) {
            final wide = c.maxWidth >= 640;
            final itemW = wide ? (c.maxWidth - 10) / 2 : c.maxWidth;
            return Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final f in folders)
                  SizedBox(width: itemW, child: _FolderTile(folder: f)),
              ],
            );
          }),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: scheme.primary.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: scheme.primary.withValues(alpha: 0.18)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline_rounded, size: 18, color: scheme.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    lang.isArabic
                        ? 'الواجهة (Flutter) لا تقرأ الملفات مباشرة؛ هي تتصل بخادم FastAPI. كل خطوة من خط الأنابيب محفوظة كملفات حقيقية داخل مجلد data/ على الخادم.'
                        : 'The Flutter UI never reads files directly; it talks to the FastAPI backend. Every pipeline stage is persisted as real files under the backend data/ folder.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                          height: 1.55,
                        ),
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

class _FlowNodeData {
  const _FlowNodeData(this.icon, this.title, this.subtitle);
  final IconData icon;
  final String title;
  final String subtitle;
}

class _FlowStrip extends StatelessWidget {
  const _FlowStrip({required this.nodes});
  final List<_FlowNodeData> nodes;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < nodes.length; i++) ...[
            SizedBox(
              width: 150,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: scheme.outlineVariant.withValues(alpha: 0.45),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: scheme.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(nodes[i].icon, size: 18, color: scheme.primary),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      nodes[i].title,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                            height: 1.25,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      nodes[i].subtitle,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                            fontSize: 11,
                            height: 1.35,
                          ),
                    ),
                  ],
                ),
              ),
            ),
            if (i != nodes.length - 1)
              Padding(
                padding: const EdgeInsets.only(top: 34, left: 6, right: 6),
                child: Icon(Icons.arrow_forward_rounded,
                    size: 18, color: scheme.primary.withValues(alpha: 0.7)),
              ),
          ],
        ],
      ),
    );
  }
}

class _FolderData {
  const _FolderData(this.path, this.note);
  final String path;
  final String note;
}

class _FolderTile extends StatelessWidget {
  const _FolderTile({required this.folder});
  final _FolderData folder;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.folder_rounded, size: 18, color: scheme.tertiary),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  folder.path,
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: scheme.onSurface,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  folder.note,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        height: 1.35,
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
