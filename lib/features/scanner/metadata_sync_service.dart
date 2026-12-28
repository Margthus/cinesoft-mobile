import 'dart:async';
import 'dart:collection';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:drift/drift.dart';

import '../../core/database/app_database.dart';
import '../../core/network/tmdb_client.dart';
import '../../core/storage/image_cache_service.dart';
import '../settings/settings_provider.dart';

typedef MetadataProgressCallback = void Function(
  int completed,
  int total,
  String currentTitle,
);

class MetadataSyncResult {
  const MetadataSyncResult({
    required this.matchedCount,
    this.networkFailed = false,
    this.errorMessage,
  });

  final int matchedCount;
  final bool networkFailed;
  final String? errorMessage;
}

class MetadataSyncService {
  MetadataSyncService({
    required AppDatabase db,
    required TmdbClient tmdb,
    required ImageCacheService imageCache,
    required AppSettings Function() getSettings,
  })  : _db = db,
        _tmdb = tmdb,
        _imageCache = imageCache,
        _getSettings = getSettings;

  final AppDatabase _db;
  final TmdbClient _tmdb;
  final ImageCacheService _imageCache;
  final AppSettings Function() _getSettings;

  Future<bool> _hasNetwork() async {
    try {
      final results = await Connectivity().checkConnectivity();
      return results.any((r) => r != ConnectivityResult.none);
    } catch (_) {
      return true;
    }
  }

  /// Processes all `pending` media items using a 2-worker concurrency queue.
  Future<MetadataSyncResult> syncPendingItems({
    MetadataProgressCallback? onProgress,
  }) async {
    if (!await _hasNetwork()) {
      return const MetadataSyncResult(
        matchedCount: 0,
        networkFailed: true,
        errorMessage: 'İnternet bağlantısı yok (çevrimdışı mod).',
      );
    }

    final pending = await _db.getPendingMediaItems();
    if (pending.isEmpty) {
      return const MetadataSyncResult(matchedCount: 0);
    }

    final queue = Queue<MediaItem>.from(pending);
    final total = pending.length;
    var completed = 0;
    var matchedCount = 0;
    var networkAborted = false;
    String? networkError;

    const concurrency = 2;
    final workers = List.generate(concurrency, (_) async {
      while (queue.isNotEmpty && !networkAborted) {
        if (!await _hasNetwork()) {
          networkAborted = true;
          networkError = 'İnternet bağlantısı kesildi.';
          break;
        }
        final item = queue.removeFirst();
        onProgress?.call(completed, total, item.parsedTitle);
        try {
          final ok = await _matchAndHydrateItem(item);
          if (ok) matchedCount++;
        } on NetworkUnreachableException catch (e) {
          networkAborted = true;
          networkError = e.message;
          break;
        }
        completed++;
        onProgress?.call(completed, total, item.parsedTitle);
      }
    });

    await Future.wait(workers);
    return MetadataSyncResult(
      matchedCount: matchedCount,
      networkFailed: networkAborted,
      errorMessage: networkError,
    );
  }

  Future<bool> _matchAndHydrateItem(MediaItem item) async {
    final settings = _getSettings();
    final lang = settings.language;

    // 1. Search with year first, fallback without year
    var results = await _tmdb.search(
      query: item.parsedTitle,
      lang: lang,
      type: item.type,
      year: item.year,
    );
    if (results.isEmpty && item.year != null) {
      results = await _tmdb.search(
        query: item.parsedTitle,
        lang: lang,
        type: item.type,
      );
    }
    if (results.isEmpty && lang != settings.fallbackLanguage) {
      results = await _tmdb.search(
        query: item.parsedTitle,
        lang: settings.fallbackLanguage,
        type: item.type,
        year: item.year,
      );
    }

    if (results.isEmpty) {
      await (_db.update(_db.mediaItems)..where((t) => t.id.equals(item.id)))
          .write(
        MediaItemsCompanion(
          matchStatus: const Value('unmatched'),
          updatedAt: Value(DateTime.now()),
        ),
      );
      return false;
    }

    final best = results.first;
    return hydrateMediaWithTmdbId(
      mediaId: item.id,
      tmdbId: best.tmdbId,
      type: item.type,
      matchStatus: 'matched',
    );
  }

  /// Downloads and applies a user-selected alternative TMDB poster for [mediaId].
  Future<bool> updateCustomPoster({
    required int mediaId,
    required String tmdbPosterPath,
  }) async {
    final item = await (_db.select(_db.mediaItems)
          ..where((t) => t.id.equals(mediaId)))
        .getSingleOrNull();
    if (item == null) return false;

    final safeSlug = tmdbPosterPath
        .replaceAll('/', '')
        .replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '');
    final fileName =
        '${item.type}_${item.tmdbId ?? mediaId}_poster_$safeSlug';

    final newLocalPath = await _imageCache.cacheTmdbImage(
      tmdbPath: tmdbPosterPath,
      kind: ImageKind.poster,
      cacheFileName: fileName,
    );
    if (newLocalPath == null) return false;

    final oldPoster = item.posterLocalPath;
    await (_db.update(_db.mediaItems)..where((t) => t.id.equals(mediaId))).write(
      MediaItemsCompanion(
        posterLocalPath: Value(newLocalPath),
        updatedAt: Value(DateTime.now()),
      ),
    );

    if (oldPoster != null && oldPoster != newLocalPath) {
      await _imageCache.deleteFiles([oldPoster]);
    }
    return true;
  }

  /// Manual Rematch: clears old metadata & images, then hydrates with the user's chosen TMDB ID.
  Future<bool> rematchMediaItem({
    required int mediaId,
    required int tmdbId,
    required String type,
  }) async {
    final oldImages = await _db.resetMediaMetadataForRematch(mediaId);
    await _imageCache.deleteFiles(oldImages);
    final ok = await hydrateMediaWithTmdbId(
      mediaId: mediaId,
      tmdbId: tmdbId,
      type: type,
      matchStatus: 'manual',
    );
    final refs = await _db.getAllReferencedImagePaths();
    await _imageCache.pruneOrphanImages(refs);
    return ok;
  }

  /// Re-downloads artwork (posters, backdrops, stills, profiles) for matched items
  /// whose local cached image files were cleared or deleted from disk.
  Future<int> restoreMissingArtwork({
    MetadataProgressCallback? onProgress,
  }) async {
    if (!await _hasNetwork()) return 0;

    final matchedItems = await (_db.select(_db.mediaItems)
          ..where((t) => t.tmdbId.isNotNull()))
        .get();
    if (matchedItems.isEmpty) return 0;

    final missing = <MediaItem>[];
    for (final item in matchedItems) {
      final posterMissing = item.posterLocalPath == null ||
          !File(item.posterLocalPath!).existsSync();
      final backdropMissing = item.backdropLocalPath == null ||
          !File(item.backdropLocalPath!).existsSync();
      if (posterMissing || backdropMissing) {
        missing.add(item);
      }
    }
    if (missing.isEmpty) return 0;

    final queue = Queue<MediaItem>.from(missing);
    final total = missing.length;
    var completed = 0;
    var restored = 0;
    var aborted = false;

    const concurrency = 2;
    final workers = List.generate(concurrency, (_) async {
      while (queue.isNotEmpty && !aborted) {
        if (!await _hasNetwork()) {
          aborted = true;
          break;
        }
        final item = queue.removeFirst();
        onProgress?.call(completed, total, item.parsedTitle);
        try {
          final ok = await hydrateMediaWithTmdbId(
            mediaId: item.id,
            tmdbId: item.tmdbId!,
            type: item.type,
            matchStatus: item.matchStatus,
          );
          if (ok) restored++;
        } on NetworkUnreachableException {
          aborted = true;
          break;
        }
        completed++;
        onProgress?.call(completed, total, item.parsedTitle);
      }
    });

    await Future.wait(workers);
    return restored;
  }

  /// Fetches missing translations and language-specific posters for [langCode]
  /// across all matched items in the library.
  Future<int> syncMissingTranslationsForLanguage(
    String langCode, {
    MetadataProgressCallback? onProgress,
  }) async {
    final matchedItems = await (_db.select(_db.mediaItems)
          ..where((t) => t.tmdbId.isNotNull()))
        .get();
    if (matchedItems.isEmpty) return 0;

    final existingLangRows = await (_db.select(_db.mediaTranslations)
          ..where((t) => t.langCode.equals(langCode)))
        .get();
    final alreadyHasTrans = existingLangRows.map((e) => e.mediaId).toSet();
    final shortLang = langCode.split('-').first.toLowerCase();

    final needsWork = <MediaItem>[];
    for (final item in matchedItems) {
      final expectedSuffix = '_poster_$shortLang.jpg';
      final hasLangPoster =
          item.posterLocalPath?.endsWith(expectedSuffix) ?? false;
      if (!alreadyHasTrans.contains(item.id) || !hasLangPoster) {
        needsWork.add(item);
      }
    }
    if (needsWork.isEmpty) return 0;

    final online = await _hasNetwork();
    if (!online) return 0;

    final queue = Queue<MediaItem>.from(needsWork);
    final total = needsWork.length;
    var completed = 0;
    var updated = 0;
    var aborted = false;

    const concurrency = 2;
    final workers = List.generate(concurrency, (_) async {
      while (queue.isNotEmpty && !aborted) {
        if (!await _hasNetwork()) {
          aborted = true;
          break;
        }
        final item = queue.removeFirst();
        onProgress?.call(completed, total, item.parsedTitle);
        try {
          final ok = await fetchLanguageForMedia(
            mediaId: item.id,
            langCode: langCode,
          );
          if (ok) updated++;
        } on NetworkUnreachableException {
          aborted = true;
          break;
        }
        completed++;
        onProgress?.call(completed, total, item.parsedTitle);
      }
    });

    await Future.wait(workers);
    return updated;
  }

  /// Fetches and caches a specific language translation & poster on demand.
  Future<bool> fetchLanguageForMedia({
    required int mediaId,
    required String langCode,
  }) async {
    if (!await _hasNetwork()) return false;
    final item = await (_db.select(_db.mediaItems)
          ..where((t) => t.id.equals(mediaId)))
        .getSingleOrNull();
    if (item == null || item.tmdbId == null) return false;

    final detail = await _tmdb.getMediaDetail(
      tmdbId: item.tmdbId!,
      type: item.type,
      lang: langCode,
    );
    if (detail == null) return false;

    final shortLang = langCode.split('-').first.toLowerCase();
    String? localizedPoster;
    if (detail.posterPath != null && detail.posterPath!.isNotEmpty) {
      localizedPoster = await _imageCache.cacheTmdbImage(
        tmdbPath: detail.posterPath,
        kind: ImageKind.poster,
        cacheFileName: '${item.type}_${item.tmdbId}_poster_$shortLang.jpg',
      );
    }

    await _db.upsertMediaTranslation(
      mediaId: mediaId,
      langCode: langCode,
      title: detail.title.isNotEmpty ? detail.title : item.parsedTitle,
      overview: detail.overview,
      tagline: detail.tagline,
    );

    if (localizedPoster != null && localizedPoster != item.posterLocalPath) {
      await (_db.update(_db.mediaItems)..where((t) => t.id.equals(mediaId)))
          .write(
        MediaItemsCompanion(
          posterLocalPath: Value(localizedPoster),
          updatedAt: Value(DateTime.now()),
        ),
      );
    }

    if (item.type == 'series') {
      await _hydrateSeasonsForSeries(
        seriesId: mediaId,
        seriesTmdbId: item.tmdbId!,
        lang: langCode,
        fallbackLang: _getSettings().fallbackLanguage,
        downloadImages: false,
      );
    }
    return true;
  }

  Future<bool> hydrateMediaWithTmdbId({
    required int mediaId,
    required int tmdbId,
    required String type,
    required String matchStatus,
  }) async {
    final settings = _getSettings();
    final primaryLang = settings.language;
    final fallbackLang = settings.fallbackLanguage;

    final primaryDetail = await _tmdb.getMediaDetail(
      tmdbId: tmdbId,
      type: type,
      lang: primaryLang,
    );
    if (primaryDetail == null) return false;

    // If overview is missing in primary language, fetch fallback (e.g. en-US) too
    TmdbMediaDetailDto? fallbackDetail;
    if (primaryDetail.overview.isEmpty && primaryLang != fallbackLang) {
      fallbackDetail = await _tmdb.getMediaDetail(
        tmdbId: tmdbId,
        type: type,
        lang: fallbackLang,
      );
    }

    // Download poster & backdrop in parallel (poster keyed by language)
    final shortLang = primaryLang.split('-').first.toLowerCase();
    final mediaImages = await Future.wait([
      _imageCache.cacheTmdbImage(
        tmdbPath: primaryDetail.posterPath ?? fallbackDetail?.posterPath,
        kind: ImageKind.poster,
        cacheFileName: '${type}_${tmdbId}_poster_$shortLang.jpg',
      ),
      _imageCache.cacheTmdbImage(
        tmdbPath: primaryDetail.backdropPath ?? fallbackDetail?.backdropPath,
        kind: ImageKind.backdrop,
        cacheFileName: '${type}_${tmdbId}_backdrop.jpg',
      ),
    ]);
    final posterLocal = mediaImages[0];
    final backdropLocal = mediaImages[1];

    await (_db.update(_db.mediaItems)..where((t) => t.id.equals(mediaId))).write(
      MediaItemsCompanion(
        tmdbId: Value(tmdbId),
        type: Value(type),
        isAnime: Value(
          primaryDetail.isAnime || (fallbackDetail?.isAnime ?? false),
        ),
        matchStatus: Value(matchStatus),
        year: Value(primaryDetail.year ?? fallbackDetail?.year),
        runtime: Value(primaryDetail.runtime ?? fallbackDetail?.runtime),
        rating: Value(primaryDetail.rating ?? fallbackDetail?.rating),
        posterLocalPath: Value(posterLocal),
        backdropLocalPath: Value(backdropLocal),
        updatedAt: Value(DateTime.now()),
      ),
    );

    // Save primary translation (and fallback if fetched)
    await _db.upsertMediaTranslation(
      mediaId: mediaId,
      langCode: primaryLang,
      title: primaryDetail.title.isNotEmpty
          ? primaryDetail.title
          : (fallbackDetail?.title ?? ''),
      overview: primaryDetail.overview.isNotEmpty
          ? primaryDetail.overview
          : (fallbackDetail?.overview ?? ''),
      tagline: primaryDetail.tagline.isNotEmpty
          ? primaryDetail.tagline
          : (fallbackDetail?.tagline ?? ''),
    );

    if (fallbackDetail != null) {
      await _db.upsertMediaTranslation(
        mediaId: mediaId,
        langCode: fallbackLang,
        title: fallbackDetail.title,
        overview: fallbackDetail.overview,
        tagline: fallbackDetail.tagline,
      );
    }

    await _db.replaceMediaGenres(mediaId, primaryDetail.genreIds);

    // Cache cast/crew profile photos in parallel (deduplicated by personTmdbId)
    final creditCompanions = await Future.wait(
      primaryDetail.credits.map((c) async {
        final profileLocal = await _imageCache.cacheTmdbImage(
          tmdbPath: c.profilePath,
          kind: ImageKind.profile,
          cacheFileName: 'person_${c.personTmdbId}.jpg',
        );
        return CreditsCompanion.insert(
          mediaId: mediaId,
          personTmdbId: c.personTmdbId,
          name: c.name,
          character: Value(c.character),
          roleType: Value(c.roleType),
          job: Value(c.job),
          profileLocalPath: Value(profileLocal),
          sortOrder: Value(c.order),
        );
      }),
    );
    await _db.replaceCredits(mediaId, creditCompanions);

    // If series, fetch only seasons present on disk
    if (type == 'series') {
      await _hydrateSeasonsForSeries(
        seriesId: mediaId,
        seriesTmdbId: tmdbId,
        lang: primaryLang,
        fallbackLang: fallbackLang,
        downloadImages: true,
      );
    }

    return true;
  }

  Future<void> _hydrateSeasonsForSeries({
    required int seriesId,
    required int seriesTmdbId,
    required String lang,
    required String fallbackLang,
    required bool downloadImages,
  }) async {
    final seasonNumbers = await _db.getSeasonNumbersForSeries(seriesId);
    final localEpisodes = await _db.getEpisodesForSeries(seriesId);

    for (final sNum in seasonNumbers) {
      final seasonDto = await _tmdb.getSeasonDetail(
        seriesTmdbId: seriesTmdbId,
        seasonNumber: sNum,
        lang: lang,
      );
      if (seasonDto == null) continue;

      TmdbSeasonDetailDto? fallbackSeasonDto;
      final needsFallback = (seasonDto.overview.isEmpty ||
              seasonDto.episodes.any((e) => e.overview.isEmpty)) &&
          lang != fallbackLang;
      if (needsFallback) {
        fallbackSeasonDto = await _tmdb.getSeasonDetail(
          seriesTmdbId: seriesTmdbId,
          seasonNumber: sNum,
          lang: fallbackLang,
        );
      }

      String? seasonPosterLocal;
      if (downloadImages) {
        seasonPosterLocal = await _imageCache.cacheTmdbImage(
          tmdbPath: seasonDto.posterPath ?? fallbackSeasonDto?.posterPath,
          kind: ImageKind.poster,
          cacheFileName: 'tv_${seriesTmdbId}_s${sNum}_poster.jpg',
        );
      }

      final seasonId = await _db.upsertSeason(
        seriesId: seriesId,
        seasonNumber: sNum,
        posterLocalPath: seasonPosterLocal,
        airDate: seasonDto.airDate,
      );

      await _db.upsertSeasonTranslation(
        seasonId: seasonId,
        langCode: lang,
        name: seasonDto.name,
        overview: seasonDto.overview.isNotEmpty
            ? seasonDto.overview
            : (fallbackSeasonDto?.overview ?? ''),
      );
      if (fallbackSeasonDto != null) {
        await _db.upsertSeasonTranslation(
          seasonId: seasonId,
          langCode: fallbackLang,
          name: fallbackSeasonDto.name,
          overview: fallbackSeasonDto.overview,
        );
      }

      final tmdbEpByNum = {for (final e in seasonDto.episodes) e.episodeNumber: e};
      final fbEpByNum = {
        for (final e in fallbackSeasonDto?.episodes ?? <TmdbEpisodeDto>[])
          e.episodeNumber: e,
      };

      final matchingLocalEps =
          localEpisodes.where((e) => e.seasonNumber == sNum);
      for (final localEp in matchingLocalEps) {
        final dto = tmdbEpByNum[localEp.episodeNumber];
        final fbDto = fbEpByNum[localEp.episodeNumber];

        String? stillLocal;
        if (downloadImages && (dto?.stillPath ?? fbDto?.stillPath) != null) {
          stillLocal = await _imageCache.cacheTmdbImage(
            tmdbPath: dto?.stillPath ?? fbDto?.stillPath,
            kind: ImageKind.still,
            cacheFileName:
                'tv_${seriesTmdbId}_s${sNum}e${localEp.episodeNumber}_still.jpg',
          );
        }

        await (_db.update(_db.episodes)..where((t) => t.id.equals(localEp.id)))
            .write(
          EpisodesCompanion(
            seasonId: Value(seasonId),
            stillLocalPath: stillLocal != null
                ? Value(stillLocal)
                : const Value.absent(),
          ),
        );

        if (dto != null) {
          await _db.upsertEpisodeTranslation(
            episodeId: localEp.id,
            langCode: lang,
            name: dto.name.isNotEmpty ? dto.name : (fbDto?.name ?? ''),
            overview: dto.overview.isNotEmpty
                ? dto.overview
                : (fbDto?.overview ?? ''),
          );
        }
        if (fbDto != null) {
          await _db.upsertEpisodeTranslation(
            episodeId: localEp.id,
            langCode: fallbackLang,
            name: fbDto.name,
            overview: fbDto.overview,
          );
        }
      }
    }
  }
}
