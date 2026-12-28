import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../../core/database/database_provider.dart';
import '../../core/network/tmdb_client.dart';
import '../../core/storage/permission_service.dart';
import '../scanner/scan_controller.dart';
import '../settings/settings_provider.dart';
import 'bridge_models.dart';
import 'bridge_service.dart';

class BridgeState {
  const BridgeState({
    this.pairedPc,
    this.discoveredPcs = const [],
    this.isDiscovering = false,
    this.isLoadingLibrary = false,
    this.libraryItems = const [],
    this.transfers = const [],
    this.error,
  });

  final PairedPcConfig? pairedPc;
  final List<DiscoveredPc> discoveredPcs;
  final bool isDiscovering;
  final bool isLoadingLibrary;
  final List<BridgeLibraryItem> libraryItems;
  final List<BridgeTransferTask> transfers;
  final String? error;

  BridgeState copyWith({
    PairedPcConfig? pairedPc,
    bool clearPairedPc = false,
    List<DiscoveredPc>? discoveredPcs,
    bool? isDiscovering,
    bool? isLoadingLibrary,
    List<BridgeLibraryItem>? libraryItems,
    List<BridgeTransferTask>? transfers,
    String? error,
    bool clearError = false,
  }) {
    return BridgeState(
      pairedPc: clearPairedPc ? null : (pairedPc ?? this.pairedPc),
      discoveredPcs: discoveredPcs ?? this.discoveredPcs,
      isDiscovering: isDiscovering ?? this.isDiscovering,
      isLoadingLibrary: isLoadingLibrary ?? this.isLoadingLibrary,
      libraryItems: libraryItems ?? this.libraryItems,
      transfers: transfers ?? this.transfers,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

final bridgeServiceProvider = Provider<BridgeService>((ref) {
  return BridgeService(ref.watch(dioProvider));
});

class BridgeController extends Notifier<BridgeState> {
  static const _kPcName = 'bridge.pcName';
  static const _kPcIp = 'bridge.pcIp';
  static const _kPcPort = 'bridge.pcPort';
  static const _kPcToken = 'bridge.pcToken';

  Timer? _pushPollTimer;
  final Set<String> _handledPushIds = {};
  bool _isDownloadingQueue = false;

  @override
  BridgeState build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final ip = prefs.getString(_kPcIp);
    final token = prefs.getString(_kPcToken);
    final port = prefs.getInt(_kPcPort) ?? 48290;
    final pcName = prefs.getString(_kPcName) ?? 'Cinesoft PC';

    PairedPcConfig? paired;
    if (ip != null && ip.isNotEmpty && token != null && token.isNotEmpty) {
      paired = PairedPcConfig(pcName: pcName, ip: ip, port: port, token: token);
    }

    ref.onDispose(() {
      _pushPollTimer?.cancel();
    });

    if (paired != null) {
      Future.microtask(() {
        _startPushPolling();
        refreshPcLibrary();
      });
    }

    return BridgeState(pairedPc: paired);
  }

  void _startPushPolling() {
    _pushPollTimer?.cancel();
    _pushPollTimer = Timer.periodic(
      const Duration(seconds: 4),
      (_) => _pollPushQueue(),
    );
  }

  Future<void> _pollPushQueue() async {
    final pc = state.pairedPc;
    if (pc == null) return;
    try {
      final jobs = await ref.read(bridgeServiceProvider).fetchPushQueue(pc);
      for (final job in jobs) {
        if (!_handledPushIds.add(job.pushId)) continue;
        await ref.read(bridgeServiceProvider).ackPushJob(pc, job.pushId);
        await enqueueFiles(
          title: job.title,
          mediaType: job.mediaType,
          files: job.files,
        );
      }
    } catch (_) {
      // PC might be offline; ignore silently during background poll.
    }
  }

  Future<void> discover() async {
    if (state.isDiscovering) return;
    state = state.copyWith(isDiscovering: true, clearError: true);
    try {
      final pcs = await ref.read(bridgeServiceProvider).discoverPcs();
      state = state.copyWith(isDiscovering: false, discoveredPcs: pcs);
    } catch (e) {
      state = state.copyWith(isDiscovering: false, error: '$e');
    }
  }

  Future<bool> pairWithPc({
    required String ip,
    required int port,
    required String pin,
  }) async {
    state = state.copyWith(clearError: true);
    try {
      final paired = await ref.read(bridgeServiceProvider).pair(
            ip: ip.trim(),
            port: port,
            pin: pin.trim(),
          );
      final prefs = ref.read(sharedPreferencesProvider);
      await prefs.setString(_kPcName, paired.pcName);
      await prefs.setString(_kPcIp, paired.ip);
      await prefs.setInt(_kPcPort, paired.port);
      await prefs.setString(_kPcToken, paired.token);

      state = state.copyWith(pairedPc: paired, clearError: true);
      _startPushPolling();
      await refreshPcLibrary();
      return true;
    } catch (e) {
      state = state.copyWith(error: '$e');
      return false;
    }
  }

  Future<void> disconnect() async {
    _pushPollTimer?.cancel();
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.remove(_kPcName);
    await prefs.remove(_kPcIp);
    await prefs.remove(_kPcPort);
    await prefs.remove(_kPcToken);
    state = const BridgeState();
  }

  Future<void> refreshPcLibrary() async {
    final pc = state.pairedPc;
    if (pc == null) return;
    state = state.copyWith(isLoadingLibrary: true, clearError: true);
    try {
      final items = await ref.read(bridgeServiceProvider).fetchLibrary(pc);
      state = state.copyWith(isLoadingLibrary: false, libraryItems: items);
    } catch (e) {
      state = state.copyWith(isLoadingLibrary: false, error: '$e');
    }
  }

  Future<String> _resolveTargetBaseDir() async {
    if (!await StoragePermissionService.hasStorageAccess()) {
      await StoragePermissionService.requestStorageAccess();
    }
    final db = ref.read(appDatabaseProvider);
    final folders = await db.getAllFolders();
    if (folders.isNotEmpty) {
      return folders.first.path;
    }
    const fallbackDir = '/storage/emulated/0/Download/Cinesoft';
    final d = Directory(fallbackDir);
    if (!await d.exists()) {
      await d.create(recursive: true);
    }
    await db.addFolder(fallbackDir);
    return fallbackDir;
  }

  Future<void> enqueueFiles({
    required String title,
    required String mediaType,
    required List<BridgeFileEntry> files,
  }) async {
    final pc = state.pairedPc;
    if (pc == null || files.isEmpty) return;

    final baseDir = await _resolveTargetBaseDir();
    final safeTitle = title
        .replaceAll(RegExp(r'[<>:"/\\|?*]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();

    final newTasks = <({
      BridgeTransferTask task,
      BridgeFileEntry file,
      String destDir,
    })>[];

    for (final f in files) {
      final destDir = (mediaType == 'tv' ||
              mediaType == 'series' ||
              f.season != null)
          ? p.join(
              baseDir,
              'Series',
              safeTitle.isEmpty ? 'Series' : safeTitle,
              'Season ${f.season ?? 1}',
            )
          : p.join(baseDir, 'Movies');

      final task = BridgeTransferTask(
        id: '${f.fileId}_${DateTime.now().millisecondsSinceEpoch}',
        title: title,
        fileName: f.fileName,
        totalBytes: f.size,
      );
      newTasks.add((task: task, file: f, destDir: destDir));
    }

    state = state.copyWith(
      transfers: [
        ...newTasks.map((e) => e.task),
        ...state.transfers,
      ],
    );

    _runDownloadLoop(pc, newTasks);
  }

  Future<void> _runDownloadLoop(
    PairedPcConfig pc,
    List<({BridgeTransferTask task, BridgeFileEntry file, String destDir})>
        batch,
  ) async {
    while (_isDownloadingQueue) {
      await Future<void>.delayed(const Duration(milliseconds: 300));
    }
    _isDownloadingQueue = true;
    var anyCompleted = false;

    try {
      final svc = ref.read(bridgeServiceProvider);
      for (final entry in batch) {
        _updateTask(
          entry.task.id,
          (t) => t.copyWith(status: BridgeTransferStatus.downloading),
        );

        try {
          final destPath = p.join(entry.destDir, entry.file.fileName);
          await svc.downloadFile(
            pc: pc,
            fileId: entry.file.fileId,
            destPath: destPath,
            onProgress: (received, total, speed) {
              _updateTask(
                entry.task.id,
                (t) => t.copyWith(
                  receivedBytes: received,
                  totalBytes: total > 0 ? total : t.totalBytes,
                  bytesPerSec: speed,
                ),
              );
            },
          );

          // Also download any sibling subtitles (.srt/.ass/.vtt)
          for (final sub in entry.file.subtitles) {
            try {
              await svc.downloadFile(
                pc: pc,
                fileId: sub.fileId,
                destPath: p.join(entry.destDir, sub.fileName),
                onProgress: (_, _, _) {},
              );
            } catch (_) {}
          }

          _updateTask(
            entry.task.id,
            (t) => t.copyWith(
              receivedBytes: t.totalBytes,
              status: BridgeTransferStatus.completed,
            ),
          );
          anyCompleted = true;
        } catch (e) {
          _updateTask(
            entry.task.id,
            (t) => t.copyWith(
              status: BridgeTransferStatus.failed,
              error: '$e',
            ),
          );
        }
      }
    } finally {
      _isDownloadingQueue = false;
    }

    if (anyCompleted) {
      await ref.read(scanControllerProvider.notifier).scanAndSync();
    }
  }

  void _updateTask(
    String id,
    BridgeTransferTask Function(BridgeTransferTask) transform,
  ) {
    final updated = [
      for (final t in state.transfers)
        if (t.id == id) transform(t) else t,
    ];
    state = state.copyWith(transfers: updated);
  }
}

final bridgeControllerProvider =
    NotifierProvider<BridgeController, BridgeState>(BridgeController.new);
