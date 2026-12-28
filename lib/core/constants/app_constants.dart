class AppConstants {
  AppConstants._();

  static const String appName = 'Cinesoft';

  /// Default Cloudflare Worker proxy URL for TMDB API requests.
  static const String defaultProxyUrl =
      'https://tmdb-android-proxy.margthus.workers.dev';

  /// Direct TMDB API base URL when using BYOK mode.
  static const String tmdbDirectBaseUrl = 'https://api.themoviedb.org/3';

  /// TMDB image CDN base URL.
  static const String tmdbImageBaseUrl = 'https://image.tmdb.org/t/p';

  static const String posterSize = 'w500';
  static const String backdropSize = 'w780';
  static const String stillSize = 'w300';
  static const String profileSize = 'w185';

  static const String defaultLanguage = 'tr-TR';
  static const String fallbackLanguage = 'en-US';

  /// Max cast members cached per title to keep local storage lean.
  static const int maxCachedCast = 15;

  /// Video completion threshold (90% watched marks item as completed).
  static const double completionThreshold = 0.90;

  static const Set<String> videoExtensions = {
    '.mkv',
    '.mp4',
    '.avi',
    '.mov',
    '.webm',
    '.m4v',
    '.ts',
    '.m2ts',
    '.flv',
    '.wmv',
  };

  static const Set<String> subtitleExtensions = {
    '.srt',
    '.ass',
    '.ssa',
    '.vtt',
  };

  /// Supported metadata languages shown in Settings & Details.
  static const Map<String, String> supportedLanguages = {
    'tr-TR': 'Türkçe',
    'en-US': 'English',
    'de-DE': 'Deutsch',
    'fr-FR': 'Français',
    'es-ES': 'Español',
    'ja-JP': '日本語',
    'ko-KR': '한국어',
    'ru-RU': 'Русский',
    'it-IT': 'Italiano',
  };

  /// Standard TMDB Movie & TV Genre IDs with Turkish & English labels.
  static const Map<int, ({String tr, String en})> genreLabels = {
    28: (tr: 'Aksiyon', en: 'Action'),
    12: (tr: 'Macera', en: 'Adventure'),
    16: (tr: 'Animasyon', en: 'Animation'),
    35: (tr: 'Komedi', en: 'Comedy'),
    80: (tr: 'Suç', en: 'Crime'),
    99: (tr: 'Belgesel', en: 'Documentary'),
    18: (tr: 'Dram', en: 'Drama'),
    10751: (tr: 'Aile', en: 'Family'),
    14: (tr: 'Fantastik', en: 'Fantasy'),
    36: (tr: 'Tarih', en: 'History'),
    27: (tr: 'Korku', en: 'Horror'),
    10402: (tr: 'Müzik', en: 'Music'),
    9648: (tr: 'Gizem', en: 'Mystery'),
    10749: (tr: 'Romantik', en: 'Romance'),
    878: (tr: 'Bilim Kurgu', en: 'Sci-Fi'),
    10770: (tr: 'TV Filmi', en: 'TV Movie'),
    53: (tr: 'Gerilim', en: 'Thriller'),
    10752: (tr: 'Savaş', en: 'War'),
    37: (tr: 'Vahşi Batı', en: 'Western'),
    // TV-specific TMDB genres
    10759: (tr: 'Aksiyon & Macera', en: 'Action & Adventure'),
    10762: (tr: 'Çocuk', en: 'Kids'),
    10763: (tr: 'Haber', en: 'News'),
    10764: (tr: 'Reality', en: 'Reality'),
    10765: (tr: 'Bilim Kurgu & Fantazi', en: 'Sci-Fi & Fantasy'),
    10766: (tr: 'Pembe Dizi', en: 'Soap'),
    10767: (tr: 'Talk Show', en: 'Talk'),
    10768: (tr: 'Savaş & Politik', en: 'War & Politics'),
  };

  static String genreName(int genreId, String langCode) {
    final label = genreLabels[genreId];
    if (label == null) return '#$genreId';
    return langCode.startsWith('tr') ? label.tr : label.en;
  }
}
