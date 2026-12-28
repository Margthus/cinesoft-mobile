import 'dart:async';
import 'dart:collection';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:permission_handler/permission_handler.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../core/database/database_provider.dart';
import '../../core/l10n/app_strings.dart';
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

class _QueuedDownload {
  _QueuedDownload({
    required this.taskId,
    required this.file,
    required this.destDir,
  });

  final String taskId;
  final BridgeFileEntry file;
  final String destDir;
}

final bridgeServiceProvider = Provider<BridgeService>((ref) {
  return BridgeService(ref.watch(dioProvider));
});

class BridgeController extends Notifier<BridgeState> {
  static const _transferChannel = MethodChannel('com.raf.raf/brightness');
  static const _kPcName = 'bridge.pcName';
  static const _kPcIp = 'bridge.pcIp';
  static const _kPcPort = 'bridge.pcPort';
  static const _kPcToken = 'bridge.pcToken';

  Timer? _pushPollTimer;
  final Set<String> _handledPushIds = {};
  final Queue<_QueuedDownload> _pendingQueue = Queue();
  final Map<String, _QueuedDownload> _jobMetaById = {};
  final Map<String, CancelToken> _cancelTokens = {};
  bool _isWorkerRunning = false;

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
      _setHighPerfLock(false);
    });

    if (paired != null) {
      Future.microtask(() {
        _startPushPolling();
        refreshPcLibrary();
      });
    }

    return BridgeState(pairedPc: paired);
  }

  Future<void> _setHighPerfLock(bool active) async {
    try {
      await _transferChannel.invokeMethod<void>(
        'setTransferLock',
        {'active': active},
      );
      if (active) {
        await WakelockPlus.enable();
      } else {
        await WakelockPlus.disable();
      }
    } catch (_) {}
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
    } catch (_) {}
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
    final pc = state.pairedPc;
    _pushPollTimer?.cancel();
    for (final ct in _cancelTokens.values) {
      ct.cancel('cancelled');
    }
    _cancelTokens.clear();
    _pendingQueue.clear();
    _jobMetaById.clear();
    await _setHighPerfLock(false);

    if (pc != null) {
      await ref.read(bridgeServiceProvider).unpair(pc);
    }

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

    final newTasks = <BridgeTransferTask>[];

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

      final id = '${f.fileId}_${DateTime.now().microsecondsSinceEpoch}';
      final task = BridgeTransferTask(
        id: id,
        title: title,
        fileName: f.fileName,
        totalBytes: f.size,
      );
      final job = _QueuedDownload(taskId: id, file: f, destDir: destDir);
      _jobMetaById[id] = job;
      _pendingQueue.add(job);
      newTasks.add(task);
    }

    state = state.copyWith(
      transfers: [...newTasks, ...state.transfers],
    );

    _pumpWorker();
  }

  void pauseTransfer(String taskId) {
    final ct = _cancelTokens[taskId];
    if (ct != null && !ct.isCancelled) {
      ct.cancel('paused');
    } else {
      // Remove from pending queue if not started yet
      _pendingQueue.removeWhere((j) => j.taskId == taskId);
      _updateTask(
        taskId,
        (t) => t.copyWith(
          status: BridgeTransferStatus.paused,
          bytesPerSec: 0,
        ),
      );
    }
  }

  void resumeTransfer(String taskId) {
    final meta = _jobMetaById[taskId];
    if (meta == null) return;
    _updateTask(
      taskId,
      (t) => t.copyWith(
        status: BridgeTransferStatus.queued,
        clearError: true,
      ),
    );
    _pendingQueue.add(meta);
    _pumpWorker();
  }

  Future<void> cancelTransfer(String taskId) async {
    final ct = _cancelTokens[taskId];
    if (ct != null && !ct.isCancelled) {
      ct.cancel('cancelled');
    }
    _pendingQueue.removeWhere((j) => j.taskId == taskId);
    final meta = _jobMetaById.remove(taskId);
    if (meta != null) {
      try {
        final partFile = File('${p.join(meta.destDir, meta.file.fileName)}.part');
        if (await partFile.exists()) await partFile.delete();
      } catch (_) {}
    }
    dismissTransfer(taskId);
  }

  void dismissTransfer(String taskId) {
    _jobMetaById.remove(taskId);
    state = state.copyWith(
      transfers: state.transfers.where((t) => t.id != taskId).toList(),
    );
  }

  Future<void> _pumpWorker() async {
    if (_isWorkerRunning) return;
    final pc = state.pairedPc;
    if (pc == null || _pendingQueue.isEmpty) return;

    _isWorkerRunning = true;
    // Request Android 13+ notification permission once so transfer progress shows in status bar
    try {
      if (Platform.isAndroid && !await Permission.notification.isGranted) {
        await Permission.notification.request();
      }
    } catch (_) {}

    await _setHighPerfLock(true);
    final s = AppStrings.of(ref.read(settingsProvider).language);
    try {
      await _transferChannel.invokeMethod<void>('startTransferService', {
        'title': s.transfers,
        'subtitle': s.transferQueued,
      });
    } catch (_) {}

    var anyCompleted = false;
    var lastNotifMs = 0;

    try {
      final svc = ref.read(bridgeServiceProvider);
      while (_pendingQueue.isNotEmpty) {
        final currentPc = state.pairedPc;
        if (currentPc == null) break;

        final job = _pendingQueue.removeFirst();
        final ct = CancelToken();
        _cancelTokens[job.taskId] = ct;

        _updateTask(
          job.taskId,
          (t) => t.copyWith(
            status: BridgeTransferStatus.downloading,
            clearError: true,
          ),
        );

        try {
          final destPath = p.join(job.destDir, job.file.fileName);
          await svc.downloadFile(
            pc: currentPc,
            fileId: job.file.fileId,
            destPath: destPath,
            cancelToken: ct,
            onProgress: (received, total, speed) {
              _updateTask(
                job.taskId,
                (t) => t.copyWith(
                  receivedBytes: received,
                  totalBytes: total > 0 ? total : t.totalBytes,
                  bytesPerSec: speed,
                ),
              );

              final nowMs = DateTime.now().millisecondsSinceEpoch;
              if (nowMs - lastNotifMs >= 600) {
                lastNotifMs = nowMs;
                final pct = total > 0
                    ? ((received / total) * 100).round().clamp(0, 100)
                    : 0;
                final mbps = (speed / (1024 * 1024)).toStringAsFixed(1);
                _transferChannel.invokeMethod<void>(
                  'updateTransferNotification',
                  {
                    'title': job.file.fileName,
                    'subtitle': '$pct% • $mbps MB/s',
                    'progress': pct,
                  },
                ).catchError((_) {});
              }
            },
          );

          // Download sibling subtitles (.srt/.ass/.vtt)
          for (final sub in job.file.subtitles) {
            try {
              await svc.downloadFile(
                pc: currentPc,
                fileId: sub.fileId,
                destPath: p.join(job.destDir, sub.fileName),
                onProgress: (_, _, _) {},
              );
            } catch (_) {}
          }

          _updateTask(
            job.taskId,
            (t) => t.copyWith(
              receivedBytes: t.totalBytes,
              bytesPerSec: 0,
              status: BridgeTransferStatus.completed,
            ),
          );
          _jobMetaById.remove(job.taskId);
          anyCompleted = true;
        } on DioException catch (e) {
          if (e.type == DioExceptionType.cancel) {
            final reason = e.error?.toString();
            if (reason == 'paused') {
              _updateTask(
                job.taskId,
                (t) => t.copyWith(
                  status: BridgeTransferStatus.paused,
                  bytesPerSec: 0,
                ),
              );
            }
            // If 'cancelled', task was already removed by cancelTransfer()
          } else {
            _updateTask(
              job.taskId,
              (t) => t.copyWith(
                status: BridgeTransferStatus.failed,
                bytesPerSec: 0,
                error: e.message ?? '$e',
              ),
            );
          }
        } catch (e) {
          _updateTask(
            job.taskId,
            (t) => t.copyWith(
              status: BridgeTransferStatus.failed,
              bytesPerSec: 0,
              error: '$e',
            ),
          );
        } finally {
          _cancelTokens.remove(job.taskId);
        }
      }
    } finally {
      _isWorkerRunning = false;
      await _setHighPerfLock(false);
      try {
        await _transferChannel.invokeMethod<void>('stopTransferService', {
          'completedTitle': anyCompleted ? s.transferDone : null,
        });
      } catch (_) {}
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
