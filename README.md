<p align="center">
  <img src="assets/icon/raf_icon.png" alt="Cinesoft Mobile" width="96" />
</p>

<h1 align="center">Cinesoft Mobile</h1>

<p align="center">
  <strong>Offline-first Android media center &amp; companion app for <a href="https://github.com/Margthus/Cinesoft">Cinesoft Desktop</a>.</strong><br/>
  Local movie, TV series &amp; anime library with multi-language TMDB metadata, libmpv video player, OpenSubtitles integration, and high-speed Wi-Fi LAN Bridge transfers.
</p>

<p align="center">
  <img alt="Flutter" src="https://img.shields.io/badge/Flutter-3.50-02569B?logo=flutter&logoColor=white" />
  <img alt="Platform" src="https://img.shields.io/badge/Android-7.0%2B%20(API%2024)-3DDC84?logo=android&logoColor=white" />
  <img alt="Player" src="https://img.shields.io/badge/Player-libmpv%20(media__kit)-2DD4BF" />
  <img alt="Database" src="https://img.shields.io/badge/DB-Drift%20SQLite%20%2B%20FTS5-1A222C" />
</p>

---

## Screenshots

<table>
  <tr>
    <td align="center" width="50%">
      <img src="screenshots/library.png" alt="Library" />
      <br /><sub><b>Library &amp; Categories</b></sub>
    </td>
    <td align="center" width="50%">
      <img src="screenshots/details.png" alt="Details" />
      <br /><sub><b>Series &amp; Movie Details</b></sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="50%">
      <img src="screenshots/player.png" alt="Video Player" />
      <br /><sub><b>libmpv Video Player &amp; Subtitles</b></sub>
    </td>
    <td align="center" width="50%">
      <img src="screenshots/settings.png" alt="Settings" />
      <br /><sub><b>Settings &amp; Languages</b></sub>
    </td>
  </tr>
</table>

---

## Features

- **100% Offline-First Library:** Scans local folders (`MKV`, `MP4`, `AVI`, `WEBM`, etc.) in a background Isolate, parses movie/series/anime filenames (including `S01E01`, multi-episode, anime absolute numbering, and parent folder context), and caches posters, backdrops, episode stills, and cast photos locally.
- **5 Full Languages (`TR`, `EN`, `ES`, `DE`, `FR`):** Auto-detects device language on first launch. Switching language updates the entire UI and automatically syncs localized TMDB titles, overviews, episodes, and language-specific posters.
- **Automatic Anime Detection:** Identifies Japanese animation automatically via TMDB metadata (`Animation` + `ja`) into a dedicated **Anime** category alongside **Movies** and **Series**.
- **Built-in `libmpv` (`media_kit`) Video Player:**
  - Zero-copy Android `MediaCodec` hardware acceleration (`hwdec=mediacodec`) for smooth playback of MKV, HEVC/10-bit, and ASS/SSA subtitles.
  - Separate **Audio Track** and **Subtitle** controls with live `libmpv` active-track detection.
  - Built-in **OpenSubtitles** search & one-tap download (with hash matching and language filter).
  - Opposite-side vertical **Brightness** & **Volume (up to 150% boost)** swipe gestures, horizontal **swipe-to-seek**, hardware volume-key capture, speed (`0.5x–2.0x`), aspect ratio, sleep timer, HW/SW toggle, and automatic resume.
- **Poster Picker & Manual Rematch:** Swap between alternative TMDB posters (`TR`, `EN`, textless) or fix mismatched titles with one tap.
- **Cinesoft Windows LAN Bridge:** Auto-discovers [Cinesoft Desktop](https://github.com/Margthus/Cinesoft) over Wi-Fi (UDP `48291`), pairs with a 6-digit PIN, and transfers movies, episodes, and sibling `.srt`/`.ass`/`.vtt` subtitles at full local Wi-Fi speed with pause/resume/cancel, high-performance Wi-Fi Lock, and automatic library import.

---

## Architecture

- **State Management:** Riverpod (`flutter_riverpod`)
- **Database:** Drift (SQLite) with 9 normalized tables (`watched_folders`, `media_items`, `media_translations`, `media_genres`, `seasons`, `season_translations`, `episodes`, `episode_translations`, `credits`) + **FTS5** instant full-text search.
- **Network:** Dio + Cloudflare Worker TMDB proxy with `429 Retry-After` handling, fast offline fail-over, and parallel artwork caching.
- **Storage:** Direct filesystem access (`MANAGE_EXTERNAL_STORAGE`) with an in-app folder browser that bypasses Android SAF restrictions on `Download/`.

---

## Installation

1. Download the APK matching your device architecture from the [**Releases**](https://github.com/Margthus/cinesoft-mobile/releases) page:
   - **`app-arm64-v8a-release.apk`** — Recommended for almost all modern Android phones & tablets.
   - **`app-armeabi-v7a-release.apk`** — Older 32-bit ARM devices.
   - **`app-x86_64-release.apk`** — Android emulators / x86_64 tablets.
2. Install the APK on your Android device (enable *Install unknown apps* if prompted).
3. Open **Settings → Watched Folders** to add your movie/series folders, or connect to **Cinesoft Desktop** via the **PC** tab.

---

## Building from Source

```bash
flutter pub get
dart run build_runner build
flutter build apk --release --split-per-abi
```
