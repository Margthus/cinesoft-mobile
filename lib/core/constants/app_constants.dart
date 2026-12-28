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

  /// The 5 fully localized app & metadata languages.
  static const Map<String, String> supportedLanguages = {
    'tr-TR': 'Türkçe',
    'en-US': 'English',
    'es-ES': 'Español',
    'de-DE': 'Deutsch',
    'fr-FR': 'Français',
  };

  /// Resolves the device's system language code to one of the 5 supported languages.
  static String resolveDeviceLanguage(String? deviceLangCode) {
    final lower = (deviceLangCode ?? '').toLowerCase();
    if (lower.startsWith('tr')) return 'tr-TR';
    if (lower.startsWith('es')) return 'es-ES';
    if (lower.startsWith('de')) return 'de-DE';
    if (lower.startsWith('fr')) return 'fr-FR';
    return 'en-US';
  }

  /// Standard TMDB Movie & TV Genre IDs localized in all 5 supported languages.
  static const Map<int, Map<String, String>> genreLabels = {
    28: {'tr': 'Aksiyon', 'en': 'Action', 'es': 'Acción', 'de': 'Action', 'fr': 'Action'},
    12: {'tr': 'Macera', 'en': 'Adventure', 'es': 'Aventura', 'de': 'Abenteuer', 'fr': 'Aventure'},
    16: {'tr': 'Animasyon', 'en': 'Animation', 'es': 'Animación', 'de': 'Animation', 'fr': 'Animation'},
    35: {'tr': 'Komedi', 'en': 'Comedy', 'es': 'Comedia', 'de': 'Komödie', 'fr': 'Comédie'},
    80: {'tr': 'Suç', 'en': 'Crime', 'es': 'Crimen', 'de': 'Krimi', 'fr': 'Crime'},
    99: {'tr': 'Belgesel', 'en': 'Documentary', 'es': 'Documental', 'de': 'Dokumentation', 'fr': 'Documentaire'},
    18: {'tr': 'Dram', 'en': 'Drama', 'es': 'Drama', 'de': 'Drama', 'fr': 'Drame'},
    10751: {'tr': 'Aile', 'en': 'Family', 'es': 'Familia', 'de': 'Familie', 'fr': 'Familial'},
    14: {'tr': 'Fantastik', 'en': 'Fantasy', 'es': 'Fantasía', 'de': 'Fantasy', 'fr': 'Fantastique'},
    36: {'tr': 'Tarih', 'en': 'History', 'es': 'Historia', 'de': 'Historie', 'fr': 'Histoire'},
    27: {'tr': 'Korku', 'en': 'Horror', 'es': 'Terror', 'de': 'Horror', 'fr': 'Horreur'},
    10402: {'tr': 'Müzik', 'en': 'Music', 'es': 'Música', 'de': 'Musik', 'fr': 'Musique'},
    9648: {'tr': 'Gizem', 'en': 'Mystery', 'es': 'Misterio', 'de': 'Mystery', 'fr': 'Mystère'},
    10749: {'tr': 'Romantik', 'en': 'Romance', 'es': 'Romance', 'de': 'Liebesfilm', 'fr': 'Romance'},
    878: {'tr': 'Bilim Kurgu', 'en': 'Sci-Fi', 'es': 'Ciencia ficción', 'de': 'Sci-Fi', 'fr': 'Science-Fiction'},
    10770: {'tr': 'TV Filmi', 'en': 'TV Movie', 'es': 'Película de TV', 'de': 'TV-Film', 'fr': 'Téléfilm'},
    53: {'tr': 'Gerilim', 'en': 'Thriller', 'es': 'Suspense', 'de': 'Thriller', 'fr': 'Thriller'},
    10752: {'tr': 'Savaş', 'en': 'War', 'es': 'Bélica', 'de': 'Kriegsfilm', 'fr': 'Guerre'},
    37: {'tr': 'Vahşi Batı', 'en': 'Western', 'es': 'Western', 'de': 'Western', 'fr': 'Western'},
    10759: {'tr': 'Aksiyon & Macera', 'en': 'Action & Adventure', 'es': 'Acción y Aventura', 'de': 'Action & Abenteuer', 'fr': 'Action & Aventure'},
    10762: {'tr': 'Çocuk', 'en': 'Kids', 'es': 'Infantil', 'de': 'Kinder', 'fr': 'Enfants'},
    10763: {'tr': 'Haber', 'en': 'News', 'es': 'Noticias', 'de': 'Nachrichten', 'fr': 'Actualités'},
    10764: {'tr': 'Reality', 'en': 'Reality', 'es': 'Reality', 'de': 'Reality', 'fr': 'Télé-réalité'},
    10765: {'tr': 'Bilim Kurgu & Fantazi', 'en': 'Sci-Fi & Fantasy', 'es': 'Sci-Fi y Fantasía', 'de': 'Sci-Fi & Fantasy', 'fr': 'Sci-Fi & Fantastique'},
    10766: {'tr': 'Pembe Dizi', 'en': 'Soap', 'es': 'Telenovela', 'de': 'Soap', 'fr': 'Feuilleton'},
    10767: {'tr': 'Talk Show', 'en': 'Talk', 'es': 'Talk Show', 'de': 'Talkshow', 'fr': 'Talk-show'},
    10768: {'tr': 'Savaş & Politik', 'en': 'War & Politics', 'es': 'Guerra y Política', 'de': 'Krieg & Politik', 'fr': 'Guerre & Politique'},
  };

  static String genreName(int genreId, String langCode) {
    final labels = genreLabels[genreId];
    if (labels == null) return '#$genreId';
    final short = langCode.split('-').first.toLowerCase();
    return labels[short] ?? labels['en'] ?? '#$genreId';
  }
}
