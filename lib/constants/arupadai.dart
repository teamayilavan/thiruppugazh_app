/// The six sacred abodes of Lord Murugan (Arupadai Veedu), for the
/// collection screen (T2.4).
///
/// [ArupadaiAbode.tamilName] is the Tamil place name exactly as stored in
/// `temples.name` / `songs.place` -- it is the join key used throughout
/// `DatabaseHelper` (see `getSongsByTemple`), so it must match those rows
/// character-for-character. `test/data/arupadai_data_test.dart` asserts
/// this against the bundled database.
class ArupadaiAbode {
  const ArupadaiAbode({
    required this.tamilName,
    required this.romanizedName,
    required this.songCount,
  });

  /// Tamil place name -- matches `temples.name` and `songs.place` exactly.
  final String tamilName;

  /// Romanized transliteration, for display when the UI language isn't
  /// Tamil.
  final String romanizedName;

  /// Expected total song count for this abode. Verified against the
  /// bundled `temples.song_count` in `test/data/arupadai_data_test.dart`.
  final int songCount;
}

/// The six Arupadai Veedu abodes, in traditional order.
class Arupadai {
  Arupadai._();

  static const List<ArupadaiAbode> abodes = [
    ArupadaiAbode(
      tamilName: 'திருப்பரங்குன்றம்',
      romanizedName: 'thirupparangkundRam',
      songCount: 14,
    ),
    ArupadaiAbode(
      tamilName: 'திருச்செந்தூர்',
      romanizedName: 'thiruchchendhUr',
      songCount: 84,
    ),
    ArupadaiAbode(tamilName: 'பழநி', romanizedName: 'pazhani', songCount: 98),
    ArupadaiAbode(
      tamilName: 'சுவாமிமலை',
      romanizedName: 'SwAmimalai',
      songCount: 40,
    ),
    ArupadaiAbode(
      tamilName: 'திருத்தணிகை',
      romanizedName: 'thiruththaNigai',
      songCount: 64,
    ),
    ArupadaiAbode(
      tamilName: 'பழமுதிர்ச்சோலை',
      romanizedName: 'pazhamudhirchOlai',
      songCount: 16,
    ),
  ];

  /// Sum of [ArupadaiAbode.songCount] across all six abodes; asserted in
  /// tests against the bundled data.
  static const int totalSongCount = 316;
}
