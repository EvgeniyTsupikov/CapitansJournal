// lib/features/quests/ui/quest_edit_page.dart
//
// Редактор квеста: название, «Выполнено», срок, папка, приоритет, теги, заметки,
// чеклист. Теги вводятся в поле (Enter или запятая — новый тег), ниже —
// подсказки из тегов других квестов.
import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test_logger/features/quests/data/quests_store.dart';
import 'package:flutter_test_logger/features/quests/models/quest.dart';
import 'package:flutter_test_logger/features/quests/models/quest_checklist_item.dart';
import 'package:flutter_test_logger/features/quests/ui/quest_dates.dart';
import 'package:flutter_test_logger/features/quests/ui/quest_folder_picker.dart';
import 'package:flutter_test_logger/features/quests/ui/quest_checklist_view.dart';
import 'package:flutter_test_logger/features/security/data/app_lock.dart';
import 'package:flutter_test_logger/features/quests/data/quest_photos.dart';
import 'package:flutter_test_logger/features/quests/data/quest_settings.dart';
import 'package:flutter_test_logger/features/quests/ui/quest_photo_view.dart';
import 'package:flutter_test_logger/l10n/app_localizations.dart';

class QuestEditPage extends StatefulWidget {
  final Quest quest;

  /// Теги других квестов — подсказки под полем тегов.
  final List<String> knownTags;

  /// Хранилище — для выбора папки; без него строки «Папка» нет.
  final QuestsStore? store;

  const QuestEditPage({
    super.key,
    required this.quest,
    this.knownTags = const [],
    this.store,
  });

  @override
  State<QuestEditPage> createState() => _QuestEditPageState();
}

class _QuestEditPageState extends State<QuestEditPage> {
  late TextEditingController _titleController;
  late TextEditingController _notesController;
  late QuestPriority _priority;
  late List<QuestChecklistItem> _checklist;
  late bool _isCompleted;
  DateTime? _dueDate;
  late QuestRepeat _repeat;
  late List<String> _blockedBy;
  late String _folderId;
  late List<String> _tags;
  late List<String> _photos;
  late List<QuestAttachment> _attachments;

  /// Фото, добавленные на этом экране: при выходе без сохранения удаляются.
  final List<String> _addedPhotos = [];
  final List<String> _addedAttachments = [];
  bool _saved = false;
  final TextEditingController _tagController = TextEditingController();
  final TextEditingController _newItemController = TextEditingController();
  final FocusNode _newItemFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.quest.title);
    _notesController = TextEditingController(text: widget.quest.notes);
    _priority = widget.quest.priority;
    _checklist = List.from(widget.quest.checklist);
    _isCompleted = widget.quest.isCompleted;
    _dueDate = widget.quest.dueDate;
    _repeat = widget.quest.repeat;
    _blockedBy = List.of(widget.quest.blockedBy);
    _folderId = widget.quest.folderId;
    _tags = List.of(widget.quest.tags);
    _photos = List.of(widget.quest.photos);
    _attachments = List.of(widget.quest.attachments);
  }

  /// Есть ли изменения относительно открытого квеста.
  bool get _hasChanges {
    final q = widget.quest;
    if (_titleController.text.trim() != q.title.trim() ||
        _notesController.text.trim() != q.notes.trim() ||
        _priority != q.priority ||
        _isCompleted != q.isCompleted ||
        _dueDate != q.dueDate ||
        _repeat != q.repeat ||
        !listEquals(_blockedBy, q.blockedBy) ||
        _folderId != q.folderId ||
        _pendingTags.isNotEmpty ||
        _newItemController.text.trim().isNotEmpty ||
        !listEquals(_tags, q.tags) ||
        !listEquals(_photos, q.photos) ||
        !listEquals(_attachments, q.attachments) ||
        _checklist.length != q.checklist.length) {
      return true;
    }
    for (var i = 0; i < _checklist.length; i++) {
      final a = _checklist[i];
      final b = q.checklist[i];
      if (a.id != b.id ||
          a.text != b.text ||
          a.isCompleted != b.isCompleted ||
          a.dueDate != b.dueDate) {
        return true;
      }
    }
    return false;
  }

  /// Выход назад с несохранёнными изменениями: сохранить, выйти без
  /// сохранения или остаться.
  Future<void> _confirmExit() async {
    final l10n = AppLocalizations.of(context)!;
    final choice = await showDialog<_ExitChoice>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.unsavedChangesTitle),
        content: Text(l10n.unsavedChangesMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, _ExitChoice.stay),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, _ExitChoice.discard),
            child: Text(l10n.discard),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, _ExitChoice.save),
            child: Text(l10n.save),
          ),
        ],
      ),
    );
    if (!mounted) return;
    switch (choice) {
      case _ExitChoice.save:
        _save();
      case _ExitChoice.discard:
        Navigator.pop(context);
      case _ExitChoice.stay:
      case null:
        break;
    }
  }

  @override
  void dispose() {
    if (!_saved) {
      QuestPhotos.instance.deleteAll(_addedPhotos);
      QuestPhotos.instance.deleteAll(_addedAttachments);
    }
    _titleController.dispose();
    _notesController.dispose();
    _tagController.dispose();
    _newItemController.dispose();
    _newItemFocus.dispose();
    super.dispose();
  }

  /// Теги, набранные в поле, но ещё не добавленные: «здоровье, спорт».
  List<String> get _pendingTags => [
    for (final part in _tagController.text.split(','))
      if (normalizeQuestTag(part) case final tag
          when tag.isNotEmpty && !_hasTag(tag))
        tag,
  ];

  bool _hasTag(String tag) =>
      _tags.any((t) => t.toLowerCase() == tag.toLowerCase());

  void _addTag(String tag) {
    final clean = normalizeQuestTag(tag);
    if (clean.isEmpty || _hasTag(clean)) return;
    setState(() => _tags.add(clean));
  }

  /// Добавляет всё, что набрано в поле, и очищает его.
  void _commitTagField() {
    final pending = _pendingTags;
    setState(() {
      _tags.addAll(pending);
      _tagController.clear();
    });
  }

  /// Запятая в поле — тег готов.
  void _onTagChanged(String text) {
    if (text.contains(',')) {
      _commitTagField();
    } else {
      setState(() {});
    }
  }

  /// Поле «Новый пункт» внизу чеклиста: Enter — пункт добавлен,
  /// поле остаётся в фокусе для следующего.
  void _addChecklistItem() {
    final text = _newItemController.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _checklist.add(
        QuestChecklistItem(id: QuestsStore.generateId(), text: text),
      );
      _newItemController.clear();
    });
    _newItemFocus.requestFocus();
  }

  Future<void> _toggleChecklistItem(int index) async {
    final before = List.of(_checklist);
    setState(() {
      _checklist[index] = _checklist[index].copyWith(
        isCompleted: !_checklist[index].isCompleted,
      );
    });
    if (justFinishedChecklist(before, _checklist, _isCompleted) &&
        await askCompleteQuest(context) &&
        mounted) {
      setState(() => _isCompleted = true);
    }
  }

  void _moveChecklistItem(int from, int to) {
    setState(() => _checklist.insert(to, _checklist.removeAt(from)));
  }

  void _editChecklistItem(int index) {
    final l10n = AppLocalizations.of(context)!;
    final item = _checklist[index];

    final controller = TextEditingController(text: item.text);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.editChecklistItem),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(hintText: l10n.itemText),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                setState(() {
                  _checklist[index] = item.copyWith(
                    text: controller.text.trim(),
                  );
                });
                Navigator.pop(context);
              }
            },
            child: Text(l10n.save),
          ),
        ],
      ),
    );
  }

  /// Срок подзадачи: выбор даты (начиная с текущего срока или сегодня).
  Future<void> _pickChecklistDue(int index) async {
    final item = _checklist[index];
    final picked = await showDatePicker(
      context: context,
      initialDate: item.dueDate ?? questDay(DateTime.now()),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _checklist[index] = item.copyWith(dueDate: () => questDay(picked));
    });
  }

  void _deleteChecklistItem(int index) {
    setState(() {
      _checklist.removeAt(index);
    });
  }

  void _save() {
    final l10n = AppLocalizations.of(context)!;

    // Разрешаем сохранение даже с пустым названием
    final updatedQuest = widget.quest.copyWith(
      title: _titleController.text.trim().isEmpty
          ? l10n.untitled
          : _titleController.text.trim(),
      notes: _notesController.text.trim(),
      priority: _priority,
      checklist: [
        ..._checklist,
        if (_newItemController.text.trim() case final text when text.isNotEmpty)
          QuestChecklistItem(id: QuestsStore.generateId(), text: text),
      ],
      isCompleted: _isCompleted,
      dueDate: () => _dueDate,
      repeat: _repeat,
      blockedBy: _blockedBy,
      folderId: _folderId,
      tags: [..._tags, ..._pendingTags],
      photos: _photos,
      attachments: _attachments,
      updatedAt: DateTime.now(),
    );

    // Убранные с квеста фото удаляем с диска, добавленные — остаются.
    _saved = true;
    QuestPhotos.instance.deleteAll(
      widget.quest.photos.where((p) => !_photos.contains(p)),
    );
    QuestPhotos.instance.deleteAll([
      for (final a in widget.quest.attachments)
        if (!_attachments.contains(a)) a.file,
    ]);
    Navigator.pop(context, updatedQuest);
  }

  Future<void> _addPhoto() async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    try {
      final file = await AppLock.instance.whileAway(
        () => FilePicker.pickFile(type: FileType.image),
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      final prefs = await SharedPreferences.getInstance();
      final settings = QuestSettings();
      final raw = prefs.getString(QuestSettings.prefsKey);
      if (raw != null) {
        try {
          settings.applyJson(jsonDecode(raw) as Map<String, dynamic>);
        } on Object {
          // Испорченная строка — настройки по умолчанию (шифровать).
        }
      }
      final name = await QuestPhotos.instance.add(
        bytes,
        encrypt: settings.encryptPhotos,
        extension: file.name.contains('.') ? file.name.split('.').last : 'jpg',
      );
      if (!mounted) {
        await QuestPhotos.instance.delete(name);
        return;
      }
      setState(() {
        _photos.add(name);
        _addedPhotos.add(name);
      });
    } on Object {
      messenger.showSnackBar(SnackBar(content: Text(l10n.questPhotoError)));
    }
  }

  Future<void> _openPhoto(String name) async {
    final remove = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => QuestPhotoViewer(name: name)),
    );
    if (remove == true && mounted) setState(() => _photos.remove(name));
  }

  /// Шифровать ли новые файлы — тот же переключатель, что у фото.
  Future<bool> _encryptNew() async {
    final prefs = await SharedPreferences.getInstance();
    final settings = QuestSettings();
    final raw = prefs.getString(QuestSettings.prefsKey);
    if (raw != null) {
      try {
        settings.applyJson(jsonDecode(raw) as Map<String, dynamic>);
      } on Object {
        // Испорченная строка — настройки по умолчанию (шифровать).
      }
    }
    return settings.encryptPhotos;
  }

  Future<void> _addAttachment() async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    try {
      final file = await AppLock.instance.whileAway(
        () => FilePicker.pickFile(type: FileType.any),
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      final ext = file.name.contains('.')
          ? file.name.split('.').last.toLowerCase()
          : 'bin';
      final stored = await QuestPhotos.instance.add(
        bytes,
        encrypt: await _encryptNew(),
        extension: RegExp(r'^[a-z0-9]{1,5}$').hasMatch(ext) ? ext : 'bin',
      );
      if (!mounted) {
        await QuestPhotos.instance.delete(stored);
        return;
      }
      setState(() {
        _attachments.add(QuestAttachment(file: stored, name: file.name));
        _addedAttachments.add(stored);
      });
    } on Object {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.questAttachmentError)),
      );
    }
  }

  /// Открыть: расшифрованная копия во временной папке уходит в системное
  /// меню «Открыть/Поделиться» (просмотрщик PDF и т. п.) и после удаляется.
  Future<void> _openAttachment(QuestAttachment attachment) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final bytes = await QuestPhotos.instance.read(attachment.file);
    if (bytes == null) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.questAttachmentMissing)),
      );
      return;
    }
    final dir = await getTemporaryDirectory();
    final safe = attachment.name.replaceAll(RegExp(r'[\\/]'), '_');
    final temp = File('${dir.path}/$safe');
    try {
      await temp.writeAsBytes(bytes, flush: true);
      await AppLock.instance.whileAway(
        () => SharePlus.instance.share(
          ShareParams(files: [XFile(temp.path)], subject: attachment.name),
        ),
      );
    } finally {
      try {
        if (await temp.exists()) await temp.delete();
      } on Object {
        // Не удалилась — лежит во временной папке до очистки системой.
      }
    }
  }

  Widget _attachmentsSection(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.questAttachments,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
        for (final a in _attachments)
          ListTile(
            key: Key('quest_attachment_${a.file}'),
            contentPadding: EdgeInsets.zero,
            leading: Icon(
              a.name.toLowerCase().endsWith('.pdf')
                  ? Icons.picture_as_pdf_outlined
                  : Icons.attach_file,
            ),
            title: Text(a.name, maxLines: 1, overflow: TextOverflow.ellipsis),
            onTap: () => _openAttachment(a),
            trailing: IconButton(
              key: Key('quest_attachment_remove_${a.file}'),
              tooltip: l10n.delete,
              icon: const Icon(Icons.close),
              onPressed: () => setState(() => _attachments.remove(a)),
            ),
          ),
        TextButton.icon(
          key: const Key('quest_attachment_add'),
          onPressed: _addAttachment,
          icon: const Icon(Icons.attach_file),
          label: Text(l10n.questAttachmentAdd),
        ),
      ],
    );
  }

  Widget _photosSection(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.questPhotos,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final name in _photos)
              InkWell(
                key: Key('quest_photo_$name'),
                onTap: () => _openPhoto(name),
                child: SizedBox(
                  width: 88,
                  height: 88,
                  child: QuestPhotoImage(name: name, thumbnail: true),
                ),
              ),
            InkWell(
              key: const Key('quest_photo_add'),
              onTap: _addPhoto,
              child: Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Tooltip(
                  message: l10n.questPhotoAdd,
                  child: const Icon(Icons.add_a_photo_outlined),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _pickDueDate() async {
    final today = questDay(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? today,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null && mounted) setState(() => _dueDate = questDay(picked));
  }

  /// Срок и, у выполненного квеста, когда его выполнили.
  List<Widget> _dueSection(AppLocalizations l10n) {
    final locale = l10n.localeName;
    final due = _dueDate;
    final done = widget.quest.completedAt;
    return [
      ListTile(
        key: const Key('quest_due'),
        contentPadding: EdgeInsets.zero,
        leading: const Icon(Icons.event_outlined),
        title: Text(l10n.questDue),
        subtitle: Text(
          due == null ? l10n.questNoDue : formatQuestDay(due, locale),
        ),
        trailing: due == null
            ? null
            : IconButton(
                key: const Key('quest_due_clear'),
                tooltip: l10n.questDueClear,
                icon: const Icon(Icons.close),
                onPressed: () => setState(() => _dueDate = null),
              ),
        onTap: _pickDueDate,
      ),
      ListTile(
        key: const Key('quest_repeat'),
        contentPadding: EdgeInsets.zero,
        leading: const Icon(Icons.repeat),
        title: Text(l10n.questRepeat),
        trailing: DropdownButton<QuestRepeat>(
          key: const Key('quest_repeat_menu'),
          value: _repeat,
          underline: const SizedBox.shrink(),
          items: [
            for (final r in QuestRepeat.values)
              DropdownMenuItem(
                value: r,
                child: Text(switch (r) {
                  QuestRepeat.none => l10n.questRepeatNone,
                  QuestRepeat.daily => l10n.questRepeatDaily,
                  QuestRepeat.weekly => l10n.questRepeatWeekly,
                  QuestRepeat.monthly => l10n.questRepeatMonthly,
                }),
              ),
          ],
          onChanged: (r) => setState(() => _repeat = r ?? QuestRepeat.none),
        ),
      ),
      if (_isCompleted && widget.quest.isCompleted && done != null)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(
            l10n.questCompletedOn(formatQuestDay(done, locale)),
            key: const Key('quest_completed_at'),
            style: TextStyle(color: Colors.grey.shade600),
          ),
        ),
    ];
  }

  /// Есть невыполненные блокирующие квесты — спросить, всё равно ли
  /// отметить выполненным. true — можно продолжать.
  Future<bool> _confirmDespiteBlockers() async {
    final store = widget.store;
    if (store == null) return true;
    final blockers = store.unfinishedBlockers(
      widget.quest.copyWith(blockedBy: _blockedBy),
    );
    if (blockers.isEmpty) return true;
    return askCompleteDespiteBlockers(context, blockers);
  }

  /// «Зависит от»: выбор квестов, которые нужно сделать раньше.
  Widget _blockedByRow(AppLocalizations l10n, QuestsStore store) {
    final titles = [
      for (final id in _blockedBy)
        if (store.quests.where((q) => q.id == id).firstOrNull case final q?)
          q.title.isEmpty ? l10n.untitled : q.title,
    ];
    final dependents = store.dependentsOf(widget.quest.id);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ListTile(
          key: const Key('quest_blocked_by'),
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.lock_clock_outlined),
          title: Text(l10n.questBlockedBy),
          subtitle: Text(
            titles.isEmpty ? l10n.questBlockedByNone : titles.join(', '),
          ),
          onTap: () async {
            final picked = await _pickBlockers(store, l10n);
            if (picked != null && mounted) setState(() => _blockedBy = picked);
          },
        ),
        if (dependents.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              '${l10n.questBlocks}: ${dependents.map((q) => q.title).join(', ')}',
              key: const Key('quest_blocks'),
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ),
      ],
    );
  }

  Future<List<String>?> _pickBlockers(
    QuestsStore store,
    AppLocalizations l10n,
  ) {
    final chosen = {..._blockedBy};
    final options = [
      for (final q in store.quests)
        if (store.canBlock(widget.quest, q.id)) q,
    ];
    return showDialog<List<String>>(
      context: context,
      builder: (dialog) => StatefulBuilder(
        builder: (dialog, setInner) => AlertDialog(
          title: Text(l10n.questBlockedBy),
          content: SizedBox(
            width: double.maxFinite,
            child: options.isEmpty
                ? Text(l10n.questBlockedByNoOptions)
                : ListView(
                    shrinkWrap: true,
                    children: [
                      for (final q in options)
                        CheckboxListTile(
                          key: Key('quest_blocker_${q.id}'),
                          dense: true,
                          value: chosen.contains(q.id),
                          title: Text(
                            q.title.isEmpty ? l10n.untitled : q.title,
                          ),
                          subtitle: q.number == null ? null : Text(q.code),
                          onChanged: (v) => setInner(() {
                            if (v ?? false) {
                              chosen.add(q.id);
                            } else {
                              chosen.remove(q.id);
                            }
                          }),
                        ),
                    ],
                  ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialog),
              child: Text(l10n.cancel),
            ),
            TextButton(
              key: const Key('quest_blockers_save'),
              onPressed: () => Navigator.pop(dialog, chosen.toList()),
              child: Text(l10n.save),
            ),
          ],
        ),
      ),
    );
  }

  /// Папка квеста; нажатие — выбор другой.
  Widget _folderRow(AppLocalizations l10n, QuestsStore store) {
    final path = _folderId == Quest.rootFolderId
        ? ''
        : store.folderPath(_folderId);
    return ListTile(
      key: const Key('quest_folder'),
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.folder_outlined),
      title: Text(l10n.questFolder),
      subtitle: Text(path.isEmpty ? l10n.questsWithoutFolder : path),
      onTap: () async {
        final picked = await pickQuestFolder(
          context,
          store,
          current: _folderId,
        );
        if (picked != null && mounted) setState(() => _folderId = picked);
      },
    );
  }

  Color _getPriorityColor(QuestPriority priority) {
    switch (priority) {
      case QuestPriority.high:
        return Colors.red;
      case QuestPriority.medium:
        return Colors.orange;
      case QuestPriority.low:
        return Colors.green;
    }
  }

  /// Теги: выбранные (с крестиком), поле ввода и подсказки.
  List<Widget> _tagsSection(AppLocalizations l10n) {
    final suggestions = [
      for (final t in widget.knownTags)
        if (!_hasTag(t)) t,
    ].take(12).toList();
    return [
      Text(
        l10n.questTags,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
      ),
      const SizedBox(height: 8),
      if (_tags.isNotEmpty) ...[
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final tag in _tags)
              InputChip(
                key: Key('quest_tag_$tag'),
                label: Text(tag),
                onDeleted: () => setState(() => _tags.remove(tag)),
                deleteButtonTooltipMessage: l10n.questRemoveTag,
              ),
          ],
        ),
        const SizedBox(height: 8),
      ],
      TextField(
        key: const Key('quest_tag_field'),
        controller: _tagController,
        textInputAction: TextInputAction.done,
        decoration: InputDecoration(
          labelText: l10n.questAddTag,
          hintText: l10n.questTagHint,
          prefixIcon: const Icon(Icons.sell_outlined),
          border: const OutlineInputBorder(),
          suffixIcon: _tagController.text.trim().isEmpty
              ? null
              : IconButton(
                  key: const Key('quest_tag_add'),
                  tooltip: l10n.questAddTag,
                  icon: const Icon(Icons.add),
                  onPressed: _commitTagField,
                ),
        ),
        onChanged: _onTagChanged,
        onSubmitted: (_) => _commitTagField(),
      ),
      if (suggestions.isNotEmpty) ...[
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final tag in suggestions)
              ActionChip(
                key: Key('quest_tag_suggestion_$tag'),
                avatar: const Icon(Icons.add, size: 16),
                label: Text(tag),
                onPressed: () => _addTag(tag),
              ),
          ],
        ),
      ],
    ];
  }

  Widget _checklistTile(
    BuildContext context,
    AppLocalizations l10n,
    int index,
  ) {
    final item = _checklist[index];
    return Card(
      key: ValueKey(item.id),
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        contentPadding: const EdgeInsets.only(left: 4, right: 4),
        leading: Checkbox(
          key: Key('quest_checklist_check_${item.id}'),
          value: item.isCompleted,
          onChanged: (_) => _toggleChecklistItem(index),
        ),
        title: Text(
          item.text,
          style: TextStyle(
            decoration: item.isCompleted ? TextDecoration.lineThrough : null,
            color: item.isCompleted ? Colors.grey : null,
          ),
        ),
        subtitle: item.dueDate == null
            ? null
            : Text(
                formatQuestDay(item.dueDate!, l10n.localeName),
                key: Key('quest_checklist_due_text_${item.id}'),
                style: TextStyle(
                  color: item.isOverdue() ? Colors.red : Colors.grey.shade600,
                ),
              ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            PopupMenuButton<String>(
              onSelected: (value) {
                switch (value) {
                  case 'edit':
                    _editChecklistItem(index);
                  case 'due':
                    _pickChecklistDue(index);
                  case 'due_clear':
                    setState(() {
                      _checklist[index] = item.copyWith(dueDate: () => null);
                    });
                  case 'delete':
                    _deleteChecklistItem(index);
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: 'edit',
                  child: Row(
                    children: [
                      const Icon(Icons.edit, size: 20),
                      const SizedBox(width: 12),
                      Text(l10n.edit),
                    ],
                  ),
                ),
                PopupMenuItem(
                  key: Key('quest_checklist_due_${item.id}'),
                  value: 'due',
                  child: Row(
                    children: [
                      const Icon(Icons.event_outlined, size: 20),
                      const SizedBox(width: 12),
                      Text(l10n.questChecklistDue),
                    ],
                  ),
                ),
                if (item.dueDate != null)
                  PopupMenuItem(
                    value: 'due_clear',
                    child: Row(
                      children: [
                        const Icon(Icons.event_busy_outlined, size: 20),
                        const SizedBox(width: 12),
                        Text(l10n.questDueClear),
                      ],
                    ),
                  ),
                PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      const Icon(Icons.delete, size: 20, color: Colors.red),
                      const SizedBox(width: 12),
                      Text(
                        l10n.delete,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            ReorderableDragStartListener(
              key: Key('quest_checklist_drag_${item.id}'),
              index: index,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Icon(Icons.drag_handle, color: Colors.grey.shade600),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return PopScope<Quest>(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (_hasChanges) {
          _confirmExit();
        } else {
          Navigator.pop(context);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            widget.quest.number == null
                ? l10n.editQuest
                : '${l10n.editQuest} · ${widget.quest.code}',
          ),
          actions: [
            TextButton.icon(
              icon: const Icon(Icons.check),
              label: Text(l10n.save),
              onPressed: _save,
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Название
              TextField(
                controller: _titleController,
                decoration: InputDecoration(
                  labelText: l10n.questTitle,
                  border: const OutlineInputBorder(),
                ),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                ),
              ),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                title: Text(l10n.questDone),
                value: _isCompleted,
                onChanged: (value) async {
                  final done = value ?? false;
                  if (done && !await _confirmDespiteBlockers()) return;
                  if (mounted) setState(() => _isCompleted = done);
                },
              ),
              ..._dueSection(l10n),
              if (widget.store case final store?) _folderRow(l10n, store),
              if (widget.store case final store?) _blockedByRow(l10n, store),
              const SizedBox(height: 8),

              // Приоритет
              Text(
                l10n.priority,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              SegmentedButton<QuestPriority>(
                segments: [
                  ButtonSegment(
                    value: QuestPriority.low,
                    label: Text(l10n.priorityLow),
                    icon: Icon(
                      Icons.arrow_downward,
                      color: _getPriorityColor(QuestPriority.low),
                    ),
                  ),
                  ButtonSegment(
                    value: QuestPriority.medium,
                    label: Text(l10n.priorityMedium),
                    icon: Icon(
                      Icons.remove,
                      color: _getPriorityColor(QuestPriority.medium),
                    ),
                  ),
                  ButtonSegment(
                    value: QuestPriority.high,
                    label: Text(l10n.priorityHigh),
                    icon: Icon(
                      Icons.arrow_upward,
                      color: _getPriorityColor(QuestPriority.high),
                    ),
                  ),
                ],
                selected: {_priority},
                onSelectionChanged: (Set<QuestPriority> newSelection) {
                  setState(() {
                    _priority = newSelection.first;
                  });
                },
              ),
              const SizedBox(height: 24),

              ..._tagsSection(l10n),
              const SizedBox(height: 24),

              // Даты создания и завершения (только чтение).
              Text(
                [
                  l10n.questCreatedOn(
                    formatQuestDay(widget.quest.createdAt, l10n.localeName),
                  ),
                  if (_isCompleted && widget.quest.completedAt != null)
                    l10n.questCompletedOn(
                      formatQuestDay(
                        widget.quest.completedAt!,
                        l10n.localeName,
                      ),
                    ),
                ].join(' · '),
                key: const Key('quest_dates_info'),
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
              ),
              const SizedBox(height: 16),

              // Заметки
              Text(
                l10n.questNotes,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _notesController,
                maxLines: 5,
                decoration: InputDecoration(
                  hintText: l10n.enterNotes,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 24),

              _photosSection(l10n),
              const SizedBox(height: 16),
              _attachmentsSection(l10n),
              const SizedBox(height: 24),

              // Чеклист
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n.checklist,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add),
                    onPressed: () => _newItemFocus.requestFocus(),
                    tooltip: l10n.addItem,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ReorderableListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                buildDefaultDragHandles: false,
                itemCount: _checklist.length,
                onReorderItem: _moveChecklistItem,
                itemBuilder: (context, index) =>
                    _checklistTile(context, l10n, index),
              ),
              TextField(
                key: const Key('quest_checklist_new'),
                controller: _newItemController,
                focusNode: _newItemFocus,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  hintText: l10n.questNewStep,
                  prefixIcon: const Icon(Icons.add),
                  border: const OutlineInputBorder(),
                ),
                onChanged: (_) => setState(() {}),
                onSubmitted: (_) => _addChecklistItem(),
              ),
              // Место под кнопку «Сохранить».
              const SizedBox(height: 88),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _save,
          icon: const Icon(Icons.check),
          label: Text(l10n.save),
        ),
      ),
    );
  }
}

enum _ExitChoice { save, discard, stay }
