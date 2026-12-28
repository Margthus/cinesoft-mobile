import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/database/app_database.dart';
import '../../core/database/database_provider.dart';
import '../../core/theme/app_theme.dart';
import '../details/details_screen.dart';
import '../scanner/scan_controller.dart';
import '../settings/settings_provider.dart';

class LibraryScreen extends ConsumerStatefulWidget {
  const LibraryScreen({super.key, required this.onOpenSettings});

  final VoidCallback onOpenSettings;

  @override
  ConsumerState<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends ConsumerState<LibraryScreen> {
  final _searchController = TextEditingController();
  bool _searching = false;
  String _searchQuery = '';
  String? _typeFilter; // null | 'movie' | 'series'
  String? _matchFilter; // null | 'unmatched'
  int? _genreFilter;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final db = ref.watch(appDatabaseProvider);
    final settings = ref.watch(settingsProvider);
    final scanStatus = ref.watch(scanControllerProvider);

    ref.listen<ScanStatus>(scanControllerProvider, (prev, next) {
      if (!next.isBusy &&
          next.lastSummary != null &&
          next.lastSummary != prev?.lastSummary &&
          context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(next.lastSummary!)),
        );
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: _searching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: 'Film, dizi veya özet ara...',
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  filled: false,
                ),
                onChanged: (v) => setState(() => _searchQuery = v),
              )
            : const Text('Raf'),
        actions: [
          IconButton(
            tooltip: _searching ? 'Aramayı Kapat' : 'Ara',
            icon: Icon(_searching ? Icons.close : Icons.search),
            onPressed: () {
              setState(() {
                _searching = !_searching;
                if (!_searching) {
                  _searchController.clear();
                  _searchQuery = '';
                }
              });
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Live Scan / Sync Progress Banner
          if (scanStatus.isBusy)
            Container(
              width: double.infinity,
              color: AppTheme.surfaceElevated,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          scanStatus.currentItem.isNotEmpty
                              ? '${scanStatus.stage} — ${scanStatus.currentItem}'
                              : scanStatus.stage,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppTheme.accent,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  LinearProgressIndicator(
                    value: scanStatus.progress,
                    minHeight: 3,
                    color: AppTheme.accent,
                    backgroundColor: AppTheme.divider,
                  ),
                ],
              ),
            ),

          // Filter Chips Row
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                _FilterChip(
                  label: 'Tümü',
                  selected: _typeFilter == null &&
                      _matchFilter == null &&
                      _genreFilter == null,
                  onTap: () => setState(() {
                    _typeFilter = null;
                    _matchFilter = null;
                    _genreFilter = null;
                  }),
                ),
                _FilterChip(
                  label: 'Filmler',
                  selected: _typeFilter == 'movie',
                  onTap: () => setState(() {
                    _typeFilter = _typeFilter == 'movie' ? null : 'movie';
                    _matchFilter = null;
                  }),
                ),
                _FilterChip(
                  label: 'Diziler',
                  selected: _typeFilter == 'series',
                  onTap: () => setState(() {
                    _typeFilter = _typeFilter == 'series' ? null : 'series';
                    _matchFilter = null;
                  }),
                ),
                _FilterChip(
                  label: 'Eşleşmemiş',
                  selected: _matchFilter == 'unmatched',
                  onTap: () => setState(() {
                    _matchFilter =
                        _matchFilter == 'unmatched' ? null : 'unmatched';
                    _typeFilter = null;
                  }),
                ),
                FutureBuilder<Set<int>>(
                  future: db.getAllUsedGenreIds(),
                  builder: (context, snap) {
                    final genres = (snap.data ?? {}).toList()..sort();
                    return Row(
                      children: [
                        for (final gId in genres)
                          _FilterChip(
                            label:
                                AppConstants.genreName(gId, settings.language),
                            selected: _genreFilter == gId,
                            onTap: () => setState(() {
                              _genreFilter = _genreFilter == gId ? null : gId;
                            }),
                          ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),

          // Main Library Stream
          Expanded(
            child: StreamBuilder<List<LocalizedMediaItem>>(
              stream: db.watchLibrary(
                preferredLang: settings.language,
                fallbackLang: settings.fallbackLanguage,
                typeFilter: _typeFilter,
                genreFilter: _genreFilter,
                matchStatusFilter: _matchFilter,
                searchQuery: _searchQuery,
              ),
              builder: (context, snapshot) {
                final items = snapshot.data ?? [];

                if (snapshot.connectionState == ConnectionState.waiting &&
                    items.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (items.isEmpty) {
                  return _EmptyLibraryState(
                    hasActiveFilter: _searchQuery.isNotEmpty ||
                        _typeFilter != null ||
                        _matchFilter != null ||
                        _genreFilter != null,
                    onOpenSettings: widget.onOpenSettings,
                  );
                }

                return CustomScrollView(
                  slivers: [
                    // Continue Watching strip (toggleable & hidden when searching/filtering)
                    if (settings.showContinueWatching &&
                        _searchQuery.isEmpty &&
                        _typeFilter == null &&
                        _matchFilter == null &&
                        _genreFilter == null)
                      SliverToBoxAdapter(
                        child: StreamBuilder<List<LocalizedMediaItem>>(
                          stream: db.watchContinueWatching(
                            preferredLang: settings.language,
                            fallbackLang: settings.fallbackLanguage,
                          ),
                          builder: (ctx, cwSnap) {
                            final cw = cwSnap.data ?? [];
                            if (cw.isEmpty) return const SizedBox.shrink();
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding:
                                      const EdgeInsets.fromLTRB(16, 6, 8, 4),
                                  child: Row(
                                    children: [
                                      const Expanded(
                                        child: Text(
                                          'Kaldığın Yerden Devam Et',
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                      IconButton(
                                        tooltip: 'Şeridi Gizle',
                                        icon: const Icon(
                                          Icons.close,
                                          size: 18,
                                          color: AppTheme.textSecondary,
                                        ),
                                        onPressed: () => ref
                                            .read(settingsProvider.notifier)
                                            .setShowContinueWatching(false),
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(
                                  height: 150,
                                  child: ListView.separated(
                                    scrollDirection: Axis.horizontal,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                    ),
                                    itemCount: cw.length,
                                    separatorBuilder: (_, _) =>
                                        const SizedBox(width: 12),
                                    itemBuilder: (_, idx) =>
                                        _ContinueWatchingCard(
                                      media: cw[idx],
                                      onTap: () => _openDetails(cw[idx].item.id),
                                    ),
                                  ),
                                ),
                                const Padding(
                                  padding: EdgeInsets.fromLTRB(16, 16, 16, 6),
                                  child: Text(
                                    'Kütüphane',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),

                    // Responsive Poster Grid (3 columns portrait, 5-6 columns landscape/tablet)
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
                      sliver: SliverGrid(
                        gridDelegate:
                            const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 155,
                          childAspectRatio: 0.58,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 12,
                        ),
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final media = items[index];
                            return _PosterCard(
                              media: media,
                              onTap: () => _openDetails(media.item.id),
                            );
                          },
                          childCount: items.length,
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _openDetails(int mediaId) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => DetailsScreen(mediaId: mediaId),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
      ),
    );
  }
}

class _PosterCard extends StatelessWidget {
  const _PosterCard({required this.media, required this.onTap});

  final LocalizedMediaItem media;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final item = media.item;
    final hasPoster = item.posterLocalPath != null &&
        File(item.posterLocalPath!).existsSync();

    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (hasPoster)
                    Image.file(
                      File(item.posterLocalPath!),
                      fit: BoxFit.cover,
                    )
                  else
                    Container(
                      color: AppTheme.surfaceElevated,
                      padding: const EdgeInsets.all(8),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            item.type == 'series' ? Icons.tv : Icons.movie,
                            color: AppTheme.textSecondary,
                            size: 28,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            media.displayTitle,
                            textAlign: TextAlign.center,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),

                  // Rating badge
                  if (item.rating != null && item.rating! > 0)
                    Positioned(
                      top: 6,
                      right: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.72),
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Text(
                          '★ ${item.rating!.toStringAsFixed(1)}',
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.accent,
                          ),
                        ),
                      ),
                    ),

                  // Series episode count badge
                  if (item.type == 'series' && media.episodeCount > 0)
                    Positioned(
                      bottom: 6,
                      left: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.72),
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Text(
                          '${media.episodeCount} blm',
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),

                  // Unmatched warning badge
                  if (item.matchStatus == 'unmatched')
                    const Positioned(
                      top: 6,
                      left: 6,
                      child: Icon(
                        Icons.help_outline,
                        size: 16,
                        color: AppTheme.accent,
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            media.displayTitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (item.year != null)
            Text(
              '${item.year}',
              style: const TextStyle(
                fontSize: 11,
                color: AppTheme.textSecondary,
              ),
            ),
        ],
      ),
    );
  }
}

class _ContinueWatchingCard extends StatelessWidget {
  const _ContinueWatchingCard({required this.media, required this.onTap});

  final LocalizedMediaItem media;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final item = media.item;
    final imgPath = item.backdropLocalPath ?? item.posterLocalPath;
    final hasImg = imgPath != null && File(imgPath).existsSync();
    final ratio = item.durationMs > 0
        ? (item.progressMs / item.durationMs).clamp(0.0, 1.0)
        : 0.0;

    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 210,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (hasImg)
                Image.file(File(imgPath), fit: BoxFit.cover)
              else
                Container(color: AppTheme.surfaceElevated),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Color(0xCC000000)],
                  ),
                ),
              ),
              const Center(
                child: Icon(
                  Icons.play_circle_fill,
                  size: 42,
                  color: Colors.white70,
                ),
              ),
              Positioned(
                left: 10,
                right: 10,
                bottom: 10,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      media.displayTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 6),
                    LinearProgressIndicator(
                      value: ratio,
                      minHeight: 3,
                      color: AppTheme.accent,
                      backgroundColor: Colors.white24,
                    ),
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

class _EmptyLibraryState extends StatelessWidget {
  const _EmptyLibraryState({
    required this.hasActiveFilter,
    required this.onOpenSettings,
  });

  final bool hasActiveFilter;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              hasActiveFilter ? Icons.search_off : Icons.video_library_outlined,
              size: 56,
              color: AppTheme.textSecondary,
            ),
            const SizedBox(height: 14),
            Text(
              hasActiveFilter
                  ? 'Filtreye uygun içerik bulunamadı.'
                  : 'Kütüphanen henüz boş',
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              hasActiveFilter
                  ? 'Farklı bir arama veya filtre deneyin.'
                  : 'Ayarlar bölümünden film/dizi klasörlerini ekleyip tarama başlatabilirsin.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppTheme.textSecondary),
            ),
            if (!hasActiveFilter) ...[
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: onOpenSettings,
                icon: const Icon(Icons.folder_open),
                label: const Text('Klasör Ekle'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
