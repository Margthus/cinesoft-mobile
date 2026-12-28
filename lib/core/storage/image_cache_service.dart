import 'dart:io';

import 'package:dio/dio.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../constants/app_constants.dart';

enum ImageKind { poster, backdrop, still, profile }

class ImageCacheService {
  ImageCacheService(this._dio);

  final Dio _dio;
  Directory? _rootDir;

  Future<Directory> _getRootDir() async {
    if (_rootDir != null) return _rootDir!;
    final support = await getApplicationSupportDirectory();
    final dir = Directory(p.join(support.path, 'media_cache'));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    _rootDir = dir;
    return dir;
  }

  String _subFolder(ImageKind kind) {
    switch (kind) {
      case ImageKind.poster:
        return 'posters';
      case ImageKind.backdrop:
        return 'backdrops';
      case ImageKind.still:
        return 'stills';
      case ImageKind.profile:
        return 'profiles';
    }
  }

  String _tmdbSize(ImageKind kind) {
    switch (kind) {
      case ImageKind.poster:
        return AppConstants.posterSize;
      case ImageKind.backdrop:
        return AppConstants.backdropSize;
      case ImageKind.still:
        return AppConstants.stillSize;
      case ImageKind.profile:
        return AppConstants.profileSize;
    }
  }

  /// Downloads a TMDB image (if not already cached locally) and returns its local file path.
  Future<String?> cacheTmdbImage({
    required String? tmdbPath,
    required ImageKind kind,
    required String cacheFileName,
  }) async {
    if (tmdbPath == null || tmdbPath.trim().isEmpty) return null;

    final root = await _getRootDir();
    final subDir = Directory(p.join(root.path, _subFolder(kind)));
    if (!await subDir.exists()) {
      await subDir.create(recursive: true);
    }

    final targetPath = p.join(subDir.path, cacheFileName);
    final targetFile = File(targetPath);
    if (await targetFile.exists() && await targetFile.length() > 0) {
      return targetPath;
    }

    final normalizedTmdbPath =
        tmdbPath.startsWith('/') ? tmdbPath : '/$tmdbPath';
    final url =
        '${AppConstants.tmdbImageBaseUrl}/${_tmdbSize(kind)}$normalizedTmdbPath';

    final tmpPath = '$targetPath.tmp';
    try {
      await _dio.download(
        url,
        tmpPath,
        options: Options(
          responseType: ResponseType.bytes,
          receiveTimeout: const Duration(seconds: 20),
          sendTimeout: const Duration(seconds: 15),
        ),
      );
      final tmpFile = File(tmpPath);
      if (await tmpFile.exists() && await tmpFile.length() > 0) {
        if (await targetFile.exists()) {
          await targetFile.delete();
        }
        await tmpFile.rename(targetPath);
        return targetPath;
      }
    } catch (_) {
      final tmpFile = File(tmpPath);
      if (await tmpFile.exists()) {
        await tmpFile.delete().catchError((_) => tmpFile);
      }
    }
    return null;
  }

  Future<void> deleteFiles(Iterable<String> paths) async {
    for (final path in paths) {
      try {
        final f = File(path);
        if (await f.exists()) await f.delete();
      } catch (_) {}
    }
  }

  /// Deletes cached images that are no longer referenced by any DB row.
  Future<int> pruneOrphanImages(Set<String> referencedPaths) async {
    final root = await _getRootDir();
    if (!await root.exists()) return 0;

    var deleted = 0;
    await for (final entity in root.list(recursive: true, followLinks: false)) {
      if (entity is! File) continue;
      if (!referencedPaths.contains(entity.path)) {
        try {
          await entity.delete();
          deleted++;
        } catch (_) {}
      }
    }
    return deleted;
  }

  Future<int> getCacheSizeBytes() async {
    final root = await _getRootDir();
    if (!await root.exists()) return 0;

    var total = 0;
    await for (final entity in root.list(recursive: true, followLinks: false)) {
      if (entity is File) {
        try {
          total += await entity.length();
        } catch (_) {}
      }
    }
    return total;
  }

  Future<void> clearAllCache() async {
    final root = await _getRootDir();
    if (await root.exists()) {
      await root.delete(recursive: true);
      await root.create(recursive: true);
    }
  }
}
