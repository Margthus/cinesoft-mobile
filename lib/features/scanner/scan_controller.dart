import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/database_provider.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/network/tmdb_client.dart';
import '../settings/settings_provider.dart';
import 'file_scanner_service.dart';
import 'metadata_sync_service.dart';

class ScanStatus {
  const ScanStatus({
    this.isBusy = false,
    this.stage = '',
    this.currentItem = '',
    this.completed = 0,
    this.total = 0,
    this.lastSummary,
  });

  final bool isBusy;
  final String stage;
  final String currentItem;
  final int completed;
  final int total;
  final String? lastSummary;

  double? get progress => total > 0 ? (completed / total).clamp(0.0, 1.0) : null;

  ScanStatus copyWith({
    bool? isBusy,
    String? stage,
    String? currentItem,
    int? completed,
    int? total,
    String? lastSummary,
  }) {
    return ScanStatus(
      isBusy: isBusy ?? this.isBusy,
      stage: stage ?? this.stage,
      currentItem: currentItem ?? this.currentItem,
      completed: completed ?? this.completed,
      total: total ?? this.total,
      lastSummary: lastSummary ?? this.lastSummary,
    );
  }
}

final fileScannerServiceProvider = Provider<FileScannerService>((ref) {
  return FileScannerService(
    ref.watch(appDatabaseProvider),
    ref.watch(imageCacheServiceProvider),
  );
});

final metadataSyncServiceProvider = Provider<MetadataSyncService>((ref) {
  return MetadataSyncService(
    db: ref.watch(appDatabaseProvider),
    tmdb: ref.watch(tmdbClientProvider),
    imageCache: ref.watch(imageCacheServiceProvider),
    getSettings: () => ref.read(settingsProvider),
  );
});

class ScanController extends Notifier<ScanStatus> {
  @override
  ScanStatus build() => const ScanStatus();

  Future<void> scanAndSync() async {
    if (state.isBusy) return;
    final s = AppStrings.of(ref.read(settingsProvider).language);

    state = ScanStatus(
      isBusy: true,
      stage: s.scanningFolders,
    );

    try {
      final scanner = ref.read(fileScannerServiceProvider);
      final scanResult = await scanner.scanWatchedFolders();

      state = ScanStatus(
        isBusy: true,
        stage: s.fetchingTmdb,
      );

      final sync = ref.read(metadataSyncServiceProvider);
      final syncResult = await sync.syncPendingItems(
        onProgress: (completed, total, title) {
          state = state.copyWith(
            isBusy: true,
            stage: s.downloadingTmdb(completed, total),
            currentItem: title,
            completed: completed,
            total: total,
          );
        },
      );

      // Re-download any cleared/missing artwork and ensure active language translations
      if (!syncResult.networkFailed) {
        await sync.restoreMissingArtwork(
          onProgress: (completed, total, title) {
            state = state.copyWith(
              isBusy: true,
              stage: s.downloadingTmdb(completed, total),
              currentItem: title,
              completed: completed,
              total: total,
            );
          },
        );

        final activeLang = ref.read(settingsProvider).language;
        await sync.syncMissingTranslationsForLanguage(
          activeLang,
          onProgress: (completed, total, title) {
            state = state.copyWith(
              isBusy: true,
              stage: s.syncingLanguage(completed, total),
              currentItem: title,
              completed: completed,
              total: total,
            );
          },
        );
      }

      final summary = syncResult.networkFailed
          ? s.offlineSummary(scanResult.totalFilesFound)
          : s.scanDoneSummary(
              scanResult.totalFilesFound,
              syncResult.matchedCount,
            );

      state = ScanStatus(
        isBusy: false,
        stage: '',
        lastSummary: summary,
      );
    } catch (e) {
      state = ScanStatus(
        isBusy: false,
        stage: '',
        lastSummary: '$e',
      );
    }
  }

  Future<void> syncLanguage(String langCode) async {
    if (state.isBusy) return;
    final s = AppStrings.of(langCode);

    state = ScanStatus(
      isBusy: true,
      stage: s.fetchingTmdb,
    );

    try {
      final sync = ref.read(metadataSyncServiceProvider);
      await sync.syncMissingTranslationsForLanguage(
        langCode,
        onProgress: (completed, total, title) {
          state = state.copyWith(
            isBusy: true,
            stage: s.syncingLanguage(completed, total),
            currentItem: title,
            completed: completed,
            total: total,
          );
        },
      );
      state = const ScanStatus(isBusy: false);
    } catch (_) {
      state = const ScanStatus(isBusy: false);
    }
  }
}

final scanControllerProvider =
    NotifierProvider<ScanController, ScanStatus>(ScanController.new);
