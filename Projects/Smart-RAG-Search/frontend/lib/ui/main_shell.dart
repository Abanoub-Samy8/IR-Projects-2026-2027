import 'package:material_ui/material_ui.dart';

import '../core/app_language.dart';
import '../core/course_sections.dart';
import '../core/shorebird_update_service.dart';
import '../state/ask_controller.dart';
import '../state/evaluation_controller.dart';
import '../state/library_controller.dart';
import '../theme/app_theme.dart';
import 'ask_screen.dart';
import 'course_sections/course_section_screen.dart';
import 'course_sections/course_sections_drawer.dart';
import 'evaluation_screen.dart';
import 'library_screen.dart';
import 'pipeline/dataflow_screen.dart';
import 'settings_dialog.dart';

class MainShell extends StatefulWidget {
  const MainShell({
    super.key,
    required this.askController,
    required this.libraryController,
    required this.evaluationController,
    required this.onToggleTheme,
    required this.language,
    required this.onLanguageChanged,
  });

  final AskController askController;
  final LibraryController libraryController;
  final EvaluationController evaluationController;
  final VoidCallback onToggleTheme;
  final AppLanguage language;
  final ValueChanged<AppLanguage> onLanguageChanged;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;
  CourseSectionId? _selectedSection;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final ShorebirdUpdateService _updateService = ShorebirdUpdateService();
  bool _updateDialogOpen = false;

  @override
  void initState() {
    super.initState();
    widget.libraryController.load();
    widget.evaluationController.load();
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkForUpdate());
  }

  @override
  void dispose() {
    _updateService.dispose();
    super.dispose();
  }

  Future<void> _checkForUpdate({bool showIfUpToDate = false}) async {
    await _updateService.check();
    if (!mounted) return;
    final status = _updateService.status;
    final shouldShow = showIfUpToDate ||
        status == AppUpdateStatus.available ||
        status == AppUpdateStatus.restartRequired ||
        status == AppUpdateStatus.failed;
    if (shouldShow) {
      await _showUpdateDialog(showIfUpToDate: showIfUpToDate);
    }
  }

  Future<void> _showUpdateDialog({bool showIfUpToDate = false}) async {
    if (_updateDialogOpen || !mounted) return;
    _updateDialogOpen = true;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AnimatedBuilder(
          animation: _updateService,
          builder: (context, _) {
            final status = _updateService.status;
            final scheme = Theme.of(context).colorScheme;
            final (IconData icon, Color color, String title, String body) = switch (status) {
              AppUpdateStatus.checking => (
                  Icons.sync_rounded,
                  scheme.primary,
                  AppStrings.checkingForUpdates(context),
                  AppStrings.checkingForUpdates(context),
                ),
              AppUpdateStatus.downloading => (
                  Icons.downloading_rounded,
                  scheme.primary,
                  AppStrings.downloadingUpdate(context),
                  AppStrings.downloadingUpdate(context),
                ),
              AppUpdateStatus.available => (
                  Icons.system_update_alt_rounded,
                  scheme.primary,
                  AppStrings.updateAvailableTitle(context),
                  AppStrings.updateAvailableBody(context),
                ),
              AppUpdateStatus.restartRequired => (
                  Icons.restart_alt_rounded,
                  Colors.green,
                  AppStrings.updateReadyTitle(context),
                  AppStrings.restartToApply(context),
                ),
              AppUpdateStatus.upToDate => (
                  Icons.check_circle_outline_rounded,
                  Colors.green,
                  AppStrings.upToDateTitle(context),
                  AppStrings.upToDateBody(context),
                ),
              AppUpdateStatus.failed => (
                  Icons.error_outline_rounded,
                  scheme.error,
                  AppStrings.updateFailedTitle(context),
                  _updateService.error ?? AppStrings.updateFailedTitle(context),
                ),
              _ => (
                  Icons.info_outline_rounded,
                  scheme.primary,
                  AppStrings.checkForUpdates(context),
                  AppStrings.upToDateBody(context),
                ),
            };
            final busy = status == AppUpdateStatus.checking || status == AppUpdateStatus.downloading;
            return AlertDialog(
              icon: busy
                  ? SizedBox(width: 28, height: 28, child: CircularProgressIndicator(strokeWidth: 2.5, color: color))
                  : Icon(icon, color: color),
              title: Text(title),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(body),
                  if (_updateService.currentPatch != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      AppStrings.patchNumber(context, _updateService.currentPatch!),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ],
                  if (status == AppUpdateStatus.restartRequired) ...[
                    const SizedBox(height: 8),
                    Text(AppStrings.updateReadyBody(context), style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
                  ],
                ],
              ),
              actions: [
                TextButton(
                  onPressed: busy ? null : () => Navigator.of(dialogContext).pop(),
                  child: Text(status == AppUpdateStatus.available ? AppStrings.later(context) : AppStrings.close(context)),
                ),
                if (status == AppUpdateStatus.available)
                  FilledButton.icon(
                    onPressed: busy ? null : () => _updateService.downloadUpdate(),
                    icon: const Icon(Icons.download_rounded),
                    label: Text(AppStrings.downloadUpdate(context)),
                  ),
                if (status == AppUpdateStatus.failed)
                  FilledButton(
                    onPressed: busy ? null : () => _updateService.check(),
                    child: Text(AppStrings.retry(context)),
                  ),
              ],
            );
          },
        );
      },
    );
    _updateDialogOpen = false;
  }

  void _select(int index) {
    setState(() {
      _index = index;
      _selectedSection = null;
    });
    if (index == 1) widget.libraryController.load();
    if (index == 3) widget.evaluationController.load();
  }

  void _selectSection(CourseSectionId id) {
    _scaffoldKey.currentState?.closeDrawer();
    setState(() => _selectedSection = id);
  }

  void _openTabFromSection(int index) {
    setState(() {
      _index = index;
      _selectedSection = null;
    });
    if (index == 1) widget.libraryController.load();
    if (index == 3) widget.evaluationController.load();
  }

  void _openSettings() {
    showDialog<void>(
      context: context,
      builder: (_) => SettingsDialog(
        controller: widget.askController,
        onCheckUpdates: () => _checkForUpdate(showIfUpToDate: true),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final width = MediaQuery.sizeOf(context).width;
    final useRail = width >= 1100;
    final titles = <String>[
      AppStrings.ragChat(context),
      AppStrings.corpusLibrary(context),
      AppStrings.documentDataflow(context),
      AppStrings.evaluation(context),
    ];
    final title = _selectedSection != null
        ? CourseSections.byId(_selectedSection!).title(widget.language)
        : titles[_index];

    final navDestinations = <NavigationDestination>[
      NavigationDestination(
        icon: const Icon(Icons.chat_bubble_outline_rounded),
        selectedIcon: const Icon(Icons.chat_bubble_rounded),
        label: AppStrings.ask(context),
      ),
      NavigationDestination(
        icon: const Icon(Icons.folder_open_outlined),
        selectedIcon: const Icon(Icons.folder_rounded),
        label: AppStrings.corpus(context),
      ),
      NavigationDestination(
        icon: const Icon(Icons.hub_outlined),
        selectedIcon: const Icon(Icons.hub_rounded),
        label: AppStrings.dataflow(context),
      ),
      NavigationDestination(
        icon: const Icon(Icons.insights_outlined),
        selectedIcon: const Icon(Icons.insights_rounded),
        label: AppStrings.evaluate(context),
      ),
    ];

    final body = AnimatedSwitcher(
      duration: AppMotion.medium,
      switchInCurve: AppMotion.ease,
      child: _selectedSection != null
          ? KeyedSubtree(
              key: ValueKey(_selectedSection),
              child: CourseSectionScreen(
                sectionId: _selectedSection!,
                onOpenTab: _openTabFromSection,
              ),
            )
          : KeyedSubtree(
              key: ValueKey('tab-'),
              child: IndexedStack(
                index: _index,
                children: [
                  AskScreen(
                    controller: widget.askController,
                    libraryController: widget.libraryController,
                  ),
                  LibraryScreen(
                    controller: widget.libraryController,
                    onExampleQuestion: (question) {
                      setState(() {
                        _index = 0;
                        _selectedSection = null;
                      });
                      widget.askController.prefill(question);
                    },
                  ),
                  const DataflowScreen(),
                  EvaluationScreen(controller: widget.evaluationController),
                ],
              ),
            ),
    );

    final drawer = CourseSectionsDrawer(
      selectedIndex: _index,
      selectedSectionId: _selectedSection,
      onSelectTab: (i) {
        _scaffoldKey.currentState?.closeDrawer();
        _select(i);
      },
      onSelectSection: _selectSection,
      language: widget.language,
      onLanguageChanged: widget.onLanguageChanged,
    );

    final appBar = AppBar(
      leading: useRail
          ? null
          : IconButton(
              tooltip: AppStrings.openCourseMenu(context),
              icon: const Icon(Icons.menu_rounded),
              onPressed: () => _scaffoldKey.currentState?.openDrawer(),
            ),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
          Text(
            _selectedSection != null
                ? AppStrings.courseDoc(context)
                : AppStrings.workspaceSubtitle(context),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          tooltip: isDark
              ? AppStrings.switchToLight(context)
              : AppStrings.switchToDark(context),
          onPressed: widget.onToggleTheme,
          icon: AnimatedSwitcher(
            duration: AppMotion.fast,
            child: Icon(
              isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
              key: ValueKey(isDark),
            ),
          ),
        ),
        IconButton(
          tooltip: AppStrings.settings(context),
          onPressed: _openSettings,
          icon: const Icon(Icons.tune_rounded),
        ),
        const SizedBox(width: 8),
      ],
    );

    if (useRail) {
      return Scaffold(
        key: _scaffoldKey,
        drawer: drawer,
        appBar: appBar,
        body: Row(
          children: [
            _DesktopRail(
              selectedIndex: _index,
              selectedSection: _selectedSection,
              onSelectTab: _select,
              onSelectSection: _selectSection,
              onOpenDrawer: () => _scaffoldKey.currentState?.openDrawer(),
            ),
            VerticalDivider(
              width: 1,
              color: scheme.outlineVariant.withValues(alpha: 0.5),
            ),
            Expanded(child: body),
          ],
        ),
      );
    }

    return Scaffold(
      key: _scaffoldKey,
      drawer: drawer,
      appBar: appBar,
      body: body,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _select,
        destinations: navDestinations,
      ),
    );
  }
}

class _DesktopRail extends StatelessWidget {
  const _DesktopRail({
    required this.selectedIndex,
    required this.selectedSection,
    required this.onSelectTab,
    required this.onSelectSection,
    required this.onOpenDrawer,
  });

  final int selectedIndex;
  final CourseSectionId? selectedSection;
  final ValueChanged<int> onSelectTab;
  final ValueChanged<CourseSectionId> onSelectSection;
  final VoidCallback onOpenDrawer;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: 88,
      color: scheme.surfaceContainerLow,
      child: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 8),
            IconButton.filledTonal(
              onPressed: onOpenDrawer,
              tooltip: AppStrings.courseDocumentation(context),
              icon: const Icon(Icons.menu_book_rounded),
            ),
            const SizedBox(height: 16),
            _RailButton(
              icon: Icons.chat_bubble_rounded,
              label: AppStrings.ask(context),
              selected: selectedSection == null && selectedIndex == 0,
              onTap: () => onSelectTab(0),
            ),
            _RailButton(
              icon: Icons.folder_rounded,
              label: AppStrings.corpus(context),
              selected: selectedSection == null && selectedIndex == 1,
              onTap: () => onSelectTab(1),
            ),
            _RailButton(
              icon: Icons.hub_rounded,
              label: AppStrings.dataflow(context),
              selected: selectedSection == null && selectedIndex == 2,
              onTap: () => onSelectTab(2),
            ),
            _RailButton(
              icon: Icons.insights_rounded,
              label: AppStrings.evaluate(context),
              selected: selectedSection == null && selectedIndex == 3,
              onTap: () => onSelectTab(3),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                'EGX\nRAG',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RailButton extends StatelessWidget {
  const _RailButton({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = selected ? scheme.primary : scheme.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: AnimatedContainer(
          duration: AppMotion.fast,
          curve: AppMotion.ease,
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected
                ? scheme.primary.withValues(alpha: 0.12)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 24),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
