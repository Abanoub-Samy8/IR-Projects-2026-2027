import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    hide GlobalMaterialLocalizations, GlobalCupertinoLocalizations;
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/api_config.dart';
import 'core/app_language.dart';
import 'data/services/rag_api_client.dart';
import 'state/ask_controller.dart';
import 'theme/app_theme.dart';

import 'state/changelog_controller.dart';
import 'state/evaluation_controller.dart';
import 'state/library_controller.dart';
import 'ui/friendly_error_view.dart';
import 'ui/main_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  ErrorWidget.builder = (FlutterErrorDetails details) =>
      FriendlyErrorView(details: details);

  final config = ApiConfig.from(kDefaultApiBaseUrl);
  final controller = AskController(
    config: config,
    client: RagApiClient(config: config),
  );

  runApp(IrRagApp(controller: controller));
}

class IrRagApp extends StatefulWidget {
  const IrRagApp({super.key, required this.controller});

  final AskController controller;

  @override
  State<IrRagApp> createState() => _IrRagAppState();
}

class _IrRagAppState extends State<IrRagApp> {
  static const _languagePrefKey = 'app_language';

  ThemeMode _themeMode = ThemeMode.system;
  AppLanguage _language = AppLanguage.en;
  final ChangelogController _changelog = ChangelogController();
  // The dialog must use a context below MaterialApp, where a Navigator exists.
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  late final LibraryController _library;
  late final EvaluationController _evaluation;
  bool _changelogShown = false;

  @override
  void initState() {
    super.initState();
    _library = LibraryController(client: widget.controller.client);
    _evaluation = EvaluationController(client: widget.controller.client);
    widget.controller.initialize();
    _loadLanguage();
    _changelog.addListener(_showChangelogIfNeeded);
    _changelog.initialize();
    _showChangelogIfNeeded(); // No-op until the controller reports changes.
  }

  Future<void> _loadLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    final code = prefs.getString(_languagePrefKey);
    if (!mounted) return;
    setState(() => _language = AppLanguageX.fromCode(code));
  }

  Future<void> _setLanguage(AppLanguage language) async {
    if (language == _language) return;
    setState(() => _language = language);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_languagePrefKey, language.code);
  }

  @override
  void dispose() {
    _changelog.removeListener(_showChangelogIfNeeded);
    _library.dispose();
    _evaluation.dispose();
    super.dispose();
  }

  void _showChangelogIfNeeded() {
    final changes = _changelog.changes;
    if (changes == null || changes.isEmpty || _changelogShown) return;
    _changelogShown = true;
    _presentChangelog(changes);
  }

  void _presentChangelog(List<String> changes) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final navigatorContext = _navigatorKey.currentState?.context;
      if (navigatorContext == null || !navigatorContext.mounted) {
        // The first frame may finish after the async version check. Retry on
        // the next frame instead of showing a dialog with the wrong context.
        _presentChangelog(changes);
        return;
      }
      showDialog<void>(
        context: navigatorContext,
        builder: (dialogContext) => AlertDialog(
          title: Text(AppStrings.whatsNew(dialogContext)),
          content: SizedBox(
            width: double.maxFinite,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final change in changes)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Text('• $change'),
                    ),
                ],
              ),
            ),
          ),
          actions: [
            FilledButton(
              onPressed: () {
                _changelog.dismiss();
                Navigator.of(dialogContext).pop();
              },
              child: Text(AppStrings.gotIt(dialogContext)),
            ),
          ],
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: _navigatorKey,
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) => AppStrings.appTitle(context),
      locale: _language.locale,
      supportedLocales: const [Locale('en'), Locale('ar')],
      localizationsDelegates: [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: _themeMode,
      home: MainShell(
        askController: widget.controller,
        libraryController: _library,
        evaluationController: _evaluation,
        onToggleTheme: () {
          setState(() {
            _themeMode = _themeMode == ThemeMode.dark
                ? ThemeMode.light
                : ThemeMode.dark;
          });
        },
        language: _language,
        onLanguageChanged: _setLanguage,
      ),
    );
  }
}
