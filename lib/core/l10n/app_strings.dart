class AppStrings {
  const AppStrings._(this.langCode);

  final String langCode;

  String get _code {
    final lower = langCode.toLowerCase();
    if (lower.startsWith('tr')) return 'tr';
    if (lower.startsWith('es')) return 'es';
    if (lower.startsWith('de')) return 'de';
    if (lower.startsWith('fr')) return 'fr';
    return 'en';
  }

  static AppStrings of(String langCode) => AppStrings._(langCode);

  String _t({
    required String tr,
    required String en,
    required String es,
    required String de,
    required String fr,
  }) {
    switch (_code) {
      case 'tr':
        return tr;
      case 'es':
        return es;
      case 'de':
        return de;
      case 'fr':
        return fr;
      default:
        return en;
    }
  }

  // Navigation & General
  String get navLibrary => _t(tr: 'Kütüphane', en: 'Library', es: 'Biblioteca', de: 'Mediathek', fr: 'Bibliothèque');
  String get navSettings => _t(tr: 'Ayarlar', en: 'Settings', es: 'Ajustes', de: 'Einstellungen', fr: 'Paramètres');
  String get cancel => _t(tr: 'İptal', en: 'Cancel', es: 'Cancelar', de: 'Abbrechen', fr: 'Annuler');
  String get add => _t(tr: 'Ekle', en: 'Add', es: 'Añadir', de: 'Hinzufügen', fr: 'Ajouter');
  String get clear => _t(tr: 'Temizle', en: 'Clear', es: 'Limpiar', de: 'Leeren', fr: 'Vider');
  String get search => _t(tr: 'Ara', en: 'Search', es: 'Buscar', de: 'Suchen', fr: 'Rechercher');
  String get sort => _t(tr: 'Sırala', en: 'Sort', es: 'Ordenar', de: 'Sortieren', fr: 'Trier');
  String get movie => _t(tr: 'Film', en: 'Movie', es: 'Película', de: 'Film', fr: 'Film');
  String get series => _t(tr: 'Dizi', en: 'Series', es: 'Serie', de: 'Serie', fr: 'Série');
  String get all => _t(tr: 'Tümü', en: 'All', es: 'Todo', de: 'Alle', fr: 'Tout');
  String get movies => _t(tr: 'Filmler', en: 'Movies', es: 'Películas', de: 'Filme', fr: 'Films');
  String get seriesPlural => _t(tr: 'Diziler', en: 'Series', es: 'Series', de: 'Serien', fr: 'Séries');
  String get anime => _t(tr: 'Animeler', en: 'Anime', es: 'Anime', de: 'Anime', fr: 'Animés');
  String get unmatched => _t(tr: 'Eşleşmemiş', en: 'Unmatched', es: 'Sin coincidencia', de: 'Nicht zugeordnet', fr: 'Non identifiés');
  String get minutesShort => _t(tr: 'dk', en: 'min', es: 'min', de: 'Min', fr: 'min');
  String get epShort => _t(tr: 'blm', en: 'ep', es: 'ep', de: 'Ep', fr: 'ép');
  String seasonLabel(int n) => _t(tr: '$n. Sezon', en: 'Season $n', es: 'Temporada $n', de: 'Staffel $n', fr: 'Saison $n');
  String episodeLabel(int n) => _t(tr: 'Bölüm $n', en: 'Episode $n', es: 'Episodio $n', de: 'Folge $n', fr: 'Épisode $n');

  // Library Screen
  String itemsReadyOffline(int count) => _t(
        tr: '$count içerik • Çevrimdışı hazır',
        en: '$count items • Offline ready',
        es: '$count títulos • Listo sin conexión',
        de: '$count Inhalte • Offline bereit',
        fr: '$count titres • Prêt hors ligne',
      );
  String get searchHint => _t(
        tr: 'Film, dizi veya özet ara...',
        en: 'Search movies, series, or overview...',
        es: 'Buscar películas, series o sinopsis...',
        de: 'Filme, Serien oder Handlung suchen...',
        fr: 'Rechercher films, séries ou synopsis...',
      );
  String get sortRecent => _t(tr: 'Son Eklenen', en: 'Recently Added', es: 'Recientes', de: 'Zuletzt hinzugefügt', fr: 'Récents');
  String get sortRating => _t(tr: 'TMDB Puanı', en: 'TMDB Rating', es: 'Valoración TMDB', de: 'TMDB-Bewertung', fr: 'Note TMDB');
  String get sortYear => _t(tr: 'Yıl', en: 'Year', es: 'Año', de: 'Jahr', fr: 'Année');
  String get sortTitle => _t(tr: 'İsim (A–Z)', en: 'Title (A–Z)', es: 'Título (A–Z)', de: 'Titel (A–Z)', fr: 'Titre (A–Z)');
  String get continueWatching => _t(
        tr: 'Kaldığın Yerden Devam Et',
        en: 'Continue Watching',
        es: 'Seguir viendo',
        de: 'Weiterschauen',
        fr: 'Reprendre la lecture',
      );
  String get hideStrip => _t(tr: 'Şeridi Gizle', en: 'Hide Row', es: 'Ocultar fila', de: 'Zeile ausblenden', fr: 'Masquer la ligne');
  String resultsCount(int count) => _t(
        tr: 'Sonuçlar ($count)',
        en: 'Results ($count)',
        es: 'Resultados ($count)',
        de: 'Ergebnisse ($count)',
        fr: 'Résultats ($count)',
      );
  String get emptyFilteredTitle => _t(
        tr: 'Filtreye uygun içerik bulunamadı.',
        en: 'No items match this filter.',
        es: 'No hay títulos para este filtro.',
        de: 'Keine passenden Inhalte gefunden.',
        fr: 'Aucun contenu pour ce filtre.',
      );
  String get emptyLibraryTitle => _t(
        tr: 'Kütüphanen henüz boş',
        en: 'Your library is empty',
        es: 'Tu biblioteca está vacía',
        de: 'Deine Mediathek ist leer',
        fr: 'Votre bibliothèque est vide',
      );
  String get emptyFilteredSubtitle => _t(
        tr: 'Farklı bir arama veya filtre deneyin.',
        en: 'Try a different search or filter.',
        es: 'Prueba otra búsqueda o filtro.',
        de: 'Versuche eine andere Suche oder einen anderen Filter.',
        fr: 'Essayez une autre recherche ou un autre filtre.',
      );
  String get emptyLibrarySubtitle => _t(
        tr: 'Ayarlar bölümünden film/dizi klasörlerini ekle, gerisini Cinesoft halletsin.',
        en: 'Add your movie/series folders in Settings and Cinesoft will organize everything.',
        es: 'Añade tus carpetas de películas/series en Ajustes y Cinesoft hará el resto.',
        de: 'Füge deine Film-/Serienordner in den Einstellungen hinzu – Cinesoft erledigt den Rest.',
        fr: 'Ajoutez vos dossiers de films/séries dans Paramètres, Cinesoft s\'occupe du reste.',
      );
  String get addFolder => _t(tr: 'Klasör Ekle', en: 'Add Folder', es: 'Añadir carpeta', de: 'Ordner hinzufügen', fr: 'Ajouter un dossier');

  // Details Screen
  String get notFound => _t(tr: 'Kayıt bulunamadı.', en: 'Item not found.', es: 'Elemento no encontrado.', de: 'Eintrag nicht gefunden.', fr: 'Élément introuvable.');
  String get rematchTooltip => _t(tr: 'Yanlış Eşleşti / Değiştir', en: 'Fix Match', es: 'Corregir coincidencia', de: 'Zuordnung korrigieren', fr: 'Corriger l\'association');
  String get matchUpdated => _t(tr: 'Eşleşme güncellendi.', en: 'Match updated.', es: 'Coincidencia actualizada.', de: 'Zuordnung aktualisiert.', fr: 'Association mise à jour.');
  String get matchFirstForPoster => _t(
        tr: 'Önce içeriği TMDB ile eşleştirmeniz gerekiyor.',
        en: 'Match this item with TMDB first.',
        es: 'Primero debes asociar este título con TMDB.',
        de: 'Ordne diesen Inhalt zuerst TMDB zu.',
        fr: 'Associez d\'abord ce titre avec TMDB.',
      );
  String get posterUpdated => _t(tr: 'Afiş güncellendi.', en: 'Poster updated.', es: 'Póster actualizado.', de: 'Poster aktualisiert.', fr: 'Affiche mise à jour.');
  String get offlineLangFallback => _t(
        tr: 'Çevrimdışı: bu dil henüz indirilmemiş, mevcut dil gösteriliyor.',
        en: 'Offline: this language is not cached yet, showing available language.',
        es: 'Sin conexión: este idioma aún no está descargado, mostrando idioma disponible.',
        de: 'Offline: Diese Sprache wurde noch nicht geladen, verfügbare Sprache wird angezeigt.',
        fr: 'Hors ligne : cette langue n\'est pas encore téléchargée, langue disponible affichée.',
      );
  String get changeLanguage => _t(tr: 'Dil Değiştir', en: 'Change Language', es: 'Cambiar idioma', de: 'Sprache ändern', fr: 'Changer de langue');
  String get changePoster => _t(tr: 'Posteri Değiş', en: 'Change Poster', es: 'Cambiar póster', de: 'Poster ändern', fr: 'Changer l\'affiche');
  String get play => _t(tr: 'Oynat', en: 'Play', es: 'Reproducir', de: 'Abspielen', fr: 'Lire');
  String get startWatching => _t(tr: 'İzlemeye Başla', en: 'Start Watching', es: 'Empezar a ver', de: 'Ansehen', fr: 'Commencer');
  String get overview => _t(tr: 'Özet', en: 'Overview', es: 'Sinopsis', de: 'Handlung', fr: 'Synopsis');
  String get episodes => _t(tr: 'Bölümler', en: 'Episodes', es: 'Episodios', de: 'Folgen', fr: 'Épisodes');
  String get castAndCrew => _t(tr: 'Oyuncular ve Ekip', en: 'Cast & Crew', es: 'Reparto y equipo', de: 'Besetzung & Crew', fr: 'Distribution & Équipe');

  // Rematch & Poster Picker Sheets
  String get rematchTitle => _t(tr: 'Eşleşmeyi Değiştir (TMDB)', en: 'Fix Match (TMDB)', es: 'Cambiar coincidencia (TMDB)', de: 'Zuordnung ändern (TMDB)', fr: 'Corriger l\'association (TMDB)');
  String get rematchSearchHint => _t(tr: 'Film veya dizi adı ara...', en: 'Search movie or series...', es: 'Buscar película o serie...', de: 'Film oder Serie suchen...', fr: 'Rechercher un film ou une série...');
  String get downloadingNewMetadata => _t(
        tr: 'Yeni metadata ve görseller indiriliyor...',
        en: 'Downloading new metadata and artwork...',
        es: 'Descargando nuevos metadatos e imágenes...',
        de: 'Neue Metadaten und Bilder werden geladen...',
        fr: 'Téléchargement des métadonnées et visuels...',
      );
  String searchFailed(Object e) => _t(tr: 'Arama başarısız: $e', en: 'Search failed: $e', es: 'Error de búsqueda: $e', de: 'Suche fehlgeschlagen: $e', fr: 'Échec de la recherche : $e');
  String get noResults => _t(tr: 'Sonuç bulunamadı.', en: 'No results found.', es: 'No se encontraron resultados.', de: 'Keine Ergebnisse gefunden.', fr: 'Aucun résultat trouvé.');
  String get pickPosterTitle => _t(tr: 'Afiş Seç', en: 'Choose Poster', es: 'Elegir póster', de: 'Poster wählen', fr: 'Choisir une affiche');
  String postersCount(int n) => _t(tr: '$n afiş', en: '$n posters', es: '$n pósters', de: '$n Poster', fr: '$n affiches');
  String get downloadingPoster => _t(tr: 'Seçilen afiş indiriliyor...', en: 'Downloading selected poster...', es: 'Descargando póster seleccionado...', de: 'Ausgewähltes Poster wird geladen...', fr: 'Téléchargement de l\'affiche...');
  String postersLoadFailed(Object e) => _t(tr: 'Afişler yüklenemedi: $e', en: 'Could not load posters: $e', es: 'No se pudieron cargar los pósters: $e', de: 'Poster konnten nicht geladen werden: $e', fr: 'Impossible de charger les affiches : $e');
  String get noPostersFound => _t(tr: 'Alternatif afiş bulunamadı.', en: 'No alternative posters found.', es: 'No se encontraron pósters alternativos.', de: 'Keine alternativen Poster gefunden.', fr: 'Aucune autre affiche trouvée.');
  String get textlessPoster => _t(tr: 'Yazısız', en: 'Textless', es: 'Sin texto', de: 'Ohne Text', fr: 'Sans texte');

  // Settings & Folder Browser
  String get permissionNeeded => _t(
        tr: 'Dosya erişimi gerekli. Ayarlardan "Tüm dosyalara erişim" iznini açın.',
        en: 'Storage permission required. Enable "All files access" in Settings.',
        es: 'Se requiere acceso al almacenamiento. Activa "Acceso a todos los archivos".',
        de: 'Speicherzugriff erforderlich. Aktiviere "Zugriff auf alle Dateien".',
        fr: 'Accès au stockage requis. Activez "Accès à tous les fichiers".',
      );
  String get watchedFolders => _t(tr: 'Taranan Klasörler', en: 'Watched Folders', es: 'Carpetas escaneadas', de: 'Überwachte Ordner', fr: 'Dossiers analysés');
  String get addManualPathTooltip => _t(tr: 'Elle yol ekle', en: 'Add path manually', es: 'Añadir ruta manualmente', de: 'Pfad manuell eingeben', fr: 'Saisir le chemin');
  String get addFolderPathTitle => _t(tr: 'Klasör Yolu Ekle', en: 'Add Folder Path', es: 'Añadir ruta de carpeta', de: 'Ordnerpfad hinzufügen', fr: 'Ajouter un chemin');
  String get folderPathLabel => _t(tr: 'Klasör yolu', en: 'Folder path', es: 'Ruta de carpeta', de: 'Ordnerpfad', fr: 'Chemin du dossier');
  String folderAddedScanning(String path) => _t(
        tr: 'Klasör eklendi ve taranıyor: $path',
        en: 'Folder added, scanning: $path',
        es: 'Carpeta añadida, escaneando: $path',
        de: 'Ordner hinzugefügt, wird gescannt: $path',
        fr: 'Dossier ajouté, analyse en cours : $path',
      );
  String folderAddedNotFound(String path) => _t(
        tr: 'Klasör eklendi (henüz diskte bulunamadı): $path',
        en: 'Folder added (not found on disk yet): $path',
        es: 'Carpeta añadida (aún no existe en disco): $path',
        de: 'Ordner hinzugefügt (noch nicht gefunden): $path',
        fr: 'Dossier ajouté (introuvable sur le disque) : $path',
      );
  String get noFoldersYet => _t(
        tr: 'Henüz klasör eklenmedi. Film/dizi klasörlerinizi ekleyin.',
        en: 'No folders added yet. Add your movie/series folders.',
        es: 'Aún no hay carpetas. Añade tus carpetas de películas/series.',
        de: 'Noch keine Ordner hinzugefügt. Füge deine Medienordner hinzu.',
        fr: 'Aucun dossier ajouté. Ajoutez vos dossiers de films/séries.',
      );
  String get scanLibraryNow => _t(tr: 'Kütüphaneyi Şimdi Tara', en: 'Scan Library Now', es: 'Escanear biblioteca ahora', de: 'Mediathek jetzt scannen', fr: 'Analyser la bibliothèque');
  String get appearance => _t(tr: 'Görünüm', en: 'Appearance', es: 'Apariencia', de: 'Darstellung', fr: 'Apparence');
  String get continueWatchingDesc => _t(
        tr: 'Ana sayfada yarım kalan içerikler şeridini göster.',
        en: 'Show the in-progress row on the home screen.',
        es: 'Mostrar la fila de títulos empezados en el inicio.',
        de: 'Zeige die Weiterschauen-Zeile auf dem Startbildschirm.',
        fr: 'Afficher la ligne de reprise sur l\'écran d\'accueil.',
      );
  String get languageSection => _t(tr: 'Dil', en: 'Language', es: 'Idioma', de: 'Sprache', fr: 'Langue');
  String get appAndMetadataLang => _t(tr: 'Uygulama ve İçerik Dili', en: 'App & Metadata Language', es: 'Idioma de app y contenido', de: 'App- & Metadatensprache', fr: 'Langue de l\'app et du contenu');
  String get fallbackLang => _t(tr: 'Yedek (Fallback) Dil', en: 'Fallback Language', es: 'Idioma de respaldo', de: 'Fallback-Sprache', fr: 'Langue de secours');
  String get offlineImageCache => _t(tr: 'Çevrimdışı Görsel Önbelleği', en: 'Offline Image Cache', es: 'Caché de imágenes sin conexión', de: 'Offline-Bildcache', fr: 'Cache d\'images hors ligne');
  String usedSpace(String size) => _t(tr: 'Kullanılan Alan: $size', en: 'Used Space: $size', es: 'Espacio usado: $size', de: 'Belegter Speicher: $size', fr: 'Espace utilisé : $size');
  String get offlineImageCacheDesc => _t(
        tr: 'Posterler, backdrop ve oyuncu fotoğrafları çevrimdışı açılış için yerel saklanır.',
        en: 'Posters, backdrops, and cast photos are stored locally for offline browsing.',
        es: 'Pósters, fondos y fotos del reparto se guardan localmente para uso sin conexión.',
        de: 'Poster, Hintergründe und Darstellerfotos werden lokal für den Offline-Betrieb gespeichert.',
        fr: 'Affiches, fonds et photos du casting sont stockés localement pour le mode hors ligne.',
      );
  String get cacheCleared => _t(tr: 'Görsel önbelleği temizlendi.', en: 'Image cache cleared.', es: 'Caché de imágenes borrada.', de: 'Bildcache geleert.', fr: 'Cache d\'images vidé.');
  String get pickFolderTitle => _t(tr: 'Klasör Seç', en: 'Select Folder', es: 'Seleccionar carpeta', de: 'Ordner auswählen', fr: 'Choisir un dossier');
  String get internalStorage => _t(tr: 'Dahili Depolama', en: 'Internal Storage', es: 'Almacenamiento interno', de: 'Interner Speicher', fr: 'Stockage interne');
  String videosInFolder(int count) => _t(
        tr: 'Bu klasörde $count video dosyası var',
        en: '$count video files in this folder',
        es: '$count archivos de vídeo en esta carpeta',
        de: '$count Videodateien in diesem Ordner',
        fr: '$count fichiers vidéo dans ce dossier',
      );
  String get noSubfolders => _t(tr: 'Alt klasör yok.', en: 'No subfolders.', es: 'Sin subcarpetas.', de: 'Keine Unterordner.', fr: 'Aucun sous-dossier.');
  String get selectThisFolder => _t(tr: 'Bu Klasörü Seç', en: 'Select This Folder', es: 'Seleccionar esta carpeta', de: 'Diesen Ordner wählen', fr: 'Choisir ce dossier');
  String folderNotFound(String path) => _t(tr: 'Klasör bulunamadı: $path', en: 'Folder not found: $path', es: 'Carpeta no encontrada: $path', de: 'Ordner nicht gefunden: $path', fr: 'Dossier introuvable : $path');
  String folderUnreadable(Object e) => _t(tr: 'Klasör okunamadı: $e', en: 'Could not read folder: $e', es: 'No se pudo leer la carpeta: $e', de: 'Ordner nicht lesbar: $e', fr: 'Impossible de lire le dossier : $e');

  // Scanner & Sync Status
  String get scanningFolders => _t(tr: 'Klasörler taranıyor...', en: 'Scanning folders...', es: 'Escaneando carpetas...', de: 'Ordner werden gescannt...', fr: 'Analyse des dossiers...');
  String get fetchingTmdb => _t(tr: 'TMDB verileri çekiliyor...', en: 'Fetching TMDB metadata...', es: 'Obteniendo datos de TMDB...', de: 'TMDB-Daten werden geladen...', fr: 'Récupération des données TMDB...');
  String downloadingTmdb(int done, int total) => _t(
        tr: 'TMDB indiriliyor ($done/$total)',
        en: 'Downloading TMDB ($done/$total)',
        es: 'Descargando TMDB ($done/$total)',
        de: 'TMDB wird geladen ($done/$total)',
        fr: 'Téléchargement TMDB ($done/$total)',
      );
  String syncingLanguage(int done, int total) => _t(
        tr: 'Dil güncelleniyor ($done/$total)',
        en: 'Updating language ($done/$total)',
        es: 'Actualizando idioma ($done/$total)',
        de: 'Sprache wird aktualisiert ($done/$total)',
        fr: 'Mise à jour de la langue ($done/$total)',
      );
  String scanDoneSummary(int files, int matched) => _t(
        tr: 'Tarama tamamlandı: $files dosya, $matched yeni eşleşme.',
        en: 'Scan complete: $files files, $matched new matches.',
        es: 'Escaneo completo: $files archivos, $matched nuevas coincidencias.',
        de: 'Scan abgeschlossen: $files Dateien, $matched neue Treffer.',
        fr: 'Analyse terminée : $files fichiers, $matched nouvelles correspondances.',
      );
  String offlineSummary(int files) => _t(
        tr: 'Çevrimdışı: $files dosya tarandı. İnternet gelince TMDB verileri indirilecek.',
        en: 'Offline: $files files scanned. TMDB metadata will sync when online.',
        es: 'Sin conexión: $files archivos escaneados. TMDB se sincronizará al conectarse.',
        de: 'Offline: $files Dateien gescannt. TMDB-Daten werden bei Verbindung geladen.',
        fr: 'Hors ligne : $files fichiers analysés. TMDB se synchronisera en ligne.',
      );

  // Player Screen
  String fileNotFound(String path) => _t(tr: 'Dosya bulunamadı: $path', en: 'File not found: $path', es: 'Archivo no encontrado: $path', de: 'Datei nicht gefunden: $path', fr: 'Fichier introuvable : $path');
  String get landscapeMode => _t(tr: 'Yatay Mod', en: 'Landscape', es: 'Horizontal', de: 'Querformat', fr: 'Paysage');
  String get portraitMode => _t(tr: 'Dikey Mod', en: 'Portrait', es: 'Vertical', de: 'Hochformat', fr: 'Portrait');
  String get sleepTimerOff => _t(tr: 'Uyku zamanlayıcı kapalı', en: 'Sleep timer off', es: 'Temporizador desactivado', de: 'Sleep-Timer aus', fr: 'Minuteur désactivé');
  String sleepTimerSet(int min) => _t(tr: 'Uyku zamanlayıcı: $min dk', en: 'Sleep timer: $min min', es: 'Temporizador: $min min', de: 'Sleep-Timer: $min Min', fr: 'Minuteur : $min min');
  String aspectFeedback(String label) => _t(tr: 'Oran: $label', en: 'Aspect: $label', es: 'Formato: $label', de: 'Format: $label', fr: 'Format : $label');
  String speedFeedback(double spd) => _t(tr: 'Hız: ${spd}x', en: 'Speed: ${spd}x', es: 'Velocidad: ${spd}x', de: 'Tempo: ${spd}x', fr: 'Vitesse : ${spd}x');
  String get aspectFit => _t(tr: 'Sığdır', en: 'Fit', es: 'Ajustar', de: 'Anpassen', fr: 'Adapter');
  String get aspectCrop => _t(tr: 'Doldur', en: 'Crop', es: 'Recortar', de: 'Füllen', fr: 'Remplir');
  String get aspectFill => _t(tr: 'Esnet', en: 'Stretch', es: 'Estirar', de: 'Strecken', fr: 'Étirer');
  String get playerSettings => _t(tr: 'Oynatıcı Ayarları', en: 'Player Settings', es: 'Ajustes del reproductor', de: 'Player-Einstellungen', fr: 'Paramètres du lecteur');
  String get playbackSpeed => _t(tr: 'Oynatma Hızı', en: 'Playback Speed', es: 'Velocidad de reproducción', de: 'Wiedergabegeschwindigkeit', fr: 'Vitesse de lecture');
  String get aspectRatio => _t(tr: 'Ekran Oranı', en: 'Aspect Ratio', es: 'Relación de aspecto', de: 'Seitenverhältnis', fr: 'Format d\'image');
  String get sleepTimer => _t(tr: 'Uyku Zamanlayıcısı', en: 'Sleep Timer', es: 'Temporizador de apagado', de: 'Sleep-Timer', fr: 'Minuteur de veille');
  String get off => _t(tr: 'Kapalı', en: 'Off', es: 'Desactivado', de: 'Aus', fr: 'Désactivé');
  String get hwDecodeTitle => _t(tr: 'Donanım Hızlandırma (HW+)', en: 'Hardware Decoding (HW+)', es: 'Aceleración por hardware (HW+)', de: 'Hardware-Dekodierung (HW+)', fr: 'Décodage matériel (HW+)');
  String get hwDecodeDesc => _t(
        tr: 'Takılma olursa kapatıp yazılım çözücüye (SW) geçin.',
        en: 'Turn off to switch to software decoding (SW) if playback stutters.',
        es: 'Desactívalo para usar decodificación por software (SW) si hay cortes.',
        de: 'Deaktivieren für Software-Dekodierung (SW) bei Rucklern.',
        fr: 'Désactivez pour passer en décodage logiciel (SW) en cas de saccades.',
      );
  String get stereoDownmixTitle => _t(tr: 'Stereo Downmix (5.1 → 2.0)', en: 'Stereo Downmix (5.1 → 2.0)', es: 'Mezcla estéreo (5.1 → 2.0)', de: 'Stereo-Downmix (5.1 → 2.0)', fr: 'Downmix stéréo (5.1 → 2.0)');
  String get stereoDownmixDesc => _t(
        tr: 'Çok kanallı MKV filmlerde diyalog sesini netleştirir.',
        en: 'Improves dialogue clarity on multi-channel MKV files.',
        es: 'Mejora la claridad de diálogos en archivos MKV multicanal.',
        de: 'Verbessert die Sprachverständlichkeit bei Mehrkanal-MKVs.',
        fr: 'Améliore la clarté des dialogues sur les fichiers MKV multicanaux.',
      );
  String get audioAndSubtitles => _t(tr: 'Ses ve Altyazı', en: 'Audio & Subtitles', es: 'Audio y subtítulos', de: 'Audio & Untertitel', fr: 'Audio & Sous-titres');
  String get audioTrack => _t(tr: 'Ses Parçası', en: 'Audio Track', es: 'Pista de audio', de: 'Tonspur', fr: 'Piste audio');
  String get defaultAudioTrack => _t(tr: 'Varsayılan ses parçası', en: 'Default audio track', es: 'Pista de audio predeterminada', de: 'Standard-Tonspur', fr: 'Piste audio par défaut');
  String audioTrackNumber(String id) => _t(tr: 'Ses #$id', en: 'Audio #$id', es: 'Audio #$id', de: 'Audio #$id', fr: 'Audio #$id');
  String get subtitle => _t(tr: 'Altyazı', en: 'Subtitles', es: 'Subtítulos', de: 'Untertitel', fr: 'Sous-titres');
  String externalSubLabel(String label) => _t(tr: '$label (Harici)', en: '$label (External)', es: '$label (Externo)', de: '$label (Extern)', fr: '$label (Externe)');
  String embeddedSubLabel(String id) => _t(tr: 'Gömülü Altyazı #$id', en: 'Embedded Subtitle #$id', es: 'Subtítulo integrado #$id', de: 'Eingebetteter Untertitel #$id', fr: 'Sous-titre intégré #$id');
  String get subStyleAndSync => _t(tr: 'Altyazı Görünümü & Senkron', en: 'Subtitle Style & Sync', es: 'Estilo y sincronización', de: 'Untertitel-Stil & Sync', fr: 'Style et synchro');
  String get delay => _t(tr: 'Gecikme:', en: 'Delay:', es: 'Retraso:', de: 'Verzögerung:', fr: 'Décalage :');
  String sizeLabel(int v) => _t(tr: 'Boyut ($v)', en: 'Size ($v)', es: 'Tamaño ($v)', de: 'Größe ($v)', fr: 'Taille ($v)');
  String positionLabel(int v) => _t(tr: 'Konum ($v)', en: 'Pos ($v)', es: 'Pos ($v)', de: 'Pos ($v)', fr: 'Pos ($v)');
  String get color => _t(tr: 'Renk:', en: 'Color:', es: 'Color:', de: 'Farbe:', fr: 'Couleur :');
  String get colorWhite => _t(tr: 'Beyaz', en: 'White', es: 'Blanco', de: 'Weiß', fr: 'Blanc');
  String get colorYellow => _t(tr: 'Sarı', en: 'Yellow', es: 'Amarillo', de: 'Gelb', fr: 'Jaune');
  String get colorCyan => _t(tr: 'Turkuaz', en: 'Cyan', es: 'Cian', de: 'Cyan', fr: 'Cyan');
  String get rotateScreen => _t(tr: 'Ekranı Döndür', en: 'Rotate Screen', es: 'Rotar pantalla', de: 'Bildschirm drehen', fr: 'Pivoter l\'écran');
  String get lockScreen => _t(tr: 'Ekranı Kilitle', en: 'Lock Screen', es: 'Bloquear pantalla', de: 'Bildschirm sperren', fr: 'Verrouiller l\'écran');
  String get nextEpisode => _t(tr: 'Sonraki Bölüm', en: 'Next Episode', es: 'Siguiente episodio', de: 'Nächste Folge', fr: 'Épisode suivant');

  // PC Bridge
  String get navPcBridge => _t(tr: 'PC Köprüsü', en: 'PC Bridge', es: 'Puente PC', de: 'PC-Brücke', fr: 'Pont PC');
  String get navPcShort => _t(tr: 'PC', en: 'PC', es: 'PC', de: 'PC', fr: 'PC');
  String get bridgeSubtitle => _t(
        tr: 'Aynı Wi-Fi\'daki Windows Cinesoft kütüphanene bağlan ve tek tıkla aktar.',
        en: 'Connect to Windows Cinesoft on the same Wi-Fi and transfer with one tap.',
        es: 'Conéctate a Cinesoft en Windows por Wi-Fi y transfiere con un toque.',
        de: 'Verbinde dich im selben WLAN mit Windows Cinesoft und übertrage per Tipp.',
        fr: 'Connectez-vous à Cinesoft Windows en Wi-Fi et transférez en un clic.',
      );
  String get scanForPc => _t(tr: 'Wi-Fi\'da PC Ara', en: 'Scan Wi-Fi for PC', es: 'Buscar PC en Wi-Fi', de: 'PC im WLAN suchen', fr: 'Chercher PC en Wi-Fi');
  String get scanningForPc => _t(tr: 'Bilgisayar aranıyor...', en: 'Searching for PC...', es: 'Buscando PC...', de: 'Suche nach PC...', fr: 'Recherche du PC...');
  String get manualConnect => _t(tr: 'Elle Bağlan', en: 'Manual Connect', es: 'Conexión manual', de: 'Manuell verbinden', fr: 'Connexion manuelle');
  String get ipAddressLabel => _t(tr: 'PC IP Adresi (örn. 192.168.1.35)', en: 'PC IP Address (e.g. 192.168.1.35)', es: 'IP del PC (ej. 192.168.1.35)', de: 'PC-IP-Adresse (z. B. 192.168.1.35)', fr: 'Adresse IP du PC (ex. 192.168.1.35)');
  String get pinLabel => _t(tr: '6 Haneli PIN', en: '6-Digit PIN', es: 'PIN de 6 dígitos', de: '6-stellige PIN', fr: 'PIN à 6 chiffres');
  String get connect => _t(tr: 'Bağlan', en: 'Connect', es: 'Conectar', de: 'Verbinden', fr: 'Connecter');
  String get disconnect => _t(tr: 'Bağlantıyı Kes', en: 'Disconnect', es: 'Desconectar', de: 'Trennen', fr: 'Déconnecter');
  String get connected => _t(tr: 'Bağlı', en: 'Connected', es: 'Conectado', de: 'Verbunden', fr: 'Connecté');
  String get transfers => _t(tr: 'Aktarımlar', en: 'Transfers', es: 'Transferencias', de: 'Übertragungen', fr: 'Transferts');
  String get pcLibrary => _t(tr: 'PC Kütüphanesi', en: 'PC Library', es: 'Biblioteca del PC', de: 'PC-Mediathek', fr: 'Bibliothèque PC');
  String get downloadToDevice => _t(tr: 'Cihaza İndir', en: 'Download', es: 'Descargar', de: 'Laden', fr: 'Télécharger');
  String get downloadStarted => _t(tr: 'Aktarım başladı, bitince kütüphaneye eklenecek.', en: 'Transfer started; will be added to library when done.', es: 'Transferencia iniciada; se añadirá a la biblioteca.', de: 'Übertragung gestartet; wird danach zur Mediathek hinzugefügt.', fr: 'Transfert démarré ; sera ajouté à la bibliothèque.');
  String get noPcFound => _t(tr: 'Aynı Wi-Fi\'da açık Cinesoft PC bulunamadı. Elle IP girebilirsin.', en: 'No Cinesoft PC found on Wi-Fi. You can connect manually.', es: 'No se encontró ningún PC en Wi-Fi. Puedes conectar manualmente.', de: 'Kein Cinesoft-PC im WLAN gefunden. Manuell verbinden.', fr: 'Aucun PC Cinesoft trouvé en Wi-Fi. Connexion manuelle possible.');
  String get pcLibraryEmpty => _t(tr: 'PC kütüphanesinde aktarılacak içerik yok.', en: 'No items in PC library.', es: 'No hay títulos en la biblioteca del PC.', de: 'Keine Inhalte in der PC-Mediathek.', fr: 'Aucun contenu dans la bibliothèque PC.');
  String get transferDone => _t(tr: 'Aktarım tamamlandı', en: 'Transfer completed', es: 'Transferencia completada', de: 'Übertragung abgeschlossen', fr: 'Transfert terminé');
  String get transferPaused => _t(tr: 'Duraklatıldı', en: 'Paused', es: 'Pausado', de: 'Pausiert', fr: 'En pause');
  String get transferQueued => _t(tr: 'Sırada', en: 'Queued', es: 'En cola', de: 'Warteschlange', fr: 'En attente');
  String get pause => _t(tr: 'Duraklat', en: 'Pause', es: 'Pausar', de: 'Pausieren', fr: 'Pause');
  String get resume => _t(tr: 'Devam Et', en: 'Resume', es: 'Reanudar', de: 'Fortsetzen', fr: 'Reprendre');
}
