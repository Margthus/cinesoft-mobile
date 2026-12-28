import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/settings/settings_provider.dart';
import '../constants/app_constants.dart';
import '../storage/image_cache_service.dart';

class TmdbPosterOption {
  const TmdbPosterOption({
    required this.filePath,
    this.langCode,
    this.voteAverage = 0,
  });

  final String filePath;
  final String? langCode;
  final double voteAverage;
}

class TmdbSearchResult {
  const TmdbSearchResult({
    required this.tmdbId,
    required this.type,
    required this.title,
    required this.overview,
    this.year,
    this.posterPath,
    this.voteAverage,
  });

  final int tmdbId;

  /// 'movie' | 'series'
  final String type;
  final String title;
  final String overview;
  final int? year;
  final String? posterPath;
  final double? voteAverage;
}

class TmdbCreditDto {
  const TmdbCreditDto({
    required this.personTmdbId,
    required this.name,
    required this.character,
    required this.roleType,
    required this.job,
    required this.order,
    this.profilePath,
  });

  final int personTmdbId;
  final String name;
  final String character;
  final String roleType;
  final String job;
  final int order;
  final String? profilePath;
}

class TmdbMediaDetailDto {
  const TmdbMediaDetailDto({
    required this.tmdbId,
    required this.type,
    required this.title,
    required this.overview,
    required this.tagline,
    required this.genreIds,
    required this.credits,
    this.originalLanguage,
    this.year,
    this.runtime,
    this.rating,
    this.posterPath,
    this.backdropPath,
  });

  final int tmdbId;
  final String type;
  final String title;
  final String overview;
  final String tagline;
  final String? originalLanguage;
  final int? year;
  final int? runtime;
  final double? rating;
  final String? posterPath;
  final String? backdropPath;
  final List<int> genreIds;
  final List<TmdbCreditDto> credits;

  /// Standard Plex/Jellyfin heuristic: TMDB Animation (16) + Japanese origin.
  bool get isAnime =>
      genreIds.contains(16) && (originalLanguage?.toLowerCase() == 'ja');
}

class TmdbEpisodeDto {
  const TmdbEpisodeDto({
    required this.seasonNumber,
    required this.episodeNumber,
    required this.name,
    required this.overview,
    this.stillPath,
  });

  final int seasonNumber;
  final int episodeNumber;
  final String name;
  final String overview;
  final String? stillPath;
}

class TmdbSeasonDetailDto {
  const TmdbSeasonDetailDto({
    required this.seasonNumber,
    required this.name,
    required this.overview,
    required this.episodes,
    this.posterPath,
    this.airDate,
  });

  final int seasonNumber;
  final String name;
  final String overview;
  final String? posterPath;
  final String? airDate;
  final List<TmdbEpisodeDto> episodes;
}

class NetworkUnreachableException implements Exception {
  const NetworkUnreachableException(this.message);
  final String message;

  @override
  String toString() => message;
}

class TmdbClient {
  TmdbClient(this._dio, this._getSettings);

  final Dio _dio;
  final AppSettings Function() _getSettings;

  Future<Map<String, dynamic>?> _getJsonWithRetry(
    String url, {
    Map<String, dynamic>? queryParams,
    Map<String, dynamic>? headers,
    int maxRetries = 2,
  }) async {
    var attempt = 0;
    while (true) {
      attempt++;
      try {
        final response = await _dio.get<dynamic>(
          url,
          queryParameters: queryParams,
          options: Options(
            headers: headers,
            receiveTimeout: const Duration(seconds: 10),
            sendTimeout: const Duration(seconds: 6),
            validateStatus: (status) => status != null && status < 500,
          ),
        );

        if (response.statusCode == 200 && response.data is Map) {
          return Map<String, dynamic>.from(response.data as Map);
        }

        if (response.statusCode == 429 && attempt <= maxRetries) {
          final retryAfterHeader = response.headers.value('retry-after');
          final seconds = int.tryParse(retryAfterHeader ?? '') ?? (attempt * 2);
          await Future<void>.delayed(Duration(seconds: seconds.clamp(1, 10)));
          continue;
        }

        return null;
      } on DioException catch (e) {
        if (e.type == DioExceptionType.connectionError ||
            e.type == DioExceptionType.connectionTimeout ||
            e.type == DioExceptionType.unknown) {
          throw NetworkUnreachableException(
            'Ağ erişilemiyor (${e.type.name}). İnternet bağlantısını kontrol edin.',
          );
        }
        if (attempt > maxRetries || e.type == DioExceptionType.cancel) {
          return null;
        }
        await Future<void>.delayed(Duration(milliseconds: 500 * attempt));
      } catch (_) {
        return null;
      }
    }
  }

  Future<Map<String, dynamic>?> _requestProxyOrDirect({
    required String workerType,
    required String directPath,
    required String lang,
    int? id,
    int? season,
    String? query,
    int? year,
    Map<String, dynamic>? extraDirectParams,
  }) {
    final settings = _getSettings();

    if (settings.usesDirectTmdb) {
      final params = <String, dynamic>{
        'language': lang,
        ...?extraDirectParams,
      };
      if (query != null) params['query'] = query;
      if (year != null) {
        if (workerType == 'search_tv') {
          params['first_air_date_year'] = year;
        } else if (workerType == 'search_movie') {
          params['year'] = year;
        }
      }
      return _getJsonWithRetry(
        '${AppConstants.tmdbDirectBaseUrl}$directPath',
        queryParams: params,
        headers: {
          'Authorization': 'Bearer ${settings.tmdbBearerToken.trim()}',
          'Accept': 'application/json',
        },
      );
    }

    final params = <String, dynamic>{
      'type': workerType,
      'lang': lang,
    };
    if (id != null) params['id'] = id;
    if (season != null) params['season'] = season;
    if (query != null) params['q'] = query;
    if (year != null) params['year'] = year;

    final headers = <String, dynamic>{'Accept': 'application/json'};
    if (settings.proxyAppKey.isNotEmpty) {
      headers['X-App-Key'] = settings.proxyAppKey;
    }

    final base = settings.proxyUrl.replaceAll(RegExp(r'/+$'), '');
    return _getJsonWithRetry(base, queryParams: params, headers: headers);
  }

  Future<List<TmdbSearchResult>> search({
    required String query,
    required String lang,
    String? type, // 'movie' | 'series' | null (multi)
    int? year,
  }) async {
    final workerType = type == 'movie'
        ? 'search_movie'
        : type == 'series'
            ? 'search_tv'
            : 'search';
    final directPath = type == 'movie'
        ? '/search/movie'
        : type == 'series'
            ? '/search/tv'
            : '/search/multi';

    final data = await _requestProxyOrDirect(
      workerType: workerType,
      directPath: directPath,
      lang: lang,
      query: query,
      year: year,
    );
    if (data == null) return [];

    final rawList = data['results'];
    if (rawList is! List) return [];

    final results = <TmdbSearchResult>[];
    for (final raw in rawList) {
      if (raw is! Map) continue;
      final map = Map<String, dynamic>.from(raw);
      final mediaType = type ??
          (map['media_type'] == 'tv'
              ? 'series'
              : map['media_type'] == 'movie'
                  ? 'movie'
                  : null);
      if (mediaType == null) continue; // skip 'person' in multi search

      final id = map['id'];
      if (id is! int) continue;

      final title = (mediaType == 'series'
              ? (map['name'] ?? map['original_name'])
              : (map['title'] ?? map['original_title']))
          ?.toString()
          .trim();
      if (title == null || title.isEmpty) continue;

      final dateStr = (mediaType == 'series'
              ? map['first_air_date']
              : map['release_date'])
          ?.toString();
      final parsedYear = (dateStr != null && dateStr.length >= 4)
          ? int.tryParse(dateStr.substring(0, 4))
          : null;

      results.add(
        TmdbSearchResult(
          tmdbId: id,
          type: mediaType,
          title: title,
          overview: (map['overview'] ?? '').toString().trim(),
          year: parsedYear,
          posterPath: map['poster_path']?.toString(),
          voteAverage: (map['vote_average'] is num)
              ? (map['vote_average'] as num).toDouble()
              : null,
        ),
      );
    }
    return results;
  }

  Future<TmdbMediaDetailDto?> getMediaDetail({
    required int tmdbId,
    required String type, // 'movie' | 'series'
    required String lang,
  }) async {
    final tmdbType = type == 'series' ? 'tv' : 'movie';
    final shortLang = lang.split('-').first;

    final data = await _requestProxyOrDirect(
      workerType: tmdbType,
      directPath: '/$tmdbType/$tmdbId',
      lang: lang,
      id: tmdbId,
      extraDirectParams: {
        'append_to_response': 'credits,images',
        'include_image_language': '$shortLang,en,null',
      },
    );
    if (data == null) return null;

    final title = (type == 'series'
            ? (data['name'] ?? data['original_name'])
            : (data['title'] ?? data['original_title']))
        ?.toString()
        .trim() ??
        '';

    final dateStr = (type == 'series'
            ? data['first_air_date']
            : data['release_date'])
        ?.toString();
    final year = (dateStr != null && dateStr.length >= 4)
        ? int.tryParse(dateStr.substring(0, 4))
        : null;

    int? runtime;
    if (data['runtime'] is int) {
      runtime = data['runtime'] as int;
    } else if (data['episode_run_time'] is List &&
        (data['episode_run_time'] as List).isNotEmpty) {
      final first = (data['episode_run_time'] as List).first;
      if (first is int) runtime = first;
    }

    final genreIds = <int>[];
    if (data['genres'] is List) {
      for (final g in data['genres'] as List) {
        if (g is Map && g['id'] is int) genreIds.add(g['id'] as int);
      }
    }

    final credits = <TmdbCreditDto>[];
    final creditsMap = data['credits'];
    if (creditsMap is Map) {
      if (creditsMap['cast'] is List) {
        final castList = creditsMap['cast'] as List;
        var order = 0;
        for (final c in castList.take(AppConstants.maxCachedCast)) {
          if (c is! Map || c['id'] is! int) continue;
          credits.add(
            TmdbCreditDto(
              personTmdbId: c['id'] as int,
              name: (c['name'] ?? '').toString(),
              character: (c['character'] ?? '').toString(),
              roleType: 'cast',
              job: 'Acting',
              order: order++,
              profilePath: c['profile_path']?.toString(),
            ),
          );
        }
      }
      if (creditsMap['crew'] is List) {
        var crewOrder = 100;
        for (final c in creditsMap['crew'] as List) {
          if (c is! Map || c['id'] is! int) continue;
          final job = (c['job'] ?? '').toString();
          if (job == 'Director' || job == 'Creator') {
            credits.add(
              TmdbCreditDto(
                personTmdbId: c['id'] as int,
                name: (c['name'] ?? '').toString(),
                character: '',
                roleType: 'crew',
                job: job,
                order: crewOrder++,
                profilePath: c['profile_path']?.toString(),
              ),
            );
            if (crewOrder >= 103) break;
          }
        }
      }
    }

    return TmdbMediaDetailDto(
      tmdbId: tmdbId,
      type: type,
      title: title,
      overview: (data['overview'] ?? '').toString().trim(),
      tagline: (data['tagline'] ?? '').toString().trim(),
      originalLanguage: data['original_language']?.toString(),
      year: year,
      runtime: runtime,
      rating: (data['vote_average'] is num)
          ? (data['vote_average'] as num).toDouble()
          : null,
      posterPath: data['poster_path']?.toString(),
      backdropPath: data['backdrop_path']?.toString(),
      genreIds: genreIds,
      credits: credits,
    );
  }

  Future<TmdbSeasonDetailDto?> getSeasonDetail({
    required int seriesTmdbId,
    required int seasonNumber,
    required String lang,
  }) async {
    final data = await _requestProxyOrDirect(
      workerType: 'season',
      directPath: '/tv/$seriesTmdbId/season/$seasonNumber',
      lang: lang,
      id: seriesTmdbId,
      season: seasonNumber,
    );
    if (data == null) return null;

    final episodes = <TmdbEpisodeDto>[];
    if (data['episodes'] is List) {
      for (final raw in data['episodes'] as List) {
        if (raw is! Map) continue;
        final map = Map<String, dynamic>.from(raw);
        final epNum = map['episode_number'];
        if (epNum is! int) continue;
        episodes.add(
          TmdbEpisodeDto(
            seasonNumber: seasonNumber,
            episodeNumber: epNum,
            name: (map['name'] ?? '').toString().trim(),
            overview: (map['overview'] ?? '').toString().trim(),
            stillPath: map['still_path']?.toString(),
          ),
        );
      }
    }

    return TmdbSeasonDetailDto(
      seasonNumber: seasonNumber,
      name: (data['name'] ?? '$seasonNumber. Sezon').toString().trim(),
      overview: (data['overview'] ?? '').toString().trim(),
      posterPath: data['poster_path']?.toString(),
      airDate: data['air_date']?.toString(),
      episodes: episodes,
    );
  }

  /// Fetches alternative poster artworks for a movie or series from TMDB `images.posters`.
  Future<List<TmdbPosterOption>> getAvailablePosters({
    required int tmdbId,
    required String type,
    required String lang,
  }) async {
    final tmdbType = type == 'series' ? 'tv' : 'movie';
    final shortLang = lang.split('-').first;

    final data = await _requestProxyOrDirect(
      workerType: tmdbType,
      directPath: '/$tmdbType/$tmdbId',
      lang: lang,
      id: tmdbId,
      extraDirectParams: {
        'append_to_response': 'credits,images',
        'include_image_language': '$shortLang,en,null',
      },
    );
    if (data == null) return [];

    final images = data['images'];
    final seen = <String>{};
    final posters = <TmdbPosterOption>[];

    if (images is Map && images['posters'] is List) {
      for (final raw in images['posters'] as List) {
        if (raw is! Map) continue;
        final fp = raw['file_path']?.toString();
        if (fp == null || fp.isEmpty || !seen.add(fp)) continue;
        posters.add(
          TmdbPosterOption(
            filePath: fp,
            langCode: raw['iso_639_1']?.toString(),
            voteAverage: (raw['vote_average'] is num)
                ? (raw['vote_average'] as num).toDouble()
                : 0,
          ),
        );
      }
    }

    // Fallback: include main poster_path if images list was empty
    final mainPoster = data['poster_path']?.toString();
    if (mainPoster != null && mainPoster.isNotEmpty && seen.add(mainPoster)) {
      posters.insert(0, TmdbPosterOption(filePath: mainPoster));
    }

    // Sort: user's language first, then English, then textless (null), then by rating
    int langRank(String? l) {
      if (l == shortLang) return 0;
      if (l == 'en') return 1;
      if (l == null || l.isEmpty) return 2;
      return 3;
    }

    posters.sort((a, b) {
      final cmp = langRank(a.langCode).compareTo(langRank(b.langCode));
      if (cmp != 0) return cmp;
      return b.voteAverage.compareTo(a.voteAverage);
    });

    return posters;
  }
}

final dioProvider = Provider<Dio>((ref) {
  return Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 6),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );
});

final imageCacheServiceProvider = Provider<ImageCacheService>((ref) {
  return ImageCacheService(ref.watch(dioProvider));
});

final tmdbClientProvider = Provider<TmdbClient>((ref) {
  final dio = ref.watch(dioProvider);
  return TmdbClient(dio, () => ref.read(settingsProvider));
});
