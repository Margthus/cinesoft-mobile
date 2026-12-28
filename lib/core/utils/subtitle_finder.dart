import 'dart:io';

import 'package:path/path.dart' as p;

import '../constants/app_constants.dart';

class ExternalSubtitleFile {
  const ExternalSubtitleFile({
    required this.path,
    required this.label,
    this.languageCode,
  });

  final String path;
  final String label;
  final String? languageCode;
}

class SubtitleFinder {
  SubtitleFinder._();

  /// Discovers external `.srt`, `.ass`, `.ssa`, `.vtt` subtitles matching [videoPath]
  /// in the same directory and in common `Subs/` / `Subtitles/` subdirectories.
  static Future<List<ExternalSubtitleFile>> findForVideo(
    String videoPath,
  ) async {
    final results = <ExternalSubtitleFile>[];
    final seen = <String>{};

    final videoDir = Directory(p.dirname(videoPath));
    if (!await videoDir.exists()) return results;

    final videoStem = p.basenameWithoutExtension(videoPath).toLowerCase();

    Future<void> scanDir(Directory dir, {required bool requireStemMatch}) async {
      if (!await dir.exists()) return;
      try {
        await for (final entity in dir.list(followLinks: false)) {
          if (entity is! File) continue;
          final ext = p.extension(entity.path).toLowerCase();
          if (!AppConstants.subtitleExtensions.contains(ext)) continue;
          if (!seen.add(entity.path)) continue;

          final subName = p.basenameWithoutExtension(entity.path);
          final subLower = subName.toLowerCase();

          if (requireStemMatch && !subLower.startsWith(videoStem)) {
            continue;
          }

          final lang = _extractLangHint(subName, videoStem);
          final label = lang != null
              ? '${lang.toUpperCase()} (${ext.substring(1)})'
              : p.basename(entity.path);

          results.add(
            ExternalSubtitleFile(
              path: entity.path,
              label: label,
              languageCode: lang,
            ),
          );
        }
      } catch (_) {
        // Ignore unreadable directories.
      }
    }

    // 1. Same directory (must match video stem, e.g. Movie.tr.srt, Movie.srt)
    await scanDir(videoDir, requireStemMatch: true);

    // 2. Subs/ or Subtitles/ subdirectories
    for (final subFolderName in const ['Subs', 'subs', 'Subtitles', 'subtitles']) {
      final subDir = Directory(p.join(videoDir.path, subFolderName));
      await scanDir(subDir, requireStemMatch: false);

      final nestedForVideo = Directory(
        p.join(subDir.path, p.basenameWithoutExtension(videoPath)),
      );
      await scanDir(nestedForVideo, requireStemMatch: false);
    }

    // Sort Turkish first, then English, then alphabetical
    results.sort((a, b) {
      int score(ExternalSubtitleFile f) {
        if (f.languageCode == 'tr' || f.languageCode == 'tur') return 0;
        if (f.languageCode == 'en' || f.languageCode == 'eng') return 1;
        return 2;
      }

      final cmp = score(a).compareTo(score(b));
      return cmp != 0 ? cmp : a.label.compareTo(b.label);
    });

    return results;
  }

  static String? _extractLangHint(String subBaseName, String videoStemLower) {
    var remainder = subBaseName;
    if (subBaseName.toLowerCase().startsWith(videoStemLower)) {
      remainder = subBaseName.substring(videoStemLower.length);
    }
    final tokens = remainder
        .split(RegExp(r'[\s._\-]+'))
        .where((t) => t.isNotEmpty)
        .map((t) => t.toLowerCase())
        .toList();

    const knownLangs = {
      'tr',
      'tur',
      'turkish',
      'en',
      'eng',
      'english',
      'de',
      'ger',
      'fr',
      'fre',
      'es',
      'spa',
      'ja',
      'jpn',
      'ko',
      'kor',
      'ru',
      'rus',
      'ar',
      'ara',
    };

    for (final t in tokens.reversed) {
      if (knownLangs.contains(t)) return t;
    }
    return null;
  }
}
