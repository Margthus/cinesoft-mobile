import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../core/constants/app_constants.dart';
import '../../core/database/app_database.dart';
import '../../core/database/database_provider.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/network/opensubtitles_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/subtitle_finder.dart';
import '../settings/settings_provider.dart';

class PlaybackItem {
  const PlaybackItem({
    required this.filePath,
    required this.title,
    required this.mediaId,
    this.subtitle,
    this.episodeId,
    this.mediaType = 'movie',
    this.seasonNumber,
    this.episodeNumber,
    this.initialPositionMs = 0,
  });

  final String filePath;
  final String title;
  final String? subtitle;
  final int mediaId;
  final int? episodeId;
  final String mediaType;
  final int? seasonNumber;
  final int? episodeNumber;
  final int initialPositionMs;
}

enum _AspectMode {
  fit(BoxFit.contain, null),
  crop(BoxFit.cover, null),
  fill(BoxFit.fill, null),
  ratio169(BoxFit.contain, 16 / 9),
  ratio43(BoxFit.contain, 4 / 3);

  const _AspectMode(this.boxFit, this.aspectRatio);
  final BoxFit boxFit;
  final double? aspectRatio;

  String label(AppStrings s) {
    switch (this) {
      case _AspectMode.fit:
        return s.aspectFit;
      case _AspectMode.crop:
        return s.aspectCrop;
      case _AspectMode.fill:
        return s.aspectFill;
      case _AspectMode.ratio169:
        return '16:9';
      case _AspectMode.ratio43:
        return '4:3';
    }
  }
}

enum _ActiveGesture { none, brightness, volume, seek }

class PlayerScreen extends ConsumerStatefulWidget {
  const PlayerScreen({
    super.key,
    required this.queue,
    this.initialIndex = 0,
  });

  final List<PlaybackItem> queue;
  final int initialIndex;

  @override
  ConsumerState<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends ConsumerState<PlayerScreen> {
  static const _brightnessChannel = MethodChannel('com.raf.raf/brightness');
  static const _kSubSize = 'player.subtitleSize';
  static const _kSubBottomPad = 'player.subtitleBottomPad';
  static const _kSubColorIdx = 'player.subtitleColorIdx';

  static const _subColorValues = <Color>[
    Colors.white,
    Color(0xFFFFE066),
    Color(0xFF7DD3FC),
  ];

  AppStrings get _s => AppStrings.of(ref.read(settingsProvider).language);

  String _subColorName(int idx, AppStrings s) {
    switch (idx) {
      case 1:
        return s.colorYellow;
      case 2:
        return s.colorCyan;
      default:
        return s.colorWhite;
    }
  }

  late final AppDatabase _db;
  late final Player _player;
  late final VideoController _controller;

  late int _currentIndex;
  PlaybackItem get _currentItem => widget.queue[_currentIndex];
  bool get _hasPrevious => _currentIndex > 0;
  bool get _hasNext => _currentIndex + 1 < widget.queue.length;

  bool _showControls = true;
  bool _isLocked = false;
  bool _isLandscape = true;
  bool _showRemainingTime = false;
  Timer? _hideTimer;
  Timer? _progressSaveTimer;
  Timer? _sleepTimer;
  int? _sleepMinutesRemaining;

  final ValueNotifier<Duration> _positionNotifier =
      ValueNotifier(Duration.zero);
  final ValueNotifier<Duration> _durationNotifier =
      ValueNotifier(Duration.zero);
  bool _isPlaying = false;
  bool _isBuffering = false;
  double _playbackSpeed = 1.0;
  _AspectMode _aspectMode = _AspectMode.fit;
  bool _hwDecodeEnabled = true;
  bool _stereoDownmix = true;

  // Gestures
  double _brightness = 0.5;
  double _volume = 100.0; // 0..100 = Android hardware STREAM_MUSIC, 100..200 = mpv boost
  _ActiveGesture _activeGesture = _ActiveGesture.none;
  double _gestureStartX = 0;
  Duration _seekStartPos = Duration.zero;
  Duration? _seekPreviewPos;
  String? _quickFeedback;
  Timer? _feedbackTimer;

  // Tracks & Subtitles
  List<ExternalSubtitleFile> _externalSubtitles = [];
  String? _activeExternalSubPath;
  double _subtitleDelaySec = 0.0;
  double _subtitleFontSize = 34.0;
  double _subtitleBottomPadding = 32.0;
  int _subtitleColorIndex = 0;
  bool _initialSeekDone = false;

  final List<StreamSubscription<dynamic>> _subs = [];

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _db = ref.read(appDatabaseProvider);

    final prefs = ref.read(sharedPreferencesProvider);
    _subtitleFontSize = prefs.getDouble(_kSubSize) ?? 34.0;
    _subtitleBottomPadding = prefs.getDouble(_kSubBottomPad) ?? 32.0;
    _subtitleColorIndex =
        (prefs.getInt(_kSubColorIdx) ?? 0).clamp(0, _subColorValues.length - 1);

    _player = Player(
      configuration: const PlayerConfiguration(
        bufferSize: 8 * 1024 * 1024,
      ),
    );
    _controller = VideoController(
      _player,
      configuration: const VideoControllerConfiguration(
        enableHardwareAcceleration: true,
        androidAttachSurfaceAfterVideoParameters: false,
      ),
    );

    _enterFullscreenLandscape();
    _initNativePlayerControl();
    _bindStreams();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeAndOpen();
    });
  }

  Future<void> _initializeAndOpen() async {
    await _configureMpvProperties();
    if (!mounted) return;
    await _openCurrentItem();
  }

  Future<void> _applyVolume(double value) async {
    _volume = value.clamp(0.0, 200.0);
    final hwPct = _volume.clamp(0.0, 100.0);
    final mpvVol = _volume <= 100.0 ? 100.0 : _volume;
    try {
      await _brightnessChannel.invokeMethod<void>(
        'setSystemVolume',
        {'value': hwPct},
      );
    } catch (_) {}
    await _player.setVolume(mpvVol);
  }

  Future<void> _initNativePlayerControl() async {
    _brightnessChannel.setMethodCallHandler((call) async {
      if (call.method == 'onVolumeKey' && mounted && !_isLocked) {
        final delta = (call.arguments is num)
            ? (call.arguments as num).toDouble()
            : 0.0;
        await _applyVolume(_volume + delta);
        _feedbackTimer?.cancel();
        setState(() => _activeGesture = _ActiveGesture.volume);
        _feedbackTimer = Timer(const Duration(milliseconds: 900), () {
          if (mounted && _activeGesture == _ActiveGesture.volume) {
            setState(() => _activeGesture = _ActiveGesture.none);
          }
        });
      }
    });
    try {
      await _brightnessChannel.invokeMethod<void>(
        'setPlayerActive',
        {'active': true},
      );
      final val = await _brightnessChannel.invokeMethod<double>('getBrightness');
      final initial = (val ?? 0.5).clamp(0.05, 1.0);
      await _applyBrightness(initial);

      final sysVol =
          await _brightnessChannel.invokeMethod<double>('getSystemVolume');
      if (sysVol != null) {
        _volume = sysVol.clamp(0.0, 100.0);
      }
      await _player.setVolume(100.0);
      if (mounted) setState(() => _brightness = initial);
    } catch (_) {}
  }

  Future<void> _applyBrightness(double value) async {
    _brightness = value.clamp(0.01, 1.0);
    try {
      await _brightnessChannel.invokeMethod<void>(
        'setBrightness',
        {'value': _brightness},
      );
    } catch (_) {}
  }

  Future<void> _enterFullscreenLandscape() async {
    await WakelockPlus.enable();
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }

  Future<void> _toggleOrientation() async {
    _isLandscape = !_isLandscape;
    if (_isLandscape) {
      await SystemChrome.setPreferredOrientations([
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
      _flashQuick(_s.landscapeMode);
    } else {
      await SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
      ]);
      _flashQuick(_s.portraitMode);
    }
    if (mounted) setState(() {});
    _restartHideTimer();
  }

  Future<void> _exitFullscreenLandscape() async {
    _brightnessChannel.setMethodCallHandler(null);
    try {
      await _brightnessChannel.invokeMethod<void>(
        'setPlayerActive',
        {'active': false},
      );
      await _brightnessChannel.invokeMethod<void>('resetBrightness');
    } catch (_) {}
    await WakelockPlus.disable();
    await SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.immersiveSticky,
      overlays: [SystemUiOverlay.top],
    );
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }

  Future<void> _configureMpvProperties() async {
    try {
      final native = _player.platform;
      if (native is NativePlayer) {
        // Use zero-copy Android MediaCodec HW decoding for smooth 60fps playback
        await native.setProperty(
          'hwdec',
          _hwDecodeEnabled ? 'mediacodec' : 'no',
        );
        await native.setProperty('hwdec-codecs', 'all');
        await native.setProperty('vd-lavc-fast', 'yes');
        await native.setProperty('vd-lavc-threads', '4');
        await native.setProperty('video-sync', 'audio');
        await native.setProperty('interpolation', 'no');
        await native.setProperty('demuxer-readahead-secs', '5');
        await native.setProperty('sub-auto', 'fuzzy');
        await native.setProperty('sub-fix-timing', 'yes');
        await native.setProperty('demuxer-mkv-subtitle-preroll', 'yes');
        await native.setProperty('volume-max', '200');
        await native.setProperty('audio-normalize-downmix', 'yes');
        await native.setProperty(
          'audio-channels',
          _stereoDownmix ? 'stereo' : 'auto-safe',
        );
        await _syncMpvSubScale();
      }
    } catch (_) {}
  }

  Future<void> _syncMpvSubScale() async {
    try {
      final native = _player.platform;
      if (native is NativePlayer) {
        // Scale ASS/embedded subtitles proportionally to the user's chosen size
        final scale = (_subtitleFontSize / 26.0).clamp(0.6, 2.2);
        await native.setProperty('sub-scale', scale.toStringAsFixed(2));
      }
    } catch (_) {}
  }

  void _bindStreams() {
    _subs.add(
      _player.stream.position.listen((pos) {
        if (!mounted) return;
        _positionNotifier.value = pos;
      }),
    );
    _subs.add(
      _player.stream.duration.listen((dur) {
        if (!mounted) return;
        _durationNotifier.value = dur;
        if (!_initialSeekDone &&
            dur.inMilliseconds > 0 &&
            _currentItem.initialPositionMs > 3000) {
          _initialSeekDone = true;
          final target = Duration(
            milliseconds: _currentItem.initialPositionMs
                .clamp(0, dur.inMilliseconds - 2000),
          );
          _player.seek(target);
        }
      }),
    );
    _subs.add(
      _player.stream.playing.listen((playing) {
        if (!mounted) return;
        setState(() => _isPlaying = playing);
        if (!playing) {
          _saveProgressNow();
        }
      }),
    );
    _subs.add(
      _player.stream.buffering.listen((buffering) {
        if (!mounted) return;
        setState(() => _isBuffering = buffering);
      }),
    );
    _subs.add(
      _player.stream.completed.listen((completed) {
        if (completed) {
          _saveProgressNow(forceCompleted: true);
          if (_hasNext) {
            _playEpisodeAt(_currentIndex + 1);
          }
        }
      }),
    );

    _progressSaveTimer = Timer.periodic(
      const Duration(seconds: 10),
      (_) => _saveProgressNow(),
    );
  }

  Future<void> _openCurrentItem() async {
    _initialSeekDone = false;
    _activeExternalSubPath = null;
    _subtitleDelaySec = 0.0;

    final file = File(_currentItem.filePath);
    if (!await file.exists()) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_s.fileNotFound(_currentItem.filePath))),
        );
      }
      return;
    }

    await _player.open(Media(_currentItem.filePath), play: true);
    await _player.setRate(_playbackSpeed);
    await _player.setVolume(_volume <= 100.0 ? 100.0 : _volume);

    final extSubs = await SubtitleFinder.findForVideo(_currentItem.filePath);
    if (!mounted) return;
    setState(() => _externalSubtitles = extSubs);

    if (extSubs.isNotEmpty) {
      await _selectExternalSubtitle(extSubs.first);
    }

    _restartHideTimer();
  }

  Future<void> _selectExternalSubtitle(ExternalSubtitleFile sub) async {
    // Clear existing subtitle track first to prevent timing overlap after seeks
    await _player.setSubtitleTrack(SubtitleTrack.no());
    await _player.setSubtitleTrack(SubtitleTrack.uri(sub.path));
    if (mounted) {
      setState(() => _activeExternalSubPath = sub.path);
    }
  }

  Future<void> _setSubtitleDelay(double deltaSec) async {
    _subtitleDelaySec = (_subtitleDelaySec + deltaSec).clamp(-30.0, 30.0);
    try {
      final native = _player.platform;
      if (native is NativePlayer) {
        await native.setProperty(
          'sub-delay',
          _subtitleDelaySec.toStringAsFixed(2),
        );
      }
    } catch (_) {}
    if (mounted) setState(() {});
  }

  Future<void> _saveSubtitlePrefs() async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setDouble(_kSubSize, _subtitleFontSize);
    await prefs.setDouble(_kSubBottomPad, _subtitleBottomPadding);
    await prefs.setInt(_kSubColorIdx, _subtitleColorIndex);
    await _syncMpvSubScale();
  }

  Future<void> _saveProgressNow({bool forceCompleted = false}) async {
    final durMs = _durationNotifier.value.inMilliseconds;
    final posMs = _positionNotifier.value.inMilliseconds;
    if (durMs <= 0 && !forceCompleted) return;

    final ratio = durMs > 0 ? posMs / durMs : 0.0;
    final isCompleted =
        forceCompleted || ratio >= AppConstants.completionThreshold;

    if (_currentItem.episodeId != null) {
      await _db.updateEpisodeProgress(
        episodeId: _currentItem.episodeId!,
        seriesId: _currentItem.mediaId,
        progressMs: posMs,
        durationMs: durMs,
        isCompleted: isCompleted,
      );
    } else {
      await _db.updateMovieProgress(
        mediaId: _currentItem.mediaId,
        progressMs: posMs,
        durationMs: durMs,
        isCompleted: isCompleted,
      );
    }
  }

  Future<void> _playEpisodeAt(int index) async {
    if (index < 0 || index >= widget.queue.length || index == _currentIndex) {
      return;
    }
    await _saveProgressNow();
    setState(() => _currentIndex = index);
    await _openCurrentItem();
  }

  void _setSleepTimer(int? minutes) {
    _sleepTimer?.cancel();
    if (minutes == null) {
      setState(() => _sleepMinutesRemaining = null);
      _flashQuick(_s.sleepTimerOff);
      return;
    }
    setState(() => _sleepMinutesRemaining = minutes);
    _flashQuick(_s.sleepTimerSet(minutes));
    _sleepTimer = Timer.periodic(const Duration(minutes: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      final left = (_sleepMinutesRemaining ?? 1) - 1;
      if (left <= 0) {
        t.cancel();
        _player.pause();
        setState(() => _sleepMinutesRemaining = null);
      } else {
        setState(() => _sleepMinutesRemaining = left);
      }
    });
  }

  void _restartHideTimer() {
    _hideTimer?.cancel();
    if (_isLocked) return;
    _hideTimer = Timer(const Duration(seconds: 4), () {
      if (mounted && _isPlaying) {
        setState(() => _showControls = false);
      }
    });
  }

  void _toggleControls() {
    setState(() => _showControls = !_showControls);
    if (_showControls) _restartHideTimer();
  }

  void _flashQuick(String text) {
    _feedbackTimer?.cancel();
    setState(() => _quickFeedback = text);
    _feedbackTimer = Timer(const Duration(milliseconds: 900), () {
      if (mounted) setState(() => _quickFeedback = null);
    });
  }

  void _seekRelative(int seconds) {
    final durMs = _durationNotifier.value.inMilliseconds;
    final maxMs = durMs > 0 ? durMs : 1 << 30;
    final targetMs =
        (_positionNotifier.value.inMilliseconds + seconds * 1000)
            .clamp(0, maxMs);
    _player.seek(Duration(milliseconds: targetMs));
    _saveProgressNow();
    _flashQuick(seconds > 0 ? '+${seconds}s' : '${seconds}s');
  }

  void _cycleAspectMode() {
    const modes = _AspectMode.values;
    final next = modes[(modes.indexOf(_aspectMode) + 1) % modes.length];
    setState(() => _aspectMode = next);
    _flashQuick(_s.aspectFeedback(next.label(_s)));
    _restartHideTimer();
  }

  void _cycleSpeed() {
    const speeds = [0.5, 0.75, 1.0, 1.25, 1.5, 1.75, 2.0];
    final nextIdx = (speeds.indexOf(_playbackSpeed) + 1) % speeds.length;
    setState(() => _playbackSpeed = speeds[nextIdx]);
    _player.setRate(_playbackSpeed);
    _flashQuick(_s.speedFeedback(_playbackSpeed));
    _restartHideTimer();
  }

  void _showPlaylistSheet() {
    _hideTimer?.cancel();
    final s = _s;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppTheme.surface,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(ctx).height * 0.75,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const Icon(Icons.playlist_play, color: AppTheme.accent),
                    const SizedBox(width: 8),
                    Text(
                      s.episodes,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, color: AppTheme.divider),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: widget.queue.length,
                  itemBuilder: (_, idx) {
                    final item = widget.queue[idx];
                    final active = idx == _currentIndex;
                    return ListTile(
                      leading: Icon(
                        active ? Icons.play_arrow_rounded : Icons.movie_outlined,
                        color: active ? AppTheme.accent : AppTheme.textSecondary,
                      ),
                      title: Text(
                        item.subtitle ?? item.title,
                        style: TextStyle(
                          fontWeight:
                              active ? FontWeight.w700 : FontWeight.w400,
                          color: active ? AppTheme.accent : AppTheme.textPrimary,
                        ),
                      ),
                      onTap: () {
                        Navigator.pop(ctx);
                        _playEpisodeAt(idx);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    ).whenComplete(_restartHideTimer);
  }

  void _showPlayerSettingsSheet() {
    _hideTimer?.cancel();
    final s = _s;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppTheme.surface,
      isScrollControlled: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        s.playerSettings,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Playback Speed
                      Text(
                        s.playbackSpeed,
                        style: const TextStyle(
                          color: AppTheme.accent,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          for (final spd in const [
                            0.5,
                            0.75,
                            1.0,
                            1.25,
                            1.5,
                            1.75,
                            2.0,
                          ])
                            ChoiceChip(
                              label: Text('${spd}x'),
                              selected: _playbackSpeed == spd,
                              onSelected: (_) {
                                setState(() => _playbackSpeed = spd);
                                _player.setRate(spd);
                                setSheetState(() {});
                              },
                            ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      // Aspect Ratio
                      Text(
                        s.aspectRatio,
                        style: const TextStyle(
                          color: AppTheme.accent,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          for (final mode in _AspectMode.values)
                            ChoiceChip(
                              label: Text(mode.label(s)),
                              selected: _aspectMode == mode,
                              onSelected: (_) {
                                setState(() => _aspectMode = mode);
                                setSheetState(() {});
                              },
                            ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      // Sleep Timer
                      Text(
                        s.sleepTimer,
                        style: const TextStyle(
                          color: AppTheme.accent,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          ChoiceChip(
                            label: Text(s.off),
                            selected: _sleepMinutesRemaining == null,
                            onSelected: (_) {
                              _setSleepTimer(null);
                              setSheetState(() {});
                            },
                          ),
                          for (final min in const [15, 30, 45, 60])
                            ChoiceChip(
                              label: Text('$min ${s.minutesShort}'),
                              selected: _sleepMinutesRemaining == min,
                              onSelected: (_) {
                                _setSleepTimer(min);
                                setSheetState(() {});
                              },
                            ),
                        ],
                      ),

                      const Divider(color: AppTheme.divider, height: 24),

                      // Decoder & Audio switches
                      SwitchListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        title: Text(s.hwDecodeTitle),
                        subtitle: Text(
                          s.hwDecodeDesc,
                          style: const TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                        value: _hwDecodeEnabled,
                        onChanged: (v) async {
                          setState(() => _hwDecodeEnabled = v);
                          await _configureMpvProperties();
                          setSheetState(() {});
                        },
                      ),
                      SwitchListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        title: Text(s.stereoDownmixTitle),
                        subtitle: Text(
                          s.stereoDownmixDesc,
                          style: const TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                        value: _stereoDownmix,
                        onChanged: (v) async {
                          setState(() => _stereoDownmix = v);
                          await _configureMpvProperties();
                          setSheetState(() {});
                        },
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    ).whenComplete(_restartHideTimer);
  }

  Future<void> _showAudioSheet() async {
    _hideTimer?.cancel();

    final audioTracks = _player.state.tracks.audio
        .where((t) => t.id != 'auto' && t.id != 'no')
        .toList();

    String? mpvAid;
    try {
      final native = _player.platform;
      if (native is NativePlayer) {
        mpvAid = await native.getProperty('aid');
      }
    } catch (_) {}

    if (!mounted) return;

    final stateAudioId = _player.state.track.audio.id;
    String? activeAudioId;
    if (mpvAid != null &&
        mpvAid.isNotEmpty &&
        mpvAid != 'no' &&
        mpvAid != 'false' &&
        mpvAid != 'auto') {
      activeAudioId = mpvAid;
    } else if (stateAudioId != 'auto' && stateAudioId != 'no') {
      activeAudioId = stateAudioId;
    } else if (audioTracks.isNotEmpty) {
      activeAudioId = audioTracks.first.id;
    }

    final s = _s;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppTheme.surface,
      isScrollControlled: true,
      builder: (ctx) {
        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(ctx).height * 0.75,
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.audiotrack_rounded,
                          color: AppTheme.accent,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          s.audioTrack,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (audioTracks.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Text(
                          s.defaultAudioTrack,
                          style: const TextStyle(color: AppTheme.textSecondary),
                        ),
                      )
                    else
                      for (final track in audioTracks)
                        ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(
                            activeAudioId == track.id
                                ? Icons.radio_button_checked
                                : Icons.radio_button_off,
                            color: AppTheme.accent,
                          ),
                          title: Text(
                            track.title ??
                                track.language ??
                                s.audioTrackNumber(track.id),
                          ),
                          subtitle: (track.language != null &&
                                  track.title != null &&
                                  track.title != track.language)
                              ? Text(
                                  track.language!,
                                  style: const TextStyle(
                                    color: AppTheme.textSecondary,
                                    fontSize: 12,
                                  ),
                                )
                              : null,
                          onTap: () {
                            _player.setAudioTrack(track);
                            Navigator.pop(ctx);
                          },
                        ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    ).whenComplete(_restartHideTimer);
  }

  Future<void> _showOpenSubtitlesSheet() async {
    _hideTimer?.cancel();
    final appLang = ref.read(settingsProvider).language.split('-').first;
    var selectedLang =
        OpenSubtitlesService.languages.containsKey(appLang) ? appLang : 'en';
    var loading = true;
    var downloadingId = '';
    String? error;
    List<OpenSubResult> results = [];

    Future<void> runSearch(StateSetter setSheetState) async {
      setSheetState(() {
        loading = true;
        error = null;
      });
      try {
        final found =
            await ref.read(openSubtitlesServiceProvider).searchSubtitles(
                  videoPath: _currentItem.filePath,
                  title: _currentItem.title,
                  mediaType: _currentItem.mediaType,
                  season: _currentItem.seasonNumber,
                  episode: _currentItem.episodeNumber,
                  langFilter: selectedLang,
                );
        setSheetState(() {
          results = found;
          loading = false;
        });
      } catch (e) {
        setSheetState(() {
          error = '$e';
          loading = false;
        });
      }
    }

    var initialized = false;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppTheme.surface,
      isScrollControlled: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            if (!initialized) {
              initialized = true;
              Future.microtask(() => runSearch(setSheetState));
            }

            return SafeArea(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.sizeOf(ctx).height * 0.85,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.cloud_download_outlined,
                              color: AppTheme.accent),
                          SizedBox(width: 8),
                          Text(
                            'OpenSubtitles',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            for (final entry
                                in OpenSubtitlesService.languages.entries)
                              Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: ChoiceChip(
                                  label: Text(entry.value.label),
                                  selected: selectedLang == entry.key,
                                  onSelected: (_) {
                                    selectedLang = entry.key;
                                    runSearch(setSheetState);
                                  },
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      Expanded(
                        child: loading
                            ? const Center(child: CircularProgressIndicator())
                            : error != null
                                ? Center(
                                    child: Text(
                                      error!,
                                      style: const TextStyle(
                                        color: AppTheme.danger,
                                      ),
                                    ),
                                  )
                                : results.isEmpty
                                    ? Center(
                                        child: Text(
                                          _s.noResults,
                                          style: const TextStyle(
                                            color: AppTheme.textSecondary,
                                          ),
                                        ),
                                      )
                                    : ListView.separated(
                                        itemCount: results.length,
                                        separatorBuilder: (_, _) =>
                                            const Divider(
                                          height: 1,
                                          color: AppTheme.divider,
                                        ),
                                        itemBuilder: (_, idx) {
                                          final sub = results[idx];
                                          final isDl = downloadingId == sub.id;
                                          return ListTile(
                                            dense: true,
                                            contentPadding: EdgeInsets.zero,
                                            leading: Icon(
                                              sub.isHashMatch
                                                  ? Icons.verified_rounded
                                                  : Icons.subtitles_outlined,
                                              color: sub.isHashMatch
                                                  ? AppTheme.success
                                                  : AppTheme.accent,
                                            ),
                                            title: Text(
                                              sub.fileName,
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w600,
                                                fontSize: 13,
                                              ),
                                            ),
                                            subtitle: Text(
                                              sub.isHashMatch
                                                  ? '${sub.langLabel} • Tam Uyumlu'
                                                  : sub.langLabel,
                                              style: TextStyle(
                                                fontSize: 11,
                                                color: sub.isHashMatch
                                                    ? AppTheme.success
                                                    : AppTheme.textSecondary,
                                              ),
                                            ),
                                            trailing: isDl
                                                ? const SizedBox(
                                                    width: 18,
                                                    height: 18,
                                                    child:
                                                        CircularProgressIndicator(
                                                      strokeWidth: 2,
                                                    ),
                                                  )
                                                : const Icon(
                                                    Icons.download_rounded,
                                                    color: AppTheme.accent,
                                                  ),
                                            onTap: isDl
                                                ? null
                                                : () async {
                                                    setSheetState(
                                                      () =>
                                                          downloadingId = sub.id,
                                                    );
                                                    try {
                                                      final savedPath = await ref
                                                          .read(
                                                            openSubtitlesServiceProvider,
                                                          )
                                                          .downloadSubtitle(
                                                            sub: sub,
                                                            videoPath:
                                                                _currentItem
                                                                    .filePath,
                                                          );
                                                      final refreshed =
                                                          await SubtitleFinder
                                                              .findForVideo(
                                                        _currentItem.filePath,
                                                      );
                                                      if (mounted) {
                                                        setState(() {
                                                          _externalSubtitles =
                                                              refreshed;
                                                          _activeExternalSubPath =
                                                              savedPath;
                                                        });
                                                        await _player
                                                            .setSubtitleTrack(
                                                          SubtitleTrack.no(),
                                                        );
                                                        await _player
                                                            .setSubtitleTrack(
                                                          SubtitleTrack.uri(
                                                            savedPath,
                                                          ),
                                                        );
                                                      }
                                                      if (ctx.mounted) {
                                                        Navigator.pop(ctx);
                                                      }
                                                      _flashQuick(
                                                        '${sub.langLabel} ✓',
                                                      );
                                                    } catch (e) {
                                                      setSheetState(() {
                                                        downloadingId = '';
                                                        error = '$e';
                                                      });
                                                    }
                                                  },
                                          );
                                        },
                                      ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    ).whenComplete(_restartHideTimer);
  }

  Future<void> _showSubtitlesSheet() async {
    _hideTimer?.cancel();

    final subtitleTracks = _player.state.tracks.subtitle
        .where((t) => t.id != 'auto' && t.id != 'no')
        .toList();

    String? mpvSid;
    try {
      final native = _player.platform;
      if (native is NativePlayer) {
        mpvSid = await native.getProperty('sid');
      }
    } catch (_) {}

    if (!mounted) return;

    final stateSubId = _player.state.track.subtitle.id;
    String? activeSubId;
    if (_activeExternalSubPath == null) {
      if (mpvSid != null &&
          mpvSid.isNotEmpty &&
          mpvSid != 'no' &&
          mpvSid != 'false' &&
          mpvSid != 'auto') {
        activeSubId = mpvSid;
      } else if (stateSubId != 'auto' && stateSubId != 'no') {
        activeSubId = stateSubId;
      }
    }

    final s = _s;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppTheme.surface,
      isScrollControlled: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final isSubOff =
                _activeExternalSubPath == null && activeSubId == null;

            return SafeArea(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.sizeOf(ctx).height * 0.85,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.subtitles_outlined,
                              color: AppTheme.accent,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                s.subtitle,
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            FilledButton.tonalIcon(
                              onPressed: () {
                                Navigator.pop(ctx);
                                _showOpenSubtitlesSheet();
                              },
                              icon: const Icon(
                                Icons.cloud_download_outlined,
                                size: 17,
                              ),
                              label: const Text('OpenSubtitles'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(
                            isSubOff
                                ? Icons.radio_button_checked
                                : Icons.radio_button_off,
                            color: AppTheme.accent,
                          ),
                          title: Text(s.off),
                          onTap: () {
                            _player.setSubtitleTrack(SubtitleTrack.no());
                            setState(() => _activeExternalSubPath = null);
                            Navigator.pop(ctx);
                          },
                        ),
                        for (final ext in _externalSubtitles)
                          ListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            leading: Icon(
                              _activeExternalSubPath == ext.path
                                  ? Icons.radio_button_checked
                                  : Icons.radio_button_off,
                              color: AppTheme.accent,
                            ),
                            title: Text(
                              s.externalSubLabel(ext.label),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            trailing: IconButton(
                              tooltip: s.clear,
                              icon: const Icon(
                                Icons.close,
                                size: 18,
                                color: AppTheme.danger,
                              ),
                              onPressed: () async {
                                if (_activeExternalSubPath == ext.path) {
                                  await _player
                                      .setSubtitleTrack(SubtitleTrack.no());
                                  _activeExternalSubPath = null;
                                }
                                try {
                                  final f = File(ext.path);
                                  if (await f.exists()) await f.delete();
                                } catch (_) {}
                                final refreshed =
                                    await SubtitleFinder.findForVideo(
                                  _currentItem.filePath,
                                );
                                if (mounted) {
                                  setState(() => _externalSubtitles = refreshed);
                                  setSheetState(() {});
                                }
                              },
                            ),
                            onTap: () async {
                              await _selectExternalSubtitle(ext);
                              if (ctx.mounted) Navigator.pop(ctx);
                            },
                          ),
                        for (final track in subtitleTracks)
                          ListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            leading: Icon(
                              activeSubId == track.id &&
                                      _activeExternalSubPath == null
                                  ? Icons.radio_button_checked
                                  : Icons.radio_button_off,
                              color: AppTheme.accent,
                            ),
                            title: Text(
                              track.title ??
                                  track.language ??
                                  s.embeddedSubLabel(track.id),
                            ),
                            onTap: () {
                              _player.setSubtitleTrack(track);
                              setState(() => _activeExternalSubPath = null);
                              Navigator.pop(ctx);
                            },
                          ),

                        const Divider(color: AppTheme.divider, height: 22),

                        // Subtitle Appearance & Sync
                        Text(
                          s.subStyleAndSync,
                          style: const TextStyle(
                            color: AppTheme.accent,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Text(s.delay),
                            const Spacer(),
                            IconButton(
                              icon: const Icon(Icons.remove_circle_outline),
                              onPressed: () async {
                                await _setSubtitleDelay(-0.1);
                                setSheetState(() {});
                              },
                            ),
                            Text(
                              '${(_subtitleDelaySec * 1000).round()} ms',
                              style:
                                  const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            IconButton(
                              icon: const Icon(Icons.add_circle_outline),
                              onPressed: () async {
                                await _setSubtitleDelay(0.1);
                                setSheetState(() {});
                              },
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            SizedBox(
                              width: 82,
                              child: Text(s.sizeLabel(_subtitleFontSize.round())),
                            ),
                            Expanded(
                              child: Slider(
                                value: _subtitleFontSize,
                                min: 18,
                                max: 56,
                                divisions: 19,
                                onChanged: (v) {
                                  setState(() => _subtitleFontSize = v);
                                  setSheetState(() {});
                                },
                                onChangeEnd: (_) => _saveSubtitlePrefs(),
                              ),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            SizedBox(
                              width: 82,
                              child: Text(
                                s.positionLabel(_subtitleBottomPadding.round()),
                              ),
                            ),
                            Expanded(
                              child: Slider(
                                value: _subtitleBottomPadding,
                                min: 12,
                                max: 110,
                                divisions: 14,
                                onChanged: (v) {
                                  setState(() => _subtitleBottomPadding = v);
                                  setSheetState(() {});
                                },
                                onChangeEnd: (_) => _saveSubtitlePrefs(),
                              ),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            Text(s.color),
                            const SizedBox(width: 12),
                            for (var i = 0; i < _subColorValues.length; i++)
                              Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: ChoiceChip(
                                  label: Text(_subColorName(i, s)),
                                  selected: _subtitleColorIndex == i,
                                  onSelected: (_) {
                                    setState(() => _subtitleColorIndex = i);
                                    _saveSubtitlePrefs();
                                    setSheetState(() {});
                                  },
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    ).whenComplete(_restartHideTimer);
  }

  String _formatDuration(Duration d) {
    final totalSecs = d.inSeconds.abs();
    final h = totalSecs ~/ 3600;
    final m = (totalSecs % 3600) ~/ 60;
    final s = totalSecs % 60;
    final mm = m.toString().padLeft(2, '0');
    final ss = s.toString().padLeft(2, '0');
    return h > 0 ? '$h:$mm:$ss' : '$mm:$ss';
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    _feedbackTimer?.cancel();
    _progressSaveTimer?.cancel();
    _sleepTimer?.cancel();
    for (final s in _subs) {
      s.cancel();
    }
    _saveProgressNow();
    _positionNotifier.dispose();
    _durationNotifier.dispose();
    _player.dispose();
    _exitFullscreenLandscape();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(ref.watch(settingsProvider).language);
    final screenSize = MediaQuery.sizeOf(context);
    final subColor = _subColorValues[_subtitleColorIndex];

    Widget videoWidget = Video(
      controller: _controller,
      fit: _aspectMode.boxFit,
      controls: NoVideoControls,
      subtitleViewConfiguration: SubtitleViewConfiguration(
        style: TextStyle(
          fontSize: _subtitleFontSize,
          height: 1.32,
          color: subColor,
          fontWeight: FontWeight.w700,
          shadows: const [
            Shadow(color: Colors.black, blurRadius: 3, offset: Offset(0, 1.5)),
          ],
        ),
        padding: EdgeInsets.fromLTRB(28, 0, 28, _subtitleBottomPadding),
      ),
    );

    if (_aspectMode.aspectRatio != null) {
      videoWidget = AspectRatio(
        aspectRatio: _aspectMode.aspectRatio!,
        child: videoWidget,
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // 1. Video Surface
          Center(child: videoWidget),

          // 2. Full-screen Gesture Layer (opaque transparent layer guarantees every drag is captured)
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _toggleControls,
              onDoubleTapDown: (details) {
                if (_isLocked) return;
                final isLeft =
                    details.globalPosition.dx < screenSize.width / 2;
                _seekRelative(isLeft ? -10 : 10);
              },
              onVerticalDragStart: (details) {
                if (_isLocked) return;
                _feedbackTimer?.cancel();
                final isLeft =
                    details.globalPosition.dx < screenSize.width / 2;
                setState(() {
                  _activeGesture = isLeft
                      ? _ActiveGesture.brightness
                      : _ActiveGesture.volume;
                });
              },
              onVerticalDragUpdate: (details) {
                if (_isLocked) return;
                final delta = -details.delta.dy / (screenSize.height * 0.55);
                if (_activeGesture == _ActiveGesture.brightness) {
                  _applyBrightness(_brightness + delta);
                  setState(() {});
                } else if (_activeGesture == _ActiveGesture.volume) {
                  _applyVolume(_volume + delta * 200.0);
                  setState(() {});
                }
              },
              onVerticalDragEnd: (_) {
                if (_activeGesture == _ActiveGesture.brightness ||
                    _activeGesture == _ActiveGesture.volume) {
                  setState(() => _activeGesture = _ActiveGesture.none);
                }
              },
              onHorizontalDragStart: (details) {
                if (_isLocked || _durationNotifier.value.inMilliseconds <= 0) {
                  return;
                }
                _gestureStartX = details.globalPosition.dx;
                _seekStartPos = _positionNotifier.value;
                setState(() {
                  _activeGesture = _ActiveGesture.seek;
                  _seekPreviewPos = _seekStartPos;
                });
              },
              onHorizontalDragUpdate: (details) {
                if (_isLocked || _activeGesture != _ActiveGesture.seek) return;
                final dx = details.globalPosition.dx - _gestureStartX;
                final deltaSec = (dx / 100.0 * 15.0).round();
                final targetMs =
                    (_seekStartPos.inMilliseconds + deltaSec * 1000)
                        .clamp(0, _durationNotifier.value.inMilliseconds);
                setState(() {
                  _seekPreviewPos = Duration(milliseconds: targetMs);
                });
              },
              onHorizontalDragEnd: (_) {
                if (_activeGesture == _ActiveGesture.seek &&
                    _seekPreviewPos != null) {
                  _player.seek(_seekPreviewPos!);
                  _saveProgressNow();
                }
                setState(() {
                  _activeGesture = _ActiveGesture.none;
                  _seekPreviewPos = null;
                });
              },
              child: const ColoredBox(color: Colors.transparent),
            ),
          ),

          // 3. Buffering indicator
          if (_isBuffering)
            const IgnorePointer(
              child: Center(
                child: CircularProgressIndicator(color: AppTheme.accent),
              ),
            ),

          // 4. Vertical Brightness Bar (shown on RIGHT when dragging LEFT side)
          if (_activeGesture == _ActiveGesture.brightness)
            IgnorePointer(
              child: Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: const EdgeInsets.only(right: 36),
                  child: _VerticalMeter(
                    icon: _brightness < 0.35
                        ? Icons.brightness_low
                        : _brightness < 0.7
                            ? Icons.brightness_medium
                            : Icons.brightness_high,
                    value: _brightness,
                    label: '%${(_brightness * 100).round()}',
                  ),
                ),
              ),
            ),

          // 5. Vertical Volume Bar (shown on LEFT when dragging RIGHT side; 0-200%)
          if (_activeGesture == _ActiveGesture.volume)
            IgnorePointer(
              child: Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: const EdgeInsets.only(left: 36),
                  child: _VerticalMeter(
                    icon: _volume == 0
                        ? Icons.volume_off
                        : _volume < 50
                            ? Icons.volume_down
                            : Icons.volume_up,
                    value: (_volume / 200.0).clamp(0.0, 1.0),
                    label: '%${_volume.round()}',
                    isBoosted: _volume > 100,
                  ),
                ),
              ),
            ),

          // 6. Swipe-to-Seek Center Preview
          if (_activeGesture == _ActiveGesture.seek && _seekPreviewPos != null)
            IgnorePointer(
              child: Center(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.78),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: AppTheme.accent.withValues(alpha: 0.5),
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${_formatDuration(_seekPreviewPos!)} / ${_formatDuration(_durationNotifier.value)}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Builder(
                        builder: (_) {
                          final diffSec =
                              (_seekPreviewPos! - _seekStartPos).inSeconds;
                          final sign = diffSec >= 0 ? '+' : '';
                          return Text(
                            '$sign${diffSec}s',
                            style: const TextStyle(
                              color: AppTheme.accent,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),

          // 7. Quick Feedback Pill (+10s, Speed, Aspect, etc.)
          if (_quickFeedback != null && _activeGesture == _ActiveGesture.none)
            IgnorePointer(
              child: Center(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.75),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _quickFeedback!,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),

          // 8. Locked Unlock Button
          if (_isLocked && _showControls)
            Positioned(
              left: 20,
              top: 20,
              child: SafeArea(
                child: IconButton.filled(
                  style: IconButton.styleFrom(backgroundColor: Colors.black54),
                  icon: const Icon(Icons.lock_open, color: AppTheme.accent),
                  onPressed: () {
                    setState(() => _isLocked = false);
                    _restartHideTimer();
                  },
                ),
              ),
            ),

          // 9. HUD Top Bar (positioned only at top so middle stays open for gestures!)
          if (!_isLocked && _showControls)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xCC000000), Colors.transparent],
                  ),
                ),
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    child: Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_back, color: Colors.white),
                          onPressed: () => Navigator.pop(context),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _currentItem.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              if (_currentItem.subtitle != null)
                                Text(
                                  _currentItem.subtitle!,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 12,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        if (_sleepMinutesRemaining != null)
                          Container(
                            margin: const EdgeInsets.only(right: 6),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.accentSoft,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '🌙 $_sleepMinutesRemaining${s.minutesShort}',
                              style: const TextStyle(
                                color: AppTheme.accent,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        if (widget.queue.length > 1)
                          IconButton(
                            tooltip: s.episodes,
                            icon: const Icon(
                              Icons.playlist_play,
                              color: Colors.white,
                            ),
                            onPressed: _showPlaylistSheet,
                          ),
                        IconButton(
                          tooltip: s.rotateScreen,
                          icon: const Icon(
                            Icons.screen_rotation,
                            color: Colors.white,
                            size: 21,
                          ),
                          onPressed: _toggleOrientation,
                        ),
                        IconButton(
                          tooltip: s.lockScreen,
                          icon: const Icon(
                            Icons.lock_outline,
                            color: Colors.white,
                          ),
                          onPressed: () => setState(() => _isLocked = true),
                        ),
                        IconButton(
                          tooltip: s.audioTrack,
                          icon: const Icon(
                            Icons.audiotrack_rounded,
                            color: Colors.white,
                          ),
                          onPressed: _showAudioSheet,
                        ),
                        IconButton(
                          tooltip: s.subtitle,
                          icon: const Icon(
                            Icons.subtitles_outlined,
                            color: Colors.white,
                          ),
                          onPressed: _showSubtitlesSheet,
                        ),
                        IconButton(
                          tooltip: s.playerSettings,
                          icon: const Icon(Icons.tune, color: Colors.white),
                          onPressed: _showPlayerSettingsSheet,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

          // 10. HUD Center Transport Controls (only centered Row, doesn't block side drags!)
          if (!_isLocked &&
              _showControls &&
              _activeGesture == _ActiveGesture.none)
            Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (widget.queue.length > 1) ...[
                    IconButton(
                      iconSize: 32,
                      color: Colors.white,
                      disabledColor: Colors.white24,
                      icon: const Icon(Icons.skip_previous_rounded),
                      onPressed: _hasPrevious
                          ? () => _playEpisodeAt(_currentIndex - 1)
                          : null,
                    ),
                    const SizedBox(width: 12),
                  ],
                  IconButton(
                    iconSize: 38,
                    color: Colors.white,
                    icon: const Icon(Icons.replay_10),
                    onPressed: () {
                      _seekRelative(-10);
                      _restartHideTimer();
                    },
                  ),
                  const SizedBox(width: 22),
                  IconButton(
                    iconSize: 58,
                    color: AppTheme.accent,
                    icon: Icon(
                      _isPlaying
                          ? Icons.pause_circle_filled
                          : Icons.play_circle_filled,
                    ),
                    onPressed: () {
                      _player.playOrPause();
                      _restartHideTimer();
                    },
                  ),
                  const SizedBox(width: 22),
                  IconButton(
                    iconSize: 38,
                    color: Colors.white,
                    icon: const Icon(Icons.forward_10),
                    onPressed: () {
                      _seekRelative(10);
                      _restartHideTimer();
                    },
                  ),
                  if (widget.queue.length > 1) ...[
                    const SizedBox(width: 12),
                    IconButton(
                      iconSize: 32,
                      color: Colors.white,
                      disabledColor: Colors.white24,
                      icon: const Icon(Icons.skip_next_rounded),
                      onPressed: _hasNext
                          ? () => _playEpisodeAt(_currentIndex + 1)
                          : null,
                    ),
                  ],
                ],
              ),
            ),

          // 11. HUD Bottom Seekbar & Controls
          if (!_isLocked && _showControls)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [Color(0xD8000000), Colors.transparent],
                  ),
                ),
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ValueListenableBuilder<Duration>(
                          valueListenable: _durationNotifier,
                          builder: (_, duration, _) {
                            return ValueListenableBuilder<Duration>(
                              valueListenable: _positionNotifier,
                              builder: (_, position, _) {
                                final remaining = duration - position;
                                return Row(
                                  children: [
                                    Text(
                                      _formatDuration(position),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    Expanded(
                                      child: SliderTheme(
                                        data: SliderTheme.of(context).copyWith(
                                          trackHeight: 3.5,
                                          thumbShape:
                                              const RoundSliderThumbShape(
                                            enabledThumbRadius: 7,
                                          ),
                                          activeTrackColor: AppTheme.accent,
                                          thumbColor: AppTheme.accent,
                                          inactiveTrackColor: Colors.white24,
                                        ),
                                        child: Slider(
                                          value: duration.inMilliseconds > 0
                                              ? position.inMilliseconds
                                                  .clamp(
                                                    0,
                                                    duration.inMilliseconds,
                                                  )
                                                  .toDouble()
                                              : 0,
                                          max: duration.inMilliseconds > 0
                                              ? duration.inMilliseconds
                                                  .toDouble()
                                              : 1,
                                          onChanged: (v) {
                                            _player.seek(
                                              Duration(milliseconds: v.round()),
                                            );
                                            _restartHideTimer();
                                          },
                                          onChangeEnd: (_) =>
                                              _saveProgressNow(),
                                        ),
                                      ),
                                    ),
                                    GestureDetector(
                                      onTap: () => setState(
                                        () => _showRemainingTime =
                                            !_showRemainingTime,
                                      ),
                                      child: Text(
                                        _showRemainingTime
                                            ? '-${_formatDuration(remaining)}'
                                            : _formatDuration(duration),
                                        style: const TextStyle(
                                          color: Colors.white70,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            );
                          },
                        ),
                        Row(
                          children: [
                            TextButton.icon(
                              onPressed: _cycleSpeed,
                              icon: const Icon(
                                Icons.speed,
                                size: 17,
                                color: Colors.white70,
                              ),
                              label: Text(
                                '${_playbackSpeed}x',
                                style: const TextStyle(color: Colors.white),
                              ),
                            ),
                            TextButton.icon(
                              onPressed: _cycleAspectMode,
                              icon: const Icon(
                                Icons.aspect_ratio,
                                size: 17,
                                color: Colors.white70,
                              ),
                              label: Text(
                                _aspectMode.label(s),
                                style: const TextStyle(color: Colors.white),
                              ),
                            ),
                            const Spacer(),
                            if (_hasNext)
                              FilledButton.icon(
                                onPressed: () =>
                                    _playEpisodeAt(_currentIndex + 1),
                                icon: const Icon(Icons.skip_next, size: 18),
                                label: Text(s.nextEpisode),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _VerticalMeter extends StatelessWidget {
  const _VerticalMeter({
    required this.icon,
    required this.value,
    required this.label,
    this.isBoosted = false,
  });

  final IconData icon;
  final double value;
  final String label;
  final bool isBoosted;

  @override
  Widget build(BuildContext context) {
    final fillColor = isBoosted ? AppTheme.danger : AppTheme.accent;

    return Container(
      width: 54,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: fillColor, size: 22),
          const SizedBox(height: 10),
          SizedBox(
            width: 8,
            height: 110,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: Stack(
                alignment: Alignment.bottomCenter,
                children: [
                  Container(color: Colors.white24),
                  FractionallySizedBox(
                    heightFactor: value.clamp(0.0, 1.0),
                    widthFactor: 1.0,
                    child: Container(color: fillColor),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
