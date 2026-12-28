import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/database_provider.dart';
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

    state = const ScanStatus(
      isBusy: true,
      stage: 'Klasörler taranıyor...',
    );

    try {
      final scanner = ref.read(fileScannerServiceProvider);
      final scanResult = await scanner.scanWatchedFolders();

      state = ScanStatus(
        isBusy: true,
        stage: 'TMDB verileri çekiliyor...',
        lastSummary:
            '${scanResult.totalFilesFound} video bulundu (${scanResult.newMoviesAdded} yeni film, ${scanResult.newSeriesAdded} yeni dizi)',
      );

      final sync = ref.read(metadataSyncServiceProvider);
      final syncResult = await sync.syncPendingItems(
        onProgress: (completed, total, title) {
          state = state.copyWith(
            isBusy: true,
            stage: 'TMDB indiriliyor ($completed/$total)',
            currentItem: title,
            completed: completed,
            total: total,
          );
        },
      );

      final summary = syncResult.networkFailed
          ? 'Çevrimdışı: ${scanResult.totalFilesFound} dosya tarandı. ${syncResult.errorMessage ?? ''}'
          : 'Tarama tamamlandı: ${scanResult.totalFilesFound} dosya, ${syncResult.matchedCount} yeni eşleşme.';

      state = ScanStatus(
        isBusy: false,
        stage: '',
        lastSummary: summary,
      );
    } catch (e) {
      state = ScanStatus(
        isBusy: false,
        stage: '',
        lastSummary: 'Tarama hatası: $e',
      );
    }
  }
}

final scanControllerProvider =
    NotifierProvider<ScanController, ScanStatus>(ScanController.new);
