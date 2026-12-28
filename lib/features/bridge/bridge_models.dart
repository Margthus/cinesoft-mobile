class DiscoveredPc {
  const DiscoveredPc({
    required this.pcName,
    required this.ip,
    required this.port,
  });

  final String pcName;
  final String ip;
  final int port;
}

class PairedPcConfig {
  const PairedPcConfig({
    required this.pcName,
    required this.ip,
    required this.port,
    required this.token,
  });

  final String pcName;
  final String ip;
  final int port;
  final String token;

  String get baseUrl => 'http://$ip:$port';
}

class BridgeSubtitleEntry {
  const BridgeSubtitleEntry({
    required this.fileId,
    required this.fileName,
    required this.size,
  });

  final String fileId;
  final String fileName;
  final int size;

  factory BridgeSubtitleEntry.fromJson(Map<String, dynamic> json) {
    return BridgeSubtitleEntry(
      fileId: (json['file_id'] ?? '').toString(),
      fileName: (json['file_name'] ?? '').toString(),
      size: (json['size'] is num) ? (json['size'] as num).toInt() : 0,
    );
  }
}

class BridgeFileEntry {
  const BridgeFileEntry({
    required this.fileId,
    required this.fileName,
    required this.size,
    required this.subtitles,
    this.season,
    this.episode,
  });

  final String fileId;
  final String fileName;
  final int size;
  final int? season;
  final int? episode;
  final List<BridgeSubtitleEntry> subtitles;

  factory BridgeFileEntry.fromJson(Map<String, dynamic> json) {
    final rawSubs = json['subtitles'];
    final subs = <BridgeSubtitleEntry>[];
    if (rawSubs is List) {
      for (final s in rawSubs) {
        if (s is Map) {
          subs.add(
            BridgeSubtitleEntry.fromJson(Map<String, dynamic>.from(s)),
          );
        }
      }
    }
    return BridgeFileEntry(
      fileId: (json['file_id'] ?? '').toString(),
      fileName: (json['file_name'] ?? '').toString(),
      size: (json['size'] is num) ? (json['size'] as num).toInt() : 0,
      season: (json['season'] is num) ? (json['season'] as num).toInt() : null,
      episode:
          (json['episode'] is num) ? (json['episode'] as num).toInt() : null,
      subtitles: subs,
    );
  }
}

class BridgeLibraryItem {
  const BridgeLibraryItem({
    required this.id,
    required this.title,
    required this.mediaType,
    required this.totalSize,
    required this.files,
    this.posterUrl,
    this.tmdbId,
  });

  final String id;
  final String title;
  final String mediaType;
  final String? posterUrl;
  final int totalSize;
  final int? tmdbId;
  final List<BridgeFileEntry> files;

  factory BridgeLibraryItem.fromJson(Map<String, dynamic> json) {
    final rawFiles = json['files'];
    final files = <BridgeFileEntry>[];
    if (rawFiles is List) {
      for (final f in rawFiles) {
        if (f is Map) {
          files.add(BridgeFileEntry.fromJson(Map<String, dynamic>.from(f)));
        }
      }
    }
    return BridgeLibraryItem(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      mediaType: (json['media_type'] ?? 'movie').toString(),
      posterUrl: json['poster_url']?.toString(),
      totalSize:
          (json['total_size'] is num) ? (json['total_size'] as num).toInt() : 0,
      tmdbId:
          (json['tmdb_id'] is num) ? (json['tmdb_id'] as num).toInt() : null,
      files: files,
    );
  }
}

class BridgePushJob {
  const BridgePushJob({
    required this.pushId,
    required this.title,
    required this.mediaType,
    required this.files,
  });

  final String pushId;
  final String title;
  final String mediaType;
  final List<BridgeFileEntry> files;

  factory BridgePushJob.fromJson(Map<String, dynamic> json) {
    final rawFiles = json['files'];
    final files = <BridgeFileEntry>[];
    if (rawFiles is List) {
      for (final f in rawFiles) {
        if (f is Map) {
          files.add(BridgeFileEntry.fromJson(Map<String, dynamic>.from(f)));
        }
      }
    }
    return BridgePushJob(
      pushId: (json['push_id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      mediaType: (json['media_type'] ?? 'movie').toString(),
      files: files,
    );
  }
}

enum BridgeTransferStatus { queued, downloading, paused, completed, failed }

class BridgeTransferTask {
  const BridgeTransferTask({
    required this.id,
    required this.title,
    required this.fileName,
    required this.totalBytes,
    this.receivedBytes = 0,
    this.bytesPerSec = 0,
    this.status = BridgeTransferStatus.queued,
    this.error,
  });

  final String id;
  final String title;
  final String fileName;
  final int totalBytes;
  final int receivedBytes;
  final double bytesPerSec;
  final BridgeTransferStatus status;
  final String? error;

  double get progress =>
      totalBytes > 0 ? (receivedBytes / totalBytes).clamp(0.0, 1.0) : 0.0;

  BridgeTransferTask copyWith({
    int? receivedBytes,
    int? totalBytes,
    double? bytesPerSec,
    BridgeTransferStatus? status,
    String? error,
    bool clearError = false,
  }) {
    return BridgeTransferTask(
      id: id,
      title: title,
      fileName: fileName,
      totalBytes: totalBytes ?? this.totalBytes,
      receivedBytes: receivedBytes ?? this.receivedBytes,
      bytesPerSec: bytesPerSec ?? this.bytesPerSec,
      status: status ?? this.status,
      error: clearError ? null : (error ?? this.error),
    );
  }
}
