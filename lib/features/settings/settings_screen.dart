import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/database/database_provider.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/network/tmdb_client.dart';
import '../../core/storage/permission_service.dart';
import '../../core/theme/app_theme.dart';
import '../scanner/scan_controller.dart';
import 'folder_browser_dialog.dart';
import 'settings_provider.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  int _cacheBytes = 0;

  @override
  void initState() {
    super.initState();
    _refreshCacheSize();
  }

  Future<void> _refreshCacheSize() async {
    final bytes = await ref.read(imageCacheServiceProvider).getCacheSizeBytes();
    if (!mounted) return;
    setState(() => _cacheBytes = bytes);
  }

  Future<bool> _ensurePermission(AppStrings s) async {
    if (await StoragePermissionService.hasStorageAccess()) return true;
    final granted = await StoragePermissionService.requestStorageAccess();
    if (!granted && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(s.permissionNeeded),
          action: SnackBarAction(
            label: s.navSettings,
            onPressed: StoragePermissionService.openSettings,
          ),
        ),
      );
    }
    return granted;
  }

  Future<void> _pickAndAddFolder(AppStrings s) async {
    if (!await _ensurePermission(s)) return;
    if (!mounted) return;
    final path = await showDialog<String>(
      context: context,
      builder: (_) => const FolderBrowserDialog(),
    );
    if (path != null && path.isNotEmpty) {
      await ref.read(appDatabaseProvider).addFolder(path);
      ref.read(scanControllerProvider.notifier).scanAndSync();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(s.folderAddedScanning(path))),
        );
      }
    }
  }

  Future<void> _addManualFolderDialog(AppStrings s) async {
    if (!await _ensurePermission(s)) return;
    if (!mounted) return;

    final controller = TextEditingController(text: '/storage/emulated/0/Movies');
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surface,
        title: Text(s.addFolderPathTitle),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(
            hintText: '/storage/emulated/0/Movies',
            labelText: s.folderPathLabel,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(s.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: Text(s.add),
          ),
        ],
      ),
    );
    controller.dispose();

    if (result != null && result.isNotEmpty) {
      final exists = await Directory(result).exists();
      await ref.read(appDatabaseProvider).addFolder(result);
      ref.read(scanControllerProvider.notifier).scanAndSync();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              exists
                  ? s.folderAddedScanning(result)
                  : s.folderAddedNotFound(result),
            ),
          ),
        );
      }
    }
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final s = AppStrings.of(settings.language);
    final db = ref.watch(appDatabaseProvider);
    final scanStatus = ref.watch(scanControllerProvider);

    return Scaffold(
      appBar: AppBar(title: Text(s.navSettings)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // 1. Watched Folders
          _SectionCard(
            title: s.watchedFolders,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: s.addManualPathTooltip,
                  icon: const Icon(Icons.edit_note),
                  onPressed: () => _addManualFolderDialog(s),
                ),
                FilledButton.icon(
                  onPressed: () => _pickAndAddFolder(s),
                  icon: const Icon(Icons.create_new_folder, size: 18),
                  label: Text(s.add),
                ),
              ],
            ),
            child: StreamBuilder(
              stream: db.watchFolders(),
              builder: (context, snapshot) {
                final folders = snapshot.data ?? [];
                if (folders.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      s.noFoldersYet,
                      style: const TextStyle(color: AppTheme.textSecondary),
                    ),
                  );
                }
                return Column(
                  children: [
                    for (final f in folders)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(
                          Icons.folder,
                          color: AppTheme.accent,
                        ),
                        title: Text(
                          f.path,
                          style: const TextStyle(fontSize: 13),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: IconButton(
                          icon: const Icon(
                            Icons.delete_outline,
                            color: AppTheme.danger,
                          ),
                          onPressed: () async {
                            await db.removeFolder(f.id);
                            ref
                                .read(scanControllerProvider.notifier)
                                .scanAndSync();
                          },
                        ),
                      ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: scanStatus.isBusy
                            ? null
                            : () => ref
                                .read(scanControllerProvider.notifier)
                                .scanAndSync(),
                        icon: scanStatus.isBusy
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Icon(Icons.sync),
                        label: Text(
                          scanStatus.isBusy
                              ? scanStatus.stage
                              : s.scanLibraryNow,
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 16),

          // 2. Appearance
          _SectionCard(
            title: s.appearance,
            child: SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(s.continueWatching),
              subtitle: Text(
                s.continueWatchingDesc,
                style: const TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 12,
                ),
              ),
              value: settings.showContinueWatching,
              onChanged: (val) => ref
                  .read(settingsProvider.notifier)
                  .setShowContinueWatching(val),
            ),
          ),
          const SizedBox(height: 16),

          // 3. Language Settings (5 languages + auto TMDB translation sync)
          _SectionCard(
            title: s.languageSection,
            child: Column(
              children: [
                DropdownButtonFormField<String>(
                  initialValue: settings.language,
                  decoration: InputDecoration(labelText: s.appAndMetadataLang),
                  items: AppConstants.supportedLanguages.entries
                      .map(
                        (e) => DropdownMenuItem(
                          value: e.key,
                          child: Text('${e.value} (${e.key})'),
                        ),
                      )
                      .toList(),
                  onChanged: (val) async {
                    if (val != null && val != settings.language) {
                      await ref
                          .read(settingsProvider.notifier)
                          .setLanguage(val);
                      ref
                          .read(scanControllerProvider.notifier)
                          .syncLanguage(val);
                    }
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: settings.fallbackLanguage,
                  decoration: InputDecoration(labelText: s.fallbackLang),
                  items: AppConstants.supportedLanguages.entries
                      .map(
                        (e) => DropdownMenuItem(
                          value: e.key,
                          child: Text('${e.value} (${e.key})'),
                        ),
                      )
                      .toList(),
                  onChanged: (val) {
                    if (val != null) {
                      ref
                          .read(settingsProvider.notifier)
                          .setFallbackLanguage(val);
                    }
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // 4. Image Cache Management
          _SectionCard(
            title: s.offlineImageCache,
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.image_outlined, color: AppTheme.accent),
              title: Text(s.usedSpace(_formatBytes(_cacheBytes))),
              subtitle: Text(
                s.offlineImageCacheDesc,
                style: const TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 12,
                ),
              ),
              trailing: TextButton(
                onPressed: () async {
                  await ref.read(imageCacheServiceProvider).clearAllCache();
                  await ref.read(appDatabaseProvider).clearAllImagePaths();
                  await _refreshCacheSize();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(s.cacheCleared)),
                    );
                  }
                },
                child: Text(
                  s.clear,
                  style: const TextStyle(color: AppTheme.danger),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.child,
    this.trailing,
  });

  final String title;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ),
              ?trailing,
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}
