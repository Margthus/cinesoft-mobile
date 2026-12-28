// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $WatchedFoldersTable extends WatchedFolders
    with TableInfo<$WatchedFoldersTable, WatchedFolder> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WatchedFoldersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _pathMeta = const VerificationMeta('path');
  @override
  late final GeneratedColumn<String> path = GeneratedColumn<String>(
    'path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _addedAtMeta = const VerificationMeta(
    'addedAt',
  );
  @override
  late final GeneratedColumn<DateTime> addedAt = GeneratedColumn<DateTime>(
    'added_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [id, path, addedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'watched_folders';
  @override
  VerificationContext validateIntegrity(
    Insertable<WatchedFolder> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('path')) {
      context.handle(
        _pathMeta,
        path.isAcceptableOrUnknown(data['path']!, _pathMeta),
      );
    } else if (isInserting) {
      context.missing(_pathMeta);
    }
    if (data.containsKey('added_at')) {
      context.handle(
        _addedAtMeta,
        addedAt.isAcceptableOrUnknown(data['added_at']!, _addedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WatchedFolder map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WatchedFolder(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      path: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}path'],
      )!,
      addedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}added_at'],
      )!,
    );
  }

  @override
  $WatchedFoldersTable createAlias(String alias) {
    return $WatchedFoldersTable(attachedDatabase, alias);
  }
}

class WatchedFolder extends DataClass implements Insertable<WatchedFolder> {
  final int id;
  final String path;
  final DateTime addedAt;
  const WatchedFolder({
    required this.id,
    required this.path,
    required this.addedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['path'] = Variable<String>(path);
    map['added_at'] = Variable<DateTime>(addedAt);
    return map;
  }

  WatchedFoldersCompanion toCompanion(bool nullToAbsent) {
    return WatchedFoldersCompanion(
      id: Value(id),
      path: Value(path),
      addedAt: Value(addedAt),
    );
  }

  factory WatchedFolder.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WatchedFolder(
      id: serializer.fromJson<int>(json['id']),
      path: serializer.fromJson<String>(json['path']),
      addedAt: serializer.fromJson<DateTime>(json['addedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'path': serializer.toJson<String>(path),
      'addedAt': serializer.toJson<DateTime>(addedAt),
    };
  }

  WatchedFolder copyWith({int? id, String? path, DateTime? addedAt}) =>
      WatchedFolder(
        id: id ?? this.id,
        path: path ?? this.path,
        addedAt: addedAt ?? this.addedAt,
      );
  WatchedFolder copyWithCompanion(WatchedFoldersCompanion data) {
    return WatchedFolder(
      id: data.id.present ? data.id.value : this.id,
      path: data.path.present ? data.path.value : this.path,
      addedAt: data.addedAt.present ? data.addedAt.value : this.addedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WatchedFolder(')
          ..write('id: $id, ')
          ..write('path: $path, ')
          ..write('addedAt: $addedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, path, addedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WatchedFolder &&
          other.id == this.id &&
          other.path == this.path &&
          other.addedAt == this.addedAt);
}

class WatchedFoldersCompanion extends UpdateCompanion<WatchedFolder> {
  final Value<int> id;
  final Value<String> path;
  final Value<DateTime> addedAt;
  const WatchedFoldersCompanion({
    this.id = const Value.absent(),
    this.path = const Value.absent(),
    this.addedAt = const Value.absent(),
  });
  WatchedFoldersCompanion.insert({
    this.id = const Value.absent(),
    required String path,
    this.addedAt = const Value.absent(),
  }) : path = Value(path);
  static Insertable<WatchedFolder> custom({
    Expression<int>? id,
    Expression<String>? path,
    Expression<DateTime>? addedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (path != null) 'path': path,
      if (addedAt != null) 'added_at': addedAt,
    });
  }

  WatchedFoldersCompanion copyWith({
    Value<int>? id,
    Value<String>? path,
    Value<DateTime>? addedAt,
  }) {
    return WatchedFoldersCompanion(
      id: id ?? this.id,
      path: path ?? this.path,
      addedAt: addedAt ?? this.addedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (path.present) {
      map['path'] = Variable<String>(path.value);
    }
    if (addedAt.present) {
      map['added_at'] = Variable<DateTime>(addedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WatchedFoldersCompanion(')
          ..write('id: $id, ')
          ..write('path: $path, ')
          ..write('addedAt: $addedAt')
          ..write(')'))
        .toString();
  }
}

class $MediaItemsTable extends MediaItems
    with TableInfo<$MediaItemsTable, MediaItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MediaItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _tmdbIdMeta = const VerificationMeta('tmdbId');
  @override
  late final GeneratedColumn<int> tmdbId = GeneratedColumn<int>(
    'tmdb_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isAnimeMeta = const VerificationMeta(
    'isAnime',
  );
  @override
  late final GeneratedColumn<bool> isAnime = GeneratedColumn<bool>(
    'is_anime',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_anime" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _matchStatusMeta = const VerificationMeta(
    'matchStatus',
  );
  @override
  late final GeneratedColumn<String> matchStatus = GeneratedColumn<String>(
    'match_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
  );
  static const VerificationMeta _filePathMeta = const VerificationMeta(
    'filePath',
  );
  @override
  late final GeneratedColumn<String> filePath = GeneratedColumn<String>(
    'file_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fileSizeMeta = const VerificationMeta(
    'fileSize',
  );
  @override
  late final GeneratedColumn<int> fileSize = GeneratedColumn<int>(
    'file_size',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _partialHashMeta = const VerificationMeta(
    'partialHash',
  );
  @override
  late final GeneratedColumn<String> partialHash = GeneratedColumn<String>(
    'partial_hash',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _parsedTitleMeta = const VerificationMeta(
    'parsedTitle',
  );
  @override
  late final GeneratedColumn<String> parsedTitle = GeneratedColumn<String>(
    'parsed_title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _yearMeta = const VerificationMeta('year');
  @override
  late final GeneratedColumn<int> year = GeneratedColumn<int>(
    'year',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _runtimeMeta = const VerificationMeta(
    'runtime',
  );
  @override
  late final GeneratedColumn<int> runtime = GeneratedColumn<int>(
    'runtime',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ratingMeta = const VerificationMeta('rating');
  @override
  late final GeneratedColumn<double> rating = GeneratedColumn<double>(
    'rating',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _posterLocalPathMeta = const VerificationMeta(
    'posterLocalPath',
  );
  @override
  late final GeneratedColumn<String> posterLocalPath = GeneratedColumn<String>(
    'poster_local_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _backdropLocalPathMeta = const VerificationMeta(
    'backdropLocalPath',
  );
  @override
  late final GeneratedColumn<String> backdropLocalPath =
      GeneratedColumn<String>(
        'backdrop_local_path',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _progressMsMeta = const VerificationMeta(
    'progressMs',
  );
  @override
  late final GeneratedColumn<int> progressMs = GeneratedColumn<int>(
    'progress_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _durationMsMeta = const VerificationMeta(
    'durationMs',
  );
  @override
  late final GeneratedColumn<int> durationMs = GeneratedColumn<int>(
    'duration_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _isCompletedMeta = const VerificationMeta(
    'isCompleted',
  );
  @override
  late final GeneratedColumn<bool> isCompleted = GeneratedColumn<bool>(
    'is_completed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_completed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _lastWatchedAtMeta = const VerificationMeta(
    'lastWatchedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastWatchedAt =
      GeneratedColumn<DateTime>(
        'last_watched_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _lastSeenScanIdMeta = const VerificationMeta(
    'lastSeenScanId',
  );
  @override
  late final GeneratedColumn<int> lastSeenScanId = GeneratedColumn<int>(
    'last_seen_scan_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    tmdbId,
    type,
    isAnime,
    matchStatus,
    filePath,
    fileSize,
    partialHash,
    parsedTitle,
    year,
    runtime,
    rating,
    posterLocalPath,
    backdropLocalPath,
    progressMs,
    durationMs,
    isCompleted,
    lastWatchedAt,
    lastSeenScanId,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'media_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<MediaItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('tmdb_id')) {
      context.handle(
        _tmdbIdMeta,
        tmdbId.isAcceptableOrUnknown(data['tmdb_id']!, _tmdbIdMeta),
      );
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('is_anime')) {
      context.handle(
        _isAnimeMeta,
        isAnime.isAcceptableOrUnknown(data['is_anime']!, _isAnimeMeta),
      );
    }
    if (data.containsKey('match_status')) {
      context.handle(
        _matchStatusMeta,
        matchStatus.isAcceptableOrUnknown(
          data['match_status']!,
          _matchStatusMeta,
        ),
      );
    }
    if (data.containsKey('file_path')) {
      context.handle(
        _filePathMeta,
        filePath.isAcceptableOrUnknown(data['file_path']!, _filePathMeta),
      );
    }
    if (data.containsKey('file_size')) {
      context.handle(
        _fileSizeMeta,
        fileSize.isAcceptableOrUnknown(data['file_size']!, _fileSizeMeta),
      );
    }
    if (data.containsKey('partial_hash')) {
      context.handle(
        _partialHashMeta,
        partialHash.isAcceptableOrUnknown(
          data['partial_hash']!,
          _partialHashMeta,
        ),
      );
    }
    if (data.containsKey('parsed_title')) {
      context.handle(
        _parsedTitleMeta,
        parsedTitle.isAcceptableOrUnknown(
          data['parsed_title']!,
          _parsedTitleMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_parsedTitleMeta);
    }
    if (data.containsKey('year')) {
      context.handle(
        _yearMeta,
        year.isAcceptableOrUnknown(data['year']!, _yearMeta),
      );
    }
    if (data.containsKey('runtime')) {
      context.handle(
        _runtimeMeta,
        runtime.isAcceptableOrUnknown(data['runtime']!, _runtimeMeta),
      );
    }
    if (data.containsKey('rating')) {
      context.handle(
        _ratingMeta,
        rating.isAcceptableOrUnknown(data['rating']!, _ratingMeta),
      );
    }
    if (data.containsKey('poster_local_path')) {
      context.handle(
        _posterLocalPathMeta,
        posterLocalPath.isAcceptableOrUnknown(
          data['poster_local_path']!,
          _posterLocalPathMeta,
        ),
      );
    }
    if (data.containsKey('backdrop_local_path')) {
      context.handle(
        _backdropLocalPathMeta,
        backdropLocalPath.isAcceptableOrUnknown(
          data['backdrop_local_path']!,
          _backdropLocalPathMeta,
        ),
      );
    }
    if (data.containsKey('progress_ms')) {
      context.handle(
        _progressMsMeta,
        progressMs.isAcceptableOrUnknown(data['progress_ms']!, _progressMsMeta),
      );
    }
    if (data.containsKey('duration_ms')) {
      context.handle(
        _durationMsMeta,
        durationMs.isAcceptableOrUnknown(data['duration_ms']!, _durationMsMeta),
      );
    }
    if (data.containsKey('is_completed')) {
      context.handle(
        _isCompletedMeta,
        isCompleted.isAcceptableOrUnknown(
          data['is_completed']!,
          _isCompletedMeta,
        ),
      );
    }
    if (data.containsKey('last_watched_at')) {
      context.handle(
        _lastWatchedAtMeta,
        lastWatchedAt.isAcceptableOrUnknown(
          data['last_watched_at']!,
          _lastWatchedAtMeta,
        ),
      );
    }
    if (data.containsKey('last_seen_scan_id')) {
      context.handle(
        _lastSeenScanIdMeta,
        lastSeenScanId.isAcceptableOrUnknown(
          data['last_seen_scan_id']!,
          _lastSeenScanIdMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MediaItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MediaItem(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      tmdbId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tmdb_id'],
      ),
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      isAnime: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_anime'],
      )!,
      matchStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}match_status'],
      )!,
      filePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_path'],
      ),
      fileSize: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}file_size'],
      ),
      partialHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}partial_hash'],
      ),
      parsedTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}parsed_title'],
      )!,
      year: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}year'],
      ),
      runtime: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}runtime'],
      ),
      rating: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}rating'],
      ),
      posterLocalPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}poster_local_path'],
      ),
      backdropLocalPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}backdrop_local_path'],
      ),
      progressMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}progress_ms'],
      )!,
      durationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_ms'],
      )!,
      isCompleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_completed'],
      )!,
      lastWatchedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_watched_at'],
      ),
      lastSeenScanId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_seen_scan_id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $MediaItemsTable createAlias(String alias) {
    return $MediaItemsTable(attachedDatabase, alias);
  }
}

class MediaItem extends DataClass implements Insertable<MediaItem> {
  final int id;
  final int? tmdbId;

  /// 'movie' | 'series'
  final String type;

  /// True when detected as Japanese animation (TMDB genre 16 + original_language 'ja').
  final bool isAnime;

  /// 'pending' | 'matched' | 'unmatched' | 'manual'
  final String matchStatus;

  /// Direct file path for movies; null for series.
  final String? filePath;
  final int? fileSize;
  final String? partialHash;

  /// Title extracted from filename/folder before TMDB matching.
  final String parsedTitle;
  final int? year;
  final int? runtime;
  final double? rating;
  final String? posterLocalPath;
  final String? backdropLocalPath;

  /// Playback tracking (used directly for movies; mirrored as latest activity for series).
  final int progressMs;
  final int durationMs;
  final bool isCompleted;
  final DateTime? lastWatchedAt;

  /// Tracks which scan pass last saw this item on disk.
  final int lastSeenScanId;
  final DateTime createdAt;
  final DateTime updatedAt;
  const MediaItem({
    required this.id,
    this.tmdbId,
    required this.type,
    required this.isAnime,
    required this.matchStatus,
    this.filePath,
    this.fileSize,
    this.partialHash,
    required this.parsedTitle,
    this.year,
    this.runtime,
    this.rating,
    this.posterLocalPath,
    this.backdropLocalPath,
    required this.progressMs,
    required this.durationMs,
    required this.isCompleted,
    this.lastWatchedAt,
    required this.lastSeenScanId,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || tmdbId != null) {
      map['tmdb_id'] = Variable<int>(tmdbId);
    }
    map['type'] = Variable<String>(type);
    map['is_anime'] = Variable<bool>(isAnime);
    map['match_status'] = Variable<String>(matchStatus);
    if (!nullToAbsent || filePath != null) {
      map['file_path'] = Variable<String>(filePath);
    }
    if (!nullToAbsent || fileSize != null) {
      map['file_size'] = Variable<int>(fileSize);
    }
    if (!nullToAbsent || partialHash != null) {
      map['partial_hash'] = Variable<String>(partialHash);
    }
    map['parsed_title'] = Variable<String>(parsedTitle);
    if (!nullToAbsent || year != null) {
      map['year'] = Variable<int>(year);
    }
    if (!nullToAbsent || runtime != null) {
      map['runtime'] = Variable<int>(runtime);
    }
    if (!nullToAbsent || rating != null) {
      map['rating'] = Variable<double>(rating);
    }
    if (!nullToAbsent || posterLocalPath != null) {
      map['poster_local_path'] = Variable<String>(posterLocalPath);
    }
    if (!nullToAbsent || backdropLocalPath != null) {
      map['backdrop_local_path'] = Variable<String>(backdropLocalPath);
    }
    map['progress_ms'] = Variable<int>(progressMs);
    map['duration_ms'] = Variable<int>(durationMs);
    map['is_completed'] = Variable<bool>(isCompleted);
    if (!nullToAbsent || lastWatchedAt != null) {
      map['last_watched_at'] = Variable<DateTime>(lastWatchedAt);
    }
    map['last_seen_scan_id'] = Variable<int>(lastSeenScanId);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  MediaItemsCompanion toCompanion(bool nullToAbsent) {
    return MediaItemsCompanion(
      id: Value(id),
      tmdbId: tmdbId == null && nullToAbsent
          ? const Value.absent()
          : Value(tmdbId),
      type: Value(type),
      isAnime: Value(isAnime),
      matchStatus: Value(matchStatus),
      filePath: filePath == null && nullToAbsent
          ? const Value.absent()
          : Value(filePath),
      fileSize: fileSize == null && nullToAbsent
          ? const Value.absent()
          : Value(fileSize),
      partialHash: partialHash == null && nullToAbsent
          ? const Value.absent()
          : Value(partialHash),
      parsedTitle: Value(parsedTitle),
      year: year == null && nullToAbsent ? const Value.absent() : Value(year),
      runtime: runtime == null && nullToAbsent
          ? const Value.absent()
          : Value(runtime),
      rating: rating == null && nullToAbsent
          ? const Value.absent()
          : Value(rating),
      posterLocalPath: posterLocalPath == null && nullToAbsent
          ? const Value.absent()
          : Value(posterLocalPath),
      backdropLocalPath: backdropLocalPath == null && nullToAbsent
          ? const Value.absent()
          : Value(backdropLocalPath),
      progressMs: Value(progressMs),
      durationMs: Value(durationMs),
      isCompleted: Value(isCompleted),
      lastWatchedAt: lastWatchedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastWatchedAt),
      lastSeenScanId: Value(lastSeenScanId),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory MediaItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MediaItem(
      id: serializer.fromJson<int>(json['id']),
      tmdbId: serializer.fromJson<int?>(json['tmdbId']),
      type: serializer.fromJson<String>(json['type']),
      isAnime: serializer.fromJson<bool>(json['isAnime']),
      matchStatus: serializer.fromJson<String>(json['matchStatus']),
      filePath: serializer.fromJson<String?>(json['filePath']),
      fileSize: serializer.fromJson<int?>(json['fileSize']),
      partialHash: serializer.fromJson<String?>(json['partialHash']),
      parsedTitle: serializer.fromJson<String>(json['parsedTitle']),
      year: serializer.fromJson<int?>(json['year']),
      runtime: serializer.fromJson<int?>(json['runtime']),
      rating: serializer.fromJson<double?>(json['rating']),
      posterLocalPath: serializer.fromJson<String?>(json['posterLocalPath']),
      backdropLocalPath: serializer.fromJson<String?>(
        json['backdropLocalPath'],
      ),
      progressMs: serializer.fromJson<int>(json['progressMs']),
      durationMs: serializer.fromJson<int>(json['durationMs']),
      isCompleted: serializer.fromJson<bool>(json['isCompleted']),
      lastWatchedAt: serializer.fromJson<DateTime?>(json['lastWatchedAt']),
      lastSeenScanId: serializer.fromJson<int>(json['lastSeenScanId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'tmdbId': serializer.toJson<int?>(tmdbId),
      'type': serializer.toJson<String>(type),
      'isAnime': serializer.toJson<bool>(isAnime),
      'matchStatus': serializer.toJson<String>(matchStatus),
      'filePath': serializer.toJson<String?>(filePath),
      'fileSize': serializer.toJson<int?>(fileSize),
      'partialHash': serializer.toJson<String?>(partialHash),
      'parsedTitle': serializer.toJson<String>(parsedTitle),
      'year': serializer.toJson<int?>(year),
      'runtime': serializer.toJson<int?>(runtime),
      'rating': serializer.toJson<double?>(rating),
      'posterLocalPath': serializer.toJson<String?>(posterLocalPath),
      'backdropLocalPath': serializer.toJson<String?>(backdropLocalPath),
      'progressMs': serializer.toJson<int>(progressMs),
      'durationMs': serializer.toJson<int>(durationMs),
      'isCompleted': serializer.toJson<bool>(isCompleted),
      'lastWatchedAt': serializer.toJson<DateTime?>(lastWatchedAt),
      'lastSeenScanId': serializer.toJson<int>(lastSeenScanId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  MediaItem copyWith({
    int? id,
    Value<int?> tmdbId = const Value.absent(),
    String? type,
    bool? isAnime,
    String? matchStatus,
    Value<String?> filePath = const Value.absent(),
    Value<int?> fileSize = const Value.absent(),
    Value<String?> partialHash = const Value.absent(),
    String? parsedTitle,
    Value<int?> year = const Value.absent(),
    Value<int?> runtime = const Value.absent(),
    Value<double?> rating = const Value.absent(),
    Value<String?> posterLocalPath = const Value.absent(),
    Value<String?> backdropLocalPath = const Value.absent(),
    int? progressMs,
    int? durationMs,
    bool? isCompleted,
    Value<DateTime?> lastWatchedAt = const Value.absent(),
    int? lastSeenScanId,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => MediaItem(
    id: id ?? this.id,
    tmdbId: tmdbId.present ? tmdbId.value : this.tmdbId,
    type: type ?? this.type,
    isAnime: isAnime ?? this.isAnime,
    matchStatus: matchStatus ?? this.matchStatus,
    filePath: filePath.present ? filePath.value : this.filePath,
    fileSize: fileSize.present ? fileSize.value : this.fileSize,
    partialHash: partialHash.present ? partialHash.value : this.partialHash,
    parsedTitle: parsedTitle ?? this.parsedTitle,
    year: year.present ? year.value : this.year,
    runtime: runtime.present ? runtime.value : this.runtime,
    rating: rating.present ? rating.value : this.rating,
    posterLocalPath: posterLocalPath.present
        ? posterLocalPath.value
        : this.posterLocalPath,
    backdropLocalPath: backdropLocalPath.present
        ? backdropLocalPath.value
        : this.backdropLocalPath,
    progressMs: progressMs ?? this.progressMs,
    durationMs: durationMs ?? this.durationMs,
    isCompleted: isCompleted ?? this.isCompleted,
    lastWatchedAt: lastWatchedAt.present
        ? lastWatchedAt.value
        : this.lastWatchedAt,
    lastSeenScanId: lastSeenScanId ?? this.lastSeenScanId,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  MediaItem copyWithCompanion(MediaItemsCompanion data) {
    return MediaItem(
      id: data.id.present ? data.id.value : this.id,
      tmdbId: data.tmdbId.present ? data.tmdbId.value : this.tmdbId,
      type: data.type.present ? data.type.value : this.type,
      isAnime: data.isAnime.present ? data.isAnime.value : this.isAnime,
      matchStatus: data.matchStatus.present
          ? data.matchStatus.value
          : this.matchStatus,
      filePath: data.filePath.present ? data.filePath.value : this.filePath,
      fileSize: data.fileSize.present ? data.fileSize.value : this.fileSize,
      partialHash: data.partialHash.present
          ? data.partialHash.value
          : this.partialHash,
      parsedTitle: data.parsedTitle.present
          ? data.parsedTitle.value
          : this.parsedTitle,
      year: data.year.present ? data.year.value : this.year,
      runtime: data.runtime.present ? data.runtime.value : this.runtime,
      rating: data.rating.present ? data.rating.value : this.rating,
      posterLocalPath: data.posterLocalPath.present
          ? data.posterLocalPath.value
          : this.posterLocalPath,
      backdropLocalPath: data.backdropLocalPath.present
          ? data.backdropLocalPath.value
          : this.backdropLocalPath,
      progressMs: data.progressMs.present
          ? data.progressMs.value
          : this.progressMs,
      durationMs: data.durationMs.present
          ? data.durationMs.value
          : this.durationMs,
      isCompleted: data.isCompleted.present
          ? data.isCompleted.value
          : this.isCompleted,
      lastWatchedAt: data.lastWatchedAt.present
          ? data.lastWatchedAt.value
          : this.lastWatchedAt,
      lastSeenScanId: data.lastSeenScanId.present
          ? data.lastSeenScanId.value
          : this.lastSeenScanId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MediaItem(')
          ..write('id: $id, ')
          ..write('tmdbId: $tmdbId, ')
          ..write('type: $type, ')
          ..write('isAnime: $isAnime, ')
          ..write('matchStatus: $matchStatus, ')
          ..write('filePath: $filePath, ')
          ..write('fileSize: $fileSize, ')
          ..write('partialHash: $partialHash, ')
          ..write('parsedTitle: $parsedTitle, ')
          ..write('year: $year, ')
          ..write('runtime: $runtime, ')
          ..write('rating: $rating, ')
          ..write('posterLocalPath: $posterLocalPath, ')
          ..write('backdropLocalPath: $backdropLocalPath, ')
          ..write('progressMs: $progressMs, ')
          ..write('durationMs: $durationMs, ')
          ..write('isCompleted: $isCompleted, ')
          ..write('lastWatchedAt: $lastWatchedAt, ')
          ..write('lastSeenScanId: $lastSeenScanId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    tmdbId,
    type,
    isAnime,
    matchStatus,
    filePath,
    fileSize,
    partialHash,
    parsedTitle,
    year,
    runtime,
    rating,
    posterLocalPath,
    backdropLocalPath,
    progressMs,
    durationMs,
    isCompleted,
    lastWatchedAt,
    lastSeenScanId,
    createdAt,
    updatedAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MediaItem &&
          other.id == this.id &&
          other.tmdbId == this.tmdbId &&
          other.type == this.type &&
          other.isAnime == this.isAnime &&
          other.matchStatus == this.matchStatus &&
          other.filePath == this.filePath &&
          other.fileSize == this.fileSize &&
          other.partialHash == this.partialHash &&
          other.parsedTitle == this.parsedTitle &&
          other.year == this.year &&
          other.runtime == this.runtime &&
          other.rating == this.rating &&
          other.posterLocalPath == this.posterLocalPath &&
          other.backdropLocalPath == this.backdropLocalPath &&
          other.progressMs == this.progressMs &&
          other.durationMs == this.durationMs &&
          other.isCompleted == this.isCompleted &&
          other.lastWatchedAt == this.lastWatchedAt &&
          other.lastSeenScanId == this.lastSeenScanId &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class MediaItemsCompanion extends UpdateCompanion<MediaItem> {
  final Value<int> id;
  final Value<int?> tmdbId;
  final Value<String> type;
  final Value<bool> isAnime;
  final Value<String> matchStatus;
  final Value<String?> filePath;
  final Value<int?> fileSize;
  final Value<String?> partialHash;
  final Value<String> parsedTitle;
  final Value<int?> year;
  final Value<int?> runtime;
  final Value<double?> rating;
  final Value<String?> posterLocalPath;
  final Value<String?> backdropLocalPath;
  final Value<int> progressMs;
  final Value<int> durationMs;
  final Value<bool> isCompleted;
  final Value<DateTime?> lastWatchedAt;
  final Value<int> lastSeenScanId;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const MediaItemsCompanion({
    this.id = const Value.absent(),
    this.tmdbId = const Value.absent(),
    this.type = const Value.absent(),
    this.isAnime = const Value.absent(),
    this.matchStatus = const Value.absent(),
    this.filePath = const Value.absent(),
    this.fileSize = const Value.absent(),
    this.partialHash = const Value.absent(),
    this.parsedTitle = const Value.absent(),
    this.year = const Value.absent(),
    this.runtime = const Value.absent(),
    this.rating = const Value.absent(),
    this.posterLocalPath = const Value.absent(),
    this.backdropLocalPath = const Value.absent(),
    this.progressMs = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.isCompleted = const Value.absent(),
    this.lastWatchedAt = const Value.absent(),
    this.lastSeenScanId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  MediaItemsCompanion.insert({
    this.id = const Value.absent(),
    this.tmdbId = const Value.absent(),
    required String type,
    this.isAnime = const Value.absent(),
    this.matchStatus = const Value.absent(),
    this.filePath = const Value.absent(),
    this.fileSize = const Value.absent(),
    this.partialHash = const Value.absent(),
    required String parsedTitle,
    this.year = const Value.absent(),
    this.runtime = const Value.absent(),
    this.rating = const Value.absent(),
    this.posterLocalPath = const Value.absent(),
    this.backdropLocalPath = const Value.absent(),
    this.progressMs = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.isCompleted = const Value.absent(),
    this.lastWatchedAt = const Value.absent(),
    this.lastSeenScanId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : type = Value(type),
       parsedTitle = Value(parsedTitle);
  static Insertable<MediaItem> custom({
    Expression<int>? id,
    Expression<int>? tmdbId,
    Expression<String>? type,
    Expression<bool>? isAnime,
    Expression<String>? matchStatus,
    Expression<String>? filePath,
    Expression<int>? fileSize,
    Expression<String>? partialHash,
    Expression<String>? parsedTitle,
    Expression<int>? year,
    Expression<int>? runtime,
    Expression<double>? rating,
    Expression<String>? posterLocalPath,
    Expression<String>? backdropLocalPath,
    Expression<int>? progressMs,
    Expression<int>? durationMs,
    Expression<bool>? isCompleted,
    Expression<DateTime>? lastWatchedAt,
    Expression<int>? lastSeenScanId,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (tmdbId != null) 'tmdb_id': tmdbId,
      if (type != null) 'type': type,
      if (isAnime != null) 'is_anime': isAnime,
      if (matchStatus != null) 'match_status': matchStatus,
      if (filePath != null) 'file_path': filePath,
      if (fileSize != null) 'file_size': fileSize,
      if (partialHash != null) 'partial_hash': partialHash,
      if (parsedTitle != null) 'parsed_title': parsedTitle,
      if (year != null) 'year': year,
      if (runtime != null) 'runtime': runtime,
      if (rating != null) 'rating': rating,
      if (posterLocalPath != null) 'poster_local_path': posterLocalPath,
      if (backdropLocalPath != null) 'backdrop_local_path': backdropLocalPath,
      if (progressMs != null) 'progress_ms': progressMs,
      if (durationMs != null) 'duration_ms': durationMs,
      if (isCompleted != null) 'is_completed': isCompleted,
      if (lastWatchedAt != null) 'last_watched_at': lastWatchedAt,
      if (lastSeenScanId != null) 'last_seen_scan_id': lastSeenScanId,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  MediaItemsCompanion copyWith({
    Value<int>? id,
    Value<int?>? tmdbId,
    Value<String>? type,
    Value<bool>? isAnime,
    Value<String>? matchStatus,
    Value<String?>? filePath,
    Value<int?>? fileSize,
    Value<String?>? partialHash,
    Value<String>? parsedTitle,
    Value<int?>? year,
    Value<int?>? runtime,
    Value<double?>? rating,
    Value<String?>? posterLocalPath,
    Value<String?>? backdropLocalPath,
    Value<int>? progressMs,
    Value<int>? durationMs,
    Value<bool>? isCompleted,
    Value<DateTime?>? lastWatchedAt,
    Value<int>? lastSeenScanId,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return MediaItemsCompanion(
      id: id ?? this.id,
      tmdbId: tmdbId ?? this.tmdbId,
      type: type ?? this.type,
      isAnime: isAnime ?? this.isAnime,
      matchStatus: matchStatus ?? this.matchStatus,
      filePath: filePath ?? this.filePath,
      fileSize: fileSize ?? this.fileSize,
      partialHash: partialHash ?? this.partialHash,
      parsedTitle: parsedTitle ?? this.parsedTitle,
      year: year ?? this.year,
      runtime: runtime ?? this.runtime,
      rating: rating ?? this.rating,
      posterLocalPath: posterLocalPath ?? this.posterLocalPath,
      backdropLocalPath: backdropLocalPath ?? this.backdropLocalPath,
      progressMs: progressMs ?? this.progressMs,
      durationMs: durationMs ?? this.durationMs,
      isCompleted: isCompleted ?? this.isCompleted,
      lastWatchedAt: lastWatchedAt ?? this.lastWatchedAt,
      lastSeenScanId: lastSeenScanId ?? this.lastSeenScanId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (tmdbId.present) {
      map['tmdb_id'] = Variable<int>(tmdbId.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (isAnime.present) {
      map['is_anime'] = Variable<bool>(isAnime.value);
    }
    if (matchStatus.present) {
      map['match_status'] = Variable<String>(matchStatus.value);
    }
    if (filePath.present) {
      map['file_path'] = Variable<String>(filePath.value);
    }
    if (fileSize.present) {
      map['file_size'] = Variable<int>(fileSize.value);
    }
    if (partialHash.present) {
      map['partial_hash'] = Variable<String>(partialHash.value);
    }
    if (parsedTitle.present) {
      map['parsed_title'] = Variable<String>(parsedTitle.value);
    }
    if (year.present) {
      map['year'] = Variable<int>(year.value);
    }
    if (runtime.present) {
      map['runtime'] = Variable<int>(runtime.value);
    }
    if (rating.present) {
      map['rating'] = Variable<double>(rating.value);
    }
    if (posterLocalPath.present) {
      map['poster_local_path'] = Variable<String>(posterLocalPath.value);
    }
    if (backdropLocalPath.present) {
      map['backdrop_local_path'] = Variable<String>(backdropLocalPath.value);
    }
    if (progressMs.present) {
      map['progress_ms'] = Variable<int>(progressMs.value);
    }
    if (durationMs.present) {
      map['duration_ms'] = Variable<int>(durationMs.value);
    }
    if (isCompleted.present) {
      map['is_completed'] = Variable<bool>(isCompleted.value);
    }
    if (lastWatchedAt.present) {
      map['last_watched_at'] = Variable<DateTime>(lastWatchedAt.value);
    }
    if (lastSeenScanId.present) {
      map['last_seen_scan_id'] = Variable<int>(lastSeenScanId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MediaItemsCompanion(')
          ..write('id: $id, ')
          ..write('tmdbId: $tmdbId, ')
          ..write('type: $type, ')
          ..write('isAnime: $isAnime, ')
          ..write('matchStatus: $matchStatus, ')
          ..write('filePath: $filePath, ')
          ..write('fileSize: $fileSize, ')
          ..write('partialHash: $partialHash, ')
          ..write('parsedTitle: $parsedTitle, ')
          ..write('year: $year, ')
          ..write('runtime: $runtime, ')
          ..write('rating: $rating, ')
          ..write('posterLocalPath: $posterLocalPath, ')
          ..write('backdropLocalPath: $backdropLocalPath, ')
          ..write('progressMs: $progressMs, ')
          ..write('durationMs: $durationMs, ')
          ..write('isCompleted: $isCompleted, ')
          ..write('lastWatchedAt: $lastWatchedAt, ')
          ..write('lastSeenScanId: $lastSeenScanId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $MediaTranslationsTable extends MediaTranslations
    with TableInfo<$MediaTranslationsTable, MediaTranslation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MediaTranslationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _mediaIdMeta = const VerificationMeta(
    'mediaId',
  );
  @override
  late final GeneratedColumn<int> mediaId = GeneratedColumn<int>(
    'media_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES media_items (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _langCodeMeta = const VerificationMeta(
    'langCode',
  );
  @override
  late final GeneratedColumn<String> langCode = GeneratedColumn<String>(
    'lang_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _overviewMeta = const VerificationMeta(
    'overview',
  );
  @override
  late final GeneratedColumn<String> overview = GeneratedColumn<String>(
    'overview',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _taglineMeta = const VerificationMeta(
    'tagline',
  );
  @override
  late final GeneratedColumn<String> tagline = GeneratedColumn<String>(
    'tagline',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    mediaId,
    langCode,
    title,
    overview,
    tagline,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'media_translations';
  @override
  VerificationContext validateIntegrity(
    Insertable<MediaTranslation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('media_id')) {
      context.handle(
        _mediaIdMeta,
        mediaId.isAcceptableOrUnknown(data['media_id']!, _mediaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_mediaIdMeta);
    }
    if (data.containsKey('lang_code')) {
      context.handle(
        _langCodeMeta,
        langCode.isAcceptableOrUnknown(data['lang_code']!, _langCodeMeta),
      );
    } else if (isInserting) {
      context.missing(_langCodeMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('overview')) {
      context.handle(
        _overviewMeta,
        overview.isAcceptableOrUnknown(data['overview']!, _overviewMeta),
      );
    }
    if (data.containsKey('tagline')) {
      context.handle(
        _taglineMeta,
        tagline.isAcceptableOrUnknown(data['tagline']!, _taglineMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {mediaId, langCode};
  @override
  MediaTranslation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MediaTranslation(
      mediaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}media_id'],
      )!,
      langCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lang_code'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      overview: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}overview'],
      )!,
      tagline: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tagline'],
      )!,
    );
  }

  @override
  $MediaTranslationsTable createAlias(String alias) {
    return $MediaTranslationsTable(attachedDatabase, alias);
  }
}

class MediaTranslation extends DataClass
    implements Insertable<MediaTranslation> {
  final int mediaId;
  final String langCode;
  final String title;
  final String overview;
  final String tagline;
  const MediaTranslation({
    required this.mediaId,
    required this.langCode,
    required this.title,
    required this.overview,
    required this.tagline,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['media_id'] = Variable<int>(mediaId);
    map['lang_code'] = Variable<String>(langCode);
    map['title'] = Variable<String>(title);
    map['overview'] = Variable<String>(overview);
    map['tagline'] = Variable<String>(tagline);
    return map;
  }

  MediaTranslationsCompanion toCompanion(bool nullToAbsent) {
    return MediaTranslationsCompanion(
      mediaId: Value(mediaId),
      langCode: Value(langCode),
      title: Value(title),
      overview: Value(overview),
      tagline: Value(tagline),
    );
  }

  factory MediaTranslation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MediaTranslation(
      mediaId: serializer.fromJson<int>(json['mediaId']),
      langCode: serializer.fromJson<String>(json['langCode']),
      title: serializer.fromJson<String>(json['title']),
      overview: serializer.fromJson<String>(json['overview']),
      tagline: serializer.fromJson<String>(json['tagline']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'mediaId': serializer.toJson<int>(mediaId),
      'langCode': serializer.toJson<String>(langCode),
      'title': serializer.toJson<String>(title),
      'overview': serializer.toJson<String>(overview),
      'tagline': serializer.toJson<String>(tagline),
    };
  }

  MediaTranslation copyWith({
    int? mediaId,
    String? langCode,
    String? title,
    String? overview,
    String? tagline,
  }) => MediaTranslation(
    mediaId: mediaId ?? this.mediaId,
    langCode: langCode ?? this.langCode,
    title: title ?? this.title,
    overview: overview ?? this.overview,
    tagline: tagline ?? this.tagline,
  );
  MediaTranslation copyWithCompanion(MediaTranslationsCompanion data) {
    return MediaTranslation(
      mediaId: data.mediaId.present ? data.mediaId.value : this.mediaId,
      langCode: data.langCode.present ? data.langCode.value : this.langCode,
      title: data.title.present ? data.title.value : this.title,
      overview: data.overview.present ? data.overview.value : this.overview,
      tagline: data.tagline.present ? data.tagline.value : this.tagline,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MediaTranslation(')
          ..write('mediaId: $mediaId, ')
          ..write('langCode: $langCode, ')
          ..write('title: $title, ')
          ..write('overview: $overview, ')
          ..write('tagline: $tagline')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(mediaId, langCode, title, overview, tagline);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MediaTranslation &&
          other.mediaId == this.mediaId &&
          other.langCode == this.langCode &&
          other.title == this.title &&
          other.overview == this.overview &&
          other.tagline == this.tagline);
}

class MediaTranslationsCompanion extends UpdateCompanion<MediaTranslation> {
  final Value<int> mediaId;
  final Value<String> langCode;
  final Value<String> title;
  final Value<String> overview;
  final Value<String> tagline;
  final Value<int> rowid;
  const MediaTranslationsCompanion({
    this.mediaId = const Value.absent(),
    this.langCode = const Value.absent(),
    this.title = const Value.absent(),
    this.overview = const Value.absent(),
    this.tagline = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MediaTranslationsCompanion.insert({
    required int mediaId,
    required String langCode,
    required String title,
    this.overview = const Value.absent(),
    this.tagline = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : mediaId = Value(mediaId),
       langCode = Value(langCode),
       title = Value(title);
  static Insertable<MediaTranslation> custom({
    Expression<int>? mediaId,
    Expression<String>? langCode,
    Expression<String>? title,
    Expression<String>? overview,
    Expression<String>? tagline,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (mediaId != null) 'media_id': mediaId,
      if (langCode != null) 'lang_code': langCode,
      if (title != null) 'title': title,
      if (overview != null) 'overview': overview,
      if (tagline != null) 'tagline': tagline,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MediaTranslationsCompanion copyWith({
    Value<int>? mediaId,
    Value<String>? langCode,
    Value<String>? title,
    Value<String>? overview,
    Value<String>? tagline,
    Value<int>? rowid,
  }) {
    return MediaTranslationsCompanion(
      mediaId: mediaId ?? this.mediaId,
      langCode: langCode ?? this.langCode,
      title: title ?? this.title,
      overview: overview ?? this.overview,
      tagline: tagline ?? this.tagline,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (mediaId.present) {
      map['media_id'] = Variable<int>(mediaId.value);
    }
    if (langCode.present) {
      map['lang_code'] = Variable<String>(langCode.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (overview.present) {
      map['overview'] = Variable<String>(overview.value);
    }
    if (tagline.present) {
      map['tagline'] = Variable<String>(tagline.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MediaTranslationsCompanion(')
          ..write('mediaId: $mediaId, ')
          ..write('langCode: $langCode, ')
          ..write('title: $title, ')
          ..write('overview: $overview, ')
          ..write('tagline: $tagline, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MediaGenresTable extends MediaGenres
    with TableInfo<$MediaGenresTable, MediaGenre> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MediaGenresTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _mediaIdMeta = const VerificationMeta(
    'mediaId',
  );
  @override
  late final GeneratedColumn<int> mediaId = GeneratedColumn<int>(
    'media_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES media_items (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _genreIdMeta = const VerificationMeta(
    'genreId',
  );
  @override
  late final GeneratedColumn<int> genreId = GeneratedColumn<int>(
    'genre_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [mediaId, genreId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'media_genres';
  @override
  VerificationContext validateIntegrity(
    Insertable<MediaGenre> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('media_id')) {
      context.handle(
        _mediaIdMeta,
        mediaId.isAcceptableOrUnknown(data['media_id']!, _mediaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_mediaIdMeta);
    }
    if (data.containsKey('genre_id')) {
      context.handle(
        _genreIdMeta,
        genreId.isAcceptableOrUnknown(data['genre_id']!, _genreIdMeta),
      );
    } else if (isInserting) {
      context.missing(_genreIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {mediaId, genreId};
  @override
  MediaGenre map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MediaGenre(
      mediaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}media_id'],
      )!,
      genreId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}genre_id'],
      )!,
    );
  }

  @override
  $MediaGenresTable createAlias(String alias) {
    return $MediaGenresTable(attachedDatabase, alias);
  }
}

class MediaGenre extends DataClass implements Insertable<MediaGenre> {
  final int mediaId;
  final int genreId;
  const MediaGenre({required this.mediaId, required this.genreId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['media_id'] = Variable<int>(mediaId);
    map['genre_id'] = Variable<int>(genreId);
    return map;
  }

  MediaGenresCompanion toCompanion(bool nullToAbsent) {
    return MediaGenresCompanion(
      mediaId: Value(mediaId),
      genreId: Value(genreId),
    );
  }

  factory MediaGenre.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MediaGenre(
      mediaId: serializer.fromJson<int>(json['mediaId']),
      genreId: serializer.fromJson<int>(json['genreId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'mediaId': serializer.toJson<int>(mediaId),
      'genreId': serializer.toJson<int>(genreId),
    };
  }

  MediaGenre copyWith({int? mediaId, int? genreId}) => MediaGenre(
    mediaId: mediaId ?? this.mediaId,
    genreId: genreId ?? this.genreId,
  );
  MediaGenre copyWithCompanion(MediaGenresCompanion data) {
    return MediaGenre(
      mediaId: data.mediaId.present ? data.mediaId.value : this.mediaId,
      genreId: data.genreId.present ? data.genreId.value : this.genreId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MediaGenre(')
          ..write('mediaId: $mediaId, ')
          ..write('genreId: $genreId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(mediaId, genreId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MediaGenre &&
          other.mediaId == this.mediaId &&
          other.genreId == this.genreId);
}

class MediaGenresCompanion extends UpdateCompanion<MediaGenre> {
  final Value<int> mediaId;
  final Value<int> genreId;
  final Value<int> rowid;
  const MediaGenresCompanion({
    this.mediaId = const Value.absent(),
    this.genreId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MediaGenresCompanion.insert({
    required int mediaId,
    required int genreId,
    this.rowid = const Value.absent(),
  }) : mediaId = Value(mediaId),
       genreId = Value(genreId);
  static Insertable<MediaGenre> custom({
    Expression<int>? mediaId,
    Expression<int>? genreId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (mediaId != null) 'media_id': mediaId,
      if (genreId != null) 'genre_id': genreId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MediaGenresCompanion copyWith({
    Value<int>? mediaId,
    Value<int>? genreId,
    Value<int>? rowid,
  }) {
    return MediaGenresCompanion(
      mediaId: mediaId ?? this.mediaId,
      genreId: genreId ?? this.genreId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (mediaId.present) {
      map['media_id'] = Variable<int>(mediaId.value);
    }
    if (genreId.present) {
      map['genre_id'] = Variable<int>(genreId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MediaGenresCompanion(')
          ..write('mediaId: $mediaId, ')
          ..write('genreId: $genreId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SeasonsTable extends Seasons with TableInfo<$SeasonsTable, Season> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SeasonsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _seriesIdMeta = const VerificationMeta(
    'seriesId',
  );
  @override
  late final GeneratedColumn<int> seriesId = GeneratedColumn<int>(
    'series_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES media_items (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _seasonNumberMeta = const VerificationMeta(
    'seasonNumber',
  );
  @override
  late final GeneratedColumn<int> seasonNumber = GeneratedColumn<int>(
    'season_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _posterLocalPathMeta = const VerificationMeta(
    'posterLocalPath',
  );
  @override
  late final GeneratedColumn<String> posterLocalPath = GeneratedColumn<String>(
    'poster_local_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _airDateMeta = const VerificationMeta(
    'airDate',
  );
  @override
  late final GeneratedColumn<String> airDate = GeneratedColumn<String>(
    'air_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    seriesId,
    seasonNumber,
    posterLocalPath,
    airDate,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'seasons';
  @override
  VerificationContext validateIntegrity(
    Insertable<Season> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('series_id')) {
      context.handle(
        _seriesIdMeta,
        seriesId.isAcceptableOrUnknown(data['series_id']!, _seriesIdMeta),
      );
    } else if (isInserting) {
      context.missing(_seriesIdMeta);
    }
    if (data.containsKey('season_number')) {
      context.handle(
        _seasonNumberMeta,
        seasonNumber.isAcceptableOrUnknown(
          data['season_number']!,
          _seasonNumberMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_seasonNumberMeta);
    }
    if (data.containsKey('poster_local_path')) {
      context.handle(
        _posterLocalPathMeta,
        posterLocalPath.isAcceptableOrUnknown(
          data['poster_local_path']!,
          _posterLocalPathMeta,
        ),
      );
    }
    if (data.containsKey('air_date')) {
      context.handle(
        _airDateMeta,
        airDate.isAcceptableOrUnknown(data['air_date']!, _airDateMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {seriesId, seasonNumber},
  ];
  @override
  Season map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Season(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      seriesId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}series_id'],
      )!,
      seasonNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}season_number'],
      )!,
      posterLocalPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}poster_local_path'],
      ),
      airDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}air_date'],
      ),
    );
  }

  @override
  $SeasonsTable createAlias(String alias) {
    return $SeasonsTable(attachedDatabase, alias);
  }
}

class Season extends DataClass implements Insertable<Season> {
  final int id;
  final int seriesId;
  final int seasonNumber;
  final String? posterLocalPath;
  final String? airDate;
  const Season({
    required this.id,
    required this.seriesId,
    required this.seasonNumber,
    this.posterLocalPath,
    this.airDate,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['series_id'] = Variable<int>(seriesId);
    map['season_number'] = Variable<int>(seasonNumber);
    if (!nullToAbsent || posterLocalPath != null) {
      map['poster_local_path'] = Variable<String>(posterLocalPath);
    }
    if (!nullToAbsent || airDate != null) {
      map['air_date'] = Variable<String>(airDate);
    }
    return map;
  }

  SeasonsCompanion toCompanion(bool nullToAbsent) {
    return SeasonsCompanion(
      id: Value(id),
      seriesId: Value(seriesId),
      seasonNumber: Value(seasonNumber),
      posterLocalPath: posterLocalPath == null && nullToAbsent
          ? const Value.absent()
          : Value(posterLocalPath),
      airDate: airDate == null && nullToAbsent
          ? const Value.absent()
          : Value(airDate),
    );
  }

  factory Season.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Season(
      id: serializer.fromJson<int>(json['id']),
      seriesId: serializer.fromJson<int>(json['seriesId']),
      seasonNumber: serializer.fromJson<int>(json['seasonNumber']),
      posterLocalPath: serializer.fromJson<String?>(json['posterLocalPath']),
      airDate: serializer.fromJson<String?>(json['airDate']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'seriesId': serializer.toJson<int>(seriesId),
      'seasonNumber': serializer.toJson<int>(seasonNumber),
      'posterLocalPath': serializer.toJson<String?>(posterLocalPath),
      'airDate': serializer.toJson<String?>(airDate),
    };
  }

  Season copyWith({
    int? id,
    int? seriesId,
    int? seasonNumber,
    Value<String?> posterLocalPath = const Value.absent(),
    Value<String?> airDate = const Value.absent(),
  }) => Season(
    id: id ?? this.id,
    seriesId: seriesId ?? this.seriesId,
    seasonNumber: seasonNumber ?? this.seasonNumber,
    posterLocalPath: posterLocalPath.present
        ? posterLocalPath.value
        : this.posterLocalPath,
    airDate: airDate.present ? airDate.value : this.airDate,
  );
  Season copyWithCompanion(SeasonsCompanion data) {
    return Season(
      id: data.id.present ? data.id.value : this.id,
      seriesId: data.seriesId.present ? data.seriesId.value : this.seriesId,
      seasonNumber: data.seasonNumber.present
          ? data.seasonNumber.value
          : this.seasonNumber,
      posterLocalPath: data.posterLocalPath.present
          ? data.posterLocalPath.value
          : this.posterLocalPath,
      airDate: data.airDate.present ? data.airDate.value : this.airDate,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Season(')
          ..write('id: $id, ')
          ..write('seriesId: $seriesId, ')
          ..write('seasonNumber: $seasonNumber, ')
          ..write('posterLocalPath: $posterLocalPath, ')
          ..write('airDate: $airDate')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, seriesId, seasonNumber, posterLocalPath, airDate);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Season &&
          other.id == this.id &&
          other.seriesId == this.seriesId &&
          other.seasonNumber == this.seasonNumber &&
          other.posterLocalPath == this.posterLocalPath &&
          other.airDate == this.airDate);
}

class SeasonsCompanion extends UpdateCompanion<Season> {
  final Value<int> id;
  final Value<int> seriesId;
  final Value<int> seasonNumber;
  final Value<String?> posterLocalPath;
  final Value<String?> airDate;
  const SeasonsCompanion({
    this.id = const Value.absent(),
    this.seriesId = const Value.absent(),
    this.seasonNumber = const Value.absent(),
    this.posterLocalPath = const Value.absent(),
    this.airDate = const Value.absent(),
  });
  SeasonsCompanion.insert({
    this.id = const Value.absent(),
    required int seriesId,
    required int seasonNumber,
    this.posterLocalPath = const Value.absent(),
    this.airDate = const Value.absent(),
  }) : seriesId = Value(seriesId),
       seasonNumber = Value(seasonNumber);
  static Insertable<Season> custom({
    Expression<int>? id,
    Expression<int>? seriesId,
    Expression<int>? seasonNumber,
    Expression<String>? posterLocalPath,
    Expression<String>? airDate,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (seriesId != null) 'series_id': seriesId,
      if (seasonNumber != null) 'season_number': seasonNumber,
      if (posterLocalPath != null) 'poster_local_path': posterLocalPath,
      if (airDate != null) 'air_date': airDate,
    });
  }

  SeasonsCompanion copyWith({
    Value<int>? id,
    Value<int>? seriesId,
    Value<int>? seasonNumber,
    Value<String?>? posterLocalPath,
    Value<String?>? airDate,
  }) {
    return SeasonsCompanion(
      id: id ?? this.id,
      seriesId: seriesId ?? this.seriesId,
      seasonNumber: seasonNumber ?? this.seasonNumber,
      posterLocalPath: posterLocalPath ?? this.posterLocalPath,
      airDate: airDate ?? this.airDate,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (seriesId.present) {
      map['series_id'] = Variable<int>(seriesId.value);
    }
    if (seasonNumber.present) {
      map['season_number'] = Variable<int>(seasonNumber.value);
    }
    if (posterLocalPath.present) {
      map['poster_local_path'] = Variable<String>(posterLocalPath.value);
    }
    if (airDate.present) {
      map['air_date'] = Variable<String>(airDate.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SeasonsCompanion(')
          ..write('id: $id, ')
          ..write('seriesId: $seriesId, ')
          ..write('seasonNumber: $seasonNumber, ')
          ..write('posterLocalPath: $posterLocalPath, ')
          ..write('airDate: $airDate')
          ..write(')'))
        .toString();
  }
}

class $SeasonTranslationsTable extends SeasonTranslations
    with TableInfo<$SeasonTranslationsTable, SeasonTranslation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SeasonTranslationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _seasonIdMeta = const VerificationMeta(
    'seasonId',
  );
  @override
  late final GeneratedColumn<int> seasonId = GeneratedColumn<int>(
    'season_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES seasons (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _langCodeMeta = const VerificationMeta(
    'langCode',
  );
  @override
  late final GeneratedColumn<String> langCode = GeneratedColumn<String>(
    'lang_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _overviewMeta = const VerificationMeta(
    'overview',
  );
  @override
  late final GeneratedColumn<String> overview = GeneratedColumn<String>(
    'overview',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [seasonId, langCode, name, overview];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'season_translations';
  @override
  VerificationContext validateIntegrity(
    Insertable<SeasonTranslation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('season_id')) {
      context.handle(
        _seasonIdMeta,
        seasonId.isAcceptableOrUnknown(data['season_id']!, _seasonIdMeta),
      );
    } else if (isInserting) {
      context.missing(_seasonIdMeta);
    }
    if (data.containsKey('lang_code')) {
      context.handle(
        _langCodeMeta,
        langCode.isAcceptableOrUnknown(data['lang_code']!, _langCodeMeta),
      );
    } else if (isInserting) {
      context.missing(_langCodeMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('overview')) {
      context.handle(
        _overviewMeta,
        overview.isAcceptableOrUnknown(data['overview']!, _overviewMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {seasonId, langCode};
  @override
  SeasonTranslation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SeasonTranslation(
      seasonId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}season_id'],
      )!,
      langCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lang_code'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      overview: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}overview'],
      )!,
    );
  }

  @override
  $SeasonTranslationsTable createAlias(String alias) {
    return $SeasonTranslationsTable(attachedDatabase, alias);
  }
}

class SeasonTranslation extends DataClass
    implements Insertable<SeasonTranslation> {
  final int seasonId;
  final String langCode;
  final String name;
  final String overview;
  const SeasonTranslation({
    required this.seasonId,
    required this.langCode,
    required this.name,
    required this.overview,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['season_id'] = Variable<int>(seasonId);
    map['lang_code'] = Variable<String>(langCode);
    map['name'] = Variable<String>(name);
    map['overview'] = Variable<String>(overview);
    return map;
  }

  SeasonTranslationsCompanion toCompanion(bool nullToAbsent) {
    return SeasonTranslationsCompanion(
      seasonId: Value(seasonId),
      langCode: Value(langCode),
      name: Value(name),
      overview: Value(overview),
    );
  }

  factory SeasonTranslation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SeasonTranslation(
      seasonId: serializer.fromJson<int>(json['seasonId']),
      langCode: serializer.fromJson<String>(json['langCode']),
      name: serializer.fromJson<String>(json['name']),
      overview: serializer.fromJson<String>(json['overview']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'seasonId': serializer.toJson<int>(seasonId),
      'langCode': serializer.toJson<String>(langCode),
      'name': serializer.toJson<String>(name),
      'overview': serializer.toJson<String>(overview),
    };
  }

  SeasonTranslation copyWith({
    int? seasonId,
    String? langCode,
    String? name,
    String? overview,
  }) => SeasonTranslation(
    seasonId: seasonId ?? this.seasonId,
    langCode: langCode ?? this.langCode,
    name: name ?? this.name,
    overview: overview ?? this.overview,
  );
  SeasonTranslation copyWithCompanion(SeasonTranslationsCompanion data) {
    return SeasonTranslation(
      seasonId: data.seasonId.present ? data.seasonId.value : this.seasonId,
      langCode: data.langCode.present ? data.langCode.value : this.langCode,
      name: data.name.present ? data.name.value : this.name,
      overview: data.overview.present ? data.overview.value : this.overview,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SeasonTranslation(')
          ..write('seasonId: $seasonId, ')
          ..write('langCode: $langCode, ')
          ..write('name: $name, ')
          ..write('overview: $overview')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(seasonId, langCode, name, overview);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SeasonTranslation &&
          other.seasonId == this.seasonId &&
          other.langCode == this.langCode &&
          other.name == this.name &&
          other.overview == this.overview);
}

class SeasonTranslationsCompanion extends UpdateCompanion<SeasonTranslation> {
  final Value<int> seasonId;
  final Value<String> langCode;
  final Value<String> name;
  final Value<String> overview;
  final Value<int> rowid;
  const SeasonTranslationsCompanion({
    this.seasonId = const Value.absent(),
    this.langCode = const Value.absent(),
    this.name = const Value.absent(),
    this.overview = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SeasonTranslationsCompanion.insert({
    required int seasonId,
    required String langCode,
    required String name,
    this.overview = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : seasonId = Value(seasonId),
       langCode = Value(langCode),
       name = Value(name);
  static Insertable<SeasonTranslation> custom({
    Expression<int>? seasonId,
    Expression<String>? langCode,
    Expression<String>? name,
    Expression<String>? overview,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (seasonId != null) 'season_id': seasonId,
      if (langCode != null) 'lang_code': langCode,
      if (name != null) 'name': name,
      if (overview != null) 'overview': overview,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SeasonTranslationsCompanion copyWith({
    Value<int>? seasonId,
    Value<String>? langCode,
    Value<String>? name,
    Value<String>? overview,
    Value<int>? rowid,
  }) {
    return SeasonTranslationsCompanion(
      seasonId: seasonId ?? this.seasonId,
      langCode: langCode ?? this.langCode,
      name: name ?? this.name,
      overview: overview ?? this.overview,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (seasonId.present) {
      map['season_id'] = Variable<int>(seasonId.value);
    }
    if (langCode.present) {
      map['lang_code'] = Variable<String>(langCode.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (overview.present) {
      map['overview'] = Variable<String>(overview.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SeasonTranslationsCompanion(')
          ..write('seasonId: $seasonId, ')
          ..write('langCode: $langCode, ')
          ..write('name: $name, ')
          ..write('overview: $overview, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EpisodesTable extends Episodes with TableInfo<$EpisodesTable, Episode> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EpisodesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _seriesIdMeta = const VerificationMeta(
    'seriesId',
  );
  @override
  late final GeneratedColumn<int> seriesId = GeneratedColumn<int>(
    'series_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES media_items (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _seasonIdMeta = const VerificationMeta(
    'seasonId',
  );
  @override
  late final GeneratedColumn<int> seasonId = GeneratedColumn<int>(
    'season_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES seasons (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _seasonNumberMeta = const VerificationMeta(
    'seasonNumber',
  );
  @override
  late final GeneratedColumn<int> seasonNumber = GeneratedColumn<int>(
    'season_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _episodeNumberMeta = const VerificationMeta(
    'episodeNumber',
  );
  @override
  late final GeneratedColumn<int> episodeNumber = GeneratedColumn<int>(
    'episode_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endEpisodeNumberMeta = const VerificationMeta(
    'endEpisodeNumber',
  );
  @override
  late final GeneratedColumn<int> endEpisodeNumber = GeneratedColumn<int>(
    'end_episode_number',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _filePathMeta = const VerificationMeta(
    'filePath',
  );
  @override
  late final GeneratedColumn<String> filePath = GeneratedColumn<String>(
    'file_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _fileSizeMeta = const VerificationMeta(
    'fileSize',
  );
  @override
  late final GeneratedColumn<int> fileSize = GeneratedColumn<int>(
    'file_size',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _partialHashMeta = const VerificationMeta(
    'partialHash',
  );
  @override
  late final GeneratedColumn<String> partialHash = GeneratedColumn<String>(
    'partial_hash',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _stillLocalPathMeta = const VerificationMeta(
    'stillLocalPath',
  );
  @override
  late final GeneratedColumn<String> stillLocalPath = GeneratedColumn<String>(
    'still_local_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _progressMsMeta = const VerificationMeta(
    'progressMs',
  );
  @override
  late final GeneratedColumn<int> progressMs = GeneratedColumn<int>(
    'progress_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _durationMsMeta = const VerificationMeta(
    'durationMs',
  );
  @override
  late final GeneratedColumn<int> durationMs = GeneratedColumn<int>(
    'duration_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _isCompletedMeta = const VerificationMeta(
    'isCompleted',
  );
  @override
  late final GeneratedColumn<bool> isCompleted = GeneratedColumn<bool>(
    'is_completed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_completed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _lastWatchedAtMeta = const VerificationMeta(
    'lastWatchedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastWatchedAt =
      GeneratedColumn<DateTime>(
        'last_watched_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _lastSeenScanIdMeta = const VerificationMeta(
    'lastSeenScanId',
  );
  @override
  late final GeneratedColumn<int> lastSeenScanId = GeneratedColumn<int>(
    'last_seen_scan_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    seriesId,
    seasonId,
    seasonNumber,
    episodeNumber,
    endEpisodeNumber,
    filePath,
    fileSize,
    partialHash,
    stillLocalPath,
    progressMs,
    durationMs,
    isCompleted,
    lastWatchedAt,
    lastSeenScanId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'episodes';
  @override
  VerificationContext validateIntegrity(
    Insertable<Episode> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('series_id')) {
      context.handle(
        _seriesIdMeta,
        seriesId.isAcceptableOrUnknown(data['series_id']!, _seriesIdMeta),
      );
    } else if (isInserting) {
      context.missing(_seriesIdMeta);
    }
    if (data.containsKey('season_id')) {
      context.handle(
        _seasonIdMeta,
        seasonId.isAcceptableOrUnknown(data['season_id']!, _seasonIdMeta),
      );
    }
    if (data.containsKey('season_number')) {
      context.handle(
        _seasonNumberMeta,
        seasonNumber.isAcceptableOrUnknown(
          data['season_number']!,
          _seasonNumberMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_seasonNumberMeta);
    }
    if (data.containsKey('episode_number')) {
      context.handle(
        _episodeNumberMeta,
        episodeNumber.isAcceptableOrUnknown(
          data['episode_number']!,
          _episodeNumberMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_episodeNumberMeta);
    }
    if (data.containsKey('end_episode_number')) {
      context.handle(
        _endEpisodeNumberMeta,
        endEpisodeNumber.isAcceptableOrUnknown(
          data['end_episode_number']!,
          _endEpisodeNumberMeta,
        ),
      );
    }
    if (data.containsKey('file_path')) {
      context.handle(
        _filePathMeta,
        filePath.isAcceptableOrUnknown(data['file_path']!, _filePathMeta),
      );
    } else if (isInserting) {
      context.missing(_filePathMeta);
    }
    if (data.containsKey('file_size')) {
      context.handle(
        _fileSizeMeta,
        fileSize.isAcceptableOrUnknown(data['file_size']!, _fileSizeMeta),
      );
    }
    if (data.containsKey('partial_hash')) {
      context.handle(
        _partialHashMeta,
        partialHash.isAcceptableOrUnknown(
          data['partial_hash']!,
          _partialHashMeta,
        ),
      );
    }
    if (data.containsKey('still_local_path')) {
      context.handle(
        _stillLocalPathMeta,
        stillLocalPath.isAcceptableOrUnknown(
          data['still_local_path']!,
          _stillLocalPathMeta,
        ),
      );
    }
    if (data.containsKey('progress_ms')) {
      context.handle(
        _progressMsMeta,
        progressMs.isAcceptableOrUnknown(data['progress_ms']!, _progressMsMeta),
      );
    }
    if (data.containsKey('duration_ms')) {
      context.handle(
        _durationMsMeta,
        durationMs.isAcceptableOrUnknown(data['duration_ms']!, _durationMsMeta),
      );
    }
    if (data.containsKey('is_completed')) {
      context.handle(
        _isCompletedMeta,
        isCompleted.isAcceptableOrUnknown(
          data['is_completed']!,
          _isCompletedMeta,
        ),
      );
    }
    if (data.containsKey('last_watched_at')) {
      context.handle(
        _lastWatchedAtMeta,
        lastWatchedAt.isAcceptableOrUnknown(
          data['last_watched_at']!,
          _lastWatchedAtMeta,
        ),
      );
    }
    if (data.containsKey('last_seen_scan_id')) {
      context.handle(
        _lastSeenScanIdMeta,
        lastSeenScanId.isAcceptableOrUnknown(
          data['last_seen_scan_id']!,
          _lastSeenScanIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Episode map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Episode(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      seriesId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}series_id'],
      )!,
      seasonId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}season_id'],
      ),
      seasonNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}season_number'],
      )!,
      episodeNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}episode_number'],
      )!,
      endEpisodeNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}end_episode_number'],
      ),
      filePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_path'],
      )!,
      fileSize: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}file_size'],
      ),
      partialHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}partial_hash'],
      ),
      stillLocalPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}still_local_path'],
      ),
      progressMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}progress_ms'],
      )!,
      durationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_ms'],
      )!,
      isCompleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_completed'],
      )!,
      lastWatchedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_watched_at'],
      ),
      lastSeenScanId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_seen_scan_id'],
      )!,
    );
  }

  @override
  $EpisodesTable createAlias(String alias) {
    return $EpisodesTable(attachedDatabase, alias);
  }
}

class Episode extends DataClass implements Insertable<Episode> {
  final int id;
  final int seriesId;
  final int? seasonId;
  final int seasonNumber;
  final int episodeNumber;
  final int? endEpisodeNumber;
  final String filePath;
  final int? fileSize;
  final String? partialHash;
  final String? stillLocalPath;
  final int progressMs;
  final int durationMs;
  final bool isCompleted;
  final DateTime? lastWatchedAt;
  final int lastSeenScanId;
  const Episode({
    required this.id,
    required this.seriesId,
    this.seasonId,
    required this.seasonNumber,
    required this.episodeNumber,
    this.endEpisodeNumber,
    required this.filePath,
    this.fileSize,
    this.partialHash,
    this.stillLocalPath,
    required this.progressMs,
    required this.durationMs,
    required this.isCompleted,
    this.lastWatchedAt,
    required this.lastSeenScanId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['series_id'] = Variable<int>(seriesId);
    if (!nullToAbsent || seasonId != null) {
      map['season_id'] = Variable<int>(seasonId);
    }
    map['season_number'] = Variable<int>(seasonNumber);
    map['episode_number'] = Variable<int>(episodeNumber);
    if (!nullToAbsent || endEpisodeNumber != null) {
      map['end_episode_number'] = Variable<int>(endEpisodeNumber);
    }
    map['file_path'] = Variable<String>(filePath);
    if (!nullToAbsent || fileSize != null) {
      map['file_size'] = Variable<int>(fileSize);
    }
    if (!nullToAbsent || partialHash != null) {
      map['partial_hash'] = Variable<String>(partialHash);
    }
    if (!nullToAbsent || stillLocalPath != null) {
      map['still_local_path'] = Variable<String>(stillLocalPath);
    }
    map['progress_ms'] = Variable<int>(progressMs);
    map['duration_ms'] = Variable<int>(durationMs);
    map['is_completed'] = Variable<bool>(isCompleted);
    if (!nullToAbsent || lastWatchedAt != null) {
      map['last_watched_at'] = Variable<DateTime>(lastWatchedAt);
    }
    map['last_seen_scan_id'] = Variable<int>(lastSeenScanId);
    return map;
  }

  EpisodesCompanion toCompanion(bool nullToAbsent) {
    return EpisodesCompanion(
      id: Value(id),
      seriesId: Value(seriesId),
      seasonId: seasonId == null && nullToAbsent
          ? const Value.absent()
          : Value(seasonId),
      seasonNumber: Value(seasonNumber),
      episodeNumber: Value(episodeNumber),
      endEpisodeNumber: endEpisodeNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(endEpisodeNumber),
      filePath: Value(filePath),
      fileSize: fileSize == null && nullToAbsent
          ? const Value.absent()
          : Value(fileSize),
      partialHash: partialHash == null && nullToAbsent
          ? const Value.absent()
          : Value(partialHash),
      stillLocalPath: stillLocalPath == null && nullToAbsent
          ? const Value.absent()
          : Value(stillLocalPath),
      progressMs: Value(progressMs),
      durationMs: Value(durationMs),
      isCompleted: Value(isCompleted),
      lastWatchedAt: lastWatchedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastWatchedAt),
      lastSeenScanId: Value(lastSeenScanId),
    );
  }

  factory Episode.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Episode(
      id: serializer.fromJson<int>(json['id']),
      seriesId: serializer.fromJson<int>(json['seriesId']),
      seasonId: serializer.fromJson<int?>(json['seasonId']),
      seasonNumber: serializer.fromJson<int>(json['seasonNumber']),
      episodeNumber: serializer.fromJson<int>(json['episodeNumber']),
      endEpisodeNumber: serializer.fromJson<int?>(json['endEpisodeNumber']),
      filePath: serializer.fromJson<String>(json['filePath']),
      fileSize: serializer.fromJson<int?>(json['fileSize']),
      partialHash: serializer.fromJson<String?>(json['partialHash']),
      stillLocalPath: serializer.fromJson<String?>(json['stillLocalPath']),
      progressMs: serializer.fromJson<int>(json['progressMs']),
      durationMs: serializer.fromJson<int>(json['durationMs']),
      isCompleted: serializer.fromJson<bool>(json['isCompleted']),
      lastWatchedAt: serializer.fromJson<DateTime?>(json['lastWatchedAt']),
      lastSeenScanId: serializer.fromJson<int>(json['lastSeenScanId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'seriesId': serializer.toJson<int>(seriesId),
      'seasonId': serializer.toJson<int?>(seasonId),
      'seasonNumber': serializer.toJson<int>(seasonNumber),
      'episodeNumber': serializer.toJson<int>(episodeNumber),
      'endEpisodeNumber': serializer.toJson<int?>(endEpisodeNumber),
      'filePath': serializer.toJson<String>(filePath),
      'fileSize': serializer.toJson<int?>(fileSize),
      'partialHash': serializer.toJson<String?>(partialHash),
      'stillLocalPath': serializer.toJson<String?>(stillLocalPath),
      'progressMs': serializer.toJson<int>(progressMs),
      'durationMs': serializer.toJson<int>(durationMs),
      'isCompleted': serializer.toJson<bool>(isCompleted),
      'lastWatchedAt': serializer.toJson<DateTime?>(lastWatchedAt),
      'lastSeenScanId': serializer.toJson<int>(lastSeenScanId),
    };
  }

  Episode copyWith({
    int? id,
    int? seriesId,
    Value<int?> seasonId = const Value.absent(),
    int? seasonNumber,
    int? episodeNumber,
    Value<int?> endEpisodeNumber = const Value.absent(),
    String? filePath,
    Value<int?> fileSize = const Value.absent(),
    Value<String?> partialHash = const Value.absent(),
    Value<String?> stillLocalPath = const Value.absent(),
    int? progressMs,
    int? durationMs,
    bool? isCompleted,
    Value<DateTime?> lastWatchedAt = const Value.absent(),
    int? lastSeenScanId,
  }) => Episode(
    id: id ?? this.id,
    seriesId: seriesId ?? this.seriesId,
    seasonId: seasonId.present ? seasonId.value : this.seasonId,
    seasonNumber: seasonNumber ?? this.seasonNumber,
    episodeNumber: episodeNumber ?? this.episodeNumber,
    endEpisodeNumber: endEpisodeNumber.present
        ? endEpisodeNumber.value
        : this.endEpisodeNumber,
    filePath: filePath ?? this.filePath,
    fileSize: fileSize.present ? fileSize.value : this.fileSize,
    partialHash: partialHash.present ? partialHash.value : this.partialHash,
    stillLocalPath: stillLocalPath.present
        ? stillLocalPath.value
        : this.stillLocalPath,
    progressMs: progressMs ?? this.progressMs,
    durationMs: durationMs ?? this.durationMs,
    isCompleted: isCompleted ?? this.isCompleted,
    lastWatchedAt: lastWatchedAt.present
        ? lastWatchedAt.value
        : this.lastWatchedAt,
    lastSeenScanId: lastSeenScanId ?? this.lastSeenScanId,
  );
  Episode copyWithCompanion(EpisodesCompanion data) {
    return Episode(
      id: data.id.present ? data.id.value : this.id,
      seriesId: data.seriesId.present ? data.seriesId.value : this.seriesId,
      seasonId: data.seasonId.present ? data.seasonId.value : this.seasonId,
      seasonNumber: data.seasonNumber.present
          ? data.seasonNumber.value
          : this.seasonNumber,
      episodeNumber: data.episodeNumber.present
          ? data.episodeNumber.value
          : this.episodeNumber,
      endEpisodeNumber: data.endEpisodeNumber.present
          ? data.endEpisodeNumber.value
          : this.endEpisodeNumber,
      filePath: data.filePath.present ? data.filePath.value : this.filePath,
      fileSize: data.fileSize.present ? data.fileSize.value : this.fileSize,
      partialHash: data.partialHash.present
          ? data.partialHash.value
          : this.partialHash,
      stillLocalPath: data.stillLocalPath.present
          ? data.stillLocalPath.value
          : this.stillLocalPath,
      progressMs: data.progressMs.present
          ? data.progressMs.value
          : this.progressMs,
      durationMs: data.durationMs.present
          ? data.durationMs.value
          : this.durationMs,
      isCompleted: data.isCompleted.present
          ? data.isCompleted.value
          : this.isCompleted,
      lastWatchedAt: data.lastWatchedAt.present
          ? data.lastWatchedAt.value
          : this.lastWatchedAt,
      lastSeenScanId: data.lastSeenScanId.present
          ? data.lastSeenScanId.value
          : this.lastSeenScanId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Episode(')
          ..write('id: $id, ')
          ..write('seriesId: $seriesId, ')
          ..write('seasonId: $seasonId, ')
          ..write('seasonNumber: $seasonNumber, ')
          ..write('episodeNumber: $episodeNumber, ')
          ..write('endEpisodeNumber: $endEpisodeNumber, ')
          ..write('filePath: $filePath, ')
          ..write('fileSize: $fileSize, ')
          ..write('partialHash: $partialHash, ')
          ..write('stillLocalPath: $stillLocalPath, ')
          ..write('progressMs: $progressMs, ')
          ..write('durationMs: $durationMs, ')
          ..write('isCompleted: $isCompleted, ')
          ..write('lastWatchedAt: $lastWatchedAt, ')
          ..write('lastSeenScanId: $lastSeenScanId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    seriesId,
    seasonId,
    seasonNumber,
    episodeNumber,
    endEpisodeNumber,
    filePath,
    fileSize,
    partialHash,
    stillLocalPath,
    progressMs,
    durationMs,
    isCompleted,
    lastWatchedAt,
    lastSeenScanId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Episode &&
          other.id == this.id &&
          other.seriesId == this.seriesId &&
          other.seasonId == this.seasonId &&
          other.seasonNumber == this.seasonNumber &&
          other.episodeNumber == this.episodeNumber &&
          other.endEpisodeNumber == this.endEpisodeNumber &&
          other.filePath == this.filePath &&
          other.fileSize == this.fileSize &&
          other.partialHash == this.partialHash &&
          other.stillLocalPath == this.stillLocalPath &&
          other.progressMs == this.progressMs &&
          other.durationMs == this.durationMs &&
          other.isCompleted == this.isCompleted &&
          other.lastWatchedAt == this.lastWatchedAt &&
          other.lastSeenScanId == this.lastSeenScanId);
}

class EpisodesCompanion extends UpdateCompanion<Episode> {
  final Value<int> id;
  final Value<int> seriesId;
  final Value<int?> seasonId;
  final Value<int> seasonNumber;
  final Value<int> episodeNumber;
  final Value<int?> endEpisodeNumber;
  final Value<String> filePath;
  final Value<int?> fileSize;
  final Value<String?> partialHash;
  final Value<String?> stillLocalPath;
  final Value<int> progressMs;
  final Value<int> durationMs;
  final Value<bool> isCompleted;
  final Value<DateTime?> lastWatchedAt;
  final Value<int> lastSeenScanId;
  const EpisodesCompanion({
    this.id = const Value.absent(),
    this.seriesId = const Value.absent(),
    this.seasonId = const Value.absent(),
    this.seasonNumber = const Value.absent(),
    this.episodeNumber = const Value.absent(),
    this.endEpisodeNumber = const Value.absent(),
    this.filePath = const Value.absent(),
    this.fileSize = const Value.absent(),
    this.partialHash = const Value.absent(),
    this.stillLocalPath = const Value.absent(),
    this.progressMs = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.isCompleted = const Value.absent(),
    this.lastWatchedAt = const Value.absent(),
    this.lastSeenScanId = const Value.absent(),
  });
  EpisodesCompanion.insert({
    this.id = const Value.absent(),
    required int seriesId,
    this.seasonId = const Value.absent(),
    required int seasonNumber,
    required int episodeNumber,
    this.endEpisodeNumber = const Value.absent(),
    required String filePath,
    this.fileSize = const Value.absent(),
    this.partialHash = const Value.absent(),
    this.stillLocalPath = const Value.absent(),
    this.progressMs = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.isCompleted = const Value.absent(),
    this.lastWatchedAt = const Value.absent(),
    this.lastSeenScanId = const Value.absent(),
  }) : seriesId = Value(seriesId),
       seasonNumber = Value(seasonNumber),
       episodeNumber = Value(episodeNumber),
       filePath = Value(filePath);
  static Insertable<Episode> custom({
    Expression<int>? id,
    Expression<int>? seriesId,
    Expression<int>? seasonId,
    Expression<int>? seasonNumber,
    Expression<int>? episodeNumber,
    Expression<int>? endEpisodeNumber,
    Expression<String>? filePath,
    Expression<int>? fileSize,
    Expression<String>? partialHash,
    Expression<String>? stillLocalPath,
    Expression<int>? progressMs,
    Expression<int>? durationMs,
    Expression<bool>? isCompleted,
    Expression<DateTime>? lastWatchedAt,
    Expression<int>? lastSeenScanId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (seriesId != null) 'series_id': seriesId,
      if (seasonId != null) 'season_id': seasonId,
      if (seasonNumber != null) 'season_number': seasonNumber,
      if (episodeNumber != null) 'episode_number': episodeNumber,
      if (endEpisodeNumber != null) 'end_episode_number': endEpisodeNumber,
      if (filePath != null) 'file_path': filePath,
      if (fileSize != null) 'file_size': fileSize,
      if (partialHash != null) 'partial_hash': partialHash,
      if (stillLocalPath != null) 'still_local_path': stillLocalPath,
      if (progressMs != null) 'progress_ms': progressMs,
      if (durationMs != null) 'duration_ms': durationMs,
      if (isCompleted != null) 'is_completed': isCompleted,
      if (lastWatchedAt != null) 'last_watched_at': lastWatchedAt,
      if (lastSeenScanId != null) 'last_seen_scan_id': lastSeenScanId,
    });
  }

  EpisodesCompanion copyWith({
    Value<int>? id,
    Value<int>? seriesId,
    Value<int?>? seasonId,
    Value<int>? seasonNumber,
    Value<int>? episodeNumber,
    Value<int?>? endEpisodeNumber,
    Value<String>? filePath,
    Value<int?>? fileSize,
    Value<String?>? partialHash,
    Value<String?>? stillLocalPath,
    Value<int>? progressMs,
    Value<int>? durationMs,
    Value<bool>? isCompleted,
    Value<DateTime?>? lastWatchedAt,
    Value<int>? lastSeenScanId,
  }) {
    return EpisodesCompanion(
      id: id ?? this.id,
      seriesId: seriesId ?? this.seriesId,
      seasonId: seasonId ?? this.seasonId,
      seasonNumber: seasonNumber ?? this.seasonNumber,
      episodeNumber: episodeNumber ?? this.episodeNumber,
      endEpisodeNumber: endEpisodeNumber ?? this.endEpisodeNumber,
      filePath: filePath ?? this.filePath,
      fileSize: fileSize ?? this.fileSize,
      partialHash: partialHash ?? this.partialHash,
      stillLocalPath: stillLocalPath ?? this.stillLocalPath,
      progressMs: progressMs ?? this.progressMs,
      durationMs: durationMs ?? this.durationMs,
      isCompleted: isCompleted ?? this.isCompleted,
      lastWatchedAt: lastWatchedAt ?? this.lastWatchedAt,
      lastSeenScanId: lastSeenScanId ?? this.lastSeenScanId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (seriesId.present) {
      map['series_id'] = Variable<int>(seriesId.value);
    }
    if (seasonId.present) {
      map['season_id'] = Variable<int>(seasonId.value);
    }
    if (seasonNumber.present) {
      map['season_number'] = Variable<int>(seasonNumber.value);
    }
    if (episodeNumber.present) {
      map['episode_number'] = Variable<int>(episodeNumber.value);
    }
    if (endEpisodeNumber.present) {
      map['end_episode_number'] = Variable<int>(endEpisodeNumber.value);
    }
    if (filePath.present) {
      map['file_path'] = Variable<String>(filePath.value);
    }
    if (fileSize.present) {
      map['file_size'] = Variable<int>(fileSize.value);
    }
    if (partialHash.present) {
      map['partial_hash'] = Variable<String>(partialHash.value);
    }
    if (stillLocalPath.present) {
      map['still_local_path'] = Variable<String>(stillLocalPath.value);
    }
    if (progressMs.present) {
      map['progress_ms'] = Variable<int>(progressMs.value);
    }
    if (durationMs.present) {
      map['duration_ms'] = Variable<int>(durationMs.value);
    }
    if (isCompleted.present) {
      map['is_completed'] = Variable<bool>(isCompleted.value);
    }
    if (lastWatchedAt.present) {
      map['last_watched_at'] = Variable<DateTime>(lastWatchedAt.value);
    }
    if (lastSeenScanId.present) {
      map['last_seen_scan_id'] = Variable<int>(lastSeenScanId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EpisodesCompanion(')
          ..write('id: $id, ')
          ..write('seriesId: $seriesId, ')
          ..write('seasonId: $seasonId, ')
          ..write('seasonNumber: $seasonNumber, ')
          ..write('episodeNumber: $episodeNumber, ')
          ..write('endEpisodeNumber: $endEpisodeNumber, ')
          ..write('filePath: $filePath, ')
          ..write('fileSize: $fileSize, ')
          ..write('partialHash: $partialHash, ')
          ..write('stillLocalPath: $stillLocalPath, ')
          ..write('progressMs: $progressMs, ')
          ..write('durationMs: $durationMs, ')
          ..write('isCompleted: $isCompleted, ')
          ..write('lastWatchedAt: $lastWatchedAt, ')
          ..write('lastSeenScanId: $lastSeenScanId')
          ..write(')'))
        .toString();
  }
}

class $EpisodeTranslationsTable extends EpisodeTranslations
    with TableInfo<$EpisodeTranslationsTable, EpisodeTranslation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EpisodeTranslationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _episodeIdMeta = const VerificationMeta(
    'episodeId',
  );
  @override
  late final GeneratedColumn<int> episodeId = GeneratedColumn<int>(
    'episode_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES episodes (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _langCodeMeta = const VerificationMeta(
    'langCode',
  );
  @override
  late final GeneratedColumn<String> langCode = GeneratedColumn<String>(
    'lang_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _overviewMeta = const VerificationMeta(
    'overview',
  );
  @override
  late final GeneratedColumn<String> overview = GeneratedColumn<String>(
    'overview',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [episodeId, langCode, name, overview];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'episode_translations';
  @override
  VerificationContext validateIntegrity(
    Insertable<EpisodeTranslation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('episode_id')) {
      context.handle(
        _episodeIdMeta,
        episodeId.isAcceptableOrUnknown(data['episode_id']!, _episodeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_episodeIdMeta);
    }
    if (data.containsKey('lang_code')) {
      context.handle(
        _langCodeMeta,
        langCode.isAcceptableOrUnknown(data['lang_code']!, _langCodeMeta),
      );
    } else if (isInserting) {
      context.missing(_langCodeMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('overview')) {
      context.handle(
        _overviewMeta,
        overview.isAcceptableOrUnknown(data['overview']!, _overviewMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {episodeId, langCode};
  @override
  EpisodeTranslation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EpisodeTranslation(
      episodeId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}episode_id'],
      )!,
      langCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lang_code'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      overview: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}overview'],
      )!,
    );
  }

  @override
  $EpisodeTranslationsTable createAlias(String alias) {
    return $EpisodeTranslationsTable(attachedDatabase, alias);
  }
}

class EpisodeTranslation extends DataClass
    implements Insertable<EpisodeTranslation> {
  final int episodeId;
  final String langCode;
  final String name;
  final String overview;
  const EpisodeTranslation({
    required this.episodeId,
    required this.langCode,
    required this.name,
    required this.overview,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['episode_id'] = Variable<int>(episodeId);
    map['lang_code'] = Variable<String>(langCode);
    map['name'] = Variable<String>(name);
    map['overview'] = Variable<String>(overview);
    return map;
  }

  EpisodeTranslationsCompanion toCompanion(bool nullToAbsent) {
    return EpisodeTranslationsCompanion(
      episodeId: Value(episodeId),
      langCode: Value(langCode),
      name: Value(name),
      overview: Value(overview),
    );
  }

  factory EpisodeTranslation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EpisodeTranslation(
      episodeId: serializer.fromJson<int>(json['episodeId']),
      langCode: serializer.fromJson<String>(json['langCode']),
      name: serializer.fromJson<String>(json['name']),
      overview: serializer.fromJson<String>(json['overview']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'episodeId': serializer.toJson<int>(episodeId),
      'langCode': serializer.toJson<String>(langCode),
      'name': serializer.toJson<String>(name),
      'overview': serializer.toJson<String>(overview),
    };
  }

  EpisodeTranslation copyWith({
    int? episodeId,
    String? langCode,
    String? name,
    String? overview,
  }) => EpisodeTranslation(
    episodeId: episodeId ?? this.episodeId,
    langCode: langCode ?? this.langCode,
    name: name ?? this.name,
    overview: overview ?? this.overview,
  );
  EpisodeTranslation copyWithCompanion(EpisodeTranslationsCompanion data) {
    return EpisodeTranslation(
      episodeId: data.episodeId.present ? data.episodeId.value : this.episodeId,
      langCode: data.langCode.present ? data.langCode.value : this.langCode,
      name: data.name.present ? data.name.value : this.name,
      overview: data.overview.present ? data.overview.value : this.overview,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EpisodeTranslation(')
          ..write('episodeId: $episodeId, ')
          ..write('langCode: $langCode, ')
          ..write('name: $name, ')
          ..write('overview: $overview')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(episodeId, langCode, name, overview);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EpisodeTranslation &&
          other.episodeId == this.episodeId &&
          other.langCode == this.langCode &&
          other.name == this.name &&
          other.overview == this.overview);
}

class EpisodeTranslationsCompanion extends UpdateCompanion<EpisodeTranslation> {
  final Value<int> episodeId;
  final Value<String> langCode;
  final Value<String> name;
  final Value<String> overview;
  final Value<int> rowid;
  const EpisodeTranslationsCompanion({
    this.episodeId = const Value.absent(),
    this.langCode = const Value.absent(),
    this.name = const Value.absent(),
    this.overview = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EpisodeTranslationsCompanion.insert({
    required int episodeId,
    required String langCode,
    required String name,
    this.overview = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : episodeId = Value(episodeId),
       langCode = Value(langCode),
       name = Value(name);
  static Insertable<EpisodeTranslation> custom({
    Expression<int>? episodeId,
    Expression<String>? langCode,
    Expression<String>? name,
    Expression<String>? overview,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (episodeId != null) 'episode_id': episodeId,
      if (langCode != null) 'lang_code': langCode,
      if (name != null) 'name': name,
      if (overview != null) 'overview': overview,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EpisodeTranslationsCompanion copyWith({
    Value<int>? episodeId,
    Value<String>? langCode,
    Value<String>? name,
    Value<String>? overview,
    Value<int>? rowid,
  }) {
    return EpisodeTranslationsCompanion(
      episodeId: episodeId ?? this.episodeId,
      langCode: langCode ?? this.langCode,
      name: name ?? this.name,
      overview: overview ?? this.overview,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (episodeId.present) {
      map['episode_id'] = Variable<int>(episodeId.value);
    }
    if (langCode.present) {
      map['lang_code'] = Variable<String>(langCode.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (overview.present) {
      map['overview'] = Variable<String>(overview.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EpisodeTranslationsCompanion(')
          ..write('episodeId: $episodeId, ')
          ..write('langCode: $langCode, ')
          ..write('name: $name, ')
          ..write('overview: $overview, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CreditsTable extends Credits with TableInfo<$CreditsTable, Credit> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CreditsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _mediaIdMeta = const VerificationMeta(
    'mediaId',
  );
  @override
  late final GeneratedColumn<int> mediaId = GeneratedColumn<int>(
    'media_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES media_items (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _personTmdbIdMeta = const VerificationMeta(
    'personTmdbId',
  );
  @override
  late final GeneratedColumn<int> personTmdbId = GeneratedColumn<int>(
    'person_tmdb_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _characterMeta = const VerificationMeta(
    'character',
  );
  @override
  late final GeneratedColumn<String> character = GeneratedColumn<String>(
    'character',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _roleTypeMeta = const VerificationMeta(
    'roleType',
  );
  @override
  late final GeneratedColumn<String> roleType = GeneratedColumn<String>(
    'role_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('cast'),
  );
  static const VerificationMeta _jobMeta = const VerificationMeta('job');
  @override
  late final GeneratedColumn<String> job = GeneratedColumn<String>(
    'job',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _profileLocalPathMeta = const VerificationMeta(
    'profileLocalPath',
  );
  @override
  late final GeneratedColumn<String> profileLocalPath = GeneratedColumn<String>(
    'profile_local_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    mediaId,
    personTmdbId,
    name,
    character,
    roleType,
    job,
    profileLocalPath,
    sortOrder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'credits';
  @override
  VerificationContext validateIntegrity(
    Insertable<Credit> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('media_id')) {
      context.handle(
        _mediaIdMeta,
        mediaId.isAcceptableOrUnknown(data['media_id']!, _mediaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_mediaIdMeta);
    }
    if (data.containsKey('person_tmdb_id')) {
      context.handle(
        _personTmdbIdMeta,
        personTmdbId.isAcceptableOrUnknown(
          data['person_tmdb_id']!,
          _personTmdbIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_personTmdbIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('character')) {
      context.handle(
        _characterMeta,
        character.isAcceptableOrUnknown(data['character']!, _characterMeta),
      );
    }
    if (data.containsKey('role_type')) {
      context.handle(
        _roleTypeMeta,
        roleType.isAcceptableOrUnknown(data['role_type']!, _roleTypeMeta),
      );
    }
    if (data.containsKey('job')) {
      context.handle(
        _jobMeta,
        job.isAcceptableOrUnknown(data['job']!, _jobMeta),
      );
    }
    if (data.containsKey('profile_local_path')) {
      context.handle(
        _profileLocalPathMeta,
        profileLocalPath.isAcceptableOrUnknown(
          data['profile_local_path']!,
          _profileLocalPathMeta,
        ),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Credit map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Credit(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      mediaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}media_id'],
      )!,
      personTmdbId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}person_tmdb_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      character: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}character'],
      )!,
      roleType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role_type'],
      )!,
      job: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}job'],
      )!,
      profileLocalPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}profile_local_path'],
      ),
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
    );
  }

  @override
  $CreditsTable createAlias(String alias) {
    return $CreditsTable(attachedDatabase, alias);
  }
}

class Credit extends DataClass implements Insertable<Credit> {
  final int id;
  final int mediaId;
  final int personTmdbId;
  final String name;
  final String character;

  /// 'cast' | 'crew'
  final String roleType;
  final String job;
  final String? profileLocalPath;
  final int sortOrder;
  const Credit({
    required this.id,
    required this.mediaId,
    required this.personTmdbId,
    required this.name,
    required this.character,
    required this.roleType,
    required this.job,
    this.profileLocalPath,
    required this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['media_id'] = Variable<int>(mediaId);
    map['person_tmdb_id'] = Variable<int>(personTmdbId);
    map['name'] = Variable<String>(name);
    map['character'] = Variable<String>(character);
    map['role_type'] = Variable<String>(roleType);
    map['job'] = Variable<String>(job);
    if (!nullToAbsent || profileLocalPath != null) {
      map['profile_local_path'] = Variable<String>(profileLocalPath);
    }
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  CreditsCompanion toCompanion(bool nullToAbsent) {
    return CreditsCompanion(
      id: Value(id),
      mediaId: Value(mediaId),
      personTmdbId: Value(personTmdbId),
      name: Value(name),
      character: Value(character),
      roleType: Value(roleType),
      job: Value(job),
      profileLocalPath: profileLocalPath == null && nullToAbsent
          ? const Value.absent()
          : Value(profileLocalPath),
      sortOrder: Value(sortOrder),
    );
  }

  factory Credit.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Credit(
      id: serializer.fromJson<int>(json['id']),
      mediaId: serializer.fromJson<int>(json['mediaId']),
      personTmdbId: serializer.fromJson<int>(json['personTmdbId']),
      name: serializer.fromJson<String>(json['name']),
      character: serializer.fromJson<String>(json['character']),
      roleType: serializer.fromJson<String>(json['roleType']),
      job: serializer.fromJson<String>(json['job']),
      profileLocalPath: serializer.fromJson<String?>(json['profileLocalPath']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'mediaId': serializer.toJson<int>(mediaId),
      'personTmdbId': serializer.toJson<int>(personTmdbId),
      'name': serializer.toJson<String>(name),
      'character': serializer.toJson<String>(character),
      'roleType': serializer.toJson<String>(roleType),
      'job': serializer.toJson<String>(job),
      'profileLocalPath': serializer.toJson<String?>(profileLocalPath),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  Credit copyWith({
    int? id,
    int? mediaId,
    int? personTmdbId,
    String? name,
    String? character,
    String? roleType,
    String? job,
    Value<String?> profileLocalPath = const Value.absent(),
    int? sortOrder,
  }) => Credit(
    id: id ?? this.id,
    mediaId: mediaId ?? this.mediaId,
    personTmdbId: personTmdbId ?? this.personTmdbId,
    name: name ?? this.name,
    character: character ?? this.character,
    roleType: roleType ?? this.roleType,
    job: job ?? this.job,
    profileLocalPath: profileLocalPath.present
        ? profileLocalPath.value
        : this.profileLocalPath,
    sortOrder: sortOrder ?? this.sortOrder,
  );
  Credit copyWithCompanion(CreditsCompanion data) {
    return Credit(
      id: data.id.present ? data.id.value : this.id,
      mediaId: data.mediaId.present ? data.mediaId.value : this.mediaId,
      personTmdbId: data.personTmdbId.present
          ? data.personTmdbId.value
          : this.personTmdbId,
      name: data.name.present ? data.name.value : this.name,
      character: data.character.present ? data.character.value : this.character,
      roleType: data.roleType.present ? data.roleType.value : this.roleType,
      job: data.job.present ? data.job.value : this.job,
      profileLocalPath: data.profileLocalPath.present
          ? data.profileLocalPath.value
          : this.profileLocalPath,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Credit(')
          ..write('id: $id, ')
          ..write('mediaId: $mediaId, ')
          ..write('personTmdbId: $personTmdbId, ')
          ..write('name: $name, ')
          ..write('character: $character, ')
          ..write('roleType: $roleType, ')
          ..write('job: $job, ')
          ..write('profileLocalPath: $profileLocalPath, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    mediaId,
    personTmdbId,
    name,
    character,
    roleType,
    job,
    profileLocalPath,
    sortOrder,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Credit &&
          other.id == this.id &&
          other.mediaId == this.mediaId &&
          other.personTmdbId == this.personTmdbId &&
          other.name == this.name &&
          other.character == this.character &&
          other.roleType == this.roleType &&
          other.job == this.job &&
          other.profileLocalPath == this.profileLocalPath &&
          other.sortOrder == this.sortOrder);
}

class CreditsCompanion extends UpdateCompanion<Credit> {
  final Value<int> id;
  final Value<int> mediaId;
  final Value<int> personTmdbId;
  final Value<String> name;
  final Value<String> character;
  final Value<String> roleType;
  final Value<String> job;
  final Value<String?> profileLocalPath;
  final Value<int> sortOrder;
  const CreditsCompanion({
    this.id = const Value.absent(),
    this.mediaId = const Value.absent(),
    this.personTmdbId = const Value.absent(),
    this.name = const Value.absent(),
    this.character = const Value.absent(),
    this.roleType = const Value.absent(),
    this.job = const Value.absent(),
    this.profileLocalPath = const Value.absent(),
    this.sortOrder = const Value.absent(),
  });
  CreditsCompanion.insert({
    this.id = const Value.absent(),
    required int mediaId,
    required int personTmdbId,
    required String name,
    this.character = const Value.absent(),
    this.roleType = const Value.absent(),
    this.job = const Value.absent(),
    this.profileLocalPath = const Value.absent(),
    this.sortOrder = const Value.absent(),
  }) : mediaId = Value(mediaId),
       personTmdbId = Value(personTmdbId),
       name = Value(name);
  static Insertable<Credit> custom({
    Expression<int>? id,
    Expression<int>? mediaId,
    Expression<int>? personTmdbId,
    Expression<String>? name,
    Expression<String>? character,
    Expression<String>? roleType,
    Expression<String>? job,
    Expression<String>? profileLocalPath,
    Expression<int>? sortOrder,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (mediaId != null) 'media_id': mediaId,
      if (personTmdbId != null) 'person_tmdb_id': personTmdbId,
      if (name != null) 'name': name,
      if (character != null) 'character': character,
      if (roleType != null) 'role_type': roleType,
      if (job != null) 'job': job,
      if (profileLocalPath != null) 'profile_local_path': profileLocalPath,
      if (sortOrder != null) 'sort_order': sortOrder,
    });
  }

  CreditsCompanion copyWith({
    Value<int>? id,
    Value<int>? mediaId,
    Value<int>? personTmdbId,
    Value<String>? name,
    Value<String>? character,
    Value<String>? roleType,
    Value<String>? job,
    Value<String?>? profileLocalPath,
    Value<int>? sortOrder,
  }) {
    return CreditsCompanion(
      id: id ?? this.id,
      mediaId: mediaId ?? this.mediaId,
      personTmdbId: personTmdbId ?? this.personTmdbId,
      name: name ?? this.name,
      character: character ?? this.character,
      roleType: roleType ?? this.roleType,
      job: job ?? this.job,
      profileLocalPath: profileLocalPath ?? this.profileLocalPath,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (mediaId.present) {
      map['media_id'] = Variable<int>(mediaId.value);
    }
    if (personTmdbId.present) {
      map['person_tmdb_id'] = Variable<int>(personTmdbId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (character.present) {
      map['character'] = Variable<String>(character.value);
    }
    if (roleType.present) {
      map['role_type'] = Variable<String>(roleType.value);
    }
    if (job.present) {
      map['job'] = Variable<String>(job.value);
    }
    if (profileLocalPath.present) {
      map['profile_local_path'] = Variable<String>(profileLocalPath.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CreditsCompanion(')
          ..write('id: $id, ')
          ..write('mediaId: $mediaId, ')
          ..write('personTmdbId: $personTmdbId, ')
          ..write('name: $name, ')
          ..write('character: $character, ')
          ..write('roleType: $roleType, ')
          ..write('job: $job, ')
          ..write('profileLocalPath: $profileLocalPath, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $WatchedFoldersTable watchedFolders = $WatchedFoldersTable(this);
  late final $MediaItemsTable mediaItems = $MediaItemsTable(this);
  late final $MediaTranslationsTable mediaTranslations =
      $MediaTranslationsTable(this);
  late final $MediaGenresTable mediaGenres = $MediaGenresTable(this);
  late final $SeasonsTable seasons = $SeasonsTable(this);
  late final $SeasonTranslationsTable seasonTranslations =
      $SeasonTranslationsTable(this);
  late final $EpisodesTable episodes = $EpisodesTable(this);
  late final $EpisodeTranslationsTable episodeTranslations =
      $EpisodeTranslationsTable(this);
  late final $CreditsTable credits = $CreditsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    watchedFolders,
    mediaItems,
    mediaTranslations,
    mediaGenres,
    seasons,
    seasonTranslations,
    episodes,
    episodeTranslations,
    credits,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'media_items',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('media_translations', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'media_items',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('media_genres', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'media_items',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('seasons', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'seasons',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('season_translations', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'media_items',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('episodes', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'seasons',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('episodes', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'episodes',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('episode_translations', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'media_items',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('credits', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$WatchedFoldersTableCreateCompanionBuilder =
    WatchedFoldersCompanion Function({
      Value<int> id,
      required String path,
      Value<DateTime> addedAt,
    });
typedef $$WatchedFoldersTableUpdateCompanionBuilder =
    WatchedFoldersCompanion Function({
      Value<int> id,
      Value<String> path,
      Value<DateTime> addedAt,
    });

class $$WatchedFoldersTableFilterComposer
    extends Composer<_$AppDatabase, $WatchedFoldersTable> {
  $$WatchedFoldersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WatchedFoldersTableOrderingComposer
    extends Composer<_$AppDatabase, $WatchedFoldersTable> {
  $$WatchedFoldersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WatchedFoldersTableAnnotationComposer
    extends Composer<_$AppDatabase, $WatchedFoldersTable> {
  $$WatchedFoldersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get path =>
      $composableBuilder(column: $table.path, builder: (column) => column);

  GeneratedColumn<DateTime> get addedAt =>
      $composableBuilder(column: $table.addedAt, builder: (column) => column);
}

class $$WatchedFoldersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WatchedFoldersTable,
          WatchedFolder,
          $$WatchedFoldersTableFilterComposer,
          $$WatchedFoldersTableOrderingComposer,
          $$WatchedFoldersTableAnnotationComposer,
          $$WatchedFoldersTableCreateCompanionBuilder,
          $$WatchedFoldersTableUpdateCompanionBuilder,
          (
            WatchedFolder,
            BaseReferences<_$AppDatabase, $WatchedFoldersTable, WatchedFolder>,
          ),
          WatchedFolder,
          PrefetchHooks Function()
        > {
  $$WatchedFoldersTableTableManager(
    _$AppDatabase db,
    $WatchedFoldersTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WatchedFoldersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WatchedFoldersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WatchedFoldersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> path = const Value.absent(),
            Value<DateTime> addedAt = const Value.absent(),
          }) => WatchedFoldersCompanion(id: id, path: path, addedAt: addedAt),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String path,
                Value<DateTime> addedAt = const Value.absent(),
              }) => WatchedFoldersCompanion.insert(
                id: id,
                path: path,
                addedAt: addedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WatchedFoldersTable, WatchedFolder>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $WatchedFoldersTable,
                    WatchedFolder
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WatchedFoldersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WatchedFoldersTable,
      WatchedFolder,
      $$WatchedFoldersTableFilterComposer,
      $$WatchedFoldersTableOrderingComposer,
      $$WatchedFoldersTableAnnotationComposer,
      $$WatchedFoldersTableCreateCompanionBuilder,
      $$WatchedFoldersTableUpdateCompanionBuilder,
      (
        WatchedFolder,
        BaseReferences<_$AppDatabase, $WatchedFoldersTable, WatchedFolder>,
      ),
      WatchedFolder,
      PrefetchHooks Function()
    >;
typedef $$MediaItemsTableCreateCompanionBuilder = MediaItemsCompanion Function({
  Value<int> id,
  Value<int?> tmdbId,
  required String type,
  Value<bool> isAnime,
  Value<String> matchStatus,
  Value<String?> filePath,
  Value<int?> fileSize,
  Value<String?> partialHash,
  required String parsedTitle,
  Value<int?> year,
  Value<int?> runtime,
  Value<double?> rating,
  Value<String?> posterLocalPath,
  Value<String?> backdropLocalPath,
  Value<int> progressMs,
  Value<int> durationMs,
  Value<bool> isCompleted,
  Value<DateTime?> lastWatchedAt,
  Value<int> lastSeenScanId,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
});
typedef $$MediaItemsTableUpdateCompanionBuilder = MediaItemsCompanion Function({
  Value<int> id,
  Value<int?> tmdbId,
  Value<String> type,
  Value<bool> isAnime,
  Value<String> matchStatus,
  Value<String?> filePath,
  Value<int?> fileSize,
  Value<String?> partialHash,
  Value<String> parsedTitle,
  Value<int?> year,
  Value<int?> runtime,
  Value<double?> rating,
  Value<String?> posterLocalPath,
  Value<String?> backdropLocalPath,
  Value<int> progressMs,
  Value<int> durationMs,
  Value<bool> isCompleted,
  Value<DateTime?> lastWatchedAt,
  Value<int> lastSeenScanId,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
});

final class $$MediaItemsTableReferences
    extends BaseReferences<_$AppDatabase, $MediaItemsTable, MediaItem> {
  $$MediaItemsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$MediaTranslationsTable, List<MediaTranslation>>
  _mediaTranslationsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.mediaTranslations,
        aliasName: 'media_items__id__media_translations__media_id',
      );

  $$MediaTranslationsTableProcessedTableManager get mediaTranslationsRefs {
    final manager = $$MediaTranslationsTableTableManager(
      $_db,
      $_db.mediaTranslations,
    ).filter((f) => f.mediaId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _mediaTranslationsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$MediaGenresTable, List<MediaGenre>>
  _mediaGenresRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.mediaGenres,
    aliasName: 'media_items__id__media_genres__media_id',
  );

  $$MediaGenresTableProcessedTableManager get mediaGenresRefs {
    final manager = $$MediaGenresTableTableManager(
      $_db,
      $_db.mediaGenres,
    ).filter((f) => f.mediaId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_mediaGenresRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SeasonsTable, List<Season>> _seasonsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.seasons,
    aliasName: 'media_items__id__seasons__series_id',
  );

  $$SeasonsTableProcessedTableManager get seasonsRefs {
    final manager = $$SeasonsTableTableManager(
      $_db,
      $_db.seasons,
    ).filter((f) => f.seriesId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_seasonsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$EpisodesTable, List<Episode>> _episodesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.episodes,
    aliasName: 'media_items__id__episodes__series_id',
  );

  $$EpisodesTableProcessedTableManager get episodesRefs {
    final manager = $$EpisodesTableTableManager(
      $_db,
      $_db.episodes,
    ).filter((f) => f.seriesId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_episodesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$CreditsTable, List<Credit>> _creditsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.credits,
    aliasName: 'media_items__id__credits__media_id',
  );

  $$CreditsTableProcessedTableManager get creditsRefs {
    final manager = $$CreditsTableTableManager(
      $_db,
      $_db.credits,
    ).filter((f) => f.mediaId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_creditsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$MediaItemsTableFilterComposer
    extends Composer<_$AppDatabase, $MediaItemsTable> {
  $$MediaItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get tmdbId => $composableBuilder(
    column: $table.tmdbId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isAnime => $composableBuilder(
    column: $table.isAnime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get matchStatus => $composableBuilder(
    column: $table.matchStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fileSize => $composableBuilder(
    column: $table.fileSize,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get partialHash => $composableBuilder(
    column: $table.partialHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get parsedTitle => $composableBuilder(
    column: $table.parsedTitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get year => $composableBuilder(
    column: $table.year,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get runtime => $composableBuilder(
    column: $table.runtime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get rating => $composableBuilder(
    column: $table.rating,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get posterLocalPath => $composableBuilder(
    column: $table.posterLocalPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get backdropLocalPath => $composableBuilder(
    column: $table.backdropLocalPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get progressMs => $composableBuilder(
    column: $table.progressMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isCompleted => $composableBuilder(
    column: $table.isCompleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastWatchedAt => $composableBuilder(
    column: $table.lastWatchedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastSeenScanId => $composableBuilder(
    column: $table.lastSeenScanId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> mediaTranslationsRefs(
    Expression<bool> Function($$MediaTranslationsTableFilterComposer f) f,
  ) {
    final $$MediaTranslationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.mediaTranslations,
      getReferencedColumn: (t) => t.mediaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MediaTranslationsTableFilterComposer(
            $db: $db,
            $table: $db.mediaTranslations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> mediaGenresRefs(
    Expression<bool> Function($$MediaGenresTableFilterComposer f) f,
  ) {
    final $$MediaGenresTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.mediaGenres,
      getReferencedColumn: (t) => t.mediaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MediaGenresTableFilterComposer(
            $db: $db,
            $table: $db.mediaGenres,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> seasonsRefs(
    Expression<bool> Function($$SeasonsTableFilterComposer f) f,
  ) {
    final $$SeasonsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.seasons,
      getReferencedColumn: (t) => t.seriesId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SeasonsTableFilterComposer(
            $db: $db,
            $table: $db.seasons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> episodesRefs(
    Expression<bool> Function($$EpisodesTableFilterComposer f) f,
  ) {
    final $$EpisodesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.episodes,
      getReferencedColumn: (t) => t.seriesId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EpisodesTableFilterComposer(
            $db: $db,
            $table: $db.episodes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> creditsRefs(
    Expression<bool> Function($$CreditsTableFilterComposer f) f,
  ) {
    final $$CreditsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.credits,
      getReferencedColumn: (t) => t.mediaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CreditsTableFilterComposer(
            $db: $db,
            $table: $db.credits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MediaItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $MediaItemsTable> {
  $$MediaItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get tmdbId => $composableBuilder(
    column: $table.tmdbId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isAnime => $composableBuilder(
    column: $table.isAnime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get matchStatus => $composableBuilder(
    column: $table.matchStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fileSize => $composableBuilder(
    column: $table.fileSize,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get partialHash => $composableBuilder(
    column: $table.partialHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get parsedTitle => $composableBuilder(
    column: $table.parsedTitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get year => $composableBuilder(
    column: $table.year,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get runtime => $composableBuilder(
    column: $table.runtime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get rating => $composableBuilder(
    column: $table.rating,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get posterLocalPath => $composableBuilder(
    column: $table.posterLocalPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get backdropLocalPath => $composableBuilder(
    column: $table.backdropLocalPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get progressMs => $composableBuilder(
    column: $table.progressMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isCompleted => $composableBuilder(
    column: $table.isCompleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastWatchedAt => $composableBuilder(
    column: $table.lastWatchedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastSeenScanId => $composableBuilder(
    column: $table.lastSeenScanId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MediaItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MediaItemsTable> {
  $$MediaItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get tmdbId =>
      $composableBuilder(column: $table.tmdbId, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<bool> get isAnime =>
      $composableBuilder(column: $table.isAnime, builder: (column) => column);

  GeneratedColumn<String> get matchStatus => $composableBuilder(
    column: $table.matchStatus,
    builder: (column) => column,
  );

  GeneratedColumn<String> get filePath =>
      $composableBuilder(column: $table.filePath, builder: (column) => column);

  GeneratedColumn<int> get fileSize =>
      $composableBuilder(column: $table.fileSize, builder: (column) => column);

  GeneratedColumn<String> get partialHash => $composableBuilder(
    column: $table.partialHash,
    builder: (column) => column,
  );

  GeneratedColumn<String> get parsedTitle => $composableBuilder(
    column: $table.parsedTitle,
    builder: (column) => column,
  );

  GeneratedColumn<int> get year =>
      $composableBuilder(column: $table.year, builder: (column) => column);

  GeneratedColumn<int> get runtime =>
      $composableBuilder(column: $table.runtime, builder: (column) => column);

  GeneratedColumn<double> get rating =>
      $composableBuilder(column: $table.rating, builder: (column) => column);

  GeneratedColumn<String> get posterLocalPath => $composableBuilder(
    column: $table.posterLocalPath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get backdropLocalPath => $composableBuilder(
    column: $table.backdropLocalPath,
    builder: (column) => column,
  );

  GeneratedColumn<int> get progressMs => $composableBuilder(
    column: $table.progressMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isCompleted => $composableBuilder(
    column: $table.isCompleted,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastWatchedAt => $composableBuilder(
    column: $table.lastWatchedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastSeenScanId => $composableBuilder(
    column: $table.lastSeenScanId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> mediaTranslationsRefs<T extends Object>(
    Expression<T> Function($$MediaTranslationsTableAnnotationComposer a) f,
  ) {
    final $$MediaTranslationsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.mediaTranslations,
          getReferencedColumn: (t) => t.mediaId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$MediaTranslationsTableAnnotationComposer(
                $db: $db,
                $table: $db.mediaTranslations,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> mediaGenresRefs<T extends Object>(
    Expression<T> Function($$MediaGenresTableAnnotationComposer a) f,
  ) {
    final $$MediaGenresTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.mediaGenres,
      getReferencedColumn: (t) => t.mediaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MediaGenresTableAnnotationComposer(
            $db: $db,
            $table: $db.mediaGenres,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> seasonsRefs<T extends Object>(
    Expression<T> Function($$SeasonsTableAnnotationComposer a) f,
  ) {
    final $$SeasonsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.seasons,
      getReferencedColumn: (t) => t.seriesId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SeasonsTableAnnotationComposer(
            $db: $db,
            $table: $db.seasons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> episodesRefs<T extends Object>(
    Expression<T> Function($$EpisodesTableAnnotationComposer a) f,
  ) {
    final $$EpisodesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.episodes,
      getReferencedColumn: (t) => t.seriesId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EpisodesTableAnnotationComposer(
            $db: $db,
            $table: $db.episodes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> creditsRefs<T extends Object>(
    Expression<T> Function($$CreditsTableAnnotationComposer a) f,
  ) {
    final $$CreditsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.credits,
      getReferencedColumn: (t) => t.mediaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CreditsTableAnnotationComposer(
            $db: $db,
            $table: $db.credits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MediaItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MediaItemsTable,
          MediaItem,
          $$MediaItemsTableFilterComposer,
          $$MediaItemsTableOrderingComposer,
          $$MediaItemsTableAnnotationComposer,
          $$MediaItemsTableCreateCompanionBuilder,
          $$MediaItemsTableUpdateCompanionBuilder,
          (MediaItem, $$MediaItemsTableReferences),
          MediaItem,
          PrefetchHooks Function({
            bool mediaTranslationsRefs,
            bool mediaGenresRefs,
            bool seasonsRefs,
            bool episodesRefs,
            bool creditsRefs,
          })
        > {
  $$MediaItemsTableTableManager(_$AppDatabase db, $MediaItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MediaItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MediaItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MediaItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> tmdbId = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<bool> isAnime = const Value.absent(),
                Value<String> matchStatus = const Value.absent(),
                Value<String?> filePath = const Value.absent(),
                Value<int?> fileSize = const Value.absent(),
                Value<String?> partialHash = const Value.absent(),
                Value<String> parsedTitle = const Value.absent(),
                Value<int?> year = const Value.absent(),
                Value<int?> runtime = const Value.absent(),
                Value<double?> rating = const Value.absent(),
                Value<String?> posterLocalPath = const Value.absent(),
                Value<String?> backdropLocalPath = const Value.absent(),
                Value<int> progressMs = const Value.absent(),
                Value<int> durationMs = const Value.absent(),
                Value<bool> isCompleted = const Value.absent(),
                Value<DateTime?> lastWatchedAt = const Value.absent(),
                Value<int> lastSeenScanId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => MediaItemsCompanion(
                id: id,
                tmdbId: tmdbId,
                type: type,
                isAnime: isAnime,
                matchStatus: matchStatus,
                filePath: filePath,
                fileSize: fileSize,
                partialHash: partialHash,
                parsedTitle: parsedTitle,
                year: year,
                runtime: runtime,
                rating: rating,
                posterLocalPath: posterLocalPath,
                backdropLocalPath: backdropLocalPath,
                progressMs: progressMs,
                durationMs: durationMs,
                isCompleted: isCompleted,
                lastWatchedAt: lastWatchedAt,
                lastSeenScanId: lastSeenScanId,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> tmdbId = const Value.absent(),
                required String type,
                Value<bool> isAnime = const Value.absent(),
                Value<String> matchStatus = const Value.absent(),
                Value<String?> filePath = const Value.absent(),
                Value<int?> fileSize = const Value.absent(),
                Value<String?> partialHash = const Value.absent(),
                required String parsedTitle,
                Value<int?> year = const Value.absent(),
                Value<int?> runtime = const Value.absent(),
                Value<double?> rating = const Value.absent(),
                Value<String?> posterLocalPath = const Value.absent(),
                Value<String?> backdropLocalPath = const Value.absent(),
                Value<int> progressMs = const Value.absent(),
                Value<int> durationMs = const Value.absent(),
                Value<bool> isCompleted = const Value.absent(),
                Value<DateTime?> lastWatchedAt = const Value.absent(),
                Value<int> lastSeenScanId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => MediaItemsCompanion.insert(
                id: id,
                tmdbId: tmdbId,
                type: type,
                isAnime: isAnime,
                matchStatus: matchStatus,
                filePath: filePath,
                fileSize: fileSize,
                partialHash: partialHash,
                parsedTitle: parsedTitle,
                year: year,
                runtime: runtime,
                rating: rating,
                posterLocalPath: posterLocalPath,
                backdropLocalPath: backdropLocalPath,
                progressMs: progressMs,
                durationMs: durationMs,
                isCompleted: isCompleted,
                lastWatchedAt: lastWatchedAt,
                lastSeenScanId: lastSeenScanId,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MediaItemsTable, MediaItem>(table),
                  $$MediaItemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                mediaTranslationsRefs = false,
                mediaGenresRefs = false,
                seasonsRefs = false,
                episodesRefs = false,
                creditsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (mediaTranslationsRefs) db.mediaTranslations,
                    if (mediaGenresRefs) db.mediaGenres,
                    if (seasonsRefs) db.seasons,
                    if (episodesRefs) db.episodes,
                    if (creditsRefs) db.credits,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (mediaTranslationsRefs)
                        await $_getPrefetchedDataByColumns<
                          MediaItem,
                          $MediaItemsTable,
                          MediaTranslation,
                          $MediaTranslationsTable
                        >(
                          currentTable: table,
                          referencedTable: $$MediaItemsTableReferences
                              ._mediaTranslationsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MediaItemsTableReferences(
                                db,
                                table,
                                p0,
                              ).mediaTranslationsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'media_id',
                          typedResults: items,
                        ),
                      if (mediaGenresRefs)
                        await $_getPrefetchedDataByColumns<
                          MediaItem,
                          $MediaItemsTable,
                          MediaGenre,
                          $MediaGenresTable
                        >(
                          currentTable: table,
                          referencedTable: $$MediaItemsTableReferences
                              ._mediaGenresRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MediaItemsTableReferences(
                                db,
                                table,
                                p0,
                              ).mediaGenresRefs,
                          currentColumn: 'id',
                          referencedColumn: 'media_id',
                          typedResults: items,
                        ),
                      if (seasonsRefs)
                        await $_getPrefetchedDataByColumns<
                          MediaItem,
                          $MediaItemsTable,
                          Season,
                          $SeasonsTable
                        >(
                          currentTable: table,
                          referencedTable: $$MediaItemsTableReferences
                              ._seasonsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MediaItemsTableReferences(
                                db,
                                table,
                                p0,
                              ).seasonsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'series_id',
                          typedResults: items,
                        ),
                      if (episodesRefs)
                        await $_getPrefetchedDataByColumns<
                          MediaItem,
                          $MediaItemsTable,
                          Episode,
                          $EpisodesTable
                        >(
                          currentTable: table,
                          referencedTable: $$MediaItemsTableReferences
                              ._episodesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MediaItemsTableReferences(
                                db,
                                table,
                                p0,
                              ).episodesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'series_id',
                          typedResults: items,
                        ),
                      if (creditsRefs)
                        await $_getPrefetchedDataByColumns<
                          MediaItem,
                          $MediaItemsTable,
                          Credit,
                          $CreditsTable
                        >(
                          currentTable: table,
                          referencedTable: $$MediaItemsTableReferences
                              ._creditsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MediaItemsTableReferences(
                                db,
                                table,
                                p0,
                              ).creditsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'media_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$MediaItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MediaItemsTable,
      MediaItem,
      $$MediaItemsTableFilterComposer,
      $$MediaItemsTableOrderingComposer,
      $$MediaItemsTableAnnotationComposer,
      $$MediaItemsTableCreateCompanionBuilder,
      $$MediaItemsTableUpdateCompanionBuilder,
      (MediaItem, $$MediaItemsTableReferences),
      MediaItem,
      PrefetchHooks Function({
        bool mediaTranslationsRefs,
        bool mediaGenresRefs,
        bool seasonsRefs,
        bool episodesRefs,
        bool creditsRefs,
      })
    >;
typedef $$MediaTranslationsTableCreateCompanionBuilder =
    MediaTranslationsCompanion Function({
      required int mediaId,
      required String langCode,
      required String title,
      Value<String> overview,
      Value<String> tagline,
      Value<int> rowid,
    });
typedef $$MediaTranslationsTableUpdateCompanionBuilder =
    MediaTranslationsCompanion Function({
      Value<int> mediaId,
      Value<String> langCode,
      Value<String> title,
      Value<String> overview,
      Value<String> tagline,
      Value<int> rowid,
    });

final class $$MediaTranslationsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $MediaTranslationsTable,
          MediaTranslation
        > {
  $$MediaTranslationsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $MediaItemsTable _mediaIdTable(_$AppDatabase db) => db.mediaItems
      .createAlias('media_translations__media_id__media_items__id');

  $$MediaItemsTableProcessedTableManager get mediaId {
    final $_column = $_itemColumn<int>('media_id')!;

    final manager = $$MediaItemsTableTableManager(
      $_db,
      $_db.mediaItems,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_mediaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$MediaTranslationsTableFilterComposer
    extends Composer<_$AppDatabase, $MediaTranslationsTable> {
  $$MediaTranslationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get langCode => $composableBuilder(
    column: $table.langCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get overview => $composableBuilder(
    column: $table.overview,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tagline => $composableBuilder(
    column: $table.tagline,
    builder: (column) => ColumnFilters(column),
  );

  $$MediaItemsTableFilterComposer get mediaId {
    final $$MediaItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.mediaId,
      referencedTable: $db.mediaItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MediaItemsTableFilterComposer(
            $db: $db,
            $table: $db.mediaItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MediaTranslationsTableOrderingComposer
    extends Composer<_$AppDatabase, $MediaTranslationsTable> {
  $$MediaTranslationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get langCode => $composableBuilder(
    column: $table.langCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get overview => $composableBuilder(
    column: $table.overview,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tagline => $composableBuilder(
    column: $table.tagline,
    builder: (column) => ColumnOrderings(column),
  );

  $$MediaItemsTableOrderingComposer get mediaId {
    final $$MediaItemsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.mediaId,
      referencedTable: $db.mediaItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MediaItemsTableOrderingComposer(
            $db: $db,
            $table: $db.mediaItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MediaTranslationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MediaTranslationsTable> {
  $$MediaTranslationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get langCode =>
      $composableBuilder(column: $table.langCode, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get overview =>
      $composableBuilder(column: $table.overview, builder: (column) => column);

  GeneratedColumn<String> get tagline =>
      $composableBuilder(column: $table.tagline, builder: (column) => column);

  $$MediaItemsTableAnnotationComposer get mediaId {
    final $$MediaItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.mediaId,
      referencedTable: $db.mediaItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MediaItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.mediaItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MediaTranslationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MediaTranslationsTable,
          MediaTranslation,
          $$MediaTranslationsTableFilterComposer,
          $$MediaTranslationsTableOrderingComposer,
          $$MediaTranslationsTableAnnotationComposer,
          $$MediaTranslationsTableCreateCompanionBuilder,
          $$MediaTranslationsTableUpdateCompanionBuilder,
          (MediaTranslation, $$MediaTranslationsTableReferences),
          MediaTranslation,
          PrefetchHooks Function({bool mediaId})
        > {
  $$MediaTranslationsTableTableManager(
    _$AppDatabase db,
    $MediaTranslationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MediaTranslationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MediaTranslationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MediaTranslationsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> mediaId = const Value.absent(),
                Value<String> langCode = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> overview = const Value.absent(),
                Value<String> tagline = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MediaTranslationsCompanion(
                mediaId: mediaId,
                langCode: langCode,
                title: title,
                overview: overview,
                tagline: tagline,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int mediaId,
                required String langCode,
                required String title,
                Value<String> overview = const Value.absent(),
                Value<String> tagline = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MediaTranslationsCompanion.insert(
                mediaId: mediaId,
                langCode: langCode,
                title: title,
                overview: overview,
                tagline: tagline,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MediaTranslationsTable, MediaTranslation>(table),
                  $$MediaTranslationsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({mediaId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (mediaId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.mediaId,
                        referencedTable: $$MediaTranslationsTableReferences
                            ._mediaIdTable(db),
                        referencedColumn: $$MediaTranslationsTableReferences
                            ._mediaIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$MediaTranslationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MediaTranslationsTable,
      MediaTranslation,
      $$MediaTranslationsTableFilterComposer,
      $$MediaTranslationsTableOrderingComposer,
      $$MediaTranslationsTableAnnotationComposer,
      $$MediaTranslationsTableCreateCompanionBuilder,
      $$MediaTranslationsTableUpdateCompanionBuilder,
      (MediaTranslation, $$MediaTranslationsTableReferences),
      MediaTranslation,
      PrefetchHooks Function({bool mediaId})
    >;
typedef $$MediaGenresTableCreateCompanionBuilder =
    MediaGenresCompanion Function({
      required int mediaId,
      required int genreId,
      Value<int> rowid,
    });
typedef $$MediaGenresTableUpdateCompanionBuilder =
    MediaGenresCompanion Function({
      Value<int> mediaId,
      Value<int> genreId,
      Value<int> rowid,
    });

final class $$MediaGenresTableReferences
    extends BaseReferences<_$AppDatabase, $MediaGenresTable, MediaGenre> {
  $$MediaGenresTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $MediaItemsTable _mediaIdTable(_$AppDatabase db) =>
      db.mediaItems.createAlias('media_genres__media_id__media_items__id');

  $$MediaItemsTableProcessedTableManager get mediaId {
    final $_column = $_itemColumn<int>('media_id')!;

    final manager = $$MediaItemsTableTableManager(
      $_db,
      $_db.mediaItems,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_mediaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$MediaGenresTableFilterComposer
    extends Composer<_$AppDatabase, $MediaGenresTable> {
  $$MediaGenresTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get genreId => $composableBuilder(
    column: $table.genreId,
    builder: (column) => ColumnFilters(column),
  );

  $$MediaItemsTableFilterComposer get mediaId {
    final $$MediaItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.mediaId,
      referencedTable: $db.mediaItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MediaItemsTableFilterComposer(
            $db: $db,
            $table: $db.mediaItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MediaGenresTableOrderingComposer
    extends Composer<_$AppDatabase, $MediaGenresTable> {
  $$MediaGenresTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get genreId => $composableBuilder(
    column: $table.genreId,
    builder: (column) => ColumnOrderings(column),
  );

  $$MediaItemsTableOrderingComposer get mediaId {
    final $$MediaItemsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.mediaId,
      referencedTable: $db.mediaItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MediaItemsTableOrderingComposer(
            $db: $db,
            $table: $db.mediaItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MediaGenresTableAnnotationComposer
    extends Composer<_$AppDatabase, $MediaGenresTable> {
  $$MediaGenresTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get genreId =>
      $composableBuilder(column: $table.genreId, builder: (column) => column);

  $$MediaItemsTableAnnotationComposer get mediaId {
    final $$MediaItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.mediaId,
      referencedTable: $db.mediaItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MediaItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.mediaItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MediaGenresTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MediaGenresTable,
          MediaGenre,
          $$MediaGenresTableFilterComposer,
          $$MediaGenresTableOrderingComposer,
          $$MediaGenresTableAnnotationComposer,
          $$MediaGenresTableCreateCompanionBuilder,
          $$MediaGenresTableUpdateCompanionBuilder,
          (MediaGenre, $$MediaGenresTableReferences),
          MediaGenre,
          PrefetchHooks Function({bool mediaId})
        > {
  $$MediaGenresTableTableManager(_$AppDatabase db, $MediaGenresTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MediaGenresTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MediaGenresTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MediaGenresTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> mediaId = const Value.absent(),
                Value<int> genreId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MediaGenresCompanion(
                mediaId: mediaId,
                genreId: genreId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int mediaId,
                required int genreId,
                Value<int> rowid = const Value.absent(),
              }) => MediaGenresCompanion.insert(
                mediaId: mediaId,
                genreId: genreId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MediaGenresTable, MediaGenre>(table),
                  $$MediaGenresTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({mediaId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (mediaId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.mediaId,
                        referencedTable: $$MediaGenresTableReferences
                            ._mediaIdTable(db),
                        referencedColumn: $$MediaGenresTableReferences
                            ._mediaIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$MediaGenresTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MediaGenresTable,
      MediaGenre,
      $$MediaGenresTableFilterComposer,
      $$MediaGenresTableOrderingComposer,
      $$MediaGenresTableAnnotationComposer,
      $$MediaGenresTableCreateCompanionBuilder,
      $$MediaGenresTableUpdateCompanionBuilder,
      (MediaGenre, $$MediaGenresTableReferences),
      MediaGenre,
      PrefetchHooks Function({bool mediaId})
    >;
typedef $$SeasonsTableCreateCompanionBuilder = SeasonsCompanion Function({
  Value<int> id,
  required int seriesId,
  required int seasonNumber,
  Value<String?> posterLocalPath,
  Value<String?> airDate,
});
typedef $$SeasonsTableUpdateCompanionBuilder = SeasonsCompanion Function({
  Value<int> id,
  Value<int> seriesId,
  Value<int> seasonNumber,
  Value<String?> posterLocalPath,
  Value<String?> airDate,
});

final class $$SeasonsTableReferences
    extends BaseReferences<_$AppDatabase, $SeasonsTable, Season> {
  $$SeasonsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $MediaItemsTable _seriesIdTable(_$AppDatabase db) =>
      db.mediaItems.createAlias('seasons__series_id__media_items__id');

  $$MediaItemsTableProcessedTableManager get seriesId {
    final $_column = $_itemColumn<int>('series_id')!;

    final manager = $$MediaItemsTableTableManager(
      $_db,
      $_db.mediaItems,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_seriesIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$SeasonTranslationsTable, List<SeasonTranslation>>
  _seasonTranslationsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.seasonTranslations,
        aliasName: 'seasons__id__season_translations__season_id',
      );

  $$SeasonTranslationsTableProcessedTableManager get seasonTranslationsRefs {
    final manager = $$SeasonTranslationsTableTableManager(
      $_db,
      $_db.seasonTranslations,
    ).filter((f) => f.seasonId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _seasonTranslationsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$EpisodesTable, List<Episode>> _episodesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.episodes,
    aliasName: 'seasons__id__episodes__season_id',
  );

  $$EpisodesTableProcessedTableManager get episodesRefs {
    final manager = $$EpisodesTableTableManager(
      $_db,
      $_db.episodes,
    ).filter((f) => f.seasonId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_episodesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SeasonsTableFilterComposer
    extends Composer<_$AppDatabase, $SeasonsTable> {
  $$SeasonsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seasonNumber => $composableBuilder(
    column: $table.seasonNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get posterLocalPath => $composableBuilder(
    column: $table.posterLocalPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get airDate => $composableBuilder(
    column: $table.airDate,
    builder: (column) => ColumnFilters(column),
  );

  $$MediaItemsTableFilterComposer get seriesId {
    final $$MediaItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.seriesId,
      referencedTable: $db.mediaItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MediaItemsTableFilterComposer(
            $db: $db,
            $table: $db.mediaItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> seasonTranslationsRefs(
    Expression<bool> Function($$SeasonTranslationsTableFilterComposer f) f,
  ) {
    final $$SeasonTranslationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.seasonTranslations,
      getReferencedColumn: (t) => t.seasonId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SeasonTranslationsTableFilterComposer(
            $db: $db,
            $table: $db.seasonTranslations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> episodesRefs(
    Expression<bool> Function($$EpisodesTableFilterComposer f) f,
  ) {
    final $$EpisodesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.episodes,
      getReferencedColumn: (t) => t.seasonId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EpisodesTableFilterComposer(
            $db: $db,
            $table: $db.episodes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SeasonsTableOrderingComposer
    extends Composer<_$AppDatabase, $SeasonsTable> {
  $$SeasonsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seasonNumber => $composableBuilder(
    column: $table.seasonNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get posterLocalPath => $composableBuilder(
    column: $table.posterLocalPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get airDate => $composableBuilder(
    column: $table.airDate,
    builder: (column) => ColumnOrderings(column),
  );

  $$MediaItemsTableOrderingComposer get seriesId {
    final $$MediaItemsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.seriesId,
      referencedTable: $db.mediaItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MediaItemsTableOrderingComposer(
            $db: $db,
            $table: $db.mediaItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SeasonsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SeasonsTable> {
  $$SeasonsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get seasonNumber => $composableBuilder(
    column: $table.seasonNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get posterLocalPath => $composableBuilder(
    column: $table.posterLocalPath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get airDate =>
      $composableBuilder(column: $table.airDate, builder: (column) => column);

  $$MediaItemsTableAnnotationComposer get seriesId {
    final $$MediaItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.seriesId,
      referencedTable: $db.mediaItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MediaItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.mediaItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> seasonTranslationsRefs<T extends Object>(
    Expression<T> Function($$SeasonTranslationsTableAnnotationComposer a) f,
  ) {
    final $$SeasonTranslationsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.seasonTranslations,
          getReferencedColumn: (t) => t.seasonId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$SeasonTranslationsTableAnnotationComposer(
                $db: $db,
                $table: $db.seasonTranslations,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> episodesRefs<T extends Object>(
    Expression<T> Function($$EpisodesTableAnnotationComposer a) f,
  ) {
    final $$EpisodesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.episodes,
      getReferencedColumn: (t) => t.seasonId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EpisodesTableAnnotationComposer(
            $db: $db,
            $table: $db.episodes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SeasonsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SeasonsTable,
          Season,
          $$SeasonsTableFilterComposer,
          $$SeasonsTableOrderingComposer,
          $$SeasonsTableAnnotationComposer,
          $$SeasonsTableCreateCompanionBuilder,
          $$SeasonsTableUpdateCompanionBuilder,
          (Season, $$SeasonsTableReferences),
          Season,
          PrefetchHooks Function({
            bool seriesId,
            bool seasonTranslationsRefs,
            bool episodesRefs,
          })
        > {
  $$SeasonsTableTableManager(_$AppDatabase db, $SeasonsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SeasonsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SeasonsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SeasonsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> seriesId = const Value.absent(),
                Value<int> seasonNumber = const Value.absent(),
                Value<String?> posterLocalPath = const Value.absent(),
                Value<String?> airDate = const Value.absent(),
              }) => SeasonsCompanion(
                id: id,
                seriesId: seriesId,
                seasonNumber: seasonNumber,
                posterLocalPath: posterLocalPath,
                airDate: airDate,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int seriesId,
                required int seasonNumber,
                Value<String?> posterLocalPath = const Value.absent(),
                Value<String?> airDate = const Value.absent(),
              }) => SeasonsCompanion.insert(
                id: id,
                seriesId: seriesId,
                seasonNumber: seasonNumber,
                posterLocalPath: posterLocalPath,
                airDate: airDate,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SeasonsTable, Season>(table),
                  $$SeasonsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                seriesId = false,
                seasonTranslationsRefs = false,
                episodesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (seasonTranslationsRefs) db.seasonTranslations,
                    if (episodesRefs) db.episodes,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (seriesId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.seriesId,
                            referencedTable: $$SeasonsTableReferences
                                ._seriesIdTable(db),
                            referencedColumn: $$SeasonsTableReferences
                                ._seriesIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (seasonTranslationsRefs)
                        await $_getPrefetchedDataByColumns<
                          Season,
                          $SeasonsTable,
                          SeasonTranslation,
                          $SeasonTranslationsTable
                        >(
                          currentTable: table,
                          referencedTable: $$SeasonsTableReferences
                              ._seasonTranslationsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SeasonsTableReferences(
                                db,
                                table,
                                p0,
                              ).seasonTranslationsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'season_id',
                          typedResults: items,
                        ),
                      if (episodesRefs)
                        await $_getPrefetchedDataByColumns<
                          Season,
                          $SeasonsTable,
                          Episode,
                          $EpisodesTable
                        >(
                          currentTable: table,
                          referencedTable: $$SeasonsTableReferences
                              ._episodesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SeasonsTableReferences(
                                db,
                                table,
                                p0,
                              ).episodesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'season_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$SeasonsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SeasonsTable,
      Season,
      $$SeasonsTableFilterComposer,
      $$SeasonsTableOrderingComposer,
      $$SeasonsTableAnnotationComposer,
      $$SeasonsTableCreateCompanionBuilder,
      $$SeasonsTableUpdateCompanionBuilder,
      (Season, $$SeasonsTableReferences),
      Season,
      PrefetchHooks Function({
        bool seriesId,
        bool seasonTranslationsRefs,
        bool episodesRefs,
      })
    >;
typedef $$SeasonTranslationsTableCreateCompanionBuilder =
    SeasonTranslationsCompanion Function({
      required int seasonId,
      required String langCode,
      required String name,
      Value<String> overview,
      Value<int> rowid,
    });
typedef $$SeasonTranslationsTableUpdateCompanionBuilder =
    SeasonTranslationsCompanion Function({
      Value<int> seasonId,
      Value<String> langCode,
      Value<String> name,
      Value<String> overview,
      Value<int> rowid,
    });

final class $$SeasonTranslationsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $SeasonTranslationsTable,
          SeasonTranslation
        > {
  $$SeasonTranslationsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $SeasonsTable _seasonIdTable(_$AppDatabase db) =>
      db.seasons.createAlias('season_translations__season_id__seasons__id');

  $$SeasonsTableProcessedTableManager get seasonId {
    final $_column = $_itemColumn<int>('season_id')!;

    final manager = $$SeasonsTableTableManager(
      $_db,
      $_db.seasons,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_seasonIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SeasonTranslationsTableFilterComposer
    extends Composer<_$AppDatabase, $SeasonTranslationsTable> {
  $$SeasonTranslationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get langCode => $composableBuilder(
    column: $table.langCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get overview => $composableBuilder(
    column: $table.overview,
    builder: (column) => ColumnFilters(column),
  );

  $$SeasonsTableFilterComposer get seasonId {
    final $$SeasonsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.seasonId,
      referencedTable: $db.seasons,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SeasonsTableFilterComposer(
            $db: $db,
            $table: $db.seasons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SeasonTranslationsTableOrderingComposer
    extends Composer<_$AppDatabase, $SeasonTranslationsTable> {
  $$SeasonTranslationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get langCode => $composableBuilder(
    column: $table.langCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get overview => $composableBuilder(
    column: $table.overview,
    builder: (column) => ColumnOrderings(column),
  );

  $$SeasonsTableOrderingComposer get seasonId {
    final $$SeasonsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.seasonId,
      referencedTable: $db.seasons,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SeasonsTableOrderingComposer(
            $db: $db,
            $table: $db.seasons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SeasonTranslationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SeasonTranslationsTable> {
  $$SeasonTranslationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get langCode =>
      $composableBuilder(column: $table.langCode, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get overview =>
      $composableBuilder(column: $table.overview, builder: (column) => column);

  $$SeasonsTableAnnotationComposer get seasonId {
    final $$SeasonsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.seasonId,
      referencedTable: $db.seasons,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SeasonsTableAnnotationComposer(
            $db: $db,
            $table: $db.seasons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SeasonTranslationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SeasonTranslationsTable,
          SeasonTranslation,
          $$SeasonTranslationsTableFilterComposer,
          $$SeasonTranslationsTableOrderingComposer,
          $$SeasonTranslationsTableAnnotationComposer,
          $$SeasonTranslationsTableCreateCompanionBuilder,
          $$SeasonTranslationsTableUpdateCompanionBuilder,
          (SeasonTranslation, $$SeasonTranslationsTableReferences),
          SeasonTranslation,
          PrefetchHooks Function({bool seasonId})
        > {
  $$SeasonTranslationsTableTableManager(
    _$AppDatabase db,
    $SeasonTranslationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SeasonTranslationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SeasonTranslationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SeasonTranslationsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> seasonId = const Value.absent(),
                Value<String> langCode = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> overview = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SeasonTranslationsCompanion(
                seasonId: seasonId,
                langCode: langCode,
                name: name,
                overview: overview,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int seasonId,
                required String langCode,
                required String name,
                Value<String> overview = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SeasonTranslationsCompanion.insert(
                seasonId: seasonId,
                langCode: langCode,
                name: name,
                overview: overview,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SeasonTranslationsTable, SeasonTranslation>(
                    table,
                  ),
                  $$SeasonTranslationsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({seasonId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (seasonId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.seasonId,
                        referencedTable: $$SeasonTranslationsTableReferences
                            ._seasonIdTable(db),
                        referencedColumn: $$SeasonTranslationsTableReferences
                            ._seasonIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$SeasonTranslationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SeasonTranslationsTable,
      SeasonTranslation,
      $$SeasonTranslationsTableFilterComposer,
      $$SeasonTranslationsTableOrderingComposer,
      $$SeasonTranslationsTableAnnotationComposer,
      $$SeasonTranslationsTableCreateCompanionBuilder,
      $$SeasonTranslationsTableUpdateCompanionBuilder,
      (SeasonTranslation, $$SeasonTranslationsTableReferences),
      SeasonTranslation,
      PrefetchHooks Function({bool seasonId})
    >;
typedef $$EpisodesTableCreateCompanionBuilder = EpisodesCompanion Function({
  Value<int> id,
  required int seriesId,
  Value<int?> seasonId,
  required int seasonNumber,
  required int episodeNumber,
  Value<int?> endEpisodeNumber,
  required String filePath,
  Value<int?> fileSize,
  Value<String?> partialHash,
  Value<String?> stillLocalPath,
  Value<int> progressMs,
  Value<int> durationMs,
  Value<bool> isCompleted,
  Value<DateTime?> lastWatchedAt,
  Value<int> lastSeenScanId,
});
typedef $$EpisodesTableUpdateCompanionBuilder = EpisodesCompanion Function({
  Value<int> id,
  Value<int> seriesId,
  Value<int?> seasonId,
  Value<int> seasonNumber,
  Value<int> episodeNumber,
  Value<int?> endEpisodeNumber,
  Value<String> filePath,
  Value<int?> fileSize,
  Value<String?> partialHash,
  Value<String?> stillLocalPath,
  Value<int> progressMs,
  Value<int> durationMs,
  Value<bool> isCompleted,
  Value<DateTime?> lastWatchedAt,
  Value<int> lastSeenScanId,
});

final class $$EpisodesTableReferences
    extends BaseReferences<_$AppDatabase, $EpisodesTable, Episode> {
  $$EpisodesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $MediaItemsTable _seriesIdTable(_$AppDatabase db) =>
      db.mediaItems.createAlias('episodes__series_id__media_items__id');

  $$MediaItemsTableProcessedTableManager get seriesId {
    final $_column = $_itemColumn<int>('series_id')!;

    final manager = $$MediaItemsTableTableManager(
      $_db,
      $_db.mediaItems,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_seriesIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $SeasonsTable _seasonIdTable(_$AppDatabase db) =>
      db.seasons.createAlias('episodes__season_id__seasons__id');

  $$SeasonsTableProcessedTableManager? get seasonId {
    final $_column = $_itemColumn<int>('season_id');
    if ($_column == null) return null;
    final manager = $$SeasonsTableTableManager(
      $_db,
      $_db.seasons,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_seasonIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<
    $EpisodeTranslationsTable,
    List<EpisodeTranslation>
  >
  _episodeTranslationsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.episodeTranslations,
        aliasName: 'episodes__id__episode_translations__episode_id',
      );

  $$EpisodeTranslationsTableProcessedTableManager get episodeTranslationsRefs {
    final manager = $$EpisodeTranslationsTableTableManager(
      $_db,
      $_db.episodeTranslations,
    ).filter((f) => f.episodeId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _episodeTranslationsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$EpisodesTableFilterComposer
    extends Composer<_$AppDatabase, $EpisodesTable> {
  $$EpisodesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seasonNumber => $composableBuilder(
    column: $table.seasonNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get episodeNumber => $composableBuilder(
    column: $table.episodeNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get endEpisodeNumber => $composableBuilder(
    column: $table.endEpisodeNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fileSize => $composableBuilder(
    column: $table.fileSize,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get partialHash => $composableBuilder(
    column: $table.partialHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get stillLocalPath => $composableBuilder(
    column: $table.stillLocalPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get progressMs => $composableBuilder(
    column: $table.progressMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isCompleted => $composableBuilder(
    column: $table.isCompleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastWatchedAt => $composableBuilder(
    column: $table.lastWatchedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastSeenScanId => $composableBuilder(
    column: $table.lastSeenScanId,
    builder: (column) => ColumnFilters(column),
  );

  $$MediaItemsTableFilterComposer get seriesId {
    final $$MediaItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.seriesId,
      referencedTable: $db.mediaItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MediaItemsTableFilterComposer(
            $db: $db,
            $table: $db.mediaItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SeasonsTableFilterComposer get seasonId {
    final $$SeasonsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.seasonId,
      referencedTable: $db.seasons,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SeasonsTableFilterComposer(
            $db: $db,
            $table: $db.seasons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> episodeTranslationsRefs(
    Expression<bool> Function($$EpisodeTranslationsTableFilterComposer f) f,
  ) {
    final $$EpisodeTranslationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.episodeTranslations,
      getReferencedColumn: (t) => t.episodeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EpisodeTranslationsTableFilterComposer(
            $db: $db,
            $table: $db.episodeTranslations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$EpisodesTableOrderingComposer
    extends Composer<_$AppDatabase, $EpisodesTable> {
  $$EpisodesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seasonNumber => $composableBuilder(
    column: $table.seasonNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get episodeNumber => $composableBuilder(
    column: $table.episodeNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endEpisodeNumber => $composableBuilder(
    column: $table.endEpisodeNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fileSize => $composableBuilder(
    column: $table.fileSize,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get partialHash => $composableBuilder(
    column: $table.partialHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stillLocalPath => $composableBuilder(
    column: $table.stillLocalPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get progressMs => $composableBuilder(
    column: $table.progressMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isCompleted => $composableBuilder(
    column: $table.isCompleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastWatchedAt => $composableBuilder(
    column: $table.lastWatchedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastSeenScanId => $composableBuilder(
    column: $table.lastSeenScanId,
    builder: (column) => ColumnOrderings(column),
  );

  $$MediaItemsTableOrderingComposer get seriesId {
    final $$MediaItemsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.seriesId,
      referencedTable: $db.mediaItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MediaItemsTableOrderingComposer(
            $db: $db,
            $table: $db.mediaItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SeasonsTableOrderingComposer get seasonId {
    final $$SeasonsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.seasonId,
      referencedTable: $db.seasons,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SeasonsTableOrderingComposer(
            $db: $db,
            $table: $db.seasons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EpisodesTableAnnotationComposer
    extends Composer<_$AppDatabase, $EpisodesTable> {
  $$EpisodesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get seasonNumber => $composableBuilder(
    column: $table.seasonNumber,
    builder: (column) => column,
  );

  GeneratedColumn<int> get episodeNumber => $composableBuilder(
    column: $table.episodeNumber,
    builder: (column) => column,
  );

  GeneratedColumn<int> get endEpisodeNumber => $composableBuilder(
    column: $table.endEpisodeNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get filePath =>
      $composableBuilder(column: $table.filePath, builder: (column) => column);

  GeneratedColumn<int> get fileSize =>
      $composableBuilder(column: $table.fileSize, builder: (column) => column);

  GeneratedColumn<String> get partialHash => $composableBuilder(
    column: $table.partialHash,
    builder: (column) => column,
  );

  GeneratedColumn<String> get stillLocalPath => $composableBuilder(
    column: $table.stillLocalPath,
    builder: (column) => column,
  );

  GeneratedColumn<int> get progressMs => $composableBuilder(
    column: $table.progressMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isCompleted => $composableBuilder(
    column: $table.isCompleted,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastWatchedAt => $composableBuilder(
    column: $table.lastWatchedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastSeenScanId => $composableBuilder(
    column: $table.lastSeenScanId,
    builder: (column) => column,
  );

  $$MediaItemsTableAnnotationComposer get seriesId {
    final $$MediaItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.seriesId,
      referencedTable: $db.mediaItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MediaItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.mediaItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SeasonsTableAnnotationComposer get seasonId {
    final $$SeasonsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.seasonId,
      referencedTable: $db.seasons,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SeasonsTableAnnotationComposer(
            $db: $db,
            $table: $db.seasons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> episodeTranslationsRefs<T extends Object>(
    Expression<T> Function($$EpisodeTranslationsTableAnnotationComposer a) f,
  ) {
    final $$EpisodeTranslationsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.episodeTranslations,
          getReferencedColumn: (t) => t.episodeId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$EpisodeTranslationsTableAnnotationComposer(
                $db: $db,
                $table: $db.episodeTranslations,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$EpisodesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EpisodesTable,
          Episode,
          $$EpisodesTableFilterComposer,
          $$EpisodesTableOrderingComposer,
          $$EpisodesTableAnnotationComposer,
          $$EpisodesTableCreateCompanionBuilder,
          $$EpisodesTableUpdateCompanionBuilder,
          (Episode, $$EpisodesTableReferences),
          Episode,
          PrefetchHooks Function({
            bool seriesId,
            bool seasonId,
            bool episodeTranslationsRefs,
          })
        > {
  $$EpisodesTableTableManager(_$AppDatabase db, $EpisodesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EpisodesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EpisodesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EpisodesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> seriesId = const Value.absent(),
                Value<int?> seasonId = const Value.absent(),
                Value<int> seasonNumber = const Value.absent(),
                Value<int> episodeNumber = const Value.absent(),
                Value<int?> endEpisodeNumber = const Value.absent(),
                Value<String> filePath = const Value.absent(),
                Value<int?> fileSize = const Value.absent(),
                Value<String?> partialHash = const Value.absent(),
                Value<String?> stillLocalPath = const Value.absent(),
                Value<int> progressMs = const Value.absent(),
                Value<int> durationMs = const Value.absent(),
                Value<bool> isCompleted = const Value.absent(),
                Value<DateTime?> lastWatchedAt = const Value.absent(),
                Value<int> lastSeenScanId = const Value.absent(),
              }) => EpisodesCompanion(
                id: id,
                seriesId: seriesId,
                seasonId: seasonId,
                seasonNumber: seasonNumber,
                episodeNumber: episodeNumber,
                endEpisodeNumber: endEpisodeNumber,
                filePath: filePath,
                fileSize: fileSize,
                partialHash: partialHash,
                stillLocalPath: stillLocalPath,
                progressMs: progressMs,
                durationMs: durationMs,
                isCompleted: isCompleted,
                lastWatchedAt: lastWatchedAt,
                lastSeenScanId: lastSeenScanId,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int seriesId,
                Value<int?> seasonId = const Value.absent(),
                required int seasonNumber,
                required int episodeNumber,
                Value<int?> endEpisodeNumber = const Value.absent(),
                required String filePath,
                Value<int?> fileSize = const Value.absent(),
                Value<String?> partialHash = const Value.absent(),
                Value<String?> stillLocalPath = const Value.absent(),
                Value<int> progressMs = const Value.absent(),
                Value<int> durationMs = const Value.absent(),
                Value<bool> isCompleted = const Value.absent(),
                Value<DateTime?> lastWatchedAt = const Value.absent(),
                Value<int> lastSeenScanId = const Value.absent(),
              }) => EpisodesCompanion.insert(
                id: id,
                seriesId: seriesId,
                seasonId: seasonId,
                seasonNumber: seasonNumber,
                episodeNumber: episodeNumber,
                endEpisodeNumber: endEpisodeNumber,
                filePath: filePath,
                fileSize: fileSize,
                partialHash: partialHash,
                stillLocalPath: stillLocalPath,
                progressMs: progressMs,
                durationMs: durationMs,
                isCompleted: isCompleted,
                lastWatchedAt: lastWatchedAt,
                lastSeenScanId: lastSeenScanId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EpisodesTable, Episode>(table),
                  $$EpisodesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                seriesId = false,
                seasonId = false,
                episodeTranslationsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (episodeTranslationsRefs) db.episodeTranslations,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (seriesId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.seriesId,
                            referencedTable: $$EpisodesTableReferences
                                ._seriesIdTable(db),
                            referencedColumn: $$EpisodesTableReferences
                                ._seriesIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (seasonId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.seasonId,
                            referencedTable: $$EpisodesTableReferences
                                ._seasonIdTable(db),
                            referencedColumn: $$EpisodesTableReferences
                                ._seasonIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (episodeTranslationsRefs)
                        await $_getPrefetchedDataByColumns<
                          Episode,
                          $EpisodesTable,
                          EpisodeTranslation,
                          $EpisodeTranslationsTable
                        >(
                          currentTable: table,
                          referencedTable: $$EpisodesTableReferences
                              ._episodeTranslationsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$EpisodesTableReferences(
                                db,
                                table,
                                p0,
                              ).episodeTranslationsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'episode_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$EpisodesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EpisodesTable,
      Episode,
      $$EpisodesTableFilterComposer,
      $$EpisodesTableOrderingComposer,
      $$EpisodesTableAnnotationComposer,
      $$EpisodesTableCreateCompanionBuilder,
      $$EpisodesTableUpdateCompanionBuilder,
      (Episode, $$EpisodesTableReferences),
      Episode,
      PrefetchHooks Function({
        bool seriesId,
        bool seasonId,
        bool episodeTranslationsRefs,
      })
    >;
typedef $$EpisodeTranslationsTableCreateCompanionBuilder =
    EpisodeTranslationsCompanion Function({
      required int episodeId,
      required String langCode,
      required String name,
      Value<String> overview,
      Value<int> rowid,
    });
typedef $$EpisodeTranslationsTableUpdateCompanionBuilder =
    EpisodeTranslationsCompanion Function({
      Value<int> episodeId,
      Value<String> langCode,
      Value<String> name,
      Value<String> overview,
      Value<int> rowid,
    });

final class $$EpisodeTranslationsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $EpisodeTranslationsTable,
          EpisodeTranslation
        > {
  $$EpisodeTranslationsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $EpisodesTable _episodeIdTable(_$AppDatabase db) =>
      db.episodes.createAlias('episode_translations__episode_id__episodes__id');

  $$EpisodesTableProcessedTableManager get episodeId {
    final $_column = $_itemColumn<int>('episode_id')!;

    final manager = $$EpisodesTableTableManager(
      $_db,
      $_db.episodes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_episodeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$EpisodeTranslationsTableFilterComposer
    extends Composer<_$AppDatabase, $EpisodeTranslationsTable> {
  $$EpisodeTranslationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get langCode => $composableBuilder(
    column: $table.langCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get overview => $composableBuilder(
    column: $table.overview,
    builder: (column) => ColumnFilters(column),
  );

  $$EpisodesTableFilterComposer get episodeId {
    final $$EpisodesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.episodeId,
      referencedTable: $db.episodes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EpisodesTableFilterComposer(
            $db: $db,
            $table: $db.episodes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EpisodeTranslationsTableOrderingComposer
    extends Composer<_$AppDatabase, $EpisodeTranslationsTable> {
  $$EpisodeTranslationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get langCode => $composableBuilder(
    column: $table.langCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get overview => $composableBuilder(
    column: $table.overview,
    builder: (column) => ColumnOrderings(column),
  );

  $$EpisodesTableOrderingComposer get episodeId {
    final $$EpisodesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.episodeId,
      referencedTable: $db.episodes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EpisodesTableOrderingComposer(
            $db: $db,
            $table: $db.episodes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EpisodeTranslationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $EpisodeTranslationsTable> {
  $$EpisodeTranslationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get langCode =>
      $composableBuilder(column: $table.langCode, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get overview =>
      $composableBuilder(column: $table.overview, builder: (column) => column);

  $$EpisodesTableAnnotationComposer get episodeId {
    final $$EpisodesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.episodeId,
      referencedTable: $db.episodes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EpisodesTableAnnotationComposer(
            $db: $db,
            $table: $db.episodes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EpisodeTranslationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EpisodeTranslationsTable,
          EpisodeTranslation,
          $$EpisodeTranslationsTableFilterComposer,
          $$EpisodeTranslationsTableOrderingComposer,
          $$EpisodeTranslationsTableAnnotationComposer,
          $$EpisodeTranslationsTableCreateCompanionBuilder,
          $$EpisodeTranslationsTableUpdateCompanionBuilder,
          (EpisodeTranslation, $$EpisodeTranslationsTableReferences),
          EpisodeTranslation,
          PrefetchHooks Function({bool episodeId})
        > {
  $$EpisodeTranslationsTableTableManager(
    _$AppDatabase db,
    $EpisodeTranslationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EpisodeTranslationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EpisodeTranslationsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$EpisodeTranslationsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> episodeId = const Value.absent(),
                Value<String> langCode = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> overview = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EpisodeTranslationsCompanion(
                episodeId: episodeId,
                langCode: langCode,
                name: name,
                overview: overview,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int episodeId,
                required String langCode,
                required String name,
                Value<String> overview = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EpisodeTranslationsCompanion.insert(
                episodeId: episodeId,
                langCode: langCode,
                name: name,
                overview: overview,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EpisodeTranslationsTable, EpisodeTranslation>(
                    table,
                  ),
                  $$EpisodeTranslationsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({episodeId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (episodeId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.episodeId,
                        referencedTable: $$EpisodeTranslationsTableReferences
                            ._episodeIdTable(db),
                        referencedColumn: $$EpisodeTranslationsTableReferences
                            ._episodeIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$EpisodeTranslationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EpisodeTranslationsTable,
      EpisodeTranslation,
      $$EpisodeTranslationsTableFilterComposer,
      $$EpisodeTranslationsTableOrderingComposer,
      $$EpisodeTranslationsTableAnnotationComposer,
      $$EpisodeTranslationsTableCreateCompanionBuilder,
      $$EpisodeTranslationsTableUpdateCompanionBuilder,
      (EpisodeTranslation, $$EpisodeTranslationsTableReferences),
      EpisodeTranslation,
      PrefetchHooks Function({bool episodeId})
    >;
typedef $$CreditsTableCreateCompanionBuilder = CreditsCompanion Function({
  Value<int> id,
  required int mediaId,
  required int personTmdbId,
  required String name,
  Value<String> character,
  Value<String> roleType,
  Value<String> job,
  Value<String?> profileLocalPath,
  Value<int> sortOrder,
});
typedef $$CreditsTableUpdateCompanionBuilder = CreditsCompanion Function({
  Value<int> id,
  Value<int> mediaId,
  Value<int> personTmdbId,
  Value<String> name,
  Value<String> character,
  Value<String> roleType,
  Value<String> job,
  Value<String?> profileLocalPath,
  Value<int> sortOrder,
});

final class $$CreditsTableReferences
    extends BaseReferences<_$AppDatabase, $CreditsTable, Credit> {
  $$CreditsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $MediaItemsTable _mediaIdTable(_$AppDatabase db) =>
      db.mediaItems.createAlias('credits__media_id__media_items__id');

  $$MediaItemsTableProcessedTableManager get mediaId {
    final $_column = $_itemColumn<int>('media_id')!;

    final manager = $$MediaItemsTableTableManager(
      $_db,
      $_db.mediaItems,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_mediaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$CreditsTableFilterComposer
    extends Composer<_$AppDatabase, $CreditsTable> {
  $$CreditsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get personTmdbId => $composableBuilder(
    column: $table.personTmdbId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get character => $composableBuilder(
    column: $table.character,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get roleType => $composableBuilder(
    column: $table.roleType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get job => $composableBuilder(
    column: $table.job,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get profileLocalPath => $composableBuilder(
    column: $table.profileLocalPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  $$MediaItemsTableFilterComposer get mediaId {
    final $$MediaItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.mediaId,
      referencedTable: $db.mediaItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MediaItemsTableFilterComposer(
            $db: $db,
            $table: $db.mediaItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CreditsTableOrderingComposer
    extends Composer<_$AppDatabase, $CreditsTable> {
  $$CreditsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get personTmdbId => $composableBuilder(
    column: $table.personTmdbId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get character => $composableBuilder(
    column: $table.character,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get roleType => $composableBuilder(
    column: $table.roleType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get job => $composableBuilder(
    column: $table.job,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get profileLocalPath => $composableBuilder(
    column: $table.profileLocalPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  $$MediaItemsTableOrderingComposer get mediaId {
    final $$MediaItemsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.mediaId,
      referencedTable: $db.mediaItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MediaItemsTableOrderingComposer(
            $db: $db,
            $table: $db.mediaItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CreditsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CreditsTable> {
  $$CreditsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get personTmdbId => $composableBuilder(
    column: $table.personTmdbId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get character =>
      $composableBuilder(column: $table.character, builder: (column) => column);

  GeneratedColumn<String> get roleType =>
      $composableBuilder(column: $table.roleType, builder: (column) => column);

  GeneratedColumn<String> get job =>
      $composableBuilder(column: $table.job, builder: (column) => column);

  GeneratedColumn<String> get profileLocalPath => $composableBuilder(
    column: $table.profileLocalPath,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  $$MediaItemsTableAnnotationComposer get mediaId {
    final $$MediaItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.mediaId,
      referencedTable: $db.mediaItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MediaItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.mediaItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CreditsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CreditsTable,
          Credit,
          $$CreditsTableFilterComposer,
          $$CreditsTableOrderingComposer,
          $$CreditsTableAnnotationComposer,
          $$CreditsTableCreateCompanionBuilder,
          $$CreditsTableUpdateCompanionBuilder,
          (Credit, $$CreditsTableReferences),
          Credit,
          PrefetchHooks Function({bool mediaId})
        > {
  $$CreditsTableTableManager(_$AppDatabase db, $CreditsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CreditsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CreditsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CreditsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> mediaId = const Value.absent(),
                Value<int> personTmdbId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> character = const Value.absent(),
                Value<String> roleType = const Value.absent(),
                Value<String> job = const Value.absent(),
                Value<String?> profileLocalPath = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
              }) => CreditsCompanion(
                id: id,
                mediaId: mediaId,
                personTmdbId: personTmdbId,
                name: name,
                character: character,
                roleType: roleType,
                job: job,
                profileLocalPath: profileLocalPath,
                sortOrder: sortOrder,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int mediaId,
                required int personTmdbId,
                required String name,
                Value<String> character = const Value.absent(),
                Value<String> roleType = const Value.absent(),
                Value<String> job = const Value.absent(),
                Value<String?> profileLocalPath = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
              }) => CreditsCompanion.insert(
                id: id,
                mediaId: mediaId,
                personTmdbId: personTmdbId,
                name: name,
                character: character,
                roleType: roleType,
                job: job,
                profileLocalPath: profileLocalPath,
                sortOrder: sortOrder,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CreditsTable, Credit>(table),
                  $$CreditsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({mediaId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (mediaId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.mediaId,
                        referencedTable: $$CreditsTableReferences._mediaIdTable(
                          db,
                        ),
                        referencedColumn: $$CreditsTableReferences
                            ._mediaIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$CreditsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CreditsTable,
      Credit,
      $$CreditsTableFilterComposer,
      $$CreditsTableOrderingComposer,
      $$CreditsTableAnnotationComposer,
      $$CreditsTableCreateCompanionBuilder,
      $$CreditsTableUpdateCompanionBuilder,
      (Credit, $$CreditsTableReferences),
      Credit,
      PrefetchHooks Function({bool mediaId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$WatchedFoldersTableTableManager get watchedFolders =>
      $$WatchedFoldersTableTableManager(_db, _db.watchedFolders);
  $$MediaItemsTableTableManager get mediaItems =>
      $$MediaItemsTableTableManager(_db, _db.mediaItems);
  $$MediaTranslationsTableTableManager get mediaTranslations =>
      $$MediaTranslationsTableTableManager(_db, _db.mediaTranslations);
  $$MediaGenresTableTableManager get mediaGenres =>
      $$MediaGenresTableTableManager(_db, _db.mediaGenres);
  $$SeasonsTableTableManager get seasons =>
      $$SeasonsTableTableManager(_db, _db.seasons);
  $$SeasonTranslationsTableTableManager get seasonTranslations =>
      $$SeasonTranslationsTableTableManager(_db, _db.seasonTranslations);
  $$EpisodesTableTableManager get episodes =>
      $$EpisodesTableTableManager(_db, _db.episodes);
  $$EpisodeTranslationsTableTableManager get episodeTranslations =>
      $$EpisodeTranslationsTableTableManager(_db, _db.episodeTranslations);
  $$CreditsTableTableManager get credits =>
      $$CreditsTableTableManager(_db, _db.credits);
}
