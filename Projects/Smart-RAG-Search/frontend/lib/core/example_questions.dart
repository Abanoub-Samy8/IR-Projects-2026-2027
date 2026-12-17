import '../data/models/library_models.dart';

/// Suggestions that are answerable from documents this app actually indexes.
///
/// Prefers backend-provided, per-document suggestions (dynamic, based on the
/// ingested page). Falls back to safe document-aware prompts when the backend
/// is older or suggestions are missing.
class ExampleQuestions {
  const ExampleQuestions._();

  /// Grounded fallback for the default Python corpus.
  static const List<String> python = <String>[
    'What is Python?',
    'What can Python be used for?',
    'What topics does this Python tutorial cover?',
    'How do you get started with Python?',
  ];

  static String _subject(String title, String url) {
    var text = title.trim();
    for (final separator in <String>[' - ', ' — ', ' – ', ' | ', ': ']) {
      final parts = text.split(separator);
      if (parts.length > 1) {
        text = parts.first.trim();
        break;
      }
    }
    if (text.isEmpty || text.toLowerCase() == 'document') {
      final segments = Uri.tryParse(url)?.pathSegments ?? const <String>[];
      final last = segments.where((part) => part.isNotEmpty).lastOrNull ?? '';
      text = last
          .replaceAll(RegExp(r'\.(html?|php|aspx?)$'), '')
          .replaceAll(RegExp(r'[_-]+'), ' ')
          .trim();
    }
    return text.isEmpty ? 'this topic' : text;
  }

  static bool _isPython(LibraryDocument document) {
    final haystack = '${document.title} ${document.url}'.toLowerCase();
    return haystack.contains('python') || haystack.contains('docs.python.org');
  }

  static List<String> _fallbackForDocument(LibraryDocument document) {
    if (_isPython(document)) return python;
    final subject = _subject(document.title, document.url);
    return <String>[
      'What is $subject?',
      'Give a short summary of $subject.',
      'What are the key points about $subject in this document?',
      'What important details does this document mention about $subject?',
    ];
  }

  /// Questions for a single ingested document.
  static List<String> forDocument(LibraryDocument document) {
    final qs = document.suggestedQuestions
        .map((q) => q.trim())
        .where((q) => q.isNotEmpty)
        .toList();
    if (qs.isNotEmpty) return qs.take(4).toList(growable: false);
    return _fallbackForDocument(document);
  }

  /// Backward-compatible helper used by older code paths.
  static List<String> forText(String title, String url) {
    return forDocument(
      LibraryDocument(
        id: '',
        url: url,
        title: title,
        chunkCount: 0,
        wordCount: 0,
        sizeBytes: 0,
        createdAt: '',
        status: 'ready',
      ),
    );
  }

  /// Suggestions drawn from the most recently ingested ready documents,
  /// falling back to Python defaults when the corpus is still empty.
  static List<String> forLibrary(Iterable<LibraryDocument> documents) {
    final ready = documents.where((document) => document.isReady).toList();
    if (ready.isEmpty) return python;

    final suggestions = <String>[];
    final seen = <String>{};
    for (final document in ready.reversed) {
      for (final question in forDocument(document)) {
        final key = question.toLowerCase();
        if (seen.add(key)) suggestions.add(question);
        if (suggestions.length >= 4) return suggestions;
      }
    }
    return suggestions.isEmpty ? python : suggestions;
  }
}
