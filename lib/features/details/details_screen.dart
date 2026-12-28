import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/database/app_database.dart';
import '../../core/database/database_provider.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../player/player_screen.dart';
import '../scanner/scan_controller.dart';
import '../settings/settings_provider.dart';
import 'poster_picker_sheet.dart';
import 'rematch_sheet.dart';

class DetailsScreen extends ConsumerStatefulWidget {
  const DetailsScreen({super.key, required this.mediaId});

  final int mediaId;

  @override
  ConsumerState<DetailsScreen> createState() => _DetailsScreenState();
}

class _DetailsScreenState extends ConsumerState<DetailsScreen> {
  MediaDetailData? _detail;
  bool _loading = true;
  bool _fetchingLang = false;
  late String _selectedLang;
  int _selectedSeasonIndex = 0;

  @override
  void initState() {
    super.initState();
    _selectedLang = ref.read(settingsProvider).language;
    _loadDetail();
  }

  Future<void> _loadDetail() async {
    final db = ref.read(appDatabaseProvider);
    final fallback = ref.read(settingsProvider).fallbackLanguage;
    final data = await db.getMediaDetail(
      widget.mediaId,
      preferredLang: _selectedLang,
      fallbackLang: fallback,
    );
    if (!mounted) return;
    setState(() {
      _detail = data;
      _loading = false;
      if (data != null && _selectedSeasonIndex >= data.seasons.length) {
        _selectedSeasonIndex = 0;
      }
    });
  }

  Future<void> _switchLanguage(String langCode) async {
    setState(() => _selectedLang = langCode);
    final hasOffline = _detail?.availableLanguages.contains(langCode) ?? false;
    if (!hasOffline && _detail?.media.item.tmdbId != null) {
      setState(() => _fetchingLang = true);
      final ok = await ref
          .read(metadataSyncServiceProvider)
          .fetchLanguageForMedia(mediaId: widget.mediaId, langCode: langCode);
      if (mounted) {
        setState(() => _fetchingLang = false);
        if (!ok) {
          final s = AppStrings.of(ref.read(settingsProvider).language);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(s.offlineLangFallback)),
          );
        }
      }
    }
    await _loadDetail();
  }

  Future<void> _openRematch() async {
    final detail = _detail;
    if (detail == null) return;
    final updated = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => RematchSheet(
        mediaId: widget.mediaId,
        initialQuery: detail.media.item.parsedTitle,
        initialType: detail.media.item.type,
      ),
    );
    if (updated == true) {
      await _loadDetail();
      if (mounted) {
        final s = AppStrings.of(ref.read(settingsProvider).language);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(s.matchUpdated)),
        );
      }
    }
  }

  Future<void> _openPosterPicker() async {
    final detail = _detail;
    final s = AppStrings.of(ref.read(settingsProvider).language);
    if (detail == null || detail.media.item.tmdbId == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(s.matchFirstForPoster)),
        );
      }
      return;
    }

    final updated = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => PosterPickerSheet(
        mediaId: widget.mediaId,
        tmdbId: detail.media.item.tmdbId!,
        type: detail.media.item.type,
      ),
    );
    if (updated == true) {
      await _loadDetail();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(s.posterUpdated)),
        );
      }
    }
  }

  Future<void> _playMovie() async {
    final detail = _detail;
    if (detail == null || detail.media.item.filePath == null) return;
    await Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => PlayerScreen(
          queue: [
            PlaybackItem(
              filePath: detail.media.item.filePath!,
              title: detail.media.displayTitle,
              mediaId: detail.media.item.id,
              mediaType: 'movie',
              initialPositionMs: detail.media.item.isCompleted
                  ? 0
                  : detail.media.item.progressMs,
            ),
          ],
        ),
      ),
    );
    await _loadDetail();
  }

  Future<void> _playSeriesFromEpisode(int seasonIdx, int episodeIdx) async {
    final detail = _detail;
    if (detail == null) return;

    final flatQueue = <PlaybackItem>[];
    var targetIndex = 0;

    for (var s = 0; s < detail.seasons.length; s++) {
      final season = detail.seasons[s];
      for (var e = 0; e < season.episodes.length; e++) {
        final ep = season.episodes[e];
        if (s == seasonIdx && e == episodeIdx) {
          targetIndex = flatQueue.length;
        }
        final code =
            'S${ep.episode.seasonNumber.toString().padLeft(2, '0')}E${ep.episode.episodeNumber.toString().padLeft(2, '0')}';
        flatQueue.add(
          PlaybackItem(
            filePath: ep.episode.filePath,
            title: detail.media.displayTitle,
            subtitle: '$code • ${ep.name}',
            mediaId: detail.media.item.id,
            episodeId: ep.episode.id,
            mediaType: 'series',
            seasonNumber: ep.episode.seasonNumber,
            episodeNumber: ep.episode.episodeNumber,
            initialPositionMs:
                ep.episode.isCompleted ? 0 : ep.episode.progressMs,
          ),
        );
      }
    }

    if (flatQueue.isEmpty) return;

    await Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => PlayerScreen(
          queue: flatQueue,
          initialIndex: targetIndex,
        ),
      ),
    );
    await _loadDetail();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(ref.watch(settingsProvider).language);

    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final detail = _detail;
    if (detail == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(s.notFound)),
      );
    }

    final item = detail.media.item;
    final hasBackdrop = item.backdropLocalPath != null &&
        File(item.backdropLocalPath!).existsSync();
    final hasPoster = item.posterLocalPath != null &&
        File(item.posterLocalPath!).existsSync();

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // 1. Hero Backdrop SliverAppBar
          SliverAppBar(
            expandedHeight: 240,
            pinned: true,
            backgroundColor: AppTheme.background,
            actions: [
              IconButton(
                tooltip: s.rematchTooltip,
                icon: const Icon(Icons.find_replace),
                onPressed: _openRematch,
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  if (hasBackdrop)
                    Image.file(
                      File(item.backdropLocalPath!),
                      fit: BoxFit.cover,
                    )
                  else
                    Container(color: AppTheme.surfaceElevated),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color(0x550B0D12),
                          Color(0x990B0D12),
                          AppTheme.background,
                        ],
                        stops: [0.0, 0.55, 1.0],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 2. Main Body
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Poster + Title + Meta Row
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: hasPoster
                            ? Image.file(
                                File(item.posterLocalPath!),
                                key: ValueKey(item.posterLocalPath),
                                width: 105,
                                height: 158,
                                fit: BoxFit.cover,
                              )
                            : Container(
                                width: 105,
                                height: 158,
                                color: AppTheme.surfaceElevated,
                                child: const Icon(Icons.movie, size: 36),
                              ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              detail.media.displayTitle,
                              style: const TextStyle(
                                fontSize: 21,
                                fontWeight: FontWeight.w800,
                                height: 1.2,
                              ),
                            ),
                            if (detail.media.tagline.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                detail.media.tagline,
                                style: const TextStyle(
                                  color: AppTheme.textSecondary,
                                  fontStyle: FontStyle.italic,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 4,
                              children: [
                                if (item.year != null)
                                  _MetaPill(label: '${item.year}'),
                                if (item.runtime != null && item.runtime! > 0)
                                  _MetaPill(
                                    label: '${item.runtime} ${s.minutesShort}',
                                  ),
                                if (item.rating != null && item.rating! > 0)
                                  _MetaPill(
                                    label:
                                        '★ ${item.rating!.toStringAsFixed(1)}',
                                    highlight: true,
                                  ),
                                _MetaPill(
                                  label: item.type == 'series'
                                      ? s.series
                                      : s.movie,
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            // Language Selector + Poster Picker
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                PopupMenuButton<String>(
                                  tooltip: s.changeLanguage,
                                  onSelected: _switchLanguage,
                                  itemBuilder: (_) => AppConstants
                                      .supportedLanguages.entries
                                      .map((e) {
                                    final cached = detail.availableLanguages
                                        .contains(e.key);
                                    return PopupMenuItem(
                                      value: e.key,
                                      child: Row(
                                        children: [
                                          Icon(
                                            cached
                                                ? Icons.offline_pin
                                                : Icons.cloud_download_outlined,
                                            size: 16,
                                            color: cached
                                                ? AppTheme.success
                                                : AppTheme.textSecondary,
                                          ),
                                          const SizedBox(width: 8),
                                          Text(e.value),
                                        ],
                                      ),
                                    );
                                  }).toList(),
                                  child: Chip(
                                    avatar: _fetchingLang
                                        ? const SizedBox(
                                            width: 14,
                                            height: 14,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                            ),
                                          )
                                        : const Icon(Icons.translate, size: 16),
                                    label: Text(
                                      AppConstants.supportedLanguages[
                                              detail.media.activeLangCode] ??
                                          detail.media.activeLangCode,
                                    ),
                                  ),
                                ),
                                ActionChip(
                                  avatar: const Icon(
                                    Icons.image_outlined,
                                    size: 15,
                                  ),
                                  label: Text(s.changePoster),
                                  onPressed: _openPosterPicker,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Play / Resume Button
                  if (item.type == 'movie')
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: FilledButton.icon(
                        onPressed: _playMovie,
                        icon: const Icon(Icons.play_arrow, size: 24),
                        label: Text(
                          item.progressMs > 3000 && !item.isCompleted
                              ? s.continueWatching
                              : s.play,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    )
                  else if (detail.seasons.isNotEmpty &&
                      detail.seasons.first.episodes.isNotEmpty)
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: FilledButton.icon(
                        onPressed: () =>
                            _playSeriesFromEpisode(_selectedSeasonIndex, 0),
                        icon: const Icon(Icons.play_arrow, size: 24),
                        label: Text(
                          s.startWatching,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),

                  // Genres
                  if (detail.media.genreIds.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: detail.media.genreIds
                          .map(
                            (gId) => Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppTheme.surfaceElevated,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: AppTheme.divider),
                              ),
                              child: Text(
                                AppConstants.genreName(
                                  gId,
                                  detail.media.activeLangCode,
                                ),
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.textSecondary,
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ],

                  // Overview
                  if (detail.media.overview.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Text(
                      s.overview,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      detail.media.overview,
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        height: 1.5,
                        fontSize: 14,
                      ),
                    ),
                  ],

                  // Seasons & Episodes (for Series)
                  if (item.type == 'series' && detail.seasons.isNotEmpty) ...[
                    const SizedBox(height: 22),
                    Text(
                      s.episodes,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (var i = 0; i < detail.seasons.length; i++)
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                label: Text(detail.seasons[i].name),
                                selected: i == _selectedSeasonIndex,
                                onSelected: (_) =>
                                    setState(() => _selectedSeasonIndex = i),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    for (var epIdx = 0;
                        epIdx <
                            detail.seasons[_selectedSeasonIndex].episodes.length;
                        epIdx++)
                      _EpisodeTile(
                        ep: detail
                            .seasons[_selectedSeasonIndex].episodes[epIdx],
                        onTap: () =>
                            _playSeriesFromEpisode(_selectedSeasonIndex, epIdx),
                      ),
                  ],

                  // Cast & Crew
                  if (detail.credits.isNotEmpty) ...[
                    const SizedBox(height: 22),
                    Text(
                      s.castAndCrew,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 146,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: detail.credits.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 10),
                        itemBuilder: (_, idx) {
                          final c = detail.credits[idx];
                          final hasPhoto = c.profileLocalPath != null &&
                              File(c.profileLocalPath!).existsSync();
                          return SizedBox(
                            width: 82,
                            child: Column(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(41),
                                  child: hasPhoto
                                      ? Image.file(
                                          File(c.profileLocalPath!),
                                          width: 72,
                                          height: 72,
                                          fit: BoxFit.cover,
                                        )
                                      : Container(
                                          width: 72,
                                          height: 72,
                                          color: AppTheme.surfaceElevated,
                                          child: const Icon(
                                            Icons.person,
                                            color: AppTheme.textSecondary,
                                          ),
                                        ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  c.name,
                                  maxLines: 2,
                                  textAlign: TextAlign.center,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                if (c.character.isNotEmpty ||
                                    c.roleType == 'crew')
                                  Text(
                                    c.roleType == 'crew' ? c.job : c.character,
                                    maxLines: 1,
                                    textAlign: TextAlign.center,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 10,
                                      color: AppTheme.textSecondary,
                                    ),
                                  ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MetaPill extends StatelessWidget {
  const _MetaPill({required this.label, this.highlight = false});

  final String label;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: highlight ? AppTheme.accentSoft : AppTheme.surfaceElevated,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: highlight ? AppTheme.accent : AppTheme.textPrimary,
        ),
      ),
    );
  }
}

class _EpisodeTile extends StatelessWidget {
  const _EpisodeTile({required this.ep, required this.onTap});

  final LocalizedEpisode ep;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final e = ep.episode;
    final hasStill =
        e.stillLocalPath != null && File(e.stillLocalPath!).existsSync();
    final progressRatio =
        e.durationMs > 0 ? (e.progressMs / e.durationMs).clamp(0.0, 1.0) : 0.0;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(
                  width: 112,
                  height: 66,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (hasStill)
                        Image.file(File(e.stillLocalPath!), fit: BoxFit.cover)
                      else
                        Container(
                          color: AppTheme.surfaceElevated,
                          child: const Icon(Icons.play_circle_outline),
                        ),
                      if (progressRatio > 0 && !e.isCompleted)
                        Align(
                          alignment: Alignment.bottomCenter,
                          child: LinearProgressIndicator(
                            value: progressRatio,
                            minHeight: 3,
                            color: AppTheme.accent,
                            backgroundColor: Colors.black54,
                          ),
                        ),
                      if (e.isCompleted)
                        const Positioned(
                          right: 4,
                          top: 4,
                          child: Icon(
                            Icons.check_circle,
                            size: 16,
                            color: AppTheme.success,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${e.episodeNumber}. ${ep.name}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                    if (ep.overview.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        ep.overview,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
