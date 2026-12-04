// lib/features/settings/ui/tab_order_page.dart
//
// Экран «Порядок вкладок»: перетаскивание, скрытие и вкладка по умолчанию.
// Каждое изменение сразу сохраняется через TabSettings.

import 'package:flutter/material.dart';
import 'package:flutter_test_logger/features/settings/data/tab_settings.dart';
import 'package:flutter_test_logger/l10n/app_localizations.dart';

class TabOrderSettingsPage extends StatefulWidget {
  const TabOrderSettingsPage({super.key});

  @override
  State<TabOrderSettingsPage> createState() => _TabOrderSettingsPageState();
}

class _TabOrderSettingsPageState extends State<TabOrderSettingsPage> {
  TabSettings _tabs = TabSettings();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final tabs = await TabSettings.load();
    if (!mounted) return;
    setState(() => _tabs = tabs);
  }

  Future<void> _save() => _tabs.save();

  String _tabName(String tabId, bool isEnglish) {
    switch (tabId) {
      case 'notes':
        return isEnglish ? 'Notes' : 'Заметки';
      case 'calendar':
        return isEnglish ? 'Calendar' : 'Календарь';
      case 'quests':
        return isEnglish ? 'Quests' : 'Квесты';
      default:
        return tabId;
    }
  }

  void _reorder(int oldIndex, int newIndex) {
    setState(() {
      if (newIndex > oldIndex) newIndex -= 1;
      final item = _tabs.order.removeAt(oldIndex);
      _tabs.order.insert(newIndex, item);
    });
    _save();
  }

  void _setVisible(String tabId, bool value) {
    setState(() {
      _tabs.visibility[tabId] = value;
      // Скрыли вкладку по умолчанию — по умолчанию станет первая видимая.
      if (!value && _tabs.defaultTab == tabId) {
        final visible = _tabs.visibleTabs;
        if (visible.isNotEmpty) _tabs.defaultTab = visible.first;
      }
    });
    _save();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isEnglish = Localizations.localeOf(context).languageCode == 'en';

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.tabOrder),
        actions: [
          TextButton.icon(
            icon: const Icon(Icons.check),
            label: Text(isEnglish ? 'Save Changes' : 'Сохранить изменения'),
            onPressed: () {
              _save();
              Navigator.pop(context);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          _preview(context, isEnglish),
          Expanded(
            child: ReorderableListView.builder(
              itemCount: _tabs.order.length,
              onReorder: _reorder,
              itemBuilder: (context, index) {
                final tabId = _tabs.order[index];
                final isVisible = _tabs.visibility[tabId] ?? true;
                return ListTile(
                  key: ValueKey(tabId),
                  title: Text(_tabName(tabId, isEnglish)),
                  subtitle: Text(
                    isVisible
                        ? (isEnglish ? 'Visible' : 'Видима')
                        : (isEnglish ? 'Hidden' : 'Скрыта'),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Switch(
                        value: isVisible,
                        onChanged: (value) => _setVisible(tabId, value),
                      ),
                      const SizedBox(width: 5),
                      const Icon(Icons.drag_handle),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  /// Блок сверху: какие вкладки видны и какая открывается по умолчанию.
  Widget _preview(BuildContext context, bool isEnglish) {
    final visibleTabs = _tabs.visibleTabs;
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isEnglish ? 'Current Tab Display' : 'Текущее отображение вкладок',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          if (visibleTabs.isEmpty)
            Text(
              isEnglish ? 'No visible tabs' : 'Нет видимых вкладок',
              style: TextStyle(color: Colors.grey.shade600),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: visibleTabs.map((tabId) {
                final isDefault = tabId == _tabs.defaultTab;
                return Chip(
                  label: Text(_tabName(tabId, isEnglish)),
                  avatar: isDefault ? const Icon(Icons.star, size: 16) : null,
                  backgroundColor: isDefault
                      ? Theme.of(context).colorScheme.primaryContainer
                      : null,
                );
              }).toList(),
            ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: _tabs.defaultTab,
            decoration: InputDecoration(
              labelText: isEnglish ? 'Default Tab' : 'Вкладка по умолчанию',
              border: const OutlineInputBorder(),
            ),
            items: visibleTabs.map((tabId) {
              return DropdownMenuItem(
                value: tabId,
                child: Text(_tabName(tabId, isEnglish)),
              );
            }).toList(),
            onChanged: visibleTabs.isEmpty
                ? null
                : (value) {
                    if (value == null) return;
                    setState(() => _tabs.defaultTab = value);
                    _save();
                  },
          ),
        ],
      ),
    );
  }
}
