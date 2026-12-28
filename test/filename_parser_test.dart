import 'package:flutter_test/flutter_test.dart';
import 'package:raf/core/utils/filename_parser.dart';

void main() {
  group('FilenameParser - Movies', () {
    test('standard dot-separated movie with year and quality', () {
      final res = FilenameParser.parse(
        '/storage/emulated/0/Movies/Dune.Part.Two.2024.1080p.WEB-DL.DDP5.1.H264.mkv',
      );
      expect(res.type, 'movie');
      expect(res.title, 'Dune Part Two');
      expect(res.year, 2024);
    });

    test('movie with parentheses year and spaces', () {
      final res = FilenameParser.parse(
        '/storage/emulated/0/Filmler/Oppenheimer (2023) 2160p BluRay x265.mkv',
      );
      expect(res.type, 'movie');
      expect(res.title, 'Oppenheimer');
      expect(res.year, 2023);
    });

    test('movie with leading year in title (2001 A Space Odyssey)', () {
      final res = FilenameParser.parse(
        '/Movies/2001.A.Space.Odyssey.1968.1080p.BluRay.mkv',
      );
      expect(res.type, 'movie');
      expect(res.title, '2001 A Space Odyssey');
      expect(res.year, 1968);
    });

    test('movie with bracketed release tags', () {
      final res = FilenameParser.parse(
        '/Movies/[YTS.MX] Interstellar 2014 [1080p] [BluRay].mp4',
      );
      expect(res.type, 'movie');
      expect(res.title, 'Interstellar');
      expect(res.year, 2014);
    });

    test('movie without year but with technical tags', () {
      final res = FilenameParser.parse(
        '/Movies/Inception.1080p.TR.DUAL.BluRay.x264.mkv',
      );
      expect(res.type, 'movie');
      expect(res.title, 'Inception');
      expect(res.year, isNull);
    });

    test('generic movie filename falls back to parent folder name', () {
      final res = FilenameParser.parse(
        '/storage/emulated/0/Movies/The Matrix (1999)/movie.mkv',
      );
      expect(res.type, 'movie');
      expect(res.title, 'The Matrix');
      expect(res.year, 1999);
    });

    test('movie with year inside title (Blade Runner 2049)', () {
      final res = FilenameParser.parse(
        '/Movies/Blade.Runner.2049.2017.2160p.UHD.BluRay.mkv',
      );
      expect(res.type, 'movie');
      expect(res.title, 'Blade Runner 2049');
      expect(res.year, 2017);
    });
  });

  group('FilenameParser - Series', () {
    test('standard S01E02 dot-separated series', () {
      final res = FilenameParser.parse(
        '/storage/emulated/0/Series/Breaking.Bad.S01E02.720p.BluRay.mkv',
      );
      expect(res.type, 'series');
      expect(res.title, 'Breaking Bad');
      expect(res.season, 1);
      expect(res.episode, 2);
      expect(res.endEpisode, isNull);
    });

    test('multi-episode S01E01E02', () {
      final res = FilenameParser.parse(
        '/Series/Lost.S01E01E02.Pilot.1080p.WEB-DL.mkv',
      );
      expect(res.type, 'series');
      expect(res.title, 'Lost');
      expect(res.season, 1);
      expect(res.episode, 1);
      expect(res.endEpisode, 2);
    });

    test('multi-episode S02E03-E04', () {
      final res = FilenameParser.parse(
        '/Series/Stranger.Things.S02E03-E04.1080p.NF.WEB-DL.mkv',
      );
      expect(res.type, 'series');
      expect(res.title, 'Stranger Things');
      expect(res.season, 2);
      expect(res.episode, 3);
      expect(res.endEpisode, 4);
    });

    test('1x02 format', () {
      final res = FilenameParser.parse(
        '/Series/The.Office.2x05.720p.HDTV.mp4',
      );
      expect(res.type, 'series');
      expect(res.title, 'The Office');
      expect(res.season, 2);
      expect(res.episode, 5);
    });

    test('verbose Season/Episode and Turkish Sezon/Bölüm format', () {
      final res = FilenameParser.parse(
        '/Diziler/Behzat C Sezon 1 Bölüm 3 720p.mp4',
      );
      expect(res.type, 'series');
      expect(res.title, 'Behzat C');
      expect(res.season, 1);
      expect(res.episode, 3);
    });

    test('bare episode filename uses parent Season folder and grandparent series folder', () {
      final res = FilenameParser.parse(
        '/storage/emulated/0/Series/Breaking Bad/Season 1/01.mkv',
      );
      expect(res.type, 'series');
      expect(res.title, 'Breaking Bad');
      expect(res.season, 1);
      expect(res.episode, 1);
    });

    test('bare episode inside Turkish season folder', () {
      final res = FilenameParser.parse(
        '/Diziler/Dark (2017)/2. Sezon/E04 - The Travelers.mkv',
      );
      expect(res.type, 'series');
      expect(res.title, 'Dark');
      expect(res.year, 2017);
      expect(res.season, 2);
      expect(res.episode, 4);
    });

    test('anime absolute episode with fansub group tag', () {
      final res = FilenameParser.parse(
        '/Anime/[SubsPlease] One Piece - 1045 (1080p) [ABCDEF12].mkv',
      );
      expect(res.type, 'series');
      expect(res.title, 'One Piece');
      expect(res.season, 1);
      expect(res.episode, 1045);
    });

    test('series with year in title', () {
      final res = FilenameParser.parse(
        '/Series/The.Last.of.Us.2023.S01E03.1080p.HMAX.WEB-DL.mkv',
      );
      expect(res.type, 'series');
      expect(res.title, 'The Last of Us');
      expect(res.year, 2023);
      expect(res.season, 1);
      expect(res.episode, 3);
    });
  });
}
