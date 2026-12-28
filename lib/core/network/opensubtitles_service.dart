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
    this.isHashMatch = false,
  });

  final String id;
  final String url;
  final String fileName;
  final String langCode;
  final String langLabel;
  final bool isHashMatch;
}

class OpenSubtitlesService {
  OpenSubtitlesService(this._dio);

  final Dio _dio;

  static const _openSubBase = 'https://opensubtitles-v3.strem.io/subtitles';
  static const _cinemetaBase = 'https://v3-cinemeta.strem.io/catalog';

  /// Supported filter languages mapped to ISO-639-2/B codes used by OpenSubtitles v3.
  static const Map<String, ({String label, Set<String> codes})> languages = {
    'tr': (label: 'Türkçe', codes: {'tur', 'tr'}),
    'en': (label: 'English', codes: {'eng', 'en'}),
    'es': (label: 'Español', codes: {'spa', 'es'}),
    'de': (label: 'Deutsch', codes: {'ger', 'deu', 'de'}),
    'fr': (label: 'Français', codes: {'fre', 'fra', 'fr'}),
    'all': (label: 'All / Tümü', codes: {}),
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

  /// Resolves an IMDb ID (`tt...`) via Cinemeta catalog search (no API key required).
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
    if (imdbId == null) return [];

    final subType = mediaType == 'series' ? 'series' : 'movie';
    final idSegment = (mediaType == 'series' && season != null && episode != null)
        ? '$imdbId:$season:$episode'
        : imdbId;

    final hashInfo = await computeHash(videoPath);
    final url = hashInfo != null
        ? '$_openSubBase/$subType/$idSegment/videoHash=${hashInfo.hash}&videoSize=${hashInfo.size}.json'
        : '$_openSubBase/$subType/$idSegment.json';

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

    for (final raw in rawList) {
      if (raw is! Map) continue;
      final subUrl = raw['url']?.toString() ?? '';
      if (subUrl.isEmpty) continue;
      final lang = (raw['lang'] ?? '').toString().toLowerCase();
      if (filterCodes.isNotEmpty && !filterCodes.contains(lang)) continue;

      final id = (raw['id'] ?? subUrl).toString();
      final isHash = (raw['m']?.toString() == 'h') ||
          subUrl.contains('hash') ||
          id.contains('hash');

      final displayName = _extractFileName(raw, subUrl, id, _friendlyLang(lang));

      results.add(
        OpenSubResult(
          id: id,
          url: subUrl,
          fileName: displayName,
          langCode: lang,
          langLabel: _friendlyLang(lang),
          isHashMatch: isHash,
        ),
      );
    }

    results.sort((a, b) {
      if (a.isHashMatch != b.isHashMatch) return a.isHashMatch ? -1 : 1;
      return a.fileName.compareTo(b.fileName);
    });

    return results.take(30).toList();
  }

  String _extractFileName(
    Map<dynamic, dynamic> raw,
    String url,
    String id,
    String langLabel,
  ) {
    for (final key in const [
      'SubFileName',
      'subtitle_file_name',
      'filename',
      'file_name',
      'MovieReleaseName',
      'movie_release_name',
      'release',
      'title',
    ]) {
      final val = raw[key]?.toString().trim();
      if (val != null && val.isNotEmpty) return val;
    }

    // Try extracting readable filename from URL path
    try {
      final uri = Uri.parse(url);
      if (uri.pathSegments.isNotEmpty) {
        final last = Uri.decodeComponent(uri.pathSegments.last).trim();
        if (last.isNotEmpty && last != 'subtitles') {
          return last;
        }
      }
    } catch (_) {}

    return id.isNotEmpty ? 'OpenSubtitles #$id ($langLabel)' : langLabel;
  }

  /// Downloads subtitle text, normalizes encoding (UTF-8 / Windows-1254 Turkish)
  /// and line endings so libmpv seeking never drifts, and saves alongside [videoPath].
  Future<String> downloadSubtitle({
    required OpenSubResult sub,
    required String videoPath,
  }) async {
    final resp = await _dio.get<List<int>>(
      sub.url,
      options: Options(
        responseType: ResponseType.bytes,
        sendTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 15),
      ),
    );
    final bytes = resp.data;
    if (bytes == null || bytes.isEmpty) {
      throw Exception('Empty subtitle response');
    }

    String text;
    try {
      text = utf8.decode(bytes, allowMalformed: false);
    } catch (_) {
      text = _decodeWindows1254(bytes);
    }

    // Strip UTF-8 BOM and normalize line endings for clean libmpv seeking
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

  /// Decodes legacy Turkish Windows-1254 (CP1254) bytes into proper UTF-8 string.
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
      0xD0: 0x011E, // Ğ
      0xDD: 0x0130, // İ
      0xDE: 0x015E, // Ş
      0xF0: 0x011F, // ğ
      0xFD: 0x0131, // ı
      0xFE: 0x015F, // ş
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
