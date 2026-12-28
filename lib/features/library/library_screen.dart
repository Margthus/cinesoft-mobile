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

enum _LibrarySort { recent, rating, year, title }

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
  _LibrarySort _sort = _LibrarySort.recent;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<LocalizedMediaItem> _applySort(List<LocalizedMediaItem> source) {
    final list = List<LocalizedMediaItem>.from(source);
    switch (_sort) {
      case _LibrarySort.recent:
        return list;
      case _LibrarySort.rating:
        list.sort(
          (a, b) => (b.item.rating ?? 0).compareTo(a.item.rating ?? 0),
        );
        return list;
      case _LibrarySort.year:
        list.sort(
          (a, b) => (b.item.year ?? 0).compareTo(a.item.year ?? 0),
        );
        return list;
      case _LibrarySort.title:
        list.sort(
          (a, b) => a.displayTitle
              .toLowerCase()
              .compareTo(b.displayTitle.toLowerCase()),
        );
        return list;
    }
  }

  String _sortLabel(_LibrarySort sort) {
    switch (sort) {
      case _LibrarySort.recent:
        return 'Son Eklenen';
      case _LibrarySort.rating:
        return 'TMDB Puanı';
      case _LibrarySort.year:
        return 'Yıl';
      case _LibrarySort.title:
        return 'İsim (A–Z)';
    }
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

    final hasFilter = _searchQuery.isNotEmpty ||
        _typeFilter != null ||
        _matchFilter != null ||
        _genreFilter != null;

    return Scaffold(
      body: SafeArea(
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
            final rawItems = snapshot.data ?? [];
            final items = _applySort(rawItems);

            // Pick a featured hero item (prefer one with a local backdrop & high rating)
            LocalizedMediaItem? heroItem;
            if (!hasFilter && items.isNotEmpty) {
              final withBackdrop = items.where(
                (m) =>
                    m.item.backdropLocalPath != null &&
                    File(m.item.backdropLocalPath!).existsSync(),
              );
              if (withBackdrop.isNotEmpty) {
                heroItem = withBackdrop.reduce(
                  (a, b) =>
                      (a.item.rating ?? 0) >= (b.item.rating ?? 0) ? a : b,
                );
              }
            }

            return Column(
              children: [
                // 1. Sleek Brand Header
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 12, 6),
                  child: Row(
                    children: [
                      if (!_searching) ...[
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [Color(0xFFFFB74D), Color(0xFFE67E22)],
                            ),
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: [
                              BoxShadow(
                                color: AppTheme.accent.withValues(alpha: 0.30),
                                blurRadius: 10,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.play_arrow_rounded,
                            color: Color(0xFF101318),
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Raf',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.4,
                                ),
                              ),
                              if (items.isNotEmpty)
                                Text(
                                  '${items.length} içerik • Çevrimdışı hazır',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ] else
                        Expanded(
                          child: Container(
                            height: 42,
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: AppTheme.surfaceElevated,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: AppTheme.accent.withValues(alpha: 0.5),
                              ),
                            ),
                            child: TextField(
                              controller: _searchController,
                              autofocus: true,
                              style: const TextStyle(fontSize: 14),
                              decoration: const InputDecoration(
                                hintText: 'Film, dizi veya özet ara...',
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                filled: false,
                                isDense: true,
                                contentPadding:
                                    EdgeInsets.symmetric(vertical: 10),
                              ),
                              onChanged: (v) =>
                                  setState(() => _searchQuery = v),
                            ),
                          ),
                        ),
                      const SizedBox(width: 6),
                      if (!_searching)
                        PopupMenuButton<_LibrarySort>(
                          tooltip: 'Sırala',
                          initialValue: _sort,
                          onSelected: (s) => setState(() => _sort = s),
                          itemBuilder: (_) => _LibrarySort.values
                              .map(
                                (s) => PopupMenuItem(
                                  value: s,
                                  child: Row(
                                    children: [
                                      Icon(
                                        _sort == s
                                            ? Icons.check
                                            : Icons.sort_rounded,
                                        size: 16,
                                        color: _sort == s
                                            ? AppTheme.accent
                                            : AppTheme.textSecondary,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(_sortLabel(s)),
                                    ],
                                  ),
                                ),
                              )
                              .toList(),
                          child: Container(
                            padding: const EdgeInsets.all(9),
                            decoration: BoxDecoration(
                              color: AppTheme.surfaceElevated,
                              borderRadius: BorderRadius.circular(11),
                              border: Border.all(color: AppTheme.divider),
                            ),
                            child: const Icon(
                              Icons.swap_vert_rounded,
                              size: 20,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                        ),
                      const SizedBox(width: 8),
                      InkWell(
                        borderRadius: BorderRadius.circular(11),
                        onTap: () {
                          setState(() {
                            _searching = !_searching;
                            if (!_searching) {
                              _searchController.clear();
                              _searchQuery = '';
                            }
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.all(9),
                          decoration: BoxDecoration(
                            color: _searching
                                ? AppTheme.accentSoft
                                : AppTheme.surfaceElevated,
                            borderRadius: BorderRadius.circular(11),
                            border: Border.all(
                              color: _searching
                                  ? AppTheme.accent
                                  : AppTheme.divider,
                            ),
                          ),
                          child: Icon(
                            _searching ? Icons.close : Icons.search_rounded,
                            size: 20,
                            color: _searching
                                ? AppTheme.accent
                                : AppTheme.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // 2. Live Scan / Sync Progress Banner
                if (scanStatus.isBusy)
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.fromLTRB(16, 2, 16, 6),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceElevated,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppTheme.accent.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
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
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: scanStatus.progress,
                            minHeight: 3,
                            color: AppTheme.accent,
                            backgroundColor: AppTheme.divider,
                          ),
                        ),
                      ],
                    ),
                  ),

                // 3. Filter Chips Row
                SizedBox(
                  height: 44,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    children: [
                      _FilterPill(
                        label: 'Tümü',
                        icon: Icons.grid_view_rounded,
                        selected: !hasFilter,
                        onTap: () => setState(() {
                          _typeFilter = null;
                          _matchFilter = null;
                          _genreFilter = null;
                        }),
                      ),
                      _FilterPill(
                        label: 'Filmler',
                        icon: Icons.movie_outlined,
                        selected: _typeFilter == 'movie',
                        onTap: () => setState(() {
                          _typeFilter =
                              _typeFilter == 'movie' ? null : 'movie';
                          _matchFilter = null;
                        }),
                      ),
                      _FilterPill(
                        label: 'Diziler',
                        icon: Icons.tv_rounded,
                        selected: _typeFilter == 'series',
                        onTap: () => setState(() {
                          _typeFilter =
                              _typeFilter == 'series' ? null : 'series';
                          _matchFilter = null;
                        }),
                      ),
                      _FilterPill(
                        label: 'Eşleşmemiş',
                        icon: Icons.help_outline_rounded,
                        selected: _matchFilter == 'unmatched',
                        onTap: () => setState(() {
                          _matchFilter = _matchFilter == 'unmatched'
                              ? null
                              : 'unmatched';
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
                                _FilterPill(
                                  label: AppConstants.genreName(
                                    gId,
                                    settings.language,
                                  ),
                                  selected: _genreFilter == gId,
                                  onTap: () => setState(() {
                                    _genreFilter =
                                        _genreFilter == gId ? null : gId;
                                  }),
                                ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),

                // 4. Scrollable Content
                Expanded(
                  child: snapshot.connectionState == ConnectionState.waiting &&
                          items.isEmpty
                      ? const Center(child: CircularProgressIndicator())
                      : items.isEmpty
                          ? _EmptyLibraryState(
                              hasActiveFilter: hasFilter,
                              onOpenSettings: widget.onOpenSettings,
                            )
                          : CustomScrollView(
                              slivers: [
                                // Featured Hero Spotlight Card
                                if (heroItem != null)
                                  SliverToBoxAdapter(
                                    child: Padding(
                                      padding: const EdgeInsets.fromLTRB(
                                        14,
                                        10,
                                        14,
                                        6,
                                      ),
                                      child: _HeroSpotlightCard(
                                        media: heroItem,
                                        langCode: settings.language,
                                        onTap: () =>
                                            _openDetails(heroItem!.item.id),
                                      ),
                                    ),
                                  ),

                                // Continue Watching strip (toggleable)
                                if (settings.showContinueWatching && !hasFilter)
                                  SliverToBoxAdapter(
                                    child:
                                        StreamBuilder<List<LocalizedMediaItem>>(
                                      stream: db.watchContinueWatching(
                                        preferredLang: settings.language,
                                        fallbackLang: settings.fallbackLanguage,
                                      ),
                                      builder: (ctx, cwSnap) {
                                        final cw = cwSnap.data ?? [];
                                        if (cw.isEmpty) {
                                          return const SizedBox.shrink();
                                        }
                                        return Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Padding(
                                              padding:
                                                  const EdgeInsets.fromLTRB(
                                                16,
                                                12,
                                                8,
                                                6,
                                              ),
                                              child: Row(
                                                children: [
                                                  const Icon(
                                                    Icons.history_rounded,
                                                    size: 18,
                                                    color: AppTheme.accent,
                                                  ),
                                                  const SizedBox(width: 6),
                                                  const Expanded(
                                                    child: Text(
                                                      'Kaldığın Yerden Devam Et',
                                                      style: TextStyle(
                                                        fontSize: 15,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                      ),
                                                    ),
                                                  ),
                                                  IconButton(
                                                    tooltip: 'Şeridi Gizle',
                                                    icon: const Icon(
                                                      Icons.close,
                                                      size: 18,
                                                      color: AppTheme
                                                          .textSecondary,
                                                    ),
                                                    onPressed: () => ref
                                                        .read(settingsProvider
                                                            .notifier)
                                                        .setShowContinueWatching(
                                                          false,
                                                        ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            SizedBox(
                                              height: 142,
                                              child: ListView.separated(
                                                scrollDirection:
                                                    Axis.horizontal,
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 14,
                                                ),
                                                itemCount: cw.length,
                                                separatorBuilder: (_, _) =>
                                                    const SizedBox(width: 12),
                                                itemBuilder: (_, idx) =>
                                                    _ContinueWatchingCard(
                                                  media: cw[idx],
                                                  onTap: () => _openDetails(
                                                    cw[idx].item.id,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        );
                                      },
                                    ),
                                  ),

                                // Library Section Header
                                SliverToBoxAdapter(
                                  child: Padding(
                                    padding: const EdgeInsets.fromLTRB(
                                      16,
                                      14,
                                      16,
                                      8,
                                    ),
                                    child: Row(
                                      children: [
                                        Text(
                                          hasFilter
                                              ? 'Sonuçlar (${items.length})'
                                              : 'Kütüphane',
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        const Spacer(),
                                        Text(
                                          _sortLabel(_sort),
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: AppTheme.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),

                                // Responsive Poster Grid
                                SliverPadding(
                                  padding:
                                      const EdgeInsets.fromLTRB(14, 2, 14, 28),
                                  sliver: SliverGrid(
                                    gridDelegate:
                                        const SliverGridDelegateWithMaxCrossAxisExtent(
                                      maxCrossAxisExtent: 155,
                                      childAspectRatio: 0.58,
                                      crossAxisSpacing: 12,
                                      mainAxisSpacing: 14,
                                    ),
                                    delegate: SliverChildBuilderDelegate(
                                      (context, index) {
                                        final media = items[index];
                                        return _PosterCard(
                                          media: media,
                                          onTap: () =>
                                              _openDetails(media.item.id),
                                        );
                                      },
                                      childCount: items.length,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                ),
              ],
            );
          },
        ),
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

class _HeroSpotlightCard extends StatelessWidget {
  const _HeroSpotlightCard({
    required this.media,
    required this.langCode,
    required this.onTap,
  });

  final LocalizedMediaItem media;
  final String langCode;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final item = media.item;
    final isLandscape =
        MediaQuery.sizeOf(context).width > MediaQuery.sizeOf(context).height;
    final heroHeight = isLandscape ? 210.0 : 225.0;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: heroHeight,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.10),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.45),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(17),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (item.backdropLocalPath != null)
                Image.file(
                  File(item.backdropLocalPath!),
                  fit: BoxFit.cover,
                ),
              // Rich cinematic gradient scrim
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0x220B0D12),
                      Color(0x880B0D12),
                      Color(0xF00B0D12),
                    ],
                    stops: [0.0, 0.45, 1.0],
                  ),
                ),
              ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [Color(0xAA0B0D12), Colors.transparent],
                    stops: [0.0, 0.7],
                  ),
                ),
              ),

              // Top-left Featured badge
              Positioned(
                top: 12,
                left: 14,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: AppTheme.accent.withValues(alpha: 0.45),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.auto_awesome,
                        size: 12,
                        color: AppTheme.accent,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        item.type == 'series' ? 'Öne Çıkan Dizi' : 'Öne Çıkan Film',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Bottom Info + Play CTA
              Positioned(
                left: 16,
                right: 16,
                bottom: 14,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            media.displayTitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.3,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              if (item.rating != null && item.rating! > 0)
                                Text(
                                  '★ ${item.rating!.toStringAsFixed(1)}',
                                  style: const TextStyle(
                                    color: AppTheme.accent,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12,
                                  ),
                                ),
                              if (item.year != null)
                                Text(
                                  '${item.year}',
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 12,
                                  ),
                                ),
                              if (media.genreIds.isNotEmpty)
                                Text(
                                  media.genreIds
                                      .take(2)
                                      .map((g) =>
                                          AppConstants.genreName(g, langCode))
                                      .join(' • '),
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 12,
                                  ),
                                ),
                            ],
                          ),
                          if (media.overview.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text(
                              media.overview,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                                height: 1.35,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppTheme.accent,
                        foregroundColor: const Color(0xFF101318),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: onTap,
                      icon: const Icon(Icons.play_arrow_rounded, size: 20),
                      label: const Text(
                        'İzle',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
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

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8, top: 4, bottom: 4),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: selected ? AppTheme.accent : AppTheme.surfaceElevated,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected ? AppTheme.accent : AppTheme.divider,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  size: 14,
                  color: selected
                      ? const Color(0xFF101318)
                      : AppTheme.textSecondary,
                ),
                const SizedBox(width: 5),
              ],
              Text(
                label,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected
                      ? const Color(0xFF101318)
                      : AppTheme.textPrimary,
                ),
              ),
            ],
          ),
        ),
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
    final progressRatio = item.durationMs > 0
        ? (item.progressMs / item.durationMs).clamp(0.0, 1.0)
        : 0.0;

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.08),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.35),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(11),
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
                              item.type == 'series'
                                  ? Icons.tv_rounded
                                  : Icons.movie_outlined,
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

                    // Subtle bottom vignette for crisp badge readability
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Color(0x66000000),
                          ],
                          stops: [0.65, 1.0],
                        ),
                      ),
                    ),

                    // Rating badge
                    if (item.rating != null && item.rating! > 0)
                      Positioned(
                        top: 6,
                        right: 6,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2.5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.72),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: AppTheme.accent.withValues(alpha: 0.35),
                            ),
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
                        bottom: 8,
                        left: 6,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.75),
                            borderRadius: BorderRadius.circular(6),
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

                    // Completed checkmark
                    if (item.isCompleted)
                      Positioned(
                        top: 6,
                        left: 6,
                        child: Container(
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.65),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.check_circle,
                            size: 15,
                            color: AppTheme.success,
                          ),
                        ),
                      )
                    else if (item.matchStatus == 'unmatched')
                      const Positioned(
                        top: 6,
                        left: 6,
                        child: Icon(
                          Icons.help_outline,
                          size: 16,
                          color: AppTheme.accent,
                        ),
                      ),

                    // Playback progress bar at bottom edge
                    if (progressRatio > 0 && !item.isCompleted)
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        child: LinearProgressIndicator(
                          value: progressRatio,
                          minHeight: 3,
                          color: AppTheme.accent,
                          backgroundColor: Colors.black54,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            media.displayTitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12.5,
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
    final pct = (ratio * 100).round();

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 224,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.10),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.35),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(13),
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
                    colors: [
                      Color(0x22000000),
                      Color(0xD80B0D12),
                    ],
                  ),
                ),
              ),
              Center(
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.55),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.35),
                    ),
                  ),
                  child: const Icon(
                    Icons.play_arrow_rounded,
                    size: 26,
                    color: Colors.white,
                  ),
                ),
              ),
              Positioned(
                left: 10,
                right: 10,
                bottom: 10,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            media.displayTitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '%$pct',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.accent,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(3),
                      child: LinearProgressIndicator(
                        value: ratio,
                        minHeight: 3.5,
                        color: AppTheme.accent,
                        backgroundColor: Colors.white24,
                      ),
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
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppTheme.surfaceElevated,
                shape: BoxShape.circle,
                border: Border.all(color: AppTheme.divider),
              ),
              child: Icon(
                hasActiveFilter
                    ? Icons.search_off_rounded
                    : Icons.video_library_outlined,
                size: 40,
                color: AppTheme.accent,
              ),
            ),
            const SizedBox(height: 16),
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
                  : 'Ayarlar bölümünden film/dizi klasörlerini ekle, gerisini Raf halletsin.',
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
