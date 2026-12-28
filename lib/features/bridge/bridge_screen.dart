import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../settings/settings_provider.dart';
import 'bridge_models.dart';
import 'bridge_provider.dart';

class BridgeScreen extends ConsumerStatefulWidget {
  const BridgeScreen({super.key});

  @override
  ConsumerState<BridgeScreen> createState() => _BridgeScreenState();
}

class _BridgeScreenState extends ConsumerState<BridgeScreen> {
  final _ipController = TextEditingController();
  final _portController = TextEditingController(text: '48290');
  final _pinController = TextEditingController();
  bool _pairing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final st = ref.read(bridgeControllerProvider);
      if (st.pairedPc == null) {
        ref.read(bridgeControllerProvider.notifier).discover();
      }
    });
  }

  @override
  void dispose() {
    _ipController.dispose();
    _portController.dispose();
    _pinController.dispose();
    super.dispose();
  }

  Future<void> _pairDialog(DiscoveredPc pc, AppStrings s) async {
    final pinCtrl = TextEditingController();
    final focusNode = FocusNode();
    final pin = await showGeneralDialog<String>(
      context: context,
      barrierDismissible: true,
      barrierLabel: s.cancel,
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 140),
      pageBuilder: (ctx, _, _) {
        Future<void>.delayed(const Duration(milliseconds: 180), () {
          if (ctx.mounted && focusNode.canRequestFocus) {
            focusNode.requestFocus();
          }
        });
        return SafeArea(
          child: Align(
            alignment: const Alignment(0, -0.45),
            child: Material(
              color: AppTheme.surface,
              borderRadius: BorderRadius.circular(18),
              elevation: 8,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 380),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 14),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${pc.pcName} (${pc.ip})',
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: pinCtrl,
                        focusNode: focusNode,
                        keyboardType: TextInputType.number,
                        maxLength: 6,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (v) => Navigator.pop(ctx, v.trim()),
                        decoration: InputDecoration(labelText: s.pinLabel),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            child: Text(s.cancel),
                          ),
                          const SizedBox(width: 8),
                          FilledButton(
                            onPressed: () =>
                                Navigator.pop(ctx, pinCtrl.text.trim()),
                            child: Text(s.connect),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
      transitionBuilder: (_, anim, _, child) =>
          FadeTransition(opacity: anim, child: child),
    );
    Future<void>.delayed(const Duration(milliseconds: 300), () {
      pinCtrl.dispose();
      focusNode.dispose();
    });

    if (pin != null && pin.isNotEmpty) {
      setState(() => _pairing = true);
      await ref.read(bridgeControllerProvider.notifier).pairWithPc(
            ip: pc.ip,
            port: pc.port,
            pin: pin,
          );
      if (mounted) setState(() => _pairing = false);
    }
  }

  Future<void> _connectManual() async {
    final ip = _ipController.text.trim();
    final port = int.tryParse(_portController.text.trim()) ?? 48290;
    final pin = _pinController.text.trim();
    if (ip.isEmpty || pin.isEmpty) return;

    setState(() => _pairing = true);
    await ref.read(bridgeControllerProvider.notifier).pairWithPc(
          ip: ip,
          port: port,
          pin: pin,
        );
    if (mounted) setState(() => _pairing = false);
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(0)} KB';
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(ref.watch(settingsProvider).language);
    final bridge = ref.watch(bridgeControllerProvider);
    final pc = bridge.pairedPc;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        title: Text(s.navPcBridge),
        actions: [
          if (pc != null) ...[
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: () =>
                  ref.read(bridgeControllerProvider.notifier).refreshPcLibrary(),
            ),
            IconButton(
              tooltip: s.disconnect,
              icon: const Icon(Icons.link_off, color: AppTheme.danger),
              onPressed: () =>
                  ref.read(bridgeControllerProvider.notifier).disconnect(),
            ),
          ],
        ],
      ),
      body: pc == null
          ? _buildPairView(bridge, s)
          : _buildConnectedView(bridge, pc, s),
    );
  }

  Widget _buildPairView(BridgeState bridge, AppStrings s) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 280),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      children: [
        Container(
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
                  const Icon(Icons.devices_rounded, color: AppTheme.accent),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      s.navPcBridge,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                s.bridgeSubtitle,
                style: const TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: bridge.isDiscovering
                      ? null
                      : () =>
                          ref.read(bridgeControllerProvider.notifier).discover(),
                  icon: bridge.isDiscovering
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.wifi_find),
                  label: Text(
                    bridge.isDiscovering ? s.scanningForPc : s.scanForPc,
                  ),
                ),
              ),
              if (bridge.discoveredPcs.isNotEmpty) ...[
                const SizedBox(height: 14),
                for (final d in bridge.discoveredPcs)
                  Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: const Icon(
                        Icons.computer,
                        color: AppTheme.accent,
                      ),
                      title: Text(
                        d.pcName,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text('${d.ip}:${d.port}'),
                      trailing: FilledButton(
                        onPressed: _pairing ? null : () => _pairDialog(d, s),
                        child: Text(s.connect),
                      ),
                    ),
                  ),
              ] else if (!bridge.isDiscovering) ...[
                const SizedBox(height: 12),
                Text(
                  s.noPcFound,
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Manual IP + PIN Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppTheme.divider),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                s.manualConnect,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: TextField(
                      controller: _ipController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(labelText: s.ipAddressLabel),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 1,
                    child: TextField(
                      controller: _portController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Port'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _pinController,
                keyboardType: TextInputType.number,
                maxLength: 6,
                decoration: InputDecoration(labelText: s.pinLabel),
              ),
              if (bridge.error != null) ...[
                const SizedBox(height: 6),
                Text(
                  bridge.error!,
                  style: const TextStyle(color: AppTheme.danger, fontSize: 12),
                ),
              ],
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _pairing ? null : _connectManual,
                  child: _pairing
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(s.connect),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildConnectedView(
    BridgeState bridge,
    PairedPcConfig pc,
    AppStrings s,
  ) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Connected PC Status Bar
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppTheme.accent.withValues(alpha: 0.4)),
          ),
          child: Row(
            children: [
              const Icon(Icons.computer, color: AppTheme.accent),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      pc.pcName,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                    Text(
                      '${pc.ip}:${pc.port}',
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.accentSoft,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  s.connected,
                  style: const TextStyle(
                    color: AppTheme.accent,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),

        if (bridge.error != null) ...[
          const SizedBox(height: 10),
          Text(
            bridge.error!,
            style: const TextStyle(color: AppTheme.danger, fontSize: 12),
          ),
        ],

        // Active / Recent Transfers
        if (bridge.transfers.isNotEmpty) ...[
          const SizedBox(height: 18),
          Text(
            s.transfers,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          for (final t in bridge.transfers.take(10))
            _TransferCard(
              task: t,
              strings: s,
              onPause: () => ref
                  .read(bridgeControllerProvider.notifier)
                  .pauseTransfer(t.id),
              onResume: () => ref
                  .read(bridgeControllerProvider.notifier)
                  .resumeTransfer(t.id),
              onCancel: () => ref
                  .read(bridgeControllerProvider.notifier)
                  .cancelTransfer(t.id),
              onDismiss: () => ref
                  .read(bridgeControllerProvider.notifier)
                  .dismissTransfer(t.id),
            ),
        ],

        // PC Library List
        const SizedBox(height: 18),
        Text(
          s.pcLibrary,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        if (bridge.isLoadingLibrary)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: CircularProgressIndicator(),
            ),
          )
        else if (bridge.libraryItems.isEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                s.pcLibraryEmpty,
                style: const TextStyle(color: AppTheme.textSecondary),
              ),
            ),
          )
        else
          for (final item in bridge.libraryItems)
            Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                contentPadding: const EdgeInsets.all(10),
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: item.posterUrl != null && item.posterUrl!.isNotEmpty
                      ? Image.network(
                          item.posterUrl!,
                          width: 48,
                          height: 70,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => _thumbFallback(),
                        )
                      : _thumbFallback(),
                ),
                title: Text(
                  item.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  '${item.files.length} dosya • ${_formatBytes(item.totalSize)}',
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 12,
                  ),
                ),
                trailing: FilledButton.icon(
                  onPressed: () {
                    ref.read(bridgeControllerProvider.notifier).enqueueFiles(
                          title: item.title,
                          mediaType: item.mediaType,
                          files: item.files,
                        );
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(s.downloadStarted)),
                    );
                  },
                  icon: const Icon(Icons.download_rounded, size: 18),
                  label: Text(s.downloadToDevice),
                ),
              ),
            ),
      ],
    );
  }

  Widget _thumbFallback() {
    return Container(
      width: 48,
      height: 70,
      color: AppTheme.surfaceElevated,
      child: const Icon(Icons.movie_outlined, color: AppTheme.textSecondary),
    );
  }
}

class _TransferCard extends StatelessWidget {
  const _TransferCard({
    required this.task,
    required this.strings,
    required this.onPause,
    required this.onResume,
    required this.onCancel,
    required this.onDismiss,
  });

  final BridgeTransferTask task;
  final AppStrings strings;
  final VoidCallback onPause;
  final VoidCallback onResume;
  final VoidCallback onCancel;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    // Completed state: no progress bar, just clean completion banner + close button
    if (task.status == BridgeTransferStatus.completed) {
      return Card(
        margin: const EdgeInsets.only(bottom: 8),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
          child: Row(
            children: [
              const Icon(
                Icons.check_circle_rounded,
                color: AppTheme.success,
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.fileName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                    Text(
                      strings.transferDone,
                      style: const TextStyle(
                        color: AppTheme.success,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(
                  Icons.close,
                  size: 18,
                  color: AppTheme.textSecondary,
                ),
                onPressed: onDismiss,
              ),
            ],
          ),
        ),
      );
    }

    final isDownloading = task.status == BridgeTransferStatus.downloading;
    final isPaused = task.status == BridgeTransferStatus.paused;
    final isFailed = task.status == BridgeTransferStatus.failed;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 6, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        task.fileName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 2),
                      if (isDownloading)
                        Text(
                          '${(task.progress * 100).round()}% • ${(task.bytesPerSec / (1024 * 1024)).toStringAsFixed(1)} MB/s',
                          style: const TextStyle(
                            color: AppTheme.accent,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        )
                      else if (isPaused)
                        Text(
                          '${strings.transferPaused} • ${(task.progress * 100).round()}%',
                          style: const TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        )
                      else if (isFailed)
                        Text(
                          task.error ?? 'Error',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppTheme.danger,
                            fontSize: 12,
                          ),
                        )
                      else
                        Text(
                          strings.transferQueued,
                          style: const TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                    ],
                  ),
                ),
                if (isDownloading || task.status == BridgeTransferStatus.queued)
                  IconButton(
                    tooltip: strings.pause,
                    icon: const Icon(
                      Icons.pause_circle_outline,
                      color: AppTheme.accent,
                      size: 22,
                    ),
                    onPressed: onPause,
                  )
                else if (isPaused || isFailed)
                  IconButton(
                    tooltip: strings.resume,
                    icon: const Icon(
                      Icons.play_circle_outline,
                      color: AppTheme.accent,
                      size: 22,
                    ),
                    onPressed: onResume,
                  ),
                IconButton(
                  tooltip: strings.cancel,
                  icon: const Icon(
                    Icons.close,
                    color: AppTheme.danger,
                    size: 20,
                  ),
                  onPressed: onCancel,
                ),
              ],
            ),
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: task.progress,
                  minHeight: 4,
                  color: isFailed
                      ? AppTheme.danger
                      : isPaused
                          ? AppTheme.textSecondary
                          : AppTheme.accent,
                  backgroundColor: AppTheme.divider,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
