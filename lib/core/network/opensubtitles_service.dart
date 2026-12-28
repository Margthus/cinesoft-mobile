import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import 'tmdb_client.dart';

class OpenSubResult {
  const OpenSubResult({
    required this.id,
    required this.url,
    required this.fileName,
    required this.langCode,
    required this.langLabel,
    this.downloadsCount = 0,
    this.isHashMatch = false,
  });

  final String id;
  final String url;
  final String fileName;
  final String langCode;
  final String langLabel;
  final int downloadsCount;
  final bool isHashMatch;
}

class OpenSubtitlesService {
  OpenSubtitlesService(this._dio);

  final Dio _dio;

  static const _restBase = 'https://rest.opensubtitles.org/search';
  static const _stremioBase = 'https://opensubtitles-v3.strem.io/subtitles';
  static const _cinemetaBase = 'https://v3-cinemeta.strem.io/catalog';

  /// Supported filter languages mapped to ISO-639-2/B codes used by OpenSubtitles.
  static const Map<String, ({String label, String restCode, Set<String> codes})>
      languages = {
    'tr': (label: 'Türkçe', restCode: 'tur', codes: {'tur', 'tr'}),
    'en': (label: 'English', restCode: 'eng', codes: {'eng', 'en'}),
    'es': (label: 'Español', restCode: 'spa', codes: {'spa', 'es'}),
    'de': (label: 'Deutsch', restCode: 'ger', codes: {'ger', 'deu', 'de'}),
    'fr': (label: 'Français', restCode: 'fre', codes: {'fre', 'fra', 'fr'}),
    'all': (label: 'All / Tümü', restCode: 'all', codes: {}),
  };

  /// Standard 64-bit OpenSubtitles hash: fileSize + sum(first 64KB as uint64 LE) + sum(last 64KB as uint64 LE).
  static Future<({String hash, int size})?> computeHash(String filePath) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) return null;
      final size = await file.length();
      const chunkSize = 65536;
      if (size < chunkSize) return null;

      final raf = await file.open();
      try {
        var hash = BigInt.from(size);
        final mask64 = (BigInt.one << 64) - BigInt.one;

        void addChunk(Uint8List bytes) {
          final bd = ByteData.sublistView(bytes);
          for (var i = 0; i + 8 <= bytes.length; i += 8) {
            final lo = bd.getUint32(i, Endian.little);
            final hi = bd.getUint32(i + 4, Endian.little);
            final word = (BigInt.from(hi) << 32) | BigInt.from(lo);
            hash = (hash + word) & mask64;
          }
        }

        addChunk(await raf.read(chunkSize));
        await raf.setPosition(size - chunkSize);
        addChunk(await raf.read(chunkSize));

        final hex = hash.toRadixString(16).padLeft(16, '0');
        return (hash: hex, size: size);
      } finally {
        await raf.close();
      }
    } catch (_) {
      return null;
    }
  }

  Future<String?> resolveImdbId({
    required String title,
    required String mediaType,
  }) async {
    final catalogType = mediaType == 'series' ? 'series' : 'movie';
    final cleanTitle = title.trim();
    if (cleanTitle.isEmpty) return null;

    try {
      final resp = await _dio.get<dynamic>(
        '$_cinemetaBase/$catalogType/top/search=${Uri.encodeComponent(cleanTitle)}.json',
        options: Options(
          sendTimeout: const Duration(seconds: 8),
          receiveTimeout: const Duration(seconds: 8),
        ),
      );
      if (resp.statusCode == 200 && resp.data is Map) {
        final metas = (resp.data as Map)['metas'];
        if (metas is List && metas.isNotEmpty) {
          for (final m in metas) {
            if (m is Map) {
              final id = (m['imdb_id'] ?? m['id'])?.toString() ?? '';
              if (id.startsWith('tt')) return id;
            }
          }
        }
      }
    } catch (_) {}
    return null;
  }

  Future<List<OpenSubResult>> searchSubtitles({
    required String videoPath,
    required String title,
    required String mediaType,
    int? season,
    int? episode,
    String langFilter = 'tr',
  }) async {
    final imdbId = await resolveImdbId(title: title, mediaType: mediaType);
    final hashInfo = await computeHash(videoPath);

    // 1. Primary: OpenSubtitles REST API (returns real SubFileName & MovieReleaseName)
    final restResults = await _searchViaRest(
      imdbId: imdbId,
      hashInfo: hashInfo,
      mediaType: mediaType,
      season: season,
      episode: episode,
      langFilter: langFilter,
    );
    if (restResults.isNotEmpty) {
      return restResults;
    }

    // 2. Fallback: OpenSubtitles v3 Stremio addon
    if (imdbId == null) return [];
    return _searchViaStremioFallback(
      imdbId: imdbId,
      hashInfo: hashInfo,
      mediaType: mediaType,
      season: season,
      episode: episode,
      langFilter: langFilter,
    );
  }

  Future<List<OpenSubResult>> _searchViaRest({
    required String? imdbId,
    required ({String hash, int size})? hashInfo,
    required String mediaType,
    int? season,
    int? episode,
    required String langFilter,
  }) async {
    final restLang = languages[langFilter]?.restCode ?? 'all';
    final urls = <String>[];

    // Parameters MUST be in strict alphabetical order for rest.opensubtitles.org
    if (hashInfo != null) {
      final parts = <String>[
        'moviebytesize-${hashInfo.size}',
        'moviehash-${hashInfo.hash}',
        if (restLang != 'all') 'sublanguageid-$restLang',
      ];
      urls.add('$_restBase/${parts.join('/')}');
    }

    if (imdbId != null && imdbId.startsWith('tt')) {
      final numericImdb = imdbId.substring(2);
      final parts = <String>[
        if (mediaType == 'series' && episode != null) 'episode-$episode',
        'imdbid-$numericImdb',
        if (mediaType == 'series' && season != null) 'season-$season',
        if (restLang != 'all') 'sublanguageid-$restLang',
      ];
      urls.add('$_restBase/${parts.join('/')}');
    }

    final seenIds = <String>{};
    final results = <OpenSubResult>[];

    for (final url in urls) {
      try {
        final resp = await _dio.get<dynamic>(
          url,
          options: Options(
            headers: const {'User-Agent': 'TemporaryUserAgent'},
            sendTimeout: const Duration(seconds: 8),
            receiveTimeout: const Duration(seconds: 10),
          ),
        );
        if (resp.statusCode != 200 || resp.data is! List) continue;

        for (final raw in resp.data as List) {
          if (raw is! Map) continue;
          final fmt = (raw['SubFormat'] ?? '').toString().toLowerCase();
          // Skip binary/image formats like .sub/.idx
          if (fmt.isNotEmpty &&
              !const {'srt', 'ass', 'ssa', 'vtt'}.contains(fmt)) {
            continue;
          }

          final dlUrl = (raw['SubDownloadLink'] ?? '').toString().trim();
          if (dlUrl.isEmpty) continue;

          final id = (raw['IDSubtitleFile'] ?? dlUrl).toString();
          if (!seenIds.add(id)) continue;

          final fileName = (raw['SubFileName']?.toString().trim().isNotEmpty == true)
              ? raw['SubFileName'].toString().trim()
              : (raw['MovieReleaseName']?.toString().trim().isNotEmpty == true)
                  ? raw['MovieReleaseName'].toString().trim()
                  : 'OpenSubtitles.$fmt';

          final langCode = (raw['SubLanguageID'] ?? '').toString().toLowerCase();
          final matchedBy = (raw['MatchedBy'] ?? '').toString().toLowerCase();
          final dlCount =
              int.tryParse((raw['SubDownloadsCnt'] ?? '0').toString()) ?? 0;

          results.add(
            OpenSubResult(
              id: id,
              url: dlUrl,
              fileName: fileName,
              langCode: langCode,
              langLabel: _friendlyLang(langCode),
              downloadsCount: dlCount,
              isHashMatch: matchedBy == 'moviehash',
            ),
          );
        }
      } catch (_) {
        // Continue to next URL or fallback
      }
    }

    results.sort((a, b) {
      if (a.isHashMatch != b.isHashMatch) return a.isHashMatch ? -1 : 1;
      return b.downloadsCount.compareTo(a.downloadsCount);
    });

    return results.take(30).toList();
  }

  Future<List<OpenSubResult>> _searchViaStremioFallback({
    required String imdbId,
    required ({String hash, int size})? hashInfo,
    required String mediaType,
    int? season,
    int? episode,
    required String langFilter,
  }) async {
    final subType = mediaType == 'series' ? 'series' : 'movie';
    final idSegment = (mediaType == 'series' && season != null && episode != null)
        ? '$imdbId:$season:$episode'
        : imdbId;

    final url = hashInfo != null
        ? '$_stremioBase/$subType/$idSegment/videoHash=${hashInfo.hash}&videoSize=${hashInfo.size}.json'
        : '$_stremioBase/$subType/$idSegment.json';

    final resp = await _dio.get<dynamic>(
      url,
      options: Options(
        sendTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 12),
      ),
    );
    if (resp.statusCode != 200 || resp.data is! Map) return [];

    final rawList = (resp.data as Map)['subtitles'];
    if (rawList is! List) return [];

    final filterCodes = languages[langFilter]?.codes ?? const <String>{};
    final results = <OpenSubResult>[];
    var idx = 0;

    for (final raw in rawList) {
      if (raw is! Map) continue;
      final subUrl = raw['url']?.toString() ?? '';
      if (subUrl.isEmpty) continue;
      final lang = (raw['lang'] ?? '').toString().toLowerCase();
      if (filterCodes.isNotEmpty && !filterCodes.contains(lang)) continue;

      idx++;
      final id = (raw['id'] ?? subUrl).toString();
      final isHash = (raw['m']?.toString() == 'h') ||
          subUrl.contains('hash') ||
          id.contains('hash');

      final langLabel = _friendlyLang(lang);
      results.add(
        OpenSubResult(
          id: id,
          url: subUrl,
          fileName: '$langLabel • OpenSubtitles #$idx',
          langCode: lang,
          langLabel: langLabel,
          isHashMatch: isHash,
        ),
      );
    }

    return results.take(30).toList();
  }

  /// Downloads subtitle (auto-decompressing `.gz` from rest.opensubtitles.org),
  /// normalizes encoding (UTF-8 / Windows-1254 Turkish) and line endings, and saves alongside [videoPath].
  Future<String> downloadSubtitle({
    required OpenSubResult sub,
    required String videoPath,
  }) async {
    final resp = await _dio.get<List<int>>(
      sub.url,
      options: Options(
        headers: const {'User-Agent': 'TemporaryUserAgent'},
        responseType: ResponseType.bytes,
        sendTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 15),
      ),
    );
    var bytes = resp.data;
    if (bytes == null || bytes.isEmpty) {
      throw Exception('Empty subtitle response');
    }

    // Decompress gzip if magic header (0x1F 0x8B) is present
    if (bytes.length >= 2 && bytes[0] == 0x1F && bytes[1] == 0x8B) {
      bytes = gzip.decode(bytes);
    }

    String text;
    try {
      text = utf8.decode(bytes, allowMalformed: false);
    } catch (_) {
      text = _decodeWindows1254(bytes);
    }

    if (text.startsWith('\uFEFF')) {
      text = text.substring(1);
    }
    text = text.replaceAll('\r\n', '\n').replaceAll('\r', '\n').trim();

    final dir = p.dirname(videoPath);
    final stem = p.basenameWithoutExtension(videoPath);
    final langTag = sub.langCode.isNotEmpty ? sub.langCode : 'sub';
    var targetPath = p.join(dir, '$stem.$langTag.srt');

    var counter = 2;
    while (await File(targetPath).exists()) {
      targetPath = p.join(dir, '$stem.$langTag.$counter.srt');
      counter++;
    }

    await File(targetPath).writeAsString('$text\n', encoding: utf8);
    return targetPath;
  }

  String _decodeWindows1254(List<int> bytes) {
    const cp1254Map = <int, int>{
      0x80: 0x20AC,
      0x82: 0x201A,
      0x83: 0x0192,
      0x84: 0x201E,
      0x85: 0x2026,
      0x86: 0x2020,
      0x87: 0x2021,
      0x88: 0x02C6,
      0x89: 0x2030,
      0x8A: 0x0160,
      0x8B: 0x2039,
      0x8C: 0x0152,
      0x91: 0x2018,
      0x92: 0x2019,
      0x93: 0x201C,
      0x94: 0x201D,
      0x95: 0x2022,
      0x96: 0x2013,
      0x97: 0x2014,
      0x98: 0x02DC,
      0x99: 0x2122,
      0x9A: 0x0161,
      0x9B: 0x203A,
      0x9C: 0x0153,
      0x9F: 0x0178,
      0xD0: 0x011E,
      0xDD: 0x0130,
      0xDE: 0x015E,
      0xF0: 0x011F,
      0xFD: 0x0131,
      0xFE: 0x015F,
    };
    final sb = StringBuffer();
    for (final b in bytes) {
      sb.writeCharCode(cp1254Map[b] ?? b);
    }
    return sb.toString();
  }

  String _friendlyLang(String code) {
    for (final entry in languages.values) {
      if (entry.codes.contains(code)) return entry.label;
    }
    return code.toUpperCase();
  }
}

final openSubtitlesServiceProvider = Provider<OpenSubtitlesService>((ref) {
  return OpenSubtitlesService(ref.watch(dioProvider));
});
