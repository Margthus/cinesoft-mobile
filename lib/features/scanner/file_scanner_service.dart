import 'dart:io';
import 'dart:isolate';

import 'package:drift/drift.dart';
import 'package:path/path.dart' as p;

import '../../core/constants/app_constants.dart';
import '../../core/database/app_database.dart';
import '../../core/storage/image_cache_service.dart';
import '../../core/utils/filename_parser.dart';
import '../../core/utils/partial_hash.dart';

class ScannedVideoEntry {
  const ScannedVideoEntry({
    required this.filePath,
    required this.fileSize,
    required this.partialHash,
    required this.parsed,
  });

  final String filePath;
  final int fileSize;
  final String? partialHash;
  final ParsedMediaFile parsed;
}

class ScanResult {
  const ScanResult({
    required this.totalFilesFound,
    required this.newMoviesAdded,
    required this.newSeriesAdded,
    required this.newEpisodesAdded,
    required this.removedOrphanImages,
  });

  final int totalFilesFound;
  final int newMoviesAdded;
  final int newSeriesAdded;
  final int newEpisodesAdded;
  final int removedOrphanImages;
}

class FileScannerService {
  FileScannerService(this._db, this._imageCache);

  final AppDatabase _db;
  final ImageCacheService _imageCache;

  /// Scans all watched folders in a background Isolate, reconciles with SQLite,
  /// and prunes orphaned cached images.
  Future<ScanResult> scanWatchedFolders() async {
    final folders = await _db.getAllFolders();
    final folderPaths = folders.map((f) => f.path).toList();
    if (folderPaths.isEmpty) {
      return const ScanResult(
        totalFilesFound: 0,
        newMoviesAdded: 0,
        newSeriesAdded: 0,
        newEpisodesAdded: 0,
        removedOrphanImages: 0,
      );
    }

    // Run filesystem crawl + regex parsing + partial hashing off the UI thread.
    final scanned = await Isolate.run(() => _crawlFoldersInIsolate(folderPaths));

    final scanId = DateTime.now().millisecondsSinceEpoch;
    var newMovies = 0;
    var newSeries = 0;
    var newEpisodes = 0;

    // Separate movies and series episodes.
    final movies = <ScannedVideoEntry>[];
    final seriesGroups = <String, List<ScannedVideoEntry>>{};

    for (final entry in scanned) {
      if (entry.parsed.isSeries) {
        seriesGroups
            .putIfAbsent(entry.parsed.normalizedSeriesKey, () => [])
            .add(entry);
      } else {
        movies.add(entry);
      }
    }

    // 1. Reconcile Movies
    for (final entry in movies) {
      final existingByPath = await (_db.select(_db.mediaItems)
            ..where(
              (t) => t.type.equals('movie') & t.filePath.equals(entry.filePath),
            ))
          .getSingleOrNull();

      if (existingByPath != null) {
        await (_db.update(_db.mediaItems)
              ..where((t) => t.id.equals(existingByPath.id)))
            .write(
          MediaItemsCompanion(
            fileSize: Value(entry.fileSize),
            partialHash: Value(entry.partialHash),
            lastSeenScanId: Value(scanId),
          ),
        );
        continue;
      }

      // Check if movie was moved/renamed via partialHash
      MediaItem? movedMatch;
      if (entry.partialHash != null) {
        movedMatch = await (_db.select(_db.mediaItems)
              ..where(
                (t) =>
                    t.type.equals('movie') &
                    t.partialHash.equals(entry.partialHash!),
              )
              ..limit(1))
            .getSingleOrNull();
      }

      if (movedMatch != null) {
        await (_db.update(_db.mediaItems)
              ..where((t) => t.id.equals(movedMatch!.id)))
            .write(
          MediaItemsCompanion(
            filePath: Value(entry.filePath),
            fileSize: Value(entry.fileSize),
            lastSeenScanId: Value(scanId),
            updatedAt: Value(DateTime.now()),
          ),
        );
        continue;
      }

      await _db.into(_db.mediaItems).insert(
            MediaItemsCompanion.insert(
              type: 'movie',
              filePath: Value(entry.filePath),
              fileSize: Value(entry.fileSize),
              partialHash: Value(entry.partialHash),
              parsedTitle: entry.parsed.title,
              year: Value(entry.parsed.year),
              lastSeenScanId: Value(scanId),
            ),
          );
      newMovies++;
    }

    // 2. Reconcile Series & Episodes (grouped by normalized series key)
    final allExistingSeries = await (_db.select(_db.mediaItems)
          ..where((t) => t.type.equals('series')))
        .get();
    final seriesByKey = <String, MediaItem>{};
    for (final s in allExistingSeries) {
      final key = ParsedMediaFile(
        type: 'series',
        title: s.parsedTitle,
        year: s.year,
      ).normalizedSeriesKey;
      seriesByKey[key] = s;
    }

    for (final groupEntry in seriesGroups.entries) {
      final key = groupEntry.key;
      final epEntries = groupEntry.value;
      final rep = epEntries.first.parsed;

      // Try to find existing series via one of its episode file paths or normalized key
      int? seriesId = seriesByKey[key]?.id;

      if (seriesId == null) {
        for (final ep in epEntries) {
          final existingEp = await (_db.select(_db.episodes)
                ..where((t) => t.filePath.equals(ep.filePath)))
              .getSingleOrNull();
          if (existingEp != null) {
            seriesId = existingEp.seriesId;
            break;
          }
        }
      }

      if (seriesId == null) {
        seriesId = await _db.into(_db.mediaItems).insert(
              MediaItemsCompanion.insert(
                type: 'series',
                parsedTitle: rep.title,
                year: Value(rep.year),
                lastSeenScanId: Value(scanId),
              ),
            );
        newSeries++;
      } else {
        await (_db.update(_db.mediaItems)
              ..where((t) => t.id.equals(seriesId!)))
            .write(MediaItemsCompanion(lastSeenScanId: Value(scanId)));
      }

      for (final ep in epEntries) {
        final seasonNum = ep.parsed.season ?? 1;
        final epNum = ep.parsed.episode ?? 1;

        final existingEp = await (_db.select(_db.episodes)
              ..where((t) => t.filePath.equals(ep.filePath)))
            .getSingleOrNull();

        if (existingEp != null) {
          await (_db.update(_db.episodes)
                ..where((t) => t.id.equals(existingEp.id)))
              .write(
            EpisodesCompanion(
              fileSize: Value(ep.fileSize),
              partialHash: Value(ep.partialHash),
              lastSeenScanId: Value(scanId),
            ),
          );
          continue;
        }

        // Check moved episode via partialHash
        Episode? movedEp;
        if (ep.partialHash != null) {
          movedEp = await (_db.select(_db.episodes)
                ..where((t) => t.partialHash.equals(ep.partialHash!))
                ..limit(1))
              .getSingleOrNull();
        }

        if (movedEp != null) {
          await (_db.update(_db.episodes)
                ..where((t) => t.id.equals(movedEp!.id)))
              .write(
            EpisodesCompanion(
              filePath: Value(ep.filePath),
              fileSize: Value(ep.fileSize),
              lastSeenScanId: Value(scanId),
            ),
          );
          continue;
        }

        await _db.into(_db.episodes).insert(
              EpisodesCompanion.insert(
                seriesId: seriesId,
                seasonNumber: seasonNum,
                episodeNumber: epNum,
                endEpisodeNumber: Value(ep.parsed.endEpisode),
                filePath: ep.filePath,
                fileSize: Value(ep.fileSize),
                partialHash: Value(ep.partialHash),
                lastSeenScanId: Value(scanId),
              ),
            );
        newEpisodes++;
      }
    }

    // 3. Remove deleted files from DB and prune orphaned cached images
    await _db.reconcileScan(scanId);
    final referenced = await _db.getAllReferencedImagePaths();
    final prunedCount = await _imageCache.pruneOrphanImages(referenced);

    return ScanResult(
      totalFilesFound: scanned.length,
      newMoviesAdded: newMovies,
      newSeriesAdded: newSeries,
      newEpisodesAdded: newEpisodes,
      removedOrphanImages: prunedCount,
    );
  }
}

Future<List<ScannedVideoEntry>> _crawlFoldersInIsolate(
  List<String> folderPaths,
) async {
  final results = <ScannedVideoEntry>[];
  final seenPaths = <String>{};

  for (final rootPath in folderPaths) {
    final dir = Directory(rootPath);
    if (!await dir.exists()) continue;

    try {
      await for (final entity in dir.list(recursive: true, followLinks: false)) {
        if (entity is! File) continue;
        final filePath = entity.path;

        // Skip hidden files / sample clips
        final base = p.basename(filePath);
        if (base.startsWith('.')) continue;

        final ext = p.extension(filePath).toLowerCase();
        if (!AppConstants.videoExtensions.contains(ext)) continue;
        if (!seenPaths.add(filePath)) continue;

        int size = 0;
        try {
          size = await entity.length();
        } catch (_) {}

        final hash = await computePartialFileHash(filePath);
        final parsed = FilenameParser.parse(filePath);

        results.add(
          ScannedVideoEntry(
            filePath: filePath,
            fileSize: size,
            partialHash: hash,
            parsed: parsed,
          ),
        );
      }
    } catch (_) {
      // Skip directories that cannot be enumerated.
    }
  }

  return results;
}
