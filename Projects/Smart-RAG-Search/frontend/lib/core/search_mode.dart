import 'package:material_ui/material_ui.dart';

import 'app_language.dart';

/// Retrieval strategy sent to `POST /ask` as the `mode` field.
enum SearchMode { hybrid, tfidf, semantic }

extension SearchModeX on SearchMode {
  String get apiValue => switch (this) {
        SearchMode.hybrid => 'hybrid',
        SearchMode.tfidf => 'tfidf',
        SearchMode.semantic => 'semantic',
      };

  IconData get icon => Icons.search_rounded;

  String label(BuildContext context) => switch (this) {
        SearchMode.hybrid => AppStrings.hybridShort(context),
        SearchMode.tfidf => AppStrings.keywordShort(context),
        SearchMode.semantic => AppStrings.semanticShort(context),
      };

  String description(BuildContext context) => switch (this) {
        SearchMode.hybrid => AppStrings.hybridDescription(context),
        SearchMode.tfidf => AppStrings.keywordDescription(context),
        SearchMode.semantic => AppStrings.semanticDescription(context),
      };

  static SearchMode fromCode(String? code) => switch (code) {
        'tfidf' || 'keyword' => SearchMode.tfidf,
        'semantic' => SearchMode.semantic,
        _ => SearchMode.hybrid,
      };
}
