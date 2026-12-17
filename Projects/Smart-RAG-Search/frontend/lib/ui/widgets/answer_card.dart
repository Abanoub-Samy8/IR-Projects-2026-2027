import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_language.dart';
import '../../data/models/ask_response.dart';

class AnswerCard extends StatelessWidget {
  const AnswerCard({super.key, required this.response});
  final AskResponse response;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final count = response.sources.length;
    final cited = AppStrings.of(
      context,
      '$count source${count == 1 ? '' : 's'} cited',
      'تم الاستشهاد بـ $count ${count == 1 ? 'مصدر' : 'مصادر'}',
    );
    return Card(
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
                    color: scheme.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    Icons.auto_awesome_rounded,
                    color: scheme.primary,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.of(
                          context,
                          'Grounded answer',
                          'إجابة مدعومة بالمصادر',
                        ),
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      Text(
                        cited,
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: AppStrings.of(context, 'Copy answer', 'نسخ الإجابة'),
                  onPressed: () async {
                    await Clipboard.setData(
                      ClipboardData(text: response.answer),
                    );
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            AppStrings.of(
                              context,
                              'Answer copied',
                              'تم نسخ الإجابة',
                            ),
                          ),
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.copy_rounded, size: 20),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest.withValues(alpha: 0.28),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: scheme.outlineVariant.withValues(alpha: 0.3),
                ),
              ),
              child: SelectableText(
                response.answer,
                style: Theme.of(context).textTheme.bodyLarge
                    ?.copyWith(height: 1.75, fontSize: 15.5),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
