import 'package:material_ui/material_ui.dart';

enum PipelineStepState { pending, active, completed }

class PipelineStep {
  const PipelineStep({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    this.detail,
    this.metric,
  });

  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final String? detail;
  final String? metric;
}
