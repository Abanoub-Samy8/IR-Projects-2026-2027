import 'package:material_ui/material_ui.dart';

enum AppLanguage { en, ar }

extension AppLanguageX on AppLanguage {
  Locale get locale => switch (this) {
        AppLanguage.en => const Locale('en'),
        AppLanguage.ar => const Locale('ar'),
      };

  String get code => locale.languageCode;
  bool get isArabic => this == AppLanguage.ar;
  String get nativeName => switch (this) {
        AppLanguage.en => 'English',
        AppLanguage.ar => 'العربية',
      };

  static AppLanguage fromCode(String? code) {
    return code == 'ar' ? AppLanguage.ar : AppLanguage.en;
  }
}

/// Centralized UI-only localization (EN/AR).
///
/// Keep UI strings organized here (by feature) to avoid scattered language
/// strings across many files. Do NOT translate indexed document content,
/// corpus questions/content, or LLM behavior.
class AppStrings {
  const AppStrings._();

  static bool _isAr(BuildContext context) =>
      Localizations.localeOf(context).languageCode == 'ar';

  static AppLanguage languageOf(BuildContext context) =>
      _isAr(context) ? AppLanguage.ar : AppLanguage.en;

  static String of(BuildContext context, String en, String ar) =>
      _isAr(context) ? ar : en;

  // ---- Shell / drawer ----
  static String appTitle(BuildContext context) =>
      of(context, 'Smart RAG Search', 'البحث الذكي بالتوليد المعزز');
  static String ask(BuildContext context) => of(context, 'Ask', 'اسأل');
  static String corpus(BuildContext context) => of(context, 'Corpus', 'المكتبة');
  static String dataflow(BuildContext context) =>
      of(context, 'Dataflow', 'تدفق البيانات');
  static String evaluate(BuildContext context) =>
      of(context, 'Evaluate', 'التقييم');
  static String ragChat(BuildContext context) => of(context, 'RAG Chat', 'محادثة RAG');
  static String corpusLibrary(BuildContext context) =>
      of(context, 'Corpus Library', 'مكتبة المستندات');
  static String documentDataflow(BuildContext context) =>
      of(context, 'Document Dataflow', 'تدفق معالجة المستند');
  static String evaluation(BuildContext context) =>
      of(context, 'Evaluation', 'التقييم');
  static String workspace(BuildContext context) => of(context, 'WORKSPACE', 'مساحة العمل');
  static String courseLectures(BuildContext context) =>
      of(context, 'COURSE LECTURES & SECTIONS', 'محاضرات وأقسام المقرر');
  static String courseLecturesTitle(BuildContext context) =>
      of(context, 'Course Lectures & Sections', 'محاضرات وأقسام المقرر');
  static String drawerSubtitle(BuildContext context) => of(
        context,
        'Interactive IR/RAG documentation hub with concepts, structures, and live app links.',
        'مركز توثيق تفاعلي لمفاهيم IR/RAG مع البنى والأمثلة وروابط التطبيق.',
      );
  static String ragChatQuery(BuildContext context) =>
      of(context, 'RAG Chat / Query', 'محادثة / سؤال RAG');
  static String askGrounded(BuildContext context) =>
      of(context, 'Ask grounded questions', 'اطرح أسئلة مبنية على المصادر');
  static String preprocessingToVector(BuildContext context) =>
      of(context, 'Preprocessing to vector store', 'من المعالجة إلى مخزن المتجهات');
  static String courseDoc(BuildContext context) =>
      of(context, 'Course lecture documentation', 'توثيق محاضرات المقرر');
  static String workspaceSubtitle(BuildContext context) => of(
        context,
        'Grounded IR-RAG learning workspace',
        'مساحة تعلم IR-RAG مبنية على المصادر',
      );
  static String openCourseMenu(BuildContext context) =>
      of(context, 'Open course menu', 'فتح قائمة المقرر');
  static String courseDocumentation(BuildContext context) =>
      of(context, 'Course documentation', 'توثيق المقرر');
  static String switchToLight(BuildContext context) =>
      of(context, 'Switch to light mode', 'التبديل إلى الوضع الفاتح');
  static String switchToDark(BuildContext context) =>
      of(context, 'Switch to dark mode', 'التبديل إلى الوضع الداكن');
  static String settings(BuildContext context) => of(context, 'Settings', 'الإعدادات');
  static String language(BuildContext context) => of(context, 'Language', 'اللغة');
  static String english(BuildContext context) => of(context, 'English', 'الإنجليزية');
  static String arabic(BuildContext context) => of(context, 'Arabic', 'العربية');
  static String appLanguage(BuildContext context) => of(context, 'App language', 'لغة التطبيق');
  static String backendSettings(BuildContext context) =>
      of(context, 'Backend settings', 'إعدادات الخادم');
  static String backendSettingsBody(BuildContext context) => of(
        context,
        'Point the app at your Python RAG server. The URL is saved on this device.',
        'وجّه التطبيق إلى خادم Python RAG. يتم حفظ الرابط على هذا الجهاز.',
      );
  static String backendBaseUrl(BuildContext context) =>
      of(context, 'Backend base URL', 'رابط الخادم الأساسي');
  static String cancel(BuildContext context) => of(context, 'Cancel', 'إلغاء');
  static String saveAndTest(BuildContext context) =>
      of(context, 'Save & test', 'حفظ واختبار');
  static String whatsNew(BuildContext context) => of(context, "What's new", 'ما الجديد');
  static String gotIt(BuildContext context) => of(context, 'Got it', 'حسنًا');

  // ---- Search mode ----
  static String searchMode(BuildContext context) =>
      of(context, 'Search mode', 'وضع البحث');
  static String hybridShort(BuildContext context) =>
      of(context, 'Hybrid', 'هجين');
  static String keywordShort(BuildContext context) =>
      of(context, 'Keyword', 'كلمات مفتاحية');
  static String semanticShort(BuildContext context) =>
      of(context, 'Semantic', 'دلالي');
  static String hybridDescription(BuildContext context) => of(
        context,
        'TF-IDF keyword ranking fused with semantic vector search.',
        'دمج ترتيب الكلمات TF-IDF مع البحث الدلالي بالمتجهات.',
      );
  static String keywordDescription(BuildContext context) => of(
        context,
        'Classic TF-IDF cosine ranking over the inverted index.',
        'ترتيب TF-IDF الجيبي الكلاسيكي فوق الفهرس المعكوس.',
      );
  static String semanticDescription(BuildContext context) => of(
        context,
        'Nearest-neighbour search over document embeddings.',
        'بحث أقرب الجيران فوق تمثيلات المستندات المتجهة.',
      );
  static String searchModeHint(BuildContext context) => of(
        context,
        'Choose how questions are matched to indexed documents.',
        'اختر طريقة مطابقة الأسئلة مع المستندات المفهرسة.',
      );

  // ---- Shorebird update ----
  static String updateAvailableTitle(BuildContext context) =>
      of(context, 'Update available', 'يتوفر تحديث');
  static String updateAvailableBody(BuildContext context) => of(
        context,
        'A new update is ready for this app. Download it now so the latest fixes and features are applied.',
        'يتوفر تحديث جديد لهذا التطبيق. قم بتنزيله الآن لتطبيق أحدث الإصلاحات والميزات.',
      );
  static String updateReadyTitle(BuildContext context) =>
      of(context, 'Update ready', 'التحديث جاهز');
  static String updateReadyBody(BuildContext context) => of(
        context,
        'The update has been downloaded. Restart the app to apply it.',
        'تم تنزيل التحديث. أعد تشغيل التطبيق وأعد فتحه لتطبيقه.',
      );
  static String downloadUpdate(BuildContext context) =>
      of(context, 'Download update', 'تنزيل التحديث');
  static String later(BuildContext context) => of(context, 'Later', 'لاحقًا');
  static String checkingForUpdates(BuildContext context) =>
      of(context, 'Checking for updates…', 'جارٍ التحقق من التحديثات…');
  static String downloadingUpdate(BuildContext context) =>
      of(context, 'Downloading update…', 'جارٍ تنزيل التحديث…');
  static String upToDateTitle(BuildContext context) =>
      of(context, 'App is up to date', 'التطبيق محدّث');
  static String upToDateBody(BuildContext context) => of(
        context,
        'You already have the latest version.',
        'لديك أحدث إصدار بالفعل.',
      );
  static String updateFailedTitle(BuildContext context) =>
      of(context, 'Update check failed', 'فشل التحقق من التحديث');
  static String restartToApply(BuildContext context) => of(
        context,
        'Close and reopen the app to finish applying the update.',
        'أغلق التطبيق وأعد فتحه لإكمال تطبيق التحديث.',
      );
  static String checkForUpdates(BuildContext context) =>
      of(context, 'Check for updates', 'التحقق من التحديثات');
  static String patchNumber(BuildContext context, int n) =>
      of(context, 'Patch $n', 'تصحيح $n');

  // ---- Course section screen ----
  static String conceptOverview(BuildContext context) =>
      of(context, 'Concept overview', 'نظرة عامة على المفهوم');
  static String whyItMatters(BuildContext context) =>
      of(context, 'Why it matters in IR / RAG', 'لماذا يهم في IR / RAG');
  static String keyMechanics(BuildContext context) =>
      of(context, 'Key mechanics & data structures', 'الآليات وبنى البيانات الأساسية');
  static String connectedAppFlow(BuildContext context) =>
      of(context, 'Connected app flow', 'التدفق المرتبط داخل التطبيق');

  // ---- Generic ----
  static String loading(BuildContext context) => of(context, 'Loading…', 'جارٍ التحميل…');
  static String retry(BuildContext context) => of(context, 'Retry', 'إعادة المحاولة');
  static String refresh(BuildContext context) => of(context, 'Refresh', 'تحديث');
  static String close(BuildContext context) => of(context, 'Close', 'إغلاق');
  static String delete(BuildContext context) => of(context, 'Delete', 'حذف');
  static String copied(BuildContext context) => of(context, 'Copied', 'تم النسخ');
  static String copy(BuildContext context) => of(context, 'Copy', 'نسخ');
  static String openLink(BuildContext context) => of(context, 'Open link', 'فتح الرابط');
  static String couldNotOpenLink(BuildContext context) =>
      of(context, 'Could not open link', 'تعذر فتح الرابط');
}
