import 'package:flutter_test/flutter_test.dart';
import 'package:ir_rag_project/core/search_mode.dart';
import 'package:ir_rag_project/ui/widgets/search_mode_selector.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('search mode selector shows all modes and reports changes', (
    tester,
  ) async {
    SearchMode? selected;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SearchModeSelector(
            mode: SearchMode.hybrid,
            onChanged: (mode) async => selected = mode,
          ),
        ),
      ),
    );

    expect(find.text('Search mode'), findsOneWidget);
    expect(find.text('Hybrid'), findsOneWidget);
    expect(find.text('Keyword'), findsOneWidget);
    expect(find.text('Semantic'), findsOneWidget);

    await tester.tap(find.text('Semantic'));
    await tester.pump();

    expect(selected, SearchMode.semantic);
  });
}
