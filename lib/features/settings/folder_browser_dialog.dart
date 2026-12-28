import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';

/// Direct filesystem directory browser that uses MANAGE_EXTERNAL_STORAGE
/// so users can freely select `/storage/emulated/0/Download`, `Movies`, etc.
/// without hitting Android SAF's "Can't use this folder" restriction.
class FolderBrowserDialog extends StatefulWidget {
  const FolderBrowserDialog({
    super.key,
    this.initialPath = '/storage/emulated/0',
  });

  final String initialPath;

  @override
  State<FolderBrowserDialog> createState() => _FolderBrowserDialogState();
}

class _FolderBrowserDialogState extends State<FolderBrowserDialog> {
  static const String _rootPath = '/storage/emulated/0';

  late String _currentPath;
  List<Directory> _subDirs = [];
  int _videoCountHere = 0;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _currentPath = widget.initialPath;
    _loadDir(_currentPath);
  }

  Future<void> _loadDir(String path) async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final dir = Directory(path);
      if (!await dir.exists()) {
        setState(() {
          _error = 'Klasör bulunamadı: $path';
          _loading = false;
        });
        return;
      }

      final dirs = <Directory>[];
      var videoCount = 0;

      await for (final entity in dir.list(followLinks: false)) {
        final name = p.basename(entity.path);
        if (name.startsWith('.')) continue;

        if (entity is Directory) {
          dirs.add(entity);
        } else if (entity is File) {
          final ext = p.extension(entity.path).toLowerCase();
          if (AppConstants.videoExtensions.contains(ext)) {
            videoCount++;
          }
        }
      }

      dirs.sort(
        (a, b) => p
            .basename(a.path)
            .toLowerCase()
            .compareTo(p.basename(b.path).toLowerCase()),
      );

      if (!mounted) return;
      setState(() {
        _currentPath = path;
        _subDirs = dirs;
        _videoCountHere = videoCount;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Klasör okunamadı: $e';
        _loading = false;
      });
    }
  }

  bool get _canGoUp =>
      _currentPath != _rootPath && _currentPath.startsWith(_rootPath);

  void _goUp() {
    if (!_canGoUp) return;
    _loadDir(p.dirname(_currentPath));
  }

  @override
  Widget build(BuildContext context) {
    final quickShortcuts = <({String label, String path})>[
      (label: 'Dahili Depolama', path: _rootPath),
      (label: 'Download', path: '$_rootPath/Download'),
      (label: 'Movies', path: '$_rootPath/Movies'),
      (label: 'RafTest', path: '$_rootPath/RafTest'),
    ];

    return Dialog(
      backgroundColor: AppTheme.surface,
      insetPadding: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: SizedBox(
        width: double.maxFinite,
        height: MediaQuery.sizeOf(context).height * 0.78,
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 8, 8),
              child: Row(
                children: [
                  if (_canGoUp)
                    IconButton(
                      icon: const Icon(Icons.arrow_back),
                      onPressed: _goUp,
                    )
                  else
                    const Icon(Icons.folder_open, color: AppTheme.accent),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Klasör Seç',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          _currentPath,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),

            // Quick shortcut chips
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                children: [
                  for (final s in quickShortcuts)
                    if (Directory(s.path).existsSync())
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ActionChip(
                          label: Text(s.label, style: const TextStyle(fontSize: 12)),
                          onPressed: () => _loadDir(s.path),
                        ),
                      ),
                ],
              ),
            ),

            if (_videoCountHere > 0)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 2),
                child: Row(
                  children: [
                    const Icon(
                      Icons.movie_outlined,
                      size: 15,
                      color: AppTheme.accent,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Bu klasörde $_videoCountHere video dosyası var',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.accent,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),

            const Divider(color: AppTheme.divider, height: 12),

            // Directory List
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _error != null
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Text(
                              _error!,
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: AppTheme.danger),
                            ),
                          ),
                        )
                      : _subDirs.isEmpty
                          ? const Center(
                              child: Text(
                                'Alt klasör yok.',
                                style: TextStyle(color: AppTheme.textSecondary),
                              ),
                            )
                          : ListView.separated(
                              itemCount: _subDirs.length,
                              separatorBuilder: (_, _) => const Divider(
                                height: 1,
                                color: AppTheme.divider,
                              ),
                              itemBuilder: (ctx, idx) {
                                final d = _subDirs[idx];
                                return ListTile(
                                  dense: true,
                                  leading: const Icon(
                                    Icons.folder,
                                    color: AppTheme.accent,
                                  ),
                                  title: Text(p.basename(d.path)),
                                  trailing: const Icon(
                                    Icons.chevron_right,
                                    color: AppTheme.textSecondary,
                                  ),
                                  onTap: () => _loadDir(d.path),
                                );
                              },
                            ),
            ),

            const Divider(color: AppTheme.divider, height: 1),

            // Footer Actions
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('İptal'),
                  ),
                  const Spacer(),
                  FilledButton.icon(
                    onPressed: () => Navigator.pop(context, _currentPath),
                    icon: const Icon(Icons.check, size: 18),
                    label: const Text('Bu Klasörü Seç'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
