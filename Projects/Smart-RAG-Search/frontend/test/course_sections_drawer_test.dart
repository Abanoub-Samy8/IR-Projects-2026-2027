import 'package:flutter_test/flutter_test.dart';
import 'package:ir_rag_project/core/course_sections.dart';
import 'package:ir_rag_project/ui/course_sections/course_section_screen.dart';
import 'package:ir_rag_project/ui/course_sections/course_sections_drawer.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('drawer shows course sections and app shortcuts', (tester) async {
    final scaffoldKey = GlobalKey<ScaffoldState>();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          key: scaffoldKey,
          drawer: CourseSectionsDrawer(
            selectedIndex: 0,
            selectedSectionId: null,
            onSelectTab: (_) {},
            onSelectSection: (_) {},
          ),
          body: const SizedBox(),
        ),
      ),
    );

    scaffoldKey.currentState!.openDrawer();
    await tester.pumpAndSettle();

    expect(find.text('Course Lectures & Sections'), findsWidgets);
    expect(find.text('RAG Chat / Query'), findsOneWidget);
    // "Dataflow" appears as both workspace shortcut and nav context in UI.
    expect(find.text('Dataflow'), findsWidgets);
    await tester.scrollUntilVisible(
      find.text('Text Preprocessing & Tokenization'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Text Preprocessing & Tokenization'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Inverted Index & Positional Index'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Inverted Index & Positional Index'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('TF-IDF & Vector Space Model'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('TF-IDF & Vector Space Model'), findsOneWidget);
  });

  testWidgets('course section screen renders concept and app link', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    int? openedTab;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CourseSectionScreen(
            sectionId: CourseSectionId.tfidf,
            onOpenTab: (i) => openedTab = i,
          ),
        ),
      ),
    );

    expect(find.text('TF-IDF & Vector Space Model'), findsOneWidget);
    expect(find.text('Concept overview'), findsOneWidget);
    expect(find.text('Key mechanics & data structures'), findsOneWidget);
    expect(find.text('Connected app flow'), findsOneWidget);

    await tester.ensureVisible(find.text('Open Evaluation'));
    await tester.tap(find.text('Open Evaluation'));
    await tester.pump();
    expect(openedTab, 3);
  });
}
