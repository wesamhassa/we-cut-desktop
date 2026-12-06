import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

import 'media_import_service.dart';

enum _Destination { workspace, folder }

class ExportDestinationService {
  static const _destinationKey = 'desktop_export_destination';
  static const _folderKey = 'desktop_export_folder';

  static Future<bool> ensureConfigured(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getString(_destinationKey) != null) return true;
    if (!context.mounted) return false;
    await chooseDestination(context);
    return prefs.getString(_destinationKey) != null;
  }

  static Future<void> chooseDestination(BuildContext context) async {
    final selection = await showDialog<_Destination>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('اختر مكان حفظ الملفات الناتجة'),
        children: [
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context, _Destination.workspace),
            child: const Text('مجلد WE CUT في المستندات'),
          ),
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context, _Destination.folder),
            child: const Text('اختيار مجلد في Windows، بما فيه مجلد مزامَن'),
          ),
        ],
      ),
    );
    if (selection == null) return;
    final prefs = await SharedPreferences.getInstance();
    if (selection == _Destination.folder) {
      final folder = await FilePicker.platform.getDirectoryPath(
        dialogTitle: 'اختر مجلد حفظ ملفات WE CUT',
      );
      if (folder == null) return;
      await prefs.setString(_folderKey, folder);
    }
    await prefs.setString(_destinationKey, selection.name);
  }

  /// Copies the completed media to the remembered destination.
  static Future<String?> save(BuildContext context, File source) async {
    if (!await ensureConfigured(context)) return null;
    final prefs = await SharedPreferences.getInstance();
    final Directory directory;
    if (prefs.getString(_destinationKey) == _Destination.folder.name) {
      final folder = prefs.getString(_folderKey);
      if (folder == null || !await Directory(folder).exists()) {
        throw StateError('مجلد الحفظ غير متاح. اختر مجلداً آخر.');
      }
      directory = Directory(folder);
    } else {
      directory = await MediaImportService.getWorkspaceDirectory('exports');
    }
    final destination = File(p.join(directory.path, p.basename(source.path)));
    if (!p.equals(source.path, destination.path)) {
      await source.copy(destination.path);
    }
    if (!await destination.exists() || await destination.length() == 0) {
      throw StateError('تعذر حفظ الملف الناتج.');
    }
    return destination.path;
  }
}
