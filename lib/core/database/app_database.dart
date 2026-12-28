import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../l10n/app_strings.dart';
import 'tables.dart';

part 'app_database.g.dart';

/// Resolved library card model combining a [MediaItem] with its localized texts.
class LocalizedMediaItem {
  const LocalizedMediaItem({
    required this.item,
    required this.displayTitle,
    required this.overview,
    required this.tagline,
    required this.activeLangCode,
    required this.genreIds,
    this.episodeCount = 0,
  });

  final MediaItem item;
  final String displayTitle;
  final String overview;
  final String tagline;
  final String activeLangCode;
  final List<int> genreIds;
  final int episodeCount;
}

class LocalizedSeason {
  const LocalizedSeason({
    required this.season,
    required this.name,
    required this.overview,
    required this.episodes,
  });

  final Season season;
  final String name;
  final String overview;
  final List<LocalizedEpisode> episodes;
}

class LocalizedEpisode {
  const LocalizedEpisode({
    required this.episode,
    required this.name,
    required this.overview,
  });

  final Episode episode;
  final String name;
  final String overview;
}

class MediaDetailData {
  const MediaDetailData({
    required this.media,
    required this.availableLanguages,
    required this.credits,
    required this.seasons,
  });

  final LocalizedMediaItem media;
  final List<String> availableLanguages;
  final List<Credit> credits;
  final List<LocalizedSeason> seasons;
}

@DriftDatabase(
  tables: [
    WatchedFolders,
    MediaItems,
    MediaTranslations,
    MediaGenres,
    Seasons,
    SeasonTranslations,
    Episodes,
    EpisodeTranslations,
    Credits,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await _createIndexesAndFts();
        },
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.addColumn(mediaItems, mediaItems.isAnime);
          }
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );

  Future<void> _createIndexesAndFts() async {
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_media_items_type ON media_items(type)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_media_items_status ON media_items(match_status)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_media_items_file_path ON media_items(file_path)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_episodes_series ON episodes(series_id, season_number, episode_number)',
    );
    await customStatement(
      'CREATE VIRTUAL TABLE IF NOT EXISTS media_search_fts USING fts5('
      'media_id UNINDEXED, title, overview, content=media_translations, content_rowid=rowid)',
    );
    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS media_translations_ai AFTER INSERT ON media_translations BEGIN
        INSERT INTO media_search_fts(rowid, media_id, title, overview)
        VALUES (new.rowid, new.media_id, new.title, new.overview);
      END;
    ''');
    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS media_translations_ad AFTER DELETE ON media_translations BEGIN
        INSERT INTO media_search_fts(media_search_fts, rowid, media_id, title, overview)
        VALUES ('delete', old.rowid, old.media_id, old.title, old.overview);
      END;
    ''');
    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS media_translations_au AFTER UPDATE ON media_translations BEGIN
        INSERT INTO media_search_fts(media_search_fts, rowid, media_id, title, overview)
        VALUES ('delete', old.rowid, old.media_id, old.title, old.overview);
        INSERT INTO media_search_fts(rowid, media_id, title, overview)
        VALUES (new.rowid, new.media_id, new.title, new.overview);
      END;
    ''');
  }

  // ---------------------------------------------------------------------------
  // Watched Folders
  // ---------------------------------------------------------------------------

  Stream<List<WatchedFolder>> watchFolders() =>
      (select(watchedFolders)..orderBy([(t) => OrderingTerm.asc(t.path)]))
          .watch();

  Future<List<WatchedFolder>> getAllFolders() => select(watchedFolders).get();

  Future<void> addFolder(String folderPath) async {
    await into(watchedFolders).insertOnConflictUpdate(
      WatchedFoldersCompanion.insert(path: folderPath),
    );
  }

  Future<void> removeFolder(int id) async {
    await (delete(watchedFolders)..where((t) => t.id.equals(id))).go();
  }

  // ---------------------------------------------------------------------------
  // Library & Search Queries
  // ---------------------------------------------------------------------------

  Future<Set<int>> searchMediaIds(String rawQuery) async {
    final cleaned = rawQuery
        .trim()
        .replaceAll(RegExp(r'["*():^]'), ' ')
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .map((w) => '$w*')
        .join(' ');
    if (cleaned.isEmpty) return {};

    final ids = <int>{};
    try {
      final rows = await customSelect(
        'SELECT DISTINCT media_id FROM media_search_fts WHERE media_search_fts MATCH ?',
        variables: [Variable.withString(cleaned)],
      ).get();
      for (final row in rows) {
        ids.add(row.read<int>('media_id'));
      }
    } catch (_) {
      // Fallback LIKE search if FTS query syntax fails on unusual characters.
    }

    // Also match parsedTitle for unmatched items that don't have translations yet.
    final likeRows = await (select(mediaItems)
          ..where((t) => t.parsedTitle.like('%${rawQuery.trim()}%')))
        .get();
    for (final item in likeRows) {
      ids.add(item.id);
    }
    return ids;
  }

  Stream<List<LocalizedMediaItem>> watchLibrary({
    required String preferredLang,
    String fallbackLang = 'en-US',
    String? typeFilter,
    bool? animeOnly,
    int? genreFilter,
    String? matchStatusFilter,
    String? searchQuery,
  }) {
    // Re-emit whenever items, translations, genres, or episodes change.
    final trigger = customSelect(
      'SELECT 1',
      readsFrom: {mediaItems, mediaTranslations, mediaGenres, episodes},
    ).watch();

    return trigger.asyncMap((_) async {
      return getLibrarySnapshot(
        preferredLang: preferredLang,
        fallbackLang: fallbackLang,
        typeFilter: typeFilter,
        animeOnly: animeOnly,
        genreFilter: genreFilter,
        matchStatusFilter: matchStatusFilter,
        searchQuery: searchQuery,
      );
    });
  }

  Future<List<LocalizedMediaItem>> getLibrarySnapshot({
    required String preferredLang,
    String fallbackLang = 'en-US',
    String? typeFilter,
    bool? animeOnly,
    int? genreFilter,
    String? matchStatusFilter,
    String? searchQuery,
  }) async {
    Set<int>? searchIds;
    if (searchQuery != null && searchQuery.trim().isNotEmpty) {
      searchIds = await searchMediaIds(searchQuery);
      if (searchIds.isEmpty) return [];
    }

    final itemsQuery = select(mediaItems)
      ..orderBy([
        (t) => OrderingTerm.desc(t.updatedAt),
        (t) => OrderingTerm.asc(t.parsedTitle),
      ]);

    if (typeFilter != null) {
      itemsQuery.where((t) => t.type.equals(typeFilter));
    }
    if (animeOnly == true) {
      itemsQuery.where((t) => t.isAnime.equals(true));
    }
    if (matchStatusFilter != null) {
      itemsQuery.where((t) => t.matchStatus.equals(matchStatusFilter));
    }
    if (searchIds != null) {
      final matchedIds = searchIds;
      itemsQuery.where((t) => t.id.isIn(matchedIds));
    }

    final items = await itemsQuery.get();
    if (items.isEmpty) return [];

    final itemIds = items.map((e) => e.id).toList();
    final translations = await (select(mediaTranslations)
          ..where((t) => t.mediaId.isIn(itemIds)))
        .get();
    final genres = await (select(mediaGenres)
          ..where((t) => t.mediaId.isIn(itemIds)))
        .get();
    final epRows = await (select(episodes)
          ..where((t) => t.seriesId.isIn(itemIds)))
        .get();

    final transByMedia = <int, List<MediaTranslation>>{};
    for (final tr in translations) {
      transByMedia.putIfAbsent(tr.mediaId, () => []).add(tr);
    }

    final genresByMedia = <int, List<int>>{};
    for (final g in genres) {
      genresByMedia.putIfAbsent(g.mediaId, () => []).add(g.genreId);
    }

    final epCountBySeries = <int, int>{};
    for (final ep in epRows) {
      epCountBySeries[ep.seriesId] = (epCountBySeries[ep.seriesId] ?? 0) + 1;
    }

    final result = <LocalizedMediaItem>[];
    for (final item in items) {
      final itemGenres = genresByMedia[item.id] ?? const [];
      if (genreFilter != null && !itemGenres.contains(genreFilter)) {
        continue;
      }

      final resolved = _pickMediaTranslation(
        transByMedia[item.id] ?? const [],
        preferredLang,
        fallbackLang,
      );

      result.add(
        LocalizedMediaItem(
          item: item,
          displayTitle: resolved?.title.isNotEmpty == true
              ? resolved!.title
              : item.parsedTitle,
          overview: resolved?.overview ?? '',
          tagline: resolved?.tagline ?? '',
          activeLangCode: resolved?.langCode ?? preferredLang,
          genreIds: itemGenres,
          episodeCount: epCountBySeries[item.id] ?? 0,
        ),
      );
    }
    return result;
  }

  Stream<List<LocalizedMediaItem>> watchContinueWatching({
    required String preferredLang,
    String fallbackLang = 'en-US',
  }) {
    final trigger = customSelect(
      'SELECT 1',
      readsFrom: {mediaItems, mediaTranslations, episodes},
    ).watch();

    return trigger.asyncMap((_) async {
      final items = await (select(mediaItems)
            ..where(
              (t) =>
                  t.lastWatchedAt.isNotNull() &
                  t.isCompleted.equals(false) &
                  t.progressMs.isBiggerThanValue(0),
            )
            ..orderBy([(t) => OrderingTerm.desc(t.lastWatchedAt)])
            ..limit(15))
          .get();

      if (items.isEmpty) return [];

      final itemIds = items.map((e) => e.id).toList();
      final translations = await (select(mediaTranslations)
            ..where((t) => t.mediaId.isIn(itemIds)))
          .get();
      final transByMedia = <int, List<MediaTranslation>>{};
      for (final tr in translations) {
        transByMedia.putIfAbsent(tr.mediaId, () => []).add(tr);
      }

      return items.map((item) {
        final resolved = _pickMediaTranslation(
          transByMedia[item.id] ?? const [],
          preferredLang,
          fallbackLang,
        );
        return LocalizedMediaItem(
          item: item,
          displayTitle: resolved?.title.isNotEmpty == true
              ? resolved!.title
              : item.parsedTitle,
          overview: resolved?.overview ?? '',
          tagline: resolved?.tagline ?? '',
          activeLangCode: resolved?.langCode ?? preferredLang,
          genreIds: const [],
        );
      }).toList();
    });
  }

  Future<Set<int>> getAllUsedGenreIds() async {
    final rows = await select(mediaGenres).get();
    return rows.map((e) => e.genreId).toSet();
  }

  // ---------------------------------------------------------------------------
  // Media Detail
  // ---------------------------------------------------------------------------

  Future<MediaDetailData?> getMediaDetail(
    int mediaId, {
    required String preferredLang,
    String fallbackLang = 'en-US',
  }) async {
    final item = await (select(mediaItems)..where((t) => t.id.equals(mediaId)))
        .getSingleOrNull();
    if (item == null) return null;

    final translations = await (select(mediaTranslations)
          ..where((t) => t.mediaId.equals(mediaId)))
        .get();
    final genres = await (select(mediaGenres)
          ..where((t) => t.mediaId.equals(mediaId)))
        .get();
    final creditRows = await (select(credits)
          ..where((t) => t.mediaId.equals(mediaId))
          ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
        .get();

    final resolved =
        _pickMediaTranslation(translations, preferredLang, fallbackLang);
    final availableLangs = translations.map((e) => e.langCode).toList();

    final seasonList = <LocalizedSeason>[];
    if (item.type == 'series') {
      final seasonRows = await (select(seasons)
            ..where((t) => t.seriesId.equals(mediaId))
            ..orderBy([(t) => OrderingTerm.asc(t.seasonNumber)]))
          .get();
      final epRows = await (select(episodes)
            ..where((t) => t.seriesId.equals(mediaId))
            ..orderBy([
              (t) => OrderingTerm.asc(t.seasonNumber),
              (t) => OrderingTerm.asc(t.episodeNumber),
            ]))
          .get();

      final seasonIds = seasonRows.map((s) => s.id).toList();
      final seasonTrans = seasonIds.isEmpty
          ? <SeasonTranslation>[]
          : await (select(seasonTranslations)
                ..where((t) => t.seasonId.isIn(seasonIds)))
              .get();

      final epIds = epRows.map((e) => e.id).toList();
      final epTrans = epIds.isEmpty
          ? <EpisodeTranslation>[]
          : await (select(episodeTranslations)
                ..where((t) => t.episodeId.isIn(epIds)))
              .get();

      final sTransMap = <int, List<SeasonTranslation>>{};
      for (final st in seasonTrans) {
        sTransMap.putIfAbsent(st.seasonId, () => []).add(st);
      }
      final eTransMap = <int, List<EpisodeTranslation>>{};
      for (final et in epTrans) {
        eTransMap.putIfAbsent(et.episodeId, () => []).add(et);
      }

      // Group episodes by seasonNumber
      final epsBySeasonNum = <int, List<LocalizedEpisode>>{};
      for (final ep in epRows) {
        final eTr = _pickEpisodeTranslation(
          eTransMap[ep.id] ?? const [],
          preferredLang,
          fallbackLang,
        );
        epsBySeasonNum.putIfAbsent(ep.seasonNumber, () => []).add(
              LocalizedEpisode(
                episode: ep,
                name: eTr?.name.isNotEmpty == true
                    ? eTr!.name
                    : AppStrings.of(preferredLang).episodeLabel(ep.episodeNumber),
                overview: eTr?.overview ?? '',
              ),
            );
      }

      final seasonByNum = {for (final s in seasonRows) s.seasonNumber: s};
      final allSeasonNums = {...seasonByNum.keys, ...epsBySeasonNum.keys}
          .toList()
        ..sort();

      for (final sNum in allSeasonNums) {
        final sRow = seasonByNum[sNum];
        final sTr = sRow == null
            ? null
            : _pickSeasonTranslation(
                sTransMap[sRow.id] ?? const [],
                preferredLang,
                fallbackLang,
              );
        seasonList.add(
          LocalizedSeason(
            season: sRow ??
                Season(
                  id: -sNum,
                  seriesId: mediaId,
                  seasonNumber: sNum,
                  posterLocalPath: null,
                  airDate: null,
                ),
            name: sTr?.name.isNotEmpty == true
                ? sTr!.name
                : AppStrings.of(preferredLang).seasonLabel(sNum),
            overview: sTr?.overview ?? '',
            episodes: epsBySeasonNum[sNum] ?? const [],
          ),
        );
      }
    }

    return MediaDetailData(
      media: LocalizedMediaItem(
        item: item,
        displayTitle: resolved?.title.isNotEmpty == true
            ? resolved!.title
            : item.parsedTitle,
        overview: resolved?.overview ?? '',
        tagline: resolved?.tagline ?? '',
        activeLangCode: resolved?.langCode ?? preferredLang,
        genreIds: genres.map((g) => g.genreId).toList(),
        episodeCount:
            seasonList.fold(0, (sum, s) => sum + s.episodes.length),
      ),
      availableLanguages: availableLangs,
      credits: creditRows,
      seasons: seasonList,
    );
  }

  // ---------------------------------------------------------------------------
  // Playback Progress
  // ---------------------------------------------------------------------------

  Future<void> updateMovieProgress({
    required int mediaId,
    required int progressMs,
    required int durationMs,
    required bool isCompleted,
  }) async {
    await (update(mediaItems)..where((t) => t.id.equals(mediaId))).write(
      MediaItemsCompanion(
        progressMs: Value(isCompleted ? 0 : progressMs),
        durationMs: Value(durationMs),
        isCompleted: Value(isCompleted),
        lastWatchedAt: Value(DateTime.now()),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<void> updateEpisodeProgress({
    required int episodeId,
    required int seriesId,
    required int progressMs,
    required int durationMs,
    required bool isCompleted,
  }) async {
    await transaction(() async {
      await (update(episodes)..where((t) => t.id.equals(episodeId))).write(
        EpisodesCompanion(
          progressMs: Value(isCompleted ? 0 : progressMs),
          durationMs: Value(durationMs),
          isCompleted: Value(isCompleted),
          lastWatchedAt: Value(DateTime.now()),
        ),
      );
      await (update(mediaItems)..where((t) => t.id.equals(seriesId))).write(
        MediaItemsCompanion(
          progressMs: Value(isCompleted ? 0 : progressMs),
          durationMs: Value(durationMs),
          isCompleted: const Value(false),
          lastWatchedAt: Value(DateTime.now()),
          updatedAt: Value(DateTime.now()),
        ),
      );
    });
  }

  // ---------------------------------------------------------------------------
  // Metadata & Sync Helpers
  // ---------------------------------------------------------------------------

  Future<List<MediaItem>> getPendingMediaItems() {
    return (select(mediaItems)
          ..where((t) => t.matchStatus.equals('pending'))
          ..orderBy([(t) => OrderingTerm.asc(t.id)]))
        .get();
  }

  Future<List<int>> getSeasonNumbersForSeries(int seriesId) async {
    final eps = await (select(episodes)
          ..where((t) => t.seriesId.equals(seriesId)))
        .get();
    return eps.map((e) => e.seasonNumber).toSet().toList()..sort();
  }

  Future<List<Episode>> getEpisodesForSeries(int seriesId) {
    return (select(episodes)
          ..where((t) => t.seriesId.equals(seriesId))
          ..orderBy([
            (t) => OrderingTerm.asc(t.seasonNumber),
            (t) => OrderingTerm.asc(t.episodeNumber),
          ]))
        .get();
  }

  Future<void> upsertMediaTranslation({
    required int mediaId,
    required String langCode,
    required String title,
    required String overview,
    String tagline = '',
  }) async {
    await into(mediaTranslations).insertOnConflictUpdate(
      MediaTranslationsCompanion.insert(
        mediaId: mediaId,
        langCode: langCode,
        title: title,
        overview: Value(overview),
        tagline: Value(tagline),
      ),
    );
  }

  Future<void> replaceMediaGenres(int mediaId, List<int> genreIds) async {
    await transaction(() async {
      await (delete(mediaGenres)..where((t) => t.mediaId.equals(mediaId))).go();
      for (final gId in genreIds.toSet()) {
        await into(mediaGenres).insertOnConflictUpdate(
          MediaGenresCompanion.insert(mediaId: mediaId, genreId: gId),
        );
      }
    });
  }

  Future<void> replaceCredits(int mediaId, List<CreditsCompanion> items) async {
    await transaction(() async {
      await (delete(credits)..where((t) => t.mediaId.equals(mediaId))).go();
      for (final c in items) {
        await into(credits).insert(c);
      }
    });
  }

  Future<int> upsertSeason({
    required int seriesId,
    required int seasonNumber,
    String? posterLocalPath,
    String? airDate,
  }) async {
    final existing = await (select(seasons)
          ..where(
            (t) =>
                t.seriesId.equals(seriesId) &
                t.seasonNumber.equals(seasonNumber),
          ))
        .getSingleOrNull();
    if (existing != null) {
      await (update(seasons)..where((t) => t.id.equals(existing.id))).write(
        SeasonsCompanion(
          posterLocalPath: posterLocalPath != null
              ? Value(posterLocalPath)
              : const Value.absent(),
          airDate: airDate != null ? Value(airDate) : const Value.absent(),
        ),
      );
      return existing.id;
    }
    return into(seasons).insert(
      SeasonsCompanion.insert(
        seriesId: seriesId,
        seasonNumber: seasonNumber,
        posterLocalPath: Value(posterLocalPath),
        airDate: Value(airDate),
      ),
    );
  }

  Future<void> upsertSeasonTranslation({
    required int seasonId,
    required String langCode,
    required String name,
    required String overview,
  }) async {
    await into(seasonTranslations).insertOnConflictUpdate(
      SeasonTranslationsCompanion.insert(
        seasonId: seasonId,
        langCode: langCode,
        name: name,
        overview: Value(overview),
      ),
    );
  }

  Future<void> upsertEpisodeTranslation({
    required int episodeId,
    required String langCode,
    required String name,
    required String overview,
  }) async {
    await into(episodeTranslations).insertOnConflictUpdate(
      EpisodeTranslationsCompanion.insert(
        episodeId: episodeId,
        langCode: langCode,
        name: name,
        overview: Value(overview),
      ),
    );
  }

  /// Clears old TMDB metadata before applying a Manual Rematch in a single transaction,
  /// while keeping local file paths and watch progress intact.
  Future<List<String>> resetMediaMetadataForRematch(int mediaId) async {
    final oldImagePaths = <String>[];
    await transaction(() async {
      final item = await (select(mediaItems)..where((t) => t.id.equals(mediaId)))
          .getSingleOrNull();
      if (item?.posterLocalPath != null) {
        oldImagePaths.add(item!.posterLocalPath!);
      }
      if (item?.backdropLocalPath != null) {
        oldImagePaths.add(item!.backdropLocalPath!);
      }

      final seasonRows = await (select(seasons)
            ..where((t) => t.seriesId.equals(mediaId)))
          .get();
      for (final s in seasonRows) {
        if (s.posterLocalPath != null) oldImagePaths.add(s.posterLocalPath!);
      }

      final epRows = await (select(episodes)
            ..where((t) => t.seriesId.equals(mediaId)))
          .get();
      for (final ep in epRows) {
        if (ep.stillLocalPath != null) oldImagePaths.add(ep.stillLocalPath!);
      }

      await (delete(mediaTranslations)..where((t) => t.mediaId.equals(mediaId)))
          .go();
      await (delete(mediaGenres)..where((t) => t.mediaId.equals(mediaId))).go();
      await (delete(credits)..where((t) => t.mediaId.equals(mediaId))).go();

      if (epRows.isNotEmpty) {
        final epIds = epRows.map((e) => e.id).toList();
        await (delete(episodeTranslations)
              ..where((t) => t.episodeId.isIn(epIds)))
            .go();
        await (update(episodes)..where((t) => t.seriesId.equals(mediaId)))
            .write(
          const EpisodesCompanion(
            seasonId: Value(null),
            stillLocalPath: Value(null),
          ),
        );
      }

      await (delete(seasons)..where((t) => t.seriesId.equals(mediaId))).go();

      await (update(mediaItems)..where((t) => t.id.equals(mediaId))).write(
        MediaItemsCompanion(
          tmdbId: const Value(null),
          posterLocalPath: const Value(null),
          backdropLocalPath: const Value(null),
          rating: const Value(null),
          runtime: const Value(null),
          matchStatus: const Value('pending'),
          updatedAt: Value(DateTime.now()),
        ),
      );
    });
    return oldImagePaths;
  }

  /// Removes movies/episodes that were not seen in [currentScanId], plus any
  /// series left with zero episodes. Returns image paths that may be orphaned.
  Future<Set<String>> reconcileScan(int currentScanId) async {
    final removedImages = <String>{};
    await transaction(() async {
      // 1. Deleted episodes
      final staleEpisodes = await (select(episodes)
            ..where((t) => t.lastSeenScanId.isNotValue(currentScanId)))
          .get();
      for (final ep in staleEpisodes) {
        if (ep.stillLocalPath != null) removedImages.add(ep.stillLocalPath!);
      }
      if (staleEpisodes.isNotEmpty) {
        await (delete(episodes)
              ..where((t) => t.lastSeenScanId.isNotValue(currentScanId)))
            .go();
      }

      // 2. Deleted movies
      final staleMovies = await (select(mediaItems)
            ..where(
              (t) =>
                  t.type.equals('movie') &
                  t.lastSeenScanId.isNotValue(currentScanId),
            ))
          .get();
      for (final m in staleMovies) {
        if (m.posterLocalPath != null) removedImages.add(m.posterLocalPath!);
        if (m.backdropLocalPath != null) {
          removedImages.add(m.backdropLocalPath!);
        }
      }
      if (staleMovies.isNotEmpty) {
        await (delete(mediaItems)
              ..where(
                (t) =>
                    t.type.equals('movie') &
                    t.lastSeenScanId.isNotValue(currentScanId),
              ))
            .go();
      }

      // 3. Series with zero remaining episodes
      final allSeries = await (select(mediaItems)
            ..where((t) => t.type.equals('series')))
          .get();
      for (final s in allSeries) {
        final remaining = await (select(episodes)
              ..where((t) => t.seriesId.equals(s.id))
              ..limit(1))
            .get();
        if (remaining.isEmpty) {
          if (s.posterLocalPath != null) removedImages.add(s.posterLocalPath!);
          if (s.backdropLocalPath != null) {
            removedImages.add(s.backdropLocalPath!);
          }
          await (delete(mediaItems)..where((t) => t.id.equals(s.id))).go();
        }
      }
    });
    return removedImages;
  }

  /// Clears all cached local image path references in the database so the next
  /// scan will re-download artwork from TMDB.
  Future<void> clearAllImagePaths() async {
    await transaction(() async {
      await update(mediaItems).write(
        const MediaItemsCompanion(
          posterLocalPath: Value(null),
          backdropLocalPath: Value(null),
        ),
      );
      await update(seasons).write(
        const SeasonsCompanion(posterLocalPath: Value(null)),
      );
      await update(episodes).write(
        const EpisodesCompanion(stillLocalPath: Value(null)),
      );
      await update(credits).write(
        const CreditsCompanion(profileLocalPath: Value(null)),
      );
    });
  }

  /// Collects every local image path currently referenced in the database.
  Future<Set<String>> getAllReferencedImagePaths() async {
    final refs = <String>{};
    final items = await select(mediaItems).get();
    for (final i in items) {
      if (i.posterLocalPath != null) refs.add(i.posterLocalPath!);
      if (i.backdropLocalPath != null) refs.add(i.backdropLocalPath!);
    }
    final seasonRows = await select(seasons).get();
    for (final s in seasonRows) {
      if (s.posterLocalPath != null) refs.add(s.posterLocalPath!);
    }
    final epRows = await select(episodes).get();
    for (final e in epRows) {
      if (e.stillLocalPath != null) refs.add(e.stillLocalPath!);
    }
    final creditRows = await select(credits).get();
    for (final c in creditRows) {
      if (c.profileLocalPath != null) refs.add(c.profileLocalPath!);
    }
    return refs;
  }

  // ---------------------------------------------------------------------------
  // Internal Translation Fallback Pickers
  // ---------------------------------------------------------------------------

  MediaTranslation? _pickMediaTranslation(
    List<MediaTranslation> list,
    String preferred,
    String fallback,
  ) {
    if (list.isEmpty) return null;
    for (final t in list) {
      if (t.langCode == preferred) return t;
    }
    for (final t in list) {
      if (t.langCode == fallback) return t;
    }
    return list.first;
  }

  SeasonTranslation? _pickSeasonTranslation(
    List<SeasonTranslation> list,
    String preferred,
    String fallback,
  ) {
    if (list.isEmpty) return null;
    for (final t in list) {
      if (t.langCode == preferred) return t;
    }
    for (final t in list) {
      if (t.langCode == fallback) return t;
    }
    return list.first;
  }

  EpisodeTranslation? _pickEpisodeTranslation(
    List<EpisodeTranslation> list,
    String preferred,
    String fallback,
  ) {
    if (list.isEmpty) return null;
    for (final t in list) {
      if (t.langCode == preferred) return t;
    }
    for (final t in list) {
      if (t.langCode == fallback) return t;
    }
    return list.first;
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationSupportDirectory();
    final file = File(p.join(dir.path, 'raf_media.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
