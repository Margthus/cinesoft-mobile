import 'package:drift/drift.dart';

/// User-selected directories to scan for movies and series.
class WatchedFolders extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get path => text().unique()();
  DateTimeColumn get addedAt => dateTime().withDefault(currentDateAndTime)();
}

/// Core table for movies and TV series.
/// For series, [filePath] is null and files live in [Episodes].
class MediaItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get tmdbId => integer().nullable()();

  /// 'movie' | 'series'
  TextColumn get type => text()();

  /// True when detected as Japanese animation (TMDB genre 16 + original_language 'ja').
  BoolColumn get isAnime => boolean().withDefault(const Constant(false))();

  /// 'pending' | 'matched' | 'unmatched' | 'manual'
  TextColumn get matchStatus => text().withDefault(const Constant('pending'))();

  /// Direct file path for movies; null for series.
  TextColumn get filePath => text().nullable()();
  IntColumn get fileSize => integer().nullable()();
  TextColumn get partialHash => text().nullable()();

  /// Title extracted from filename/folder before TMDB matching.
  TextColumn get parsedTitle => text()();
  IntColumn get year => integer().nullable()();
  IntColumn get runtime => integer().nullable()();
  RealColumn get rating => real().nullable()();

  TextColumn get posterLocalPath => text().nullable()();
  TextColumn get backdropLocalPath => text().nullable()();

  /// Playback tracking (used directly for movies; mirrored as latest activity for series).
  IntColumn get progressMs => integer().withDefault(const Constant(0))();
  IntColumn get durationMs => integer().withDefault(const Constant(0))();
  BoolColumn get isCompleted => boolean().withDefault(const Constant(false))();
  DateTimeColumn get lastWatchedAt => dateTime().nullable()();

  /// Tracks which scan pass last saw this item on disk.
  IntColumn get lastSeenScanId => integer().withDefault(const Constant(0))();

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}

/// Multi-language metadata for a [MediaItems] row.
class MediaTranslations extends Table {
  IntColumn get mediaId =>
      integer().references(MediaItems, #id, onDelete: KeyAction.cascade)();
  TextColumn get langCode => text()();
  TextColumn get title => text()();
  TextColumn get overview => text().withDefault(const Constant(''))();
  TextColumn get tagline => text().withDefault(const Constant(''))();

  @override
  Set<Column> get primaryKey => {mediaId, langCode};
}

/// TMDB genre IDs associated with a [MediaItems] row.
class MediaGenres extends Table {
  IntColumn get mediaId =>
      integer().references(MediaItems, #id, onDelete: KeyAction.cascade)();
  IntColumn get genreId => integer()();

  @override
  Set<Column> get primaryKey => {mediaId, genreId};
}

/// Seasons belonging to a series in [MediaItems].
class Seasons extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get seriesId =>
      integer().references(MediaItems, #id, onDelete: KeyAction.cascade)();
  IntColumn get seasonNumber => integer()();
  TextColumn get posterLocalPath => text().nullable()();
  TextColumn get airDate => text().nullable()();

  @override
  List<Set<Column>> get uniqueKeys => [
        {seriesId, seasonNumber},
      ];
}

/// Multi-language season title & overview.
class SeasonTranslations extends Table {
  IntColumn get seasonId =>
      integer().references(Seasons, #id, onDelete: KeyAction.cascade)();
  TextColumn get langCode => text()();
  TextColumn get name => text()();
  TextColumn get overview => text().withDefault(const Constant(''))();

  @override
  Set<Column> get primaryKey => {seasonId, langCode};
}

/// Individual episode video files belonging to a series & season.
class Episodes extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get seriesId =>
      integer().references(MediaItems, #id, onDelete: KeyAction.cascade)();
  IntColumn get seasonId => integer()
      .nullable()
      .references(Seasons, #id, onDelete: KeyAction.setNull)();
  IntColumn get seasonNumber => integer()();
  IntColumn get episodeNumber => integer()();
  IntColumn get endEpisodeNumber => integer().nullable()();

  TextColumn get filePath => text().unique()();
  IntColumn get fileSize => integer().nullable()();
  TextColumn get partialHash => text().nullable()();
  TextColumn get stillLocalPath => text().nullable()();

  IntColumn get progressMs => integer().withDefault(const Constant(0))();
  IntColumn get durationMs => integer().withDefault(const Constant(0))();
  BoolColumn get isCompleted => boolean().withDefault(const Constant(false))();
  DateTimeColumn get lastWatchedAt => dateTime().nullable()();
  IntColumn get lastSeenScanId => integer().withDefault(const Constant(0))();
}

/// Multi-language episode title & overview.
class EpisodeTranslations extends Table {
  IntColumn get episodeId =>
      integer().references(Episodes, #id, onDelete: KeyAction.cascade)();
  TextColumn get langCode => text()();
  TextColumn get name => text()();
  TextColumn get overview => text().withDefault(const Constant(''))();

  @override
  Set<Column> get primaryKey => {episodeId, langCode};
}

/// Cast & crew members for a media item.
class Credits extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get mediaId =>
      integer().references(MediaItems, #id, onDelete: KeyAction.cascade)();
  IntColumn get personTmdbId => integer()();
  TextColumn get name => text()();
  TextColumn get character => text().withDefault(const Constant(''))();

  /// 'cast' | 'crew'
  TextColumn get roleType => text().withDefault(const Constant('cast'))();
  TextColumn get job => text().withDefault(const Constant(''))();
  TextColumn get profileLocalPath => text().nullable()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
}
