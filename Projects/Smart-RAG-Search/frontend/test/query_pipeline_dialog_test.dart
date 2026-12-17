import 'package:flutter_test/flutter_test.dart';
import 'package:ir_rag_project/state/query_pipeline_controller.dart';
import 'package:ir_rag_project/ui/pipeline/query_pipeline_dialog.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('query pipeline dialog shows stages and completes', (
    tester,
  ) async {
    final controller = QueryPipelineController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: QueryPipelineDialog(
            controller: controller,
            question: 'What is Python?',
          ),
        ),
      ),
    );

    controller.start();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Query-to-Answer Pipeline'), findsOneWidget);
    expect(find.text('Query received'), findsOneWidget);
    expect(
      find.text('Hybrid search (keyword + vectors)'),
      findsOneWidget,
    );
    expect(find.text('LLM synthesis'), findsOneWidget);
    expect(find.text('Processing…'), findsOneWidget);

    controller.markCompleted(sourceCount: 3, topScore: 0.82);
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Answer ready'), findsWidgets);
    expect(find.text('3 sources'), findsOneWidget);
    expect(find.text('Show answer'), findsOneWidget);
  });
}
