import 'package:path/path.dart' as p;

class ParsedMediaFile {
  const ParsedMediaFile({
    required this.type,
    required this.title,
    this.year,
    this.season,
    this.episode,
    this.endEpisode,
  });

  /// 'movie' or 'series'
  final String type;
  final String title;
  final int? year;
  final int? season;
  final int? episode;
  final int? endEpisode;

  bool get isSeries => type == 'series';

  /// Normalized key used to group episodes of the same series across folders.
  String get normalizedSeriesKey {
    final base = title
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9\u00c0-\u024f]+'), '');
    return year != null ? '${base}_$year' : base;
  }

  @override
  String toString() =>
      'ParsedMediaFile(type: $type, title: "$title", year: $year, S:$season E:$episode${endEpisode != null ? '-$endEpisode' : ''})';
}

class FilenameParser {
  FilenameParser._();

  // S01E02, S01E02E03, S01E02-E04, S1.E2, S01_E02
  static final _seasonEpRegex = RegExp(
    r'(?:^|[\s._\-\(\[])[Ss](\d{1,2})[\s._\-]?[Ee](\d{1,3})(?:[\s._\-]?[Ee\-](\d{1,3}))?(?=$|[\s._\-\)\]])',
  );

  // 1x02, 01x02-03
  static final _altSeasonEpRegex = RegExp(
    r'(?:^|[\s._\-\(\[])(\d{1,2})[xX](\d{1,3})(?:-(\d{1,3}))?(?=$|[\s._\-\)\]])',
  );

  // "Season 1 Episode 2" / "Sezon 1 Bölüm 2"
  static final _verboseSeasonEpRegex = RegExp(
    r'(?:season|sezon)\s*(\d{1,2})\s*(?:episode|ep|bölüm|bolum)\s*(\d{1,3})',
    caseSensitive: false,
  );

  // Anime absolute episode: "[Group] Show Name - 1045 (1080p)" or "Show Name - 05 [720p]"
  static final _animeEpRegex = RegExp(
    r'^(.+?)\s+-\s+(\d{1,4})(?:v\d)?(?:\s*[\(\[\s._\-]|$)',
  );

  // Folder season pattern: "Season 1", "Season 02", "S01", "1. Sezon", "Sezon 2"
  static final _folderSeasonRegex = RegExp(
    r'^(?:season|sezon|s)\s*[\._\-]?\s*(\d{1,2})$|^(\d{1,2})\.?\s*(?:sezon|season)$',
    caseSensitive: false,
  );

  // Bare episode filename inside a season folder: "01", "E02", "Ep 03", "Episode 04", "01 - Pilot"
  static final _bareEpisodeRegex = RegExp(
    r'^(?:(?:ep|episode|e|bölüm|bolum)[\s._\-]*)?(\d{1,3})(?:[\s._\-]+.*)?$',
    caseSensitive: false,
  );

  // Year between 1900 and 2099
  static final _yearRegex = RegExp(r'(?:^|[\s._\-\(\[])((?:19|20)\d{2})(?=$|[\s._\-\)\]])');

  // Release / technical noise tokens where title ends
  static final _noiseTokenRegex = RegExp(
    r'(?:^|[\s._\-\(\[])('
    r'2160p|1080p|1080i|720p|576p|480p|360p|4k|uhd|fhd|hd|sd|'
    r'web[\s._\-]?dl|web[\s._\-]?rip|webrip|webdl|bluray|blu[\s._\-]?ray|bdrip|brrip|dvdrip|dvdscr|hdtv|hdrip|cam|ts|telesync|remux|'
    r'x264|x265|h[\s._\-]?264|h[\s._\-]?265|hevc|avc|av1|xvid|divx|vp9|mpeg|'
    r'hdr|hdr10|hdr10plus|dv|dolby[\s._\-]?vision|10bit|8bit|hi10p|'
    r'aac|ac3|eac3|dts|dtshd|truehd|atmos|flac|mp3|ddp\d[\s._]?\d?|dd5[\s._]?1|5[\s._]?1|7[\s._]?1|'
    r'dual|multi|dublaj|turkce|tr[\s._\-]?dub|altyazili|subbed|dubbed|'
    r'proper|repack|internal|extended|unrated|directors[\s._\-]?cut|theatrical|imax|uncut|'
    r'yts|yify|rarbg|ettv|eztv|sparks|geckos|ntb|nf|amzn|dsnp|hmax|atvp|hulu|subsplease|erai[\s._\-]?raws'
    r')(?=$|[\s._\-\)\]])',
    caseSensitive: false,
  );

  static const _genericFilenames = {
    'movie',
    'film',
    'video',
    'main',
    'feature',
    'media',
    'file',
  };

  static const _genericFolderNames = {
    'movies',
    'films',
    'filmler',
    'series',
    'tv',
    'tv shows',
    'diziler',
    'downloads',
    'download',
    'indirilenler',
    'videos',
    'videolar',
    'media',
    'storage',
    'emulated',
    '0',
    'sdcard',
    'dcim',
  };

  /// Parses a full video file path (using both filename and parent folder context).
  static ParsedMediaFile parse(String filePath) {
    final normalizedPath = filePath.replaceAll('\\', '/');
    final fileNameNoExt = p.basenameWithoutExtension(normalizedPath);
    final parentDir = p.dirname(normalizedPath);
    final parentName = p.basename(parentDir);
    final grandParentName = p.basename(p.dirname(parentDir));

    // Strip leading bracketed release tags like "[SubsPlease]" or "[YTS.MX]"
    final withoutLeadingBrackets = _stripBracketGroups(fileNameNoExt);

    // 1. Check standard S01E02 / 1x02 / Season X Episode Y patterns in filename
    final sxeMatch = _seasonEpRegex.firstMatch(fileNameNoExt);
    if (sxeMatch != null) {
      final season = int.parse(sxeMatch.group(1)!);
      final episode = int.parse(sxeMatch.group(2)!);
      final endEp =
          sxeMatch.group(3) != null ? int.tryParse(sxeMatch.group(3)!) : null;
      final rawBefore = fileNameNoExt.substring(0, sxeMatch.start);
      final titleAndYear = _extractTitleAndYear(rawBefore);
      final resolvedTitle = titleAndYear.title.isNotEmpty
          ? titleAndYear.title
          : _resolveSeriesTitleFromFolders(parentName, grandParentName);

      return ParsedMediaFile(
        type: 'series',
        title: resolvedTitle.isNotEmpty ? resolvedTitle : fileNameNoExt,
        year: titleAndYear.year,
        season: season,
        episode: episode,
        endEpisode: (endEp != null && endEp > episode) ? endEp : null,
      );
    }

    final altMatch = _altSeasonEpRegex.firstMatch(fileNameNoExt);
    if (altMatch != null) {
      final season = int.parse(altMatch.group(1)!);
      final episode = int.parse(altMatch.group(2)!);
      final endEp =
          altMatch.group(3) != null ? int.tryParse(altMatch.group(3)!) : null;
      final rawBefore = fileNameNoExt.substring(0, altMatch.start);
      final titleAndYear = _extractTitleAndYear(rawBefore);
      final resolvedTitle = titleAndYear.title.isNotEmpty
          ? titleAndYear.title
          : _resolveSeriesTitleFromFolders(parentName, grandParentName);

      return ParsedMediaFile(
        type: 'series',
        title: resolvedTitle.isNotEmpty ? resolvedTitle : fileNameNoExt,
        year: titleAndYear.year,
        season: season,
        episode: episode,
        endEpisode: (endEp != null && endEp > episode) ? endEp : null,
      );
    }

    final verboseMatch = _verboseSeasonEpRegex.firstMatch(fileNameNoExt);
    if (verboseMatch != null) {
      final season = int.parse(verboseMatch.group(1)!);
      final episode = int.parse(verboseMatch.group(2)!);
      final rawBefore = fileNameNoExt.substring(0, verboseMatch.start);
      final titleAndYear = _extractTitleAndYear(rawBefore);
      final resolvedTitle = titleAndYear.title.isNotEmpty
          ? titleAndYear.title
          : _resolveSeriesTitleFromFolders(parentName, grandParentName);

      return ParsedMediaFile(
        type: 'series',
        title: resolvedTitle.isNotEmpty ? resolvedTitle : fileNameNoExt,
        year: titleAndYear.year,
        season: season,
        episode: episode,
      );
    }

    // 2. Check parent folder context: e.g. "Breaking Bad/Season 1/01.mkv"
    final folderSeason = _parseFolderSeason(parentName);
    if (folderSeason != null) {
      final bareEp = _bareEpisodeRegex.firstMatch(withoutLeadingBrackets.trim());
      if (bareEp != null) {
        final epNum = int.tryParse(bareEp.group(1)!);
        if (epNum != null && epNum > 0 && epNum < 1900) {
          final seriesInfo = _extractTitleAndYear(grandParentName);
          if (seriesInfo.title.isNotEmpty &&
              !_isGenericFolder(seriesInfo.title)) {
            return ParsedMediaFile(
              type: 'series',
              title: seriesInfo.title,
              year: seriesInfo.year,
              season: folderSeason,
              episode: epNum,
            );
          }
        }
      }
    }

    // 3. Check anime absolute episode format: "[SubsPlease] One Piece - 1045 (1080p)"
    final hasLeadingGroupTag = fileNameNoExt.trimLeft().startsWith('[');
    final animeMatch = _animeEpRegex.firstMatch(withoutLeadingBrackets);
    if (animeMatch != null) {
      final epNum = int.tryParse(animeMatch.group(2)!);
      final candidateRaw = animeMatch.group(1) ?? '';
      // Avoid misclassifying movies like "Spider-Man - 2002" or "Blade Runner - 2049"
      final looksLikeYear = epNum != null && epNum >= 1900 && epNum <= 2099;
      if (epNum != null && !looksLikeYear && (hasLeadingGroupTag || folderSeason != null)) {
        final titleAndYear = _extractTitleAndYear(candidateRaw);
        if (titleAndYear.title.isNotEmpty) {
          return ParsedMediaFile(
            type: 'series',
            title: titleAndYear.title,
            year: titleAndYear.year,
            season: folderSeason ?? 1,
            episode: epNum,
          );
        }
      }
    }

    // 4. Movie parsing (with parent folder fallback for generic filenames like "movie.mkv")
    final movieInfo = _extractTitleAndYear(withoutLeadingBrackets);
    final isGenericFile =
        _genericFilenames.contains(movieInfo.title.toLowerCase()) ||
            movieInfo.title.isEmpty;

    if (isGenericFile && !_isGenericFolder(parentName)) {
      final folderInfo = _extractTitleAndYear(parentName);
      if (folderInfo.title.isNotEmpty) {
        return ParsedMediaFile(
          type: 'movie',
          title: folderInfo.title,
          year: folderInfo.year ?? movieInfo.year,
        );
      }
    }

    return ParsedMediaFile(
      type: 'movie',
      title: movieInfo.title.isNotEmpty ? movieInfo.title : fileNameNoExt,
      year: movieInfo.year,
    );
  }

  static int? _parseFolderSeason(String folderName) {
    final m = _folderSeasonRegex.firstMatch(folderName.trim());
    if (m == null) return null;
    return int.tryParse(m.group(1) ?? m.group(2) ?? '');
  }

  static String _resolveSeriesTitleFromFolders(
    String parentName,
    String grandParentName,
  ) {
    if (_parseFolderSeason(parentName) != null) {
      if (!_isGenericFolder(grandParentName)) {
        return _extractTitleAndYear(grandParentName).title;
      }
    }
    if (!_isGenericFolder(parentName)) {
      return _extractTitleAndYear(parentName).title;
    }
    return '';
  }

  static bool _isGenericFolder(String name) {
    return _genericFolderNames.contains(name.trim().toLowerCase());
  }

  static String _stripBracketGroups(String input) {
    return input.replaceAll(RegExp(r'\[[^\]]*\]'), ' ').trim();
  }

  static ({String title, int? year}) _extractTitleAndYear(String raw) {
    var working = _stripBracketGroups(raw);

    // Cut at the earliest technical noise token
    final noiseMatch = _noiseTokenRegex.firstMatch(working);
    if (noiseMatch != null && noiseMatch.start > 0) {
      working = working.substring(0, noiseMatch.start);
    }

    // Find the last plausible year (so "2001 A Space Odyssey 1968" picks 1968)
    int? year;
    final yearMatches = _yearRegex.allMatches(working).toList();
    if (yearMatches.isNotEmpty) {
      final lastYearMatch = yearMatches.last;
      // Only treat as release year if there is title text before it
      if (lastYearMatch.start > 0) {
        year = int.tryParse(lastYearMatch.group(1)!);
        working = working.substring(0, lastYearMatch.start);
      }
    }

    // Remove empty parentheses or trailing separators
    working = working
        .replaceAll(RegExp(r'[\(\)\[\]\{\}]'), ' ')
        .replaceAll(RegExp(r'[._]+'), ' ')
        .replaceAll(RegExp(r'\s*-\s*$'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();

    return (title: working, year: year);
  }
}
