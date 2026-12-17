import 'package:material_ui/material_ui.dart';

import '../../core/app_language.dart';

class RefusalCard extends StatelessWidget {
  const RefusalCard({super.key, required this.onSuggestionTap});
  final ValueChanged<String> onSuggestionTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final suggestions = <String>[
      AppStrings.of(
        context,
        'What topics are in the indexed documents?',
        'ما الموضوعات الموجودة في المستندات المفهرسة؟',
      ),
      AppStrings.of(
        context,
        'Summarize the main concepts in the corpus',
        'لخّص المفاهيم الرئيسية في المجموعة',
      ),
      AppStrings.of(
        context,
        'What sources are currently available?',
        'ما المصادر المتاحة حاليًا؟',
      ),
    ];
    return Card(
      color: scheme.tertiaryContainer.withValues(alpha: 0.25),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: scheme.tertiary.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.policy_outlined, color: scheme.tertiary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    AppStrings.of(
                      context,
                      'Not enough grounded evidence',
                      'لا توجد أدلة كافية مدعومة بالمصادر',
                    ),
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              AppStrings.of(
                context,
                "I couldn't find enough relevant context in the indexed documents to answer that confidently. Try rephrasing, or ask about a topic covered by the corpus.",
                'لم أجد سياقًا كافيًا ذا صلة في المستندات المفهرسة للإجابة بثقة. جرّب إعادة صياغة السؤال أو اسأل عن موضوع موجود ضمن المجموعة.',
              ),
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: scheme.onSurfaceVariant, height: 1.6),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final s in suggestions)
                  ActionChip(
                    label: Text(s),
                    onPressed: () => onSuggestionTap(s),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
