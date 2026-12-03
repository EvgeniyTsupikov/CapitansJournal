// lib/pages/export_page.dart
//
// Отдельное меню «Экспорт и резервная копия». Сейчас здесь экспорт в
// Markdown для Obsidian; позже — импорт и восстановление из копии.

import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../export/markdown_export.dart';
import '../l10n/app_localizations.dart';
import '../models/note.dart';

class ExportPage extends StatefulWidget {
  const ExportPage({super.key});

  @override
  State<ExportPage> createState() => _ExportPageState();
}

class _ExportPageState extends State<ExportPage> {
  bool _exporting = false;

  /// Экспорт: ZIP с файлами дней для Obsidian и копией всех данных,
  /// затем системное меню «Поделиться» (сохранить на диск, отправить на ПК).
  Future<void> _exportMarkdown(AppLocalizations l10n) async {
    if (_exporting) return;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _exporting = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('notes_json');
      final notes = raw == null
          ? <Note>[]
          : (jsonDecode(raw) as List)
              .map((e) => Note.fromJson(e as Map<String, dynamic>))
              .toList();
      if (notes.isEmpty) {
        messenger.showSnackBar(SnackBar(content: Text(l10n.exportNoNotes)));
        return;
      }
      final backup = <String, Object?>{
        for (final key in prefs.getKeys()) key: prefs.get(key),
      };
      final now = DateTime.now();
      final bytes = MarkdownExport.buildZip(
        notes: notes,
        backup: backup,
        exportedAt: now,
        notesHeading: l10n.exportNotesHeading,
      );
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/${MarkdownExport.zipFileName(now)}');
      await file.writeAsBytes(bytes, flush: true);
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path, mimeType: 'application/zip')],
          subject: MarkdownExport.zipFileName(now),
        ),
      );
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text('${l10n.exportFailed}: $e')),
      );
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.exportMenu)),
      body: ListView(
        children: [
          ListTile(
            leading: _exporting
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.ios_share),
            title: Text(l10n.exportMarkdown),
            subtitle: Text(l10n.exportMarkdownSubtitle),
            onTap: _exporting ? null : () => _exportMarkdown(l10n),
          ),
        ],
      ),
    );
  }
}
