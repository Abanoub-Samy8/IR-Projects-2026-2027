import 'package:material_ui/material_ui.dart';

import '../../core/app_language.dart';
import '../../core/search_mode.dart';

/// Lets the user choose between keyword, semantic and hybrid retrieval.
class SearchModeSelector extends StatelessWidget {
  const SearchModeSelector({
    super.key,
    required this.mode,
    required this.onChanged,
    this.enabled = true,
  });

  final SearchMode mode;
  final Future<void> Function(SearchMode mode) onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.search_rounded, size: 16, color: scheme.primary),
            const SizedBox(width: 8),
            Text(
              AppStrings.searchMode(context),
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final option in SearchMode.values)
              ChoiceChip(
                avatar: Icon(option.icon, size: 16),
                label: Text(option.label(context)),
                selected: option == mode,
                tooltip: option.description(context),
                onSelected: enabled ? (_) => onChanged(option) : null,
              ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.search_rounded,
              size: 14,
              color: scheme.onSurfaceVariant,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                '${mode.description(context)} ${AppStrings.searchModeHint(context)}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      height: 1.45,
                    ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
