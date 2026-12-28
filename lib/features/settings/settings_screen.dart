import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/database/database_provider.dart';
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

  Future<bool> _ensurePermission() async {
    if (await StoragePermissionService.hasStorageAccess()) return true;
    final granted = await StoragePermissionService.requestStorageAccess();
    if (!granted && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            'Dosya erişimi gerekli. Ayarlardan "Tüm dosyalara erişim" iznini açın.',
          ),
          action: SnackBarAction(
            label: 'Ayarlar',
            onPressed: StoragePermissionService.openSettings,
          ),
        ),
      );
    }
    return granted;
  }

  Future<void> _pickAndAddFolder() async {
    if (!await _ensurePermission()) return;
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
          SnackBar(content: Text('Klasör eklendi ve taranıyor: $path')),
        );
      }
    }
  }

  Future<void> _addManualFolderDialog() async {
    if (!await _ensurePermission()) return;
    if (!mounted) return;

    final controller = TextEditingController(text: '/storage/emulated/0/Movies');
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surface,
        title: const Text('Klasör Yolu Ekle'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: '/storage/emulated/0/Movies',
            labelText: 'Klasör yolu',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('İptal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: const Text('Ekle'),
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
                  ? 'Klasör eklendi ve taranıyor: $result'
                  : 'Klasör eklendi (henüz diskte bulunamadı): $result',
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
    final db = ref.watch(appDatabaseProvider);
    final scanStatus = ref.watch(scanControllerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Ayarlar')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // 1. Watched Folders
          _SectionCard(
            title: 'Taranan Klasörler',
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'Elle yol ekle',
                  icon: const Icon(Icons.edit_note),
                  onPressed: _addManualFolderDialog,
                ),
                FilledButton.icon(
                  onPressed: _pickAndAddFolder,
                  icon: const Icon(Icons.create_new_folder, size: 18),
                  label: const Text('Ekle'),
                ),
              ],
            ),
            child: StreamBuilder(
              stream: db.watchFolders(),
              builder: (context, snapshot) {
                final folders = snapshot.data ?? [];
                if (folders.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      'Henüz klasör eklenmedi. Film/dizi klasörlerinizi ekleyin.',
                      style: TextStyle(color: AppTheme.textSecondary),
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
                          onPressed: () => db.removeFolder(f.id),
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
                              : 'Kütüphaneyi Şimdi Tara',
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
            title: 'Görünüm',
            child: SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Kaldığın Yerden Devam Et'),
              subtitle: const Text(
                'Ana sayfada yarım kalan içerikler şeridini göster.',
                style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
              ),
              value: settings.showContinueWatching,
              onChanged: (val) => ref
                  .read(settingsProvider.notifier)
                  .setShowContinueWatching(val),
            ),
          ),
          const SizedBox(height: 16),

          // 3. Language Settings
          _SectionCard(
            title: 'Metadata Dili',
            child: Column(
              children: [
                DropdownButtonFormField<String>(
                  initialValue: settings.language,
                  decoration: const InputDecoration(labelText: 'Varsayılan Dil'),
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
                      ref.read(settingsProvider.notifier).setLanguage(val);
                    }
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: settings.fallbackLanguage,
                  decoration: const InputDecoration(
                    labelText: 'Yedek (Fallback) Dil',
                  ),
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
            title: 'Çevrimdışı Görsel Önbelleği',
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.image_outlined, color: AppTheme.accent),
              title: Text('Kullanılan Alan: ${_formatBytes(_cacheBytes)}'),
              subtitle: const Text(
                'Posterler, backdrop ve oyuncu fotoğrafları çevrimdışı açılış için yerel saklanır.',
                style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
              ),
              trailing: TextButton(
                onPressed: () async {
                  await ref.read(imageCacheServiceProvider).clearAllCache();
                  await _refreshCacheSize();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Görsel önbelleği temizlendi.'),
                      ),
                    );
                  }
                },
                child: const Text(
                  'Temizle',
                  style: TextStyle(color: AppTheme.danger),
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
