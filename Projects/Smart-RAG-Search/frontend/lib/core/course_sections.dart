import 'package:material_ui/material_ui.dart';

import 'app_language.dart';

enum CourseSectionId {
  dataAcquisition,
  preprocessing,
  stemming,
  invertedIndex,
  tfidf,
  rag,
  semanticSearch,
  projectFlow,
}

class CourseSectionLink {
  const CourseSectionLink({
    required this.labelEn,
    required this.labelAr,
    required this.descriptionEn,
    required this.descriptionAr,
    required this.icon,
    required this.tabIndex,
  });

  final String labelEn;
  final String labelAr;
  final String descriptionEn;
  final String descriptionAr;
  final IconData icon;
  final int tabIndex;

  String label(AppLanguage lang) => lang.isArabic ? labelAr : labelEn;
  String description(AppLanguage lang) =>
      lang.isArabic ? descriptionAr : descriptionEn;
}

class CourseSection {
  const CourseSection({
    required this.id,
    required this.lectureTagEn,
    required this.lectureTagAr,
    required this.titleEn,
    required this.titleAr,
    required this.subtitleEn,
    required this.subtitleAr,
    required this.icon,
    required this.overviewEn,
    required this.overviewAr,
    required this.whyItMattersEn,
    required this.whyItMattersAr,
    required this.mechanicsEn,
    required this.mechanicsAr,
    required this.exampleTitleEn,
    required this.exampleTitleAr,
    required this.example,
    required this.appFlowEn,
    required this.appFlowAr,
    required this.appLink,
  });

  final CourseSectionId id;
  final String lectureTagEn;
  final String lectureTagAr;
  final String titleEn;
  final String titleAr;
  final String subtitleEn;
  final String subtitleAr;
  final IconData icon;
  final String overviewEn;
  final String overviewAr;
  final String whyItMattersEn;
  final String whyItMattersAr;
  final List<String> mechanicsEn;
  final List<String> mechanicsAr;
  final String exampleTitleEn;
  final String exampleTitleAr;
  final String example;
  final String appFlowEn;
  final String appFlowAr;
  final CourseSectionLink appLink;

  String lectureTag(AppLanguage lang) =>
      lang.isArabic ? lectureTagAr : lectureTagEn;
  String title(AppLanguage lang) => lang.isArabic ? titleAr : titleEn;
  String subtitle(AppLanguage lang) => lang.isArabic ? subtitleAr : subtitleEn;
  String overview(AppLanguage lang) => lang.isArabic ? overviewAr : overviewEn;
  String whyItMatters(AppLanguage lang) =>
      lang.isArabic ? whyItMattersAr : whyItMattersEn;
  List<String> mechanics(AppLanguage lang) =>
      lang.isArabic ? mechanicsAr : mechanicsEn;
  String exampleTitle(AppLanguage lang) =>
      lang.isArabic ? exampleTitleAr : exampleTitleEn;
  String appFlow(AppLanguage lang) => lang.isArabic ? appFlowAr : appFlowEn;
}

class CourseSections {
  const CourseSections._();

  static const List<CourseSection> all = <CourseSection>[
    CourseSection(
      id: CourseSectionId.dataAcquisition,
      lectureTagEn: 'Section 5',
      lectureTagAr: 'القسم 5',
      titleEn: 'Data Acquisition & Web Crawling',
      titleAr: 'جمع البيانات والزحف على الويب',
      subtitleEn: 'Fetch pages, follow links, and build a raw corpus.',
      subtitleAr: 'جلب الصفحات، تتبع الروابط، وبناء مستودع خام.',
      icon: Icons.travel_explore_rounded,
      overviewEn:
          'Data acquisition is the first IR step: collect documents from the web so they can later be searched. A crawler starts from seed URLs, downloads pages, extracts links, and keeps crawling within a safe boundary (same host / depth / page limit). The result is a raw corpus plus metadata such as URL, title, and fetch time.',
      overviewAr:
          'جمع البيانات هو الخطوة الأولى في استرجاع المعلومات: نجمع المستندات من الويب حتى يمكن البحث فيها لاحقًا. يبدأ الزاحف من عناوين أولية، وينزّل الصفحات، ويستخرج الروابط، ثم يواصل الزحف ضمن حدود آمنة (نفس الموقع/العمق/عدد الصفحات). الناتج هو مستودع خام مع بيانات وصفية مثل الرابط والعنوان ووقت الجلب.',
      whyItMattersEn:
          'RAG quality is limited by what it can retrieve. If an important page was never crawled, cleaned, and indexed, the LLM cannot cite it. Crawling also preserves provenance (source URL), which makes answers explainable and trustworthy.',
      whyItMattersAr:
          'جودة RAG محدودة بما يمكن استرجاعه. إذا لم يتم زحف صفحة مهمة وتنظيفها وفهرستها فلن يتمكن النموذج من الاستشهاد بها. كما يحافظ الزحف على مصدر المعلومة (الرابط) مما يجعل الإجابات قابلة للتفسير والوثوق.',
      mechanicsEn: <String>[
        'Frontier (queue): URLs waiting to be visited; BFS crawling uses a FIFO queue.',
        'Visited set / dedup: hash or URL-normalized set prevents revisiting the same page.',
        'Fetch + parse: download HTML, extract main text, collect outgoing links.',
        'Politeness & scope: max pages, max depth, same-domain rule, and timeouts.',
        'Stored record: raw document + metadata (url, title, fetched_at, content).',
      ],
      mechanicsAr: <String>[
        'قائمة الانتظار (Frontier): روابط بانتظار الزيارة؛ زحف BFS يستخدم طابور FIFO.',
        'مجموعة الزيارات/إزالة التكرار: تمنع إعادة زيارة نفس الصفحة عبر تطبيع الرابط أو بصمته.',
        'الجلب والتحليل: تنزيل HTML واستخراج النص الأساسي وجمع الروابط الخارجة.',
        'التهذيب والنطاق: حد أقصى للصفحات والعمق ونطاق الموقع والمهلات.',
        'السجل المخزن: المستند الخام + بيانات وصفية (الرابط، العنوان، وقت الجلب، المحتوى).',
      ],
      exampleTitleEn: 'Example: crawling a small site',
      exampleTitleAr: 'مثال: زحف موقع صغير',
      example:
          'Seed: https://example.edu\n'
          'Queue: [ / ]\n'
          'Visit /      -> save page, discover [/about, /courses]\n'
          'Visit /about -> save page, discover [/contact]\n'
          'Visit /courses -> save page\n'
          'Stop when: max_pages reached or queue is empty.\n\n'
          'Corpus = {page_1, page_2, page_3, ...} + metadata.json',
      appFlowEn:
          'In this app, the Corpus tab is the acquisition/indexing control room. When you ingest a URL, the backend crawls/fetches the page, stores it as a document, then pushes it into the preprocessing + indexing pipeline so it becomes searchable.',
      appFlowAr:
          'في هذا التطبيق، تبويب المكتبة هو غرفة التحكم في الجمع والفهرسة. عند إدخال رابط، يقوم الخادم بجلب الصفحة وحفظها كمستند ثم يمررها إلى خط المعالجة والفهرسة لتصبح قابلة للبحث.',
      appLink: CourseSectionLink(
        labelEn: 'Open Corpus Library',
        labelAr: 'افتح مكتبة المستندات',
        descriptionEn: 'Ingest URLs and inspect stored documents.',
        descriptionAr: 'أضف روابط واطّلع على المستندات المخزنة.',
        icon: Icons.library_books_rounded,
        tabIndex: 1,
      ),
    ),
    CourseSection(
      id: CourseSectionId.preprocessing,
      lectureTagEn: 'Section 2',
      lectureTagAr: 'القسم 2',
      titleEn: 'Text Preprocessing & Tokenization',
      titleAr: 'معالجة النصوص والتقطيع',
      subtitleEn: 'Normalize raw text into clean, searchable tokens.',
      subtitleAr: 'تحويل النص الخام إلى رموز نظيفة قابلة للبحث.',
      icon: Icons.cleaning_services_rounded,
      overviewEn:
          'Preprocessing converts messy raw text into a standard form that search can compare reliably. Tokenization splits text into terms; normalization (lowercasing, punctuation/number handling) reduces accidental differences so “RAG”, “rag!”, and “Rag” map to the same token.',
      overviewAr:
          'تُحوّل المعالجة النص الخام غير المنظم إلى صيغة معيارية يمكن للبحث مقارنتها بثقة. التقطيع يقسم النص إلى مصطلحات؛ والتطبيع (تحويل للأحرف الصغيرة، معالجة العلامات/الأرقام) يقلل الاختلافات العرضية حتى تتطابق "RAG" و"rag!" و"Rag".',
      whyItMattersEn:
          'Search works by matching query terms to document terms. Without consistent preprocessing, the same word looks different to the system, recall drops, and relevant chunks are missed before ranking even starts.',
      whyItMattersAr:
          'يعمل البحث بمطابقة مصطلحات السؤال مع مصطلحات المستند. بدون معالجة متسقة يبدو اللفظ نفسه مختلفًا للنظام، فتنخفض الاستدعائية وتضيع المقاطع المهمة قبل بدء الترتيب.',
      mechanicsEn: <String>[
        'Text extraction: remove boilerplate/HTML and keep meaningful content.',
        'Tokenization: split on whitespace/punctuation into tokens.',
        'Normalization: lowercase, trim punctuation, handle unicode.',
        'Filtering: drop empty tokens and optionally very short/noisy tokens.',
        'Output: a token list per document/chunk used by the indexer.',
      ],
      mechanicsAr: <String>[
        'استخراج النص: إزالة الضوضاء/HTML والإبقاء على المحتوى المفيد.',
        'التقطيع: تقسيم النص حسب الفراغات والعلامات إلى رموز.',
        'التطبيع: أحرف صغيرة، إزالة علامات الترقيم، معالجة يونيكود.',
        'الترشيح: حذف الرموز الفارغة والرموز القصيرة/المزعجة اختياريًا.',
        'المخرج: قائمة رموز لكل مستند/مقطع يستخدمها المفهرس.',
      ],
      exampleTitleEn: 'Example: raw text to tokens',
      exampleTitleAr: 'مثال: من نص خام إلى رموز',
      example:
          'Input:  "RAG Systems, retrieve  (2026)!"\n'
          'Lower:  "rag systems, retrieve  (2026)!"\n'
          'Tokens: ["rag", "systems", "retrieve", "2026"]\n'
          'Clean:  ["rag", "systems", "retrieve", "2026"]',
      appFlowEn:
          'The Dataflow tab visualizes this as the “Clean + Tokenize” step. The same preprocessing logic is applied before building TF-IDF vectors and again to the user question so both live in the same vocabulary space.',
      appFlowAr:
          'يعرض تبويب تدفق البيانات هذه المرحلة كخطوة "تنظيف + تقطيع". تُطبَّق نفس المعالجة قبل بناء متجهات TF-IDF وعلى سؤال المستخدم أيضًا حتى يكونا في نفس فضاء المفردات.',
      appLink: CourseSectionLink(
        labelEn: 'Open Dataflow',
        labelAr: 'افتح تدفق البيانات',
        descriptionEn: 'See the cleaning/tokenization pipeline stage.',
        descriptionAr: 'شاهد مرحلة التنظيف والتقطيع في خط المعالجة.',
        icon: Icons.account_tree_rounded,
        tabIndex: 2,
      ),
    ),
    CourseSection(
      id: CourseSectionId.stemming,
      lectureTagEn: 'Section 3',
      lectureTagAr: 'القسم 3',
      titleEn: 'Stemming & Lemmatization',
      titleAr: 'التجذيع والتأصيل',
      subtitleEn: 'Conflate word forms so related terms match.',
      subtitleAr: 'توحيد صيغ الكلمات حتى تتطابق المصطلحات المرتبطة.',
      icon: Icons.grain_rounded,
      overviewEn:
          'Users and documents use different word forms: “connect”, “connected”, “connection”. Stemming/lemmatization reduces words to a common base form so the retriever can match them. Stemming is a fast heuristic (chops suffixes); lemmatization uses vocabulary/morphology to return a real lemma.',
      overviewAr:
          'يستخدم المستخدمون والمستندات صيغًا مختلفة للكلمة: "connect", "connected", "connection". يُرجع التجذيع/التأصيل الكلمات إلى أصل مشترك ليتمكن المسترجع من مطابقتها. التجذيع قاعدة سريعة (تقطع اللواحق)؛ أما التأصيل فيعيد جذراً لغويًا حقيقيًا باستخدام المعجم/الصرف.',
      whyItMattersEn:
          'This improves recall: a query about “indexing” should match documents that say “index”, “indexes”, or “indexed”. In a small course corpus, that recall boost is often the difference between a grounded answer and a refusal.',
      whyItMattersAr:
          'هذا يحسن الاستدعائية: سؤال عن "indexing" يجب أن يطابق مستندات تحتوي "index" أو "indexes" أو "indexed". في مستودع مقرر صغير، قد يكون هذا الفرق بين إجابة موثقة ورفض.',
      mechanicsEn: <String>[
        'Input tokens: ["connecting", "connected", "connections"].',
        'Stemmer rule: remove common suffixes (-ing, -ed, -s/ -ions).',
        'Output stem: "connect" (shared key in the index).',
        'Tradeoff: overstemming can merge unrelated words; understemming misses matches.',
        'Lemmatizer alternative: “better” -> “good” using linguistic rules.',
      ],
      mechanicsAr: <String>[
        'رموز الدخل: ["connecting", "connected", "connections"].',
        'قاعدة التجذيع: إزالة اللواحق الشائعة (-ing, -ed, -s/-ions).',
        'الجذر الناتج: "connect" (مفتاح مشترك في الفهرس).',
        'مفاضلة: التجذيع الزائد يدمج كلمات غير مرتبطة؛ والقليل يفوّت مطابقات.',
        'بديل التأصيل: "better" -> "good" باستخدام قواعد لغوية.',
      ],
      exampleTitleEn: 'Example: stemming collapses variants',
      exampleTitleAr: 'مثال: التجذيع يوحّد الصيغ',
      example:
          'tokens:    ["retrieval", "retrieved", "retrieving"]\n'
          'stemmed:   ["retriev",    "retriev",   "retriev"]\n\n'
          'Query:  "How does retrieval work?"\n'
          'Match:  document chunk containing "retrieved documents..." ✅',
      appFlowEn:
          'In the Dataflow and Ask pipeline, token normalization/stemming happens before vectorization. That is why the query and the indexed chunks can meet on the same terms even when their surface forms differ.',
      appFlowAr:
          'في تدفق البيانات وخط سؤال RAG، يحدث التطبيع/التجذيع قبل التحويل لمتجه. لذلك يلتقي السؤال مع المقاطع المفهرسة على نفس المصطلحات حتى لو اختلف شكلها.',
      appLink: CourseSectionLink(
        labelEn: 'Open Query Pipeline',
        labelAr: 'افتح خط الاستعلام',
        descriptionEn: 'Ask a question to watch preprocessing in action.',
        descriptionAr: 'اطرح سؤالًا لمشاهدة المعالجة أثناء العمل.',
        icon: Icons.chat_rounded,
        tabIndex: 0,
      ),
    ),
    CourseSection(
      id: CourseSectionId.invertedIndex,
      lectureTagEn: 'Section 4',
      lectureTagAr: 'القسم 4',
      titleEn: 'Inverted Index & Positional Index',
      titleAr: 'الفهرس المعكوس والفهرس الموضعي',
      subtitleEn: 'Map each term to the documents/chunks that contain it.',
      subtitleAr: 'ربط كل مصطلح بالمستندات/المقاطع التي تحتويه.',
      icon: Icons.view_list_rounded,
      overviewEn:
          'An inverted index is the core IR data structure. Instead of scanning every document for every query, we precompute a posting list per term: the list of documents (or chunks) where that term appears. A positional index also stores positions, enabling phrase/proximity queries.',
      overviewAr:
          'الفهرس المعكوس هو بنية البيانات الأساسية في IR. بدل مسح كل مستند لكل سؤال، نحسب مسبقًا قائمة postings لكل مصطلح: المستندات (أو المقاطع) التي ظهر فيها. أما الفهرس الموضعي فيخزن المواقع أيضًا ويدعم عبارات القرب.',
      whyItMattersEn:
          'It makes retrieval fast and scalable. For RAG, it narrows the whole corpus down to a handful of candidate chunks that actually mention the query terms, which are then ranked and passed as grounded context to the LLM.',
      whyItMattersAr:
          'يجعل الاسترجاع سريعًا وقابلًا للتوسع. في RAG يضيّق المستودع بالكامل إلى عدد قليل من المقاطع المرشحة التي تذكر مصطلحات السؤال، ثم تُرتّب وتُمرَّر كسياق موثّق للنموذج.',
      mechanicsEn: <String>[
        'Dictionary: sorted/hashed set of all terms (vocabulary).',
        'Postings list: term -> [docId, docId, ...] (optionally with tf/positions).',
        'Build: tokenize docs, then append each docId to each term’s list.',
        'Query: look up terms, intersect/union posting lists to get candidates.',
        'Positional: term -> [(docId, [pos1, pos2]), ...] for phrase queries.',
      ],
      mechanicsAr: <String>[
        'القاموس: مجموعة مرتبة/مجزأة لكل المصطلحات (المفردات).',
        'قائمة postings: مصطلح -> [معرف مستند، ...] (مع tf/المواضع اختياريًا).',
        'البناء: تقطيع المستندات ثم إضافة المعرف إلى قائمة كل مصطلح.',
        'الاستعلام: البحث عن المصطلحات وتقاطع/اتحاد القوائم للحصول على المرشحين.',
        'الموضعي: مصطلح -> [(معرف مستند، [موضع1، موضع2])] لعبارات البحث.',
      ],
      exampleTitleEn: 'Example: postings for two chunks',
      exampleTitleAr: 'مثال: postings لمقطعين',
      example:
          'D1: "python is easy"\n'
          'D2: "python is powerful"\n\n'
          'python  -> [D1, D2]\n'
          'easy    -> [D1]\n'
          'powerful-> [D2]\n'
          'is      -> [D1, D2]  (often a stopword)\n\n'
          'Query "python powerful" => intersect => [D2]',
      appFlowEn:
          'The Dataflow tab shows the index as a real structure feeding retrieval. When a question is asked, the backend uses the indexed terms/vectors to select candidate chunks instead of scanning raw documents.',
      appFlowAr:
          'يُظهر تبويب تدفق البيانات الفهرس كبنية حقيقية تغذي الاسترجاع. عند طرح سؤال يستخدم الخادم المصطلحات/المتجهات المفهرسة لاختيار المقاطع المرشحة بدل مسح المستندات الخام.',
      appLink: CourseSectionLink(
        labelEn: 'Open Dataflow',
        labelAr: 'افتح تدفق البيانات',
        descriptionEn: 'Inspect the index and retrieval stages.',
        descriptionAr: 'اطّلع على مرحلتي الفهرسة والاسترجاع.',
        icon: Icons.account_tree_rounded,
        tabIndex: 2,
      ),
    ),
    CourseSection(
      id: CourseSectionId.tfidf,
      lectureTagEn: 'Section 6 & 7',
      lectureTagAr: 'القسم 6 و7',
      titleEn: 'TF-IDF & Vector Space Model',
      titleAr: 'TF-IDF ونموذج فضاء المتجهات',
      subtitleEn: 'Weight terms and rank chunks by cosine similarity.',
      subtitleAr: 'ترجيح المصطلحات وترتيب المقاطع بتشابه جيب التمام.',
      icon: Icons.functions_rounded,
      overviewEn:
          'TF-IDF turns text into numeric vectors. Term Frequency (TF) rewards terms that appear in a chunk; Inverse Document Frequency (IDF) down-weights terms that appear everywhere. With the Vector Space Model, both query and chunks are vectors, and cosine similarity ranks the closest chunks.',
      overviewAr:
          'يحوّل TF-IDF النص إلى متجهات رقمية. تكرار المصطلح (TF) يكافئ المصطلحات المتكررة داخل المقطع؛ بينما التكرار العكسي في المستندات (IDF) يقلل وزن المصطلحات الشائعة جدًا. في نموذج فضاء المتجهات يصبح السؤال والمقاطع متجهات، ويُرتبها تشابه جيب التمام.',
      whyItMattersEn:
          'This is the “retrieval” in RAG. Good ranking puts the most relevant evidence at the top, so the LLM gets a small, high-signal context window and can answer accurately instead of guessing.',
      whyItMattersAr:
          'هذا هو "الاسترجاع" في RAG. الترتيب الجيد يضع الأدلة الأهم في الأعلى، فيحصل النموذج على سياق صغير عالي الإشارة ويجيب بدقة بدل التخمين.',
      mechanicsEn: <String>[
        'TF(term, doc): how often the term appears in the chunk (often normalized).',
        'IDF(term): log(N / df) — rare terms get higher weight.',
        'Weight: w = TF * IDF for each term dimension.',
        'Vectors: query vector q and chunk vector d over the same vocabulary.',
        'Cosine similarity: score = (q · d) / (||q|| * ||d||), rank top-k.',
      ],
      mechanicsAr: <String>[
        'TF(مصطلح، مقطع): عدد مرات ظهور المصطلح داخل المقطع (غالبًا مُطبّع).',
        'IDF(مصطلح): log(N / df) — المصطلحات النادرة وزنها أعلى.',
        'الوزن: w = TF * IDF لكل بُعد مصطلح.',
        'المتجهات: متجه السؤال q ومتجه المقطع d على نفس المفردات.',
        'تشابه جيب التمام: score = (q · d) / (||q|| * ||d||) ثم ترتيب أعلى k.',
      ],
      exampleTitleEn: 'Example: TF-IDF intuition',
      exampleTitleAr: 'مثال: فكرة TF-IDF',
      example:
          'Query: "python tutorial"\n'
          'Chunk A: mentions "python" many times, mentions "tutorial" once\n'
          'Chunk B: mentions "python" once (common), mentions "tutorial" twice\n\n'
          'IDF("python") is lower (common term)\n'
          'IDF("tutorial") is higher (more specific)\n'
          '=> Chunk B can rank above A for this query.',
      appFlowEn:
          'The Dataflow tab’s TF-IDF Vector stage and the Ask pipeline’s retrieval/sources use this scoring idea. The returned chunks and their relevance scores are what the answer is grounded on.',
      appFlowAr:
          'مرحلة متجه TF-IDF في تبويب التدفق ومرحلة الاسترجاع/المصادر في خط السؤال تستخدمان فكرة الترجيح هذه. المقاطع المُعادة ودرجات صلتها هي الأساس الذي تُبنى عليه الإجابة.',
      appLink: CourseSectionLink(
        labelEn: 'Open Evaluation',
        labelAr: 'افتح التقييم',
        descriptionEn: 'See retrieval quality metrics for the corpus.',
        descriptionAr: 'شاهد مقاييس جودة الاسترجاع للمستودع.',
        icon: Icons.analytics_rounded,
        tabIndex: 3,
      ),
    ),
    CourseSection(
      id: CourseSectionId.rag,
      lectureTagEn: 'Lecture 9',
      lectureTagAr: 'المحاضرة 9',
      titleEn: 'RAG: Retrieval-Augmented Generation',
      titleAr: 'RAG: التوليد المعزز بالاسترجاع',
      subtitleEn: 'Retrieve evidence, then generate a grounded answer.',
      subtitleAr: 'استرجع الأدلة ثم ولّد إجابة موثوقة.',
      icon: Icons.auto_awesome_rounded,
      overviewEn:
          'Retrieval-Augmented Generation (RAG) combines IR with an LLM. First retrieve the most relevant chunks from the indexed corpus; then give those chunks to the model as context and ask it to answer using only that evidence. This keeps answers tied to real documents.',
      overviewAr:
          'يجمع RAG بين استرجاع المعلومات ونموذج لغوي. أولاً نسترجع أهم المقاطع من المستودع المفهرس؛ ثم نعطيها للنموذج كسياق ونطلب الإجابة اعتمادًا على هذا الدليل فقط. هذا يبقي الإجابات مرتبطة بمستندات حقيقية.',
      whyItMattersEn:
          'An LLM alone can hallucinate or lack your private/course data. RAG grounds responses in retrieved sources, enables citations, and allows updating knowledge by re-indexing documents instead of retraining the model.',
      whyItMattersAr:
          'النموذج وحده قد يهلوس أو يفتقر لبيانات المقرر/الخاصة. يربط RAG الإجابات بمصادر مسترجعة، ويمكّن من الاستشهاد، ويسمح بتحديث المعرفة بإعادة الفهرسة بدل إعادة تدريب النموذج.',
      mechanicsEn: <String>[
        'Index time: crawl -> clean/tokenize -> chunk -> embed/TF-IDF -> store.',
        'Query time: preprocess question -> retrieve top-k relevant chunks.',
        'Augment: build a prompt with the question + retrieved context + instructions.',
        'Generate: LLM produces an answer constrained to the context.',
        'Grounding: show sources/citations so the user can verify the answer.',
      ],
      mechanicsAr: <String>[
        'وقت الفهرسة: زحف -> تنظيف/تقطيع -> تقسيم مقاطع -> TF-IDF/تمثيل -> تخزين.',
        'وقت السؤال: معالجة السؤال -> استرجاع أعلى k مقاطع ذات صلة.',
        'التعزيز: بناء موجه يحتوي السؤال + السياق المسترجع + التعليمات.',
        'التوليد: ينتج النموذج إجابة ملتزمة بالسياق.',
        'التأسيس: عرض المصادر/الاستشهادات ليتمكن المستخدم من التحقق.',
      ],
      exampleTitleEn: 'Example: grounded answer',
      exampleTitleAr: 'مثال: إجابة موثقة',
      example:
          'Question: "What is Python used for?"\n'
          'Retrieve: [chunk from docs.python.org/tutorial]\n'
          'Prompt: "Answer using ONLY the context..." + context\n'
          'Answer: "Python is used for ... (source: python.org)"\n'
          'If no evidence: refuse / say not found.',
      appFlowEn:
          'The Ask tab runs the full RAG loop. The query pipeline dialog shows the real stages (retrieve, rank, generate) and the answer panel shows the grounded response with its sources.',
      appFlowAr:
          'ينفّذ تبويب "اسأل" حلقة RAG كاملة. يعرض مربع خط الاستعلام المراحل الحقيقية (استرجاع، ترتيب، توليد) وتعرض لوحة الإجابة الرد الموثّق مع مصادره.',
      appLink: CourseSectionLink(
        labelEn: 'Open Ask (RAG Chat)',
        labelAr: 'افتح اسأل (محادثة RAG)',
        descriptionEn: 'Ask a question and see grounded sources.',
        descriptionAr: 'اطرح سؤالًا وشاهد المصادر الموثِّقة.',
        icon: Icons.chat_rounded,
        tabIndex: 0,
      ),
    ),
    CourseSection(
      id: CourseSectionId.semanticSearch,
      lectureTagEn: 'New Section',
      lectureTagAr: 'قسم جديد',
      titleEn: 'Semantic Search & Vector Databases',
      titleAr: 'البحث الدلالي وقواعد البيانات المتجهة',
      subtitleEn: 'Find meaning with embeddings and a vector index.',
      subtitleAr: 'اعثر على المعنى باستخدام المتجهات وفهرس المتجهات.',
      icon: Icons.travel_explore_outlined,
      overviewEn:
          'Semantic search retrieves information by meaning, not only by exact keyword overlap. Text (documents and queries) is converted into embeddings: dense numeric vectors where similar meanings are close together. A vector database stores these vectors with metadata and uses approximate nearest-neighbor search to return the closest matches quickly.',
      overviewAr:
          'يسترجع البحث الدلالي المعلومات بناءً على المعنى، وليس فقط بتطابق الكلمات. يتم تحويل النص (المستندات والأسئلة) إلى تمثيلات متجهة (Embeddings): متجهات عددية كثيفة تكون فيها المعاني المتشابهة قريبة من بعضها. تخزن قاعدة البيانات المتجهة هذه المتجهات مع بياناتها الوصفية وتستخدم بحث أقرب الجيران التقريبي لإرجاع أقرب النتائج بسرعة.',
      whyItMattersEn:
          'Keyword search can miss relevant results when wording differs (synonyms, paraphrases). Semantic search bridges that vocabulary gap, and a vector database makes it fast at scale. In RAG, this means retrieving the right evidence even when the question uses different words than the source.',
      whyItMattersAr:
          'قد يفوّت البحث بالكلمات المفتاحية نتائج مهمة عندما تختلف الصياغة (مرادفات/إعادة صياغة). يسد البحث الدلالي فجوة المفردات، وتجعل قاعدة البيانات المتجهة ذلك سريعًا على نطاق كبير. في RAG يعني هذا استرجاع الدليل الصحيح حتى لو استُخدمت كلمات مختلفة عن المصدر.',
      mechanicsEn: <String>[
        'Embedding model: map text -> dense vector (e.g., 384/768 dimensions).',
        'Vector DB/index: store (vector, chunk_id, metadata, source) for each chunk.',
        'Similarity: compare query vector to stored vectors (cosine/dot/Euclidean).',
        'ANN search: approximate nearest-neighbor structures (HNSW/IVF) for speed.',
        'Hybrid option: combine semantic similarity with lexical/TF-IDF signals for robustness.',
      ],
      mechanicsAr: <String>[
        'نموذج التضمين: تحويل النص -> متجه كثيف (مثلاً 384/768 بُعدًا).',
        'قاعدة/فهرس المتجهات: تخزين (المتجه، معرف المقطع، البيانات الوصفية، المصدر) لكل مقطع.',
        'التشابه: مقارنة متجه السؤال بالمتجهات المخزنة (جيب التمام/الضرب النقطي/الإقليدي).',
        'بحث ANN: بنى أقرب الجيران التقريبية (HNSW/IVF) للسرعة.',
        'خيار هجين: دمج التشابه الدلالي مع إشارات TF-IDF/المفردات لمتانة أعلى.',
      ],
      exampleTitleEn: 'Example: meaning beats exact words',
      exampleTitleAr: 'مثال: المعنى يتفوق على تطابق الكلمات',
      example:
          'Query: "How do I begin learning Python?"\n'
          'Chunk A: "Getting started with the Python tutorial..."  (few shared words)\n'
          'Chunk B: "Python installation requirements..."         (shares "Python")\n\n'
          'Lexical match may prefer B, but semantic vectors place the query closer to A.\n'
          'Vector DB returns A as a top nearest neighbor -> better context for the answer.',
      appFlowEn:
          'In this app, indexed chunks are stored as searchable vectors (a vector index). When you ask a question, the query is represented as a vector/terms and the system performs vector similarity search to retrieve the closest chunks before the LLM generates a grounded answer.',
      appFlowAr:
          'في هذا التطبيق تُخزَّن المقاطع المفهرسة كمتجهات قابلة للبحث (فهرس متجهات). عند طرح سؤال يتم تمثيل السؤال كمتجه/مصطلحات ثم ينفّذ النظام بحث تشابه متجهات لاسترجاع أقرب المقاطع قبل أن يولّد النموذج إجابة موثّقة.',
      appLink: CourseSectionLink(
        labelEn: 'Open Dataflow',
        labelAr: 'افتح تدفق البيانات',
        descriptionEn: 'See how chunks become vectors and get searched.',
        descriptionAr: 'شاهد كيف تتحول المقاطع إلى متجهات ويتم البحث فيها.',
        icon: Icons.account_tree_rounded,
        tabIndex: 2,
      ),
    ),
    CourseSection(
      id: CourseSectionId.projectFlow,
      lectureTagEn: 'Project',
      lectureTagAr: 'المشروع',
      titleEn: 'End-to-End Project Flow',
      titleAr: 'تدفق المشروع من البداية للنهاية',
      subtitleEn: 'From URL ingestion to backend storage to grounded answers.',
      subtitleAr: 'من إدخال الرابط إلى تخزين الخادم وصولًا للإجابة الموثقة.',
      icon: Icons.map_outlined,
      overviewEn:
          'This screen is a virtualized map of the whole IR-RAG project. It shows how a URL entered in the Flutter app travels to the Python/FastAPI backend, how each IR stage transforms it into searchable evidence, where files are stored on disk, and how a user question comes back as a grounded answer with sources.',
      overviewAr:
          'هذه الشاشة خريطة مرئية للمشروع بالكامل. توضّح كيف ينتقل الرابط المُدخل في تطبيق Flutter إلى خادم Python/FastAPI، وكيف تحوّل كل مرحلة من مراحل IR المستند إلى دليل قابل للبحث، وأين تُحفظ الملفات على القرص، وكيف يعود سؤال المستخدم كإجابة موثقة مع المصادر.',
      whyItMattersEn:
          'Seeing the full flow connects the course concepts to the real system. You can trace every answer back to a source URL, a stored file, an index entry, and a retrieved chunk—so the project is explainable, debuggable, and grounded (not a black box).',
      whyItMattersAr:
          'رؤية التدفق الكامل تربط مفاهيم المقرر بالنظام الحقيقي. يمكنك تتبع كل إجابة إلى رابط المصدر، والملف المخزن، ومدخل الفهرس، والمقطع المسترجع—لذلك يكون المشروع قابلًا للتفسير والتصحيح وموثوقًا (وليس صندوقًا أسود).',
      mechanicsEn: <String>[
        '1) Ingest (Flutter -> Backend): Corpus tab sends the URL to POST /ingest/url; the backend creates a job and runs the pipeline.',
        '2) Crawl & extract: crawler fetches the page (polite, normalized URL) and extract.py removes boilerplate -> raw/clean text.',
        '3) Preprocess & chunk: text is normalized/tokenized/stemmed and split into chunks with metadata.',
        '4) Index (vector store): TF-IDF/semantic vectors are built and saved to data/index/index.json for fast similarity search.',
        '5) Store on disk: raw pages, cleaned text, metadata registry, index, and job state are persisted under data/.',
        '6) Ask (query flow): the question is embedded with the same analyzer -> cosine/semantic top-k retrieval -> context prompt -> local LLM -> grounded answer + cited sources.',
      ],
      mechanicsAr: <String>[
        '1) الإدخال (Flutter -> الخادم): يرسل تبويب المكتبة الرابط إلى POST /ingest/url؛ ينشئ الخادم مهمة ويشغّل خط المعالجة.',
        '2) الزحف والاستخراج: يجلب الزاحف الصفحة (بتهذيب وتطبيع للرابط) وextract.py يزيل المحتوى الزائد -> نص خام/منظف.',
        '3) المعالجة والتقسيم: يُطبَّع النص ويُقطَّع ويُجزَّأ إلى مقاطع مع بيانات وصفية.',
        '4) الفهرسة (مخزن المتجهات): تُبنى متجهات TF-IDF/الدلالية وتُحفظ في data/index/index.json لبحث تشابه سريع.',
        '5) التخزين على القرص: تُحفظ الصفحات الخام والنص المنظف وسجل البيانات الوصفية والفهرس وحالة المهام تحت data/.',
        '6) السؤال (تدفق الاستعلام): يُمثَّل السؤال بنفس المُحلل -> استرجاع أعلى k بالتشابه/الدلالة -> موجه سياقي -> نموذج محلي -> إجابة موثقة + مصادر مستشهد بها.',
      ],
      exampleTitleEn: 'Example: one URL, one question (end-to-end)',
      exampleTitleAr: 'مثال: رابط واحد وسؤال واحد (من البداية للنهاية)',
      example:
          'URL  -> POST /ingest/url  (Corpus tab)\n'
          'save -> data/raw/... + data/clean/... + data/meta/documents.json\n'
          'index-> data/index/index.json  (vectors for chunks)\n\n'
          'Q: "How do I get started?"\n'
          'embed -> retrieve top-k chunks (semantic/vector similarity)\n'
          'prompt-> context + question -> local LLM\n'
          'A: grounded answer + cited source URLs',
      appFlowEn:
          'Use the Corpus tab to ingest a URL, watch Dataflow to see how it becomes vectors, then ask a question in Ask to see retrieval + grounded generation. This section ties all those screens into one map.',
      appFlowAr:
          'استخدم تبويب المكتبة لإضافة رابط، وشاهد تبويب التدفق لمعرفة كيف يصبح متجهات، ثم اطرح سؤالًا في "اسأل" لترى الاسترجاع والتوليد الموثّق. هذا القسم يربط كل هذه الشاشات في خريطة واحدة.',
      appLink: CourseSectionLink(
        labelEn: 'Open Corpus Library',
        labelAr: 'افتح مكتبة المستندات',
        descriptionEn: 'Start from URL ingestion (the first step).',
        descriptionAr: 'ابدأ من إدخال الرابط (الخطوة الأولى).',
        icon: Icons.folder_open_rounded,
        tabIndex: 1,
      ),
    ),
  ];

  static final Map<CourseSectionId, CourseSection> byIdMap = {
    for (final section in all) section.id: section,
  };

  static CourseSection byId(CourseSectionId id) => byIdMap[id]!;
}
