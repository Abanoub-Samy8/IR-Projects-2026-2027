import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../core/pipeline_models.dart';

class QueryPipelineController extends ChangeNotifier {
  QueryPipelineController();

  static const List<PipelineStep> steps = <PipelineStep>[
    PipelineStep(
      id: 'query',
      title: 'Query received',
      subtitle: 'Normalize the user question',
      icon: Icons.chat_bubble_outline_rounded,
      detail: 'Cleaning and preparing your question for retrieval.',
    ),
    PipelineStep(
      id: 'embed',
      title: 'Query embedding / terms',
      subtitle: 'Build a searchable representation',
      icon: Icons.hub_outlined,
      detail: 'Turning the question into TF-IDF/query terms.',
    ),
    PipelineStep(
      id: 'retrieve',
      title: 'Vector similarity search',
      subtitle: 'Find relevant chunks',
      icon: Icons.manage_search_rounded,
      detail: 'Ranking corpus chunks by cosine similarity.',
    ),
    PipelineStep(
      id: 'semantic',
      title: 'Semantic ranking (vector DB)',
      subtitle: 'Match meaning, not just keywords',
      icon: Icons.travel_explore_outlined,
      detail: 'Nearest-neighbor lookup over the vector index for semantically close chunks.',
    ),
    PipelineStep(
      id: 'context',
      title: 'Context assembly',
      subtitle: 'Select grounded evidence',
      icon: Icons.inventory_2_outlined,
      detail: 'Collecting top chunks and source metadata.',
    ),
    PipelineStep(
      id: 'generate',
      title: 'LLM synthesis',
      subtitle: 'Generate grounded answer',
      icon: Icons.auto_awesome_rounded,
      detail: 'The local model composes an answer from retrieved context.',
    ),
    PipelineStep(
      id: 'ready',
      title: 'Answer ready',
      subtitle: 'Show answer and sources',
      icon: Icons.check_circle_outline_rounded,
      detail: 'Response is ready with citations.',
    ),
  ];

  int _currentIndex = 0;
  bool _completed = false;
  bool _failed = false;
  String? _error;
  Timer? _timer;
  DateTime? _startedAt;
  int? _sourceCount;
  double? _topScore;

  int get currentIndex => _currentIndex;
  bool get completed => _completed;
  bool get failed => _failed;
  String? get error => _error;
  int? get sourceCount => _sourceCount;
  double? get topScore => _topScore;
  Duration get elapsed => _startedAt == null
      ? Duration.zero
      : DateTime.now().difference(_startedAt!);

  PipelineStepState stateFor(int index) {
    if (_completed || index < _currentIndex) return PipelineStepState.completed;
    if (!_failed && index == _currentIndex) return PipelineStepState.active;
    return PipelineStepState.pending;
  }

  void start() {
    _timer?.cancel();
    _currentIndex = 0;
    _completed = false;
    _failed = false;
    _error = null;
    _sourceCount = null;
    _topScore = null;
    _startedAt = DateTime.now();
    notifyListeners();
    // Simulate realistic progression while the real ask request runs.
    // The final step is completed only when markCompleted/markFailed is called.
    _timer = Timer.periodic(const Duration(milliseconds: 1400), (_) {
      if (_completed || _failed) return;
      if (_currentIndex < steps.length - 2) {
        _currentIndex++;
        notifyListeners();
      }
    });
  }

  void markCompleted({int? sourceCount, double? topScore}) {
    _timer?.cancel();
    _sourceCount = sourceCount;
    _topScore = topScore;
    _currentIndex = steps.length - 1;
    _completed = true;
    _failed = false;
    notifyListeners();
  }

  void markFailed(String message) {
    _timer?.cancel();
    _failed = true;
    _error = message;
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
