// lib/app/home_page.dart
//
// Главный экран: вкладки (Заметки, Календарь, Архив, Локации, Квесты), меню «⋯»
// (Команды, История, Корзина) и настройки. Сам экран только собирает
// модули: данные — в контроллерах и хранилищах, части интерфейса —
// в отдельных виджетах и диалогах.

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'package:flutter_test_logger/core/storage/data_restored.dart';
import 'package:flutter_test_logger/core/debug/debug_log.dart';
import 'package:flutter_test_logger/core/utils/date_format.dart';
import 'package:flutter_test_logger/app/keep_alive_tab.dart';
import 'package:flutter_test_logger/features/archive/ui/archive_page.dart';
import 'package:flutter_test_logger/features/inventory/data/inventory_store.dart';
import 'package:flutter_test_logger/features/inventory/ui/inventory_page.dart';
import 'package:flutter_test_logger/features/places/ui/places_page.dart';
import 'package:flutter_test_logger/features/facts/data/facts_store.dart';
import 'package:flutter_test_logger/features/calendar/data/calendar_view_mode.dart';
import 'package:flutter_test_logger/features/calendar/ui/calendar_view_page.dart';
import 'package:flutter_test_logger/features/commands/data/commands_store.dart';
import 'package:flutter_test_logger/features/commands/ui/commands_page.dart';
import 'package:flutter_test_logger/features/history/data/action_log_store.dart';
import 'package:flutter_test_logger/features/history/ui/logs_page.dart';
import 'package:flutter_test_logger/features/home_widget/data/home_widget_launch.dart';
import 'package:flutter_test_logger/features/notes/data/notes_controller.dart';
import 'package:flutter_test_logger/features/notes/data/notes_session_store.dart';
import 'package:flutter_test_logger/features/notes/models/note.dart';
import 'package:flutter_test_logger/features/notes/ui/app_title.dart';
import 'package:flutter_test_logger/features/security/data/app_lock.dart';
import 'package:flutter_test_logger/features/supplements/data/supplements_store.dart';
import 'package:flutter_test_logger/features/supplements/ui/take_supplements_sheet.dart';
import 'package:flutter_test_logger/features/exercises/data/exercises_store.dart';
import 'package:flutter_test_logger/features/flow/data/flow_store.dart';
import 'package:flutter_test_logger/features/quests/data/quests_store.dart';
import 'package:flutter_test_logger/features/flow/ui/flow_page.dart';
import 'package:flutter_test_logger/features/routines/data/routines_store.dart';
import 'package:flutter_test_logger/features/notes/ui/day_section.dart';
import 'package:flutter_test_logger/features/notes/ui/launch_keyboard.dart';
import 'package:flutter_test_logger/features/notes/ui/note_dialogs.dart';
import 'package:flutter_test_logger/features/notes/ui/notes_tab.dart';
import 'package:flutter_test_logger/features/onboarding/ui/guide_page.dart';
import 'package:flutter_test_logger/features/onboarding/ui/welcome_dialog.dart';
import 'package:flutter_test_logger/features/quests/ui/quests_page.dart';
import 'package:flutter_test_logger/features/settings/data/tab_settings.dart';
import 'package:flutter_test_logger/features/settings/data/ui_preferences.dart';
import 'package:flutter_test_logger/features/settings/ui/settings_page.dart';
import 'package:flutter_test_logger/features/search/ui/search_page.dart';
import 'package:flutter_test_logger/features/settings/ui/tab_names.dart';
import 'package:flutter_test_logger/features/templates/data/templates_store.dart';
import 'package:flutter_test_logger/features/trash/data/trash_store.dart';
import 'package:flutter_test_logger/features/trash/ui/trash_page.dart';
import 'package:flutter_test_logger/features/export/data/auto_backup.dart';
import 'package:flutter_test_logger/features/notes/data/notes_repository.dart';
import 'package:flutter_test_logger/features/system_log/data/system_log_store.dart';
import 'package:flutter_test_logger/features/review/ui/week_review_page.dart';
import 'package:flutter_test_logger/l10n/app_localizations.dart';

class HomePage extends StatefulWidget {
  final void Function(bool isDark)? onThemeChanged;
  final void Function(Locale locale)? onLanguageChanged;
  final Locale? currentLocale;

  const HomePage({
    super.key,
    this.onThemeChanged,
    this.onLanguageChanged,
    this.currentLocale,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with
        SingleTickerProviderStateMixin,
        WidgetsBindingObserver,
        RouteAware,
        LaunchKeyboard<HomePage> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scroll = ScrollController();
  final ScrollController _calendarScroll = ScrollController();
  final FocusNode _inputFocus = FocusNode();
  TabController? _tabController;

  final ActionLogStore _history = ActionLogStore();
  final TrashStore _trash = TrashStore();
  final CommandsStore _commands = CommandsStore();
  final SupplementsStore _supplements = SupplementsStore();
  late final RoutinesStore _routines = RoutinesStore(history: _history);
  late final ExercisesStore _exercises = ExercisesStore(history: _history);
  late final InventoryStore _inventory = InventoryStore(history: _history);
  // Квесты общие для вкладок «Квесты» и «Поток»: задача «Потока» — квест.
  late final QuestsStore _quests = QuestsStore(history: _history);
  late final FlowStore _flow = FlowStore(
    history: _history,
    exercises: _exercises,
    quests: _quests,
  );
  final TemplatesStore _templates = TemplatesStore();
  final NotesSessionStore _session = NotesSessionStore();
  final FactsStore _facts = FactsStore();
  late final NotesController _notes = NotesController(
    history: _history,
    trash: _trash,
    onError: _showStorageError,
  );

  final Map<String, bool> _expandedDays = {};
  TabSettings _tabs = TabSettings();
  bool _animationsEnabled = true;
  CalendarViewMode _calendarView = CalendarViewMode.list;

  /// Настройка «Запоминать вкладку и положение».
  bool _rememberPosition = false;

  /// Версия приложения и показывать ли её в заголовке.
  String? _appVersion;
  bool _showVersion = true;

  /// Сохранённые позиции прокрутки, которые ещё не удалось применить
  /// (список не на экране или записи не загружены).
  double? _pendingNotesScroll;
  double? _pendingCalendarScroll;

  /// Месяц календаря: сохранённый при прошлом запуске или выбранный стрелками.
  DateTime? _calendarMonth;

  /// Записи загружены — списки имеют настоящую длину.
  bool _notesReady = false;
  late final Future<void> _notesLoaded;
  StreamSubscription<Uri?>? _widgetClicks;

  @override
  FocusNode get inputFocus => _inputFocus;

  @override
  bool get inputTabShown {
    final controller = _tabController;
    final tabs = _tabs.visibleTabs;
    return controller != null &&
        controller.index < tabs.length &&
        tabs[controller.index] == 'notes';
  }

  /// Вкладки построены и выбрана стартовая (запомненная или по умолчанию).
  final Completer<void> _tabsReady = Completer<void>();

  @override
  void showInputTab() {
    final notesIndex = _tabs.visibleTabs.indexOf('notes');
    final controller = _tabController;
    if (notesIndex >= 0 &&
        controller != null &&
        controller.index != notesIndex) {
      controller.index = notesIndex;
    }
  }

  // ─────────────────────────────────────────────
  // Жизненный цикл
  // ─────────────────────────────────────────────

  @override
  void initState() {
    super.initState();
    for (final store in [
      _notes,
      _history,
      _trash,
      _commands,
      _facts,
      _supplements,
    ]) {
      store.addListener(_rebuild);
    }
    _loadAnimationsSetting();
    _loadVersionTitle();
    _loadCalendarView();
    _initializeTabs();
    initLaunchKeyboard();
    _notesLoaded = _notes.load();
    // Корзина: после загрузки убираем записи старше 30 дней.
    _trash.load().then((_) => _trash.removeExpired());
    _history.load();
    _templates.load();
    _commands.load();
    _facts.load();
    _supplements.load();
    _routines.load();
    _exercises.load();
    _inventory.load();
    _quests.load();
    _flow.load();
    dataRestored.addListener(_reloadRestored);
    AppLock.instance.quickNoteSaver = _saveQuickNote;
    _loadDraftText();
    _scroll.addListener(_saveNotesScrollPosition);
    _calendarScroll.addListener(_saveCalendarScrollPosition);
    _controller.addListener(_saveDraftText);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Незаконченное редактирование открываем, когда записи уже загружены.
      _notesLoaded.then((_) {
        if (!mounted) return;
        _notesReady = true;
        _restoreScrollsSoon();
        _restoreEditingNoteState();
      });
      _onLaunch();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    subscribeLaunchKeyboardRoute();
  }

  /// После восстановления из копии: перечитать списки из базы.
  Future<void> _reloadRestored() async {
    await Future.wait([
      _history.load(),
      _trash.load(),
      _commands.load(),
      _templates.load(),
      _facts.load(),
      _supplements.load(),
      _routines.load(),
      _exercises.load(),
      _inventory.load(),
      _quests.load(),
      _flow.load(),
    ]);
    if (mounted) setState(() {});
  }

  /// «Принял БАД»: выбранное вставляется в поле ввода (с новой строки,
  /// если там уже есть текст); отправляется запись как обычно.
  Future<void> _takeSupplements() async {
    _inputFocus.unfocus();
    final text = await showTakeSupplementsSheet(context, _supplements);
    if (text == null || !mounted) return;
    final current = _controller.text.trimRight();
    _controller.text = current.isEmpty ? text : '$current\n$text';
    _controller.selection = TextSelection.collapsed(
      offset: _controller.text.length,
    );
    openNewNoteInput(switchTab: false);
  }

  /// «Быстрая запись» с экрана блокировки (нажали на виджет).
  Future<bool> _saveQuickNote(String text) async {
    await _notesLoaded;
    return _notes.add(Note(text: text, createdAt: DateTime.now()));
  }

  /// Нажали на виджет: при блокировке — «Быстрая запись», иначе поле ввода.
  void _onNoteWidget() {
    if (!AppLock.instance.requestQuickNote()) openNewNoteInput();
  }

  @override
  void dispose() {
    if (AppLock.instance.quickNoteSaver == _saveQuickNote) {
      AppLock.instance.quickNoteSaver = null;
    }
    dataRestored.removeListener(_reloadRestored);
    disposeLaunchKeyboard();
    _widgetClicks?.cancel();
    for (final store in [
      _notes,
      _history,
      _trash,
      _commands,
      _facts,
      _supplements,
    ]) {
      store.removeListener(_rebuild);
    }
    _inputFocus.dispose();
    _controller.removeListener(_saveDraftText);
    _scroll.removeListener(_saveNotesScrollPosition);
    _calendarScroll.removeListener(_saveCalendarScrollPosition);
    _controller.dispose();
    _scroll.dispose();
    _calendarScroll.dispose();
    _tabController?.dispose();
    super.dispose();
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  /// Приветствие, затем — клавиатура (по настройке или при запуске с виджета).
  /// Запуск с виджета всегда открывает поле новой записи. По настройке
  /// клавиатуры при «Запоминать вкладку и положение» вкладка не меняется:
  /// клавиатура открывается, только если запомнена вкладка с полем.
  /// При запуске: проверка базы и (раз в неделю) автокопия. Фоном, без
  /// ожидания; сбой не мешает запуску.
  Future<void> _maintainData() async {
    try {
      final db = await NotesRepository.instance.recordsDatabase();
      if (db != null) {
        final problems = await db.integrityProblems();
        if (problems.isNotEmpty) {
          DebugLog.instance.error(
            'Проверка базы: ${problems.join('; ')}',
            null,
            StackTrace.current,
          );
          final log = SystemLogStore();
          await log.load();
          await log.add(SystemEventKind.integrityCheck, {
            'problems': problems.length,
          });
          if (mounted) {
            final l10n = AppLocalizations.of(context)!;
            await showDialog<void>(
              context: context,
              builder: (dialogContext) => AlertDialog(
                key: const Key('integrity_dialog'),
                title: Text(l10n.integrityTitle),
                content: Text(l10n.integrityProblem),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(dialogContext),
                    child: Text(l10n.close),
                  ),
                ],
              ),
            );
          }
          // Повреждённую базу не копируем поверх хороших копий.
          return;
        }
      }
      await AutoBackup().runIfDue(
        notes: await NotesRepository.instance.loadAll(),
      );
    } catch (error, stack) {
      DebugLog.instance.error('Обслуживание данных при запуске', error, stack);
    }
  }

  Future<void> _onLaunch() async {
    unawaited(_maintainData());
    final firstLaunch = await showWelcomeOnFirstLaunch(
      context,
      onThemeChanged: widget.onThemeChanged,
      onLanguageChanged: widget.onLanguageChanged,
      onShowVersionChanged: (value) {
        if (mounted) setState(() => _showVersion = value);
      },
    );
    // Гайд «Как это работает» — только при первом запуске, после приветствия
    // (тем, кто уже пользуется приложением, он доступен в настройках).
    if (firstLaunch && mounted) await showGuideOnFirstLaunch(context);
    final keyboardOnLaunch = await keyboardOnLaunchEnabled();
    var fromWidget = await launchedFromNoteWidget();
    _widgetClicks = listenNoteWidgetClicks(_onNoteWidget);
    // При блокировке виджет открывает «Быструю запись», а клавиатуру
    // после ввода ПИН-кода откроет [LaunchKeyboard].
    if (fromWidget && AppLock.instance.requestQuickNote()) fromWidget = false;
    if (AppLock.instance.locked.value) return;
    if (!keyboardOnLaunch && !fromWidget) return;
    // Иначе клавиатура откроется раньше, чем выбрана запомненная вкладка.
    await _tabsReady.future;
    if (!mounted) return;
    openNewNoteInput(switchTab: fromWidget || !_rememberPosition);
  }

  // ─────────────────────────────────────────────
  // Вкладки и настройки
  // ─────────────────────────────────────────────

  Future<void> _loadVersionTitle() async {
    final show = await loadShowVersionInTitle();
    String? version;
    try {
      version = (await PackageInfo.fromPlatform()).version;
    } catch (_) {
      // Версия только для показа; без неё заголовок — одно название.
    }
    if (!mounted) return;
    setState(() {
      _showVersion = show;
      _appVersion = version;
    });
  }

  Widget _title(AppLocalizations l10n) => AppTitle(
    title: l10n.appTitle,
    version: _showVersion ? _appVersion : null,
  );

  Future<void> _loadAnimationsSetting() async {
    final enabled = await loadAnimationsEnabled();
    if (!mounted) return;
    setState(() => _animationsEnabled = enabled);
  }

  Future<void> _loadCalendarView() async {
    final mode = await loadCalendarViewMode();
    if (!mounted) return;
    setState(() => _calendarView = mode);
  }

  void _setCalendarView(CalendarViewMode mode) {
    setState(() => _calendarView = mode);
    saveCalendarViewMode(mode);
  }

  /// Открыта ли сейчас вкладка «Календарь».
  bool get _calendarTabShown {
    final controller = _tabController;
    final tabs = _tabs.visibleTabs;
    return controller != null &&
        controller.index < tabs.length &&
        tabs[controller.index] == 'calendar';
  }

  Future<void> _loadTabSettings() async {
    final tabs = await TabSettings.load();
    if (!mounted) return;
    setState(() => _tabs = tabs);
  }

  Future<void> _initializeTabs() async {
    await _loadTabSettings();
    // При запуске (а не после настроек) — сохранённое положение.
    final lastTab = _tabController == null ? await _loadSavedPosition() : null;
    final visibleTabs = _tabs.visibleTabs;
    if (visibleTabs.isEmpty || !mounted) {
      if (!_tabsReady.isCompleted) _tabsReady.complete();
      return;
    }
    final oldIndex = _tabController?.index ?? 0;
    _tabController?.dispose();
    _tabController = TabController(length: visibleTabs.length, vsync: this)
      ..addListener(_onTabChanged);

    // Вкладка выбирается после построения: последняя открытая (если
    // включено «Запоминать вкладку и положение»), иначе — по умолчанию.
    final rememberedIndex = lastTab == null ? -1 : visibleTabs.indexOf(lastTab);
    final defaultTabIndex = rememberedIndex >= 0
        ? rememberedIndex
        : visibleTabs.indexOf(_tabs.defaultTab);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final controller = _tabController;
      if (controller == null || !mounted) {
        if (!_tabsReady.isCompleted) _tabsReady.complete();
        return;
      }
      final target = defaultTabIndex >= 0
          ? defaultTabIndex
          : (oldIndex < visibleTabs.length ? oldIndex : null);
      if (target != null) {
        if (_animationsEnabled) {
          controller.animateTo(target);
        } else {
          controller.index = target;
        }
      }
      setState(() {});
      _restoreScrollsSoon();
      if (!_tabsReady.isCompleted) _tabsReady.complete();
    });
  }

  /// Растёт после возврата из настроек: вкладки пересобираются с нуля.
  int _tabsEpoch = 0;

  /// Ключи вкладок — чтобы при перетаскивании узнать, над какой вкладкой палец.
  final Map<String, GlobalKey> _tabKeys = {};

  /// Вкладка, которую сейчас тащат (null — никакую).
  String? _dragTab;

  /// Палец ведут по панели вкладок: как только он пересёк середину соседней
  /// вкладки, вкладки меняются местами. Порядок сохраняется сразу.
  void _dragTabTo(String id, double x) {
    final visible = List.of(_tabs.visibleTabs);
    final from = visible.indexOf(id);
    if (from < 0) return;
    for (var to = 0; to < visible.length; to++) {
      if (to == from) continue;
      final box = _tabKeys[visible[to]]?.currentContext?.findRenderObject();
      if (box is! RenderBox || !box.attached) continue;
      final left = box.localToGlobal(Offset.zero).dx;
      final center = left + box.size.width / 2;
      final crossed = to > from ? x > center : x < center;
      final inside = x >= left && x <= left + box.size.width;
      if (inside && crossed) {
        visible.insert(to, visible.removeAt(from));
        HapticFeedback.selectionClick();
        _applyTabOrder(visible);
        return;
      }
    }
  }

  /// Применяет новый порядок видимых вкладок, оставаясь на текущей вкладке.
  void _applyTabOrder(List<String> visible) {
    final controller = _tabController;
    final currentId =
        controller == null || controller.index >= _tabs.visibleTabs.length
        ? null
        : _tabs.visibleTabs[controller.index];
    setState(() => _tabs.reorderVisible(visible));
    _tabs.save();
    final index = currentId == null ? -1 : visible.indexOf(currentId);
    if (controller != null && index >= 0) controller.index = index;
  }

  Future<void> _openSettings() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SettingsPage(
          isDarkTheme: Theme.of(context).brightness == Brightness.dark,
          onThemeChanged: widget.onThemeChanged ?? (bool _) {},
          onLanguageChanged: widget.onLanguageChanged,
          currentLocale: widget.currentLocale,
          notes: _notes,
        ),
      ),
    );
    // После настроек: анимации, вкладки и «запоминать положение»
    // могли измениться.
    _rememberPosition = await loadRememberPosition();
    _showVersion = await loadShowVersionInTitle();
    await _loadAnimationsSetting();
    await _loadTabSettings();
    if (mounted) setState(() => _tabsEpoch++);
    final visibleCount = _tabs.visibleTabs.length;
    if (_tabController == null || _tabController!.length != visibleCount) {
      await _initializeTabs();
    } else if (mounted) {
      setState(() {});
    }
  }

  // ─────────────────────────────────────────────
  // Действия с записями
  // ─────────────────────────────────────────────

  void _addNote(DateTime? at) {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    _controller.clear();
    _session.clearDraft();
    final note = Note(text: text, createdAt: at ?? DateTime.now());
    _notes.add(note).then((saved) {
      // Текст не теряем: при ошибке возвращаем его в поле ввода.
      if (!saved && mounted && _controller.text.isEmpty) {
        _controller.text = note.text;
      }
    });
  }

  void _showStorageError(Object error) {
    DebugLog.instance.error('Хранилище записей', error);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${AppLocalizations.of(context)!.storageError}: $error'),
      ),
    );
  }

  Future<void> _copyDay(String key) async {
    final items = _notes.groupedByDay()[key];
    if (items == null) return;
    final buf = StringBuffer()..writeln(formatDayKey(key));
    for (final n in items.reversed) {
      buf.writeln('${formatTime(n.createdAt)}: ${n.text}');
    }
    await Clipboard.setData(ClipboardData(text: buf.toString()));
  }

  /// ⓘ у дня: сколько записей и «Итог дня».
  Future<void> _showDayInfo(String key) async {
    final before = _facts.daySummary(key) ?? '';
    final summary = await showDayInfoDialog(
      context,
      title: formatDayKey(key),
      notesCount: _notes.groupedByDay()[key]?.length ?? 0,
      summary: before,
    );
    if (summary == null || summary.trim() == before || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final saved = AppLocalizations.of(context)!.daySummarySaved;
    await _facts.setDaySummary(key, summary);
    messenger.showSnackBar(SnackBar(content: Text(saved)));
  }

  Future<void> _copyNote(Note note) async {
    await Clipboard.setData(ClipboardData(text: note.text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context)!.noteCopied)),
    );
  }

  /// Правка текста. Введённое сохраняется на случай закрытия приложения
  /// и восстанавливается при следующем запуске.
  Future<void> _editNote(Note note, {String? savedText}) async {
    final noteKey = note.createdAt.toIso8601String();
    final initialText = savedText ?? note.text;
    _session.saveEditing(noteKey, initialText);
    final result = await showEditNoteDialog(
      context,
      initialText: initialText,
      onChanged: (text) => _session.saveEditing(noteKey, text),
    );
    if (result == null) return; // закрыт касанием вне диалога
    _session.clearEditing();
    if (result.saved && result.text.isNotEmpty && result.text != note.text) {
      _notes.updateText(note, result.text);
    }
  }

  Future<void> _restoreEditingNoteState() async {
    final draft = await _session.loadEditing();
    if (draft == null || !mounted) return;
    // Окно правки — не поверх экрана блокировки.
    await AppLock.instance.whenUnlocked();
    if (!mounted) return;
    final matches = _notes.notes.where(
      (n) => n.createdAt.toIso8601String() == draft.noteCreatedAt,
    );
    if (matches.isEmpty) {
      await _session.clearEditing();
      return;
    }
    _editNote(matches.first, savedText: draft.text);
  }

  Future<void> _changeNoteDate(Note note) async {
    final picked = await pickNoteDate(context, note.createdAt);
    if (picked != null) _notes.changeDate(note, picked);
  }

  Future<void> _changeNoteTime(Note note) async {
    final picked = await pickNoteTime(context, note.createdAt);
    if (picked != null) _notes.changeTime(note, picked);
  }

  Future<void> _deleteNote(Note note) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context)!;
    if (!await confirmDeleteNote(context, note)) return;
    _notes.moveToTrash(note);
    messenger.showSnackBar(
      SnackBar(
        content: Text(l10n.noteDeleted),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // ─────────────────────────────────────────────
  // Черновик и позиции прокрутки
  // ─────────────────────────────────────────────

  /// Читает настройку и сохранённое положение. Возвращает последнюю
  /// открытую вкладку или null, если запоминать не нужно.
  Future<String?> _loadSavedPosition() async {
    _rememberPosition = await loadRememberPosition();
    if (!_rememberPosition) return null;
    _pendingNotesScroll = await _session.loadScroll(
      NotesSessionStore.notesScrollKey,
    );
    _pendingCalendarScroll = await _session.loadScroll(
      NotesSessionStore.calendarScrollKey,
    );
    _calendarMonth = await _session.loadCalendarMonth();
    return _session.loadLastTab();
  }

  /// Вкладка сменилась (после анимации): запоминаем её и, если её список
  /// только что появился на экране, прокручиваем к сохранённому месту.
  void _onTabChanged() {
    final controller = _tabController;
    if (controller == null) return;
    // Клавиатура нужна только на «Записях» — уходим с них сразу, ещё во
    // время анимации перехода.
    if (!inputTabShown) leaveInputTab();
    if (controller.indexIsChanging) return;
    final tabs = _tabs.visibleTabs;
    if (controller.index < tabs.length) {
      _session.saveLastTab(tabs[controller.index]);
    }
    _restoreScrollsSoon();
  }

  void _onCalendarMonthChanged(DateTime month) {
    if (!_rememberPosition) return;
    _calendarMonth = month;
    _session.saveCalendarMonth(month);
  }

  void _restoreScrollsSoon() {
    if (_pendingNotesScroll == null && _pendingCalendarScroll == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _pendingNotesScroll = _restoreScroll(_scroll, _pendingNotesScroll);
      _pendingCalendarScroll = _restoreScroll(
        _calendarScroll,
        _pendingCalendarScroll,
      );
    });
  }

  /// Прокручивает список к [offset], если он на экране и записи загружены.
  /// Возвращает то, что ещё осталось применить (null — готово).
  double? _restoreScroll(ScrollController controller, double? offset) {
    if (offset == null) return null;
    if (!_notesReady || !controller.hasClients) return offset;
    final max = controller.position.maxScrollExtent;
    controller.jumpTo(offset.clamp(0.0, max));
    return null;
  }

  Future<void> _loadDraftText() async {
    final draft = await _session.loadDraft();
    if (draft != null && draft.isNotEmpty) _controller.text = draft;
  }

  void _saveDraftText() => _session.saveDraft(_controller.text);

  void _saveNotesScrollPosition() {
    if (_scroll.hasClients) {
      _session.saveScroll(NotesSessionStore.notesScrollKey, _scroll.offset);
    }
  }

  void _saveCalendarScrollPosition() {
    if (_calendarScroll.hasClients) {
      _session.saveScroll(
        NotesSessionStore.calendarScrollKey,
        _calendarScroll.offset,
      );
    }
  }

  // ─────────────────────────────────────────────
  // Меню «⋯»
  // ─────────────────────────────────────────────

  void _onMenuSelected(String value) {
    final Widget page;
    switch (value) {
      case 'calendar_list':
        _setCalendarView(CalendarViewMode.list);
        return;
      case 'calendar_grid':
        _setCalendarView(CalendarViewMode.grid);
        return;
      case 'commands':
        page = CommandsPage(
          commands: _commands.commands,
          onCommandsChanged: _commands.replaceAll,
        );
      case 'history':
        page = LogsPage(actionLogs: _history.logs);
      case 'trash':
        page = TrashPage(
          deletedNotes: _trash.items,
          onRestore: _notes.restore,
          onPermanentDelete: _trash.remove,
        );
      case 'week_review':
        page = WeekReviewPage(notes: _notes, quests: _quests, flow: _flow);
      default:
        return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => page),
    ).then((_) => _rebuild());
  }

  /// Поиск по записям; правки оттуда видны сразу.
  void _openSearch() {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => SearchPage(
          notes: _notes,
          actions: _noteActions,
          quests: _quests,
          routines: _routines,
          exercises: _exercises,
        ),
      ),
    ).then((_) => _rebuild());
  }

  List<PopupMenuEntry<String>> _menuItems(AppLocalizations l10n) {
    PopupMenuItem<String> item(String value, Widget icon, String label) =>
        PopupMenuItem<String>(
          value: value,
          child: Row(children: [icon, const SizedBox(width: 12), Text(label)]),
        );
    return [
      item(
        'commands',
        const Text(
          '#',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        l10n.menuCommands,
      ),
      item('history', const Icon(Icons.history, size: 20), l10n.menuHistory),
      item('trash', const Icon(Icons.delete_outline, size: 20), l10n.menuTrash),
      item(
        'week_review',
        const Icon(Icons.insights, size: 20),
        l10n.weekReviewTitle,
      ),
      // Вид календаря — только на вкладке «Календарь».
      if (_calendarTabShown) ...[
        const PopupMenuDivider(),
        PopupMenuItem<String>(
          enabled: false,
          height: 32,
          child: Text(l10n.calendarView),
        ),
        _viewItem(
          'calendar_list',
          Icons.view_list,
          l10n.calendarViewList,
          CalendarViewMode.list,
        ),
        _viewItem(
          'calendar_grid',
          Icons.calendar_view_month,
          l10n.calendarViewGrid,
          CalendarViewMode.grid,
        ),
      ],
    ];
  }

  /// Пункт выбора вида календаря; выбранный отмечен галочкой.
  PopupMenuItem<String> _viewItem(
    String value,
    IconData icon,
    String label,
    CalendarViewMode mode,
  ) {
    return PopupMenuItem<String>(
      value: value,
      child: Row(
        children: [
          Icon(icon, size: 20),
          const SizedBox(width: 12),
          Expanded(child: Text(label)),
          if (_calendarView == mode) const Icon(Icons.check, size: 20),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────
  // Интерфейс
  // ─────────────────────────────────────────────

  /// Действия с записью — общие для «Заметок» и «Архива».
  NoteActions get _noteActions => NoteActions(
    onEdit: _editNote,
    onCopy: _copyNote,
    onChangeDate: _changeNoteDate,
    onChangeTime: _changeNoteTime,
    onDelete: _deleteNote,
  );

  Widget _tabWidget(String tabId) {
    switch (tabId) {
      case 'notes':
        return NotesTab(
          notesByDay: _notes.groupedByDay(),
          inputController: _controller,
          inputFocus: _inputFocus,
          scrollController: _scroll,
          animationsEnabled: _animationsEnabled,
          expandedDays: _expandedDays,
          onToggleDay: (key, expanded) =>
              setState(() => _expandedDays[key] = expanded),
          onSend: _addNote,
          onCopyDay: _copyDay,
          onDayInfo: _showDayInfo,
          hasSummary: (key) => _facts.daySummary(key) != null,
          actions: _noteActions,
          onSupplements: _supplements.supplements.isEmpty
              ? null
              : _takeSupplements,
        );
      case 'calendar':
        return CalendarViewPage(
          notes: _notes.notes,
          onEditNote: (note) => _editNote(note),
          onDeleteNote: (note) => _deleteNote(note),
          locationFor: (day, dayNotes) =>
              _facts.locationFor(dayKey(day), dayNotes),
          onSetLocation: (day, location) =>
              _facts.setUserLocation(dayKey(day), location),
          scrollController: _calendarScroll,
          commands: _commands.commands,
          viewMode: _calendarView,
          initialMonth: _calendarMonth,
          onMonthChanged: _onCalendarMonthChanged,
        );
      case 'quests':
        return QuestsPage(store: _quests);
      case 'flow':
        return FlowPage(
          flow: _flow,
          routines: _routines,
          exercises: _exercises,
          quests: _quests,
        );
      case 'archive':
        return ArchivePage(
          notes: _notes.notes,
          actions: _noteActions,
          supplements: _supplements,
          facts: _facts,
          routines: _routines,
          exercises: _exercises,
          questsStore: _quests,
        );
      case 'places':
        return PlacesPage(notes: _notes.notes, facts: _facts);
      case 'inventory':
        return InventoryPage(store: _inventory);
      default:
        return const SizedBox();
    }
  }

  @override
  Widget build(BuildContext context) {
    focusInputIfPending();
    final l10n = AppLocalizations.of(context)!;
    final visibleTabs = _tabs.visibleTabs;

    // Пока TabController не готов — индикатор загрузки.
    if (_tabController == null ||
        _tabController!.length != visibleTabs.length) {
      return Scaffold(
        appBar: AppBar(title: _title(l10n)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: _title(l10n),
        bottom: visibleTabs.isEmpty
            ? null
            : TabBar(
                controller: _tabController!,
                tabs: [
                  for (final id in visibleTabs)
                    // Зажали вкладку и потащили — она встаёт на новое место
                    // (можно выключить в «Порядке вкладок»).
                    GestureDetector(
                      key: Key('tab_$id'),
                      behavior: HitTestBehavior.opaque,
                      onLongPressStart: _tabs.longPressReorder
                          ? (_) {
                              HapticFeedback.mediumImpact();
                              setState(() => _dragTab = id);
                            }
                          : null,
                      onLongPressMoveUpdate: _tabs.longPressReorder
                          ? (d) => _dragTabTo(id, d.globalPosition.dx)
                          : null,
                      onLongPressEnd: (_) => setState(() => _dragTab = null),
                      onLongPressCancel: () => setState(() => _dragTab = null),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: _dragTab == id
                              ? Theme.of(
                                  context,
                                ).colorScheme.primary.withValues(alpha: 0.2)
                              : null,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Tab(
                          key: _tabKeys.putIfAbsent(id, GlobalKey.new),
                          text: tabName(l10n, id),
                        ),
                      ),
                    ),
                ],
              ),
        actions: [
          IconButton(
            key: const Key('search_button'),
            icon: const Icon(Icons.search),
            tooltip: l10n.searchTooltip,
            onPressed: _openSearch,
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            onSelected: _onMenuSelected,
            itemBuilder: (context) => _menuItems(l10n),
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: _openSettings,
            tooltip: l10n.settings,
          ),
        ],
      ),
      body: visibleTabs.isEmpty
          ? Center(
              child: Text(
                l10n.noTabsAvailable,
                style: TextStyle(color: Colors.grey.shade600),
              ),
            )
          : TabBarView(
              controller: _tabController!,
              // Вкладки не уничтожаются при уходе (KeepAliveTab); после настроек
              // строятся заново (epoch), чтобы подхватить изменённые настройки.
              children: [
                for (final id in visibleTabs)
                  KeepAliveTab(
                    key: ValueKey('$id-$_tabsEpoch'),
                    child: _tabWidget(id),
                  ),
              ],
            ),
    );
  }
}
