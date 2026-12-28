class QuranAyah {
  final int number;

  /// Teks Hafs, diakhiri penanda nomor ayat. Tampilkan dengan font
  /// UthmanicHafs.
  final String arabic;
  final String translation;

  const QuranAyah({
    required this.number,
    required this.arabic,
    required this.translation,
  });

  /// Satu item `verses` dari Quran Foundation.
  factory QuranAyah.fromJson(Map<String, dynamic> json) {
    // Teks ayat hanya dikirim per kata.
    final words = [for (final word in json['words'] as List) word as Map]
      ..sort((a, b) => (a['position'] as num).compareTo(b['position'] as num));

    final translations = json['translations'];

    return QuranAyah(
      number: (json['verse_number'] as num).toInt(),
      arabic: words.map((word) => word['text_qpc_hafs'] as String).join(' '),
      translation: translations is List && translations.isNotEmpty
          ? _plainText((translations.first as Map)['text']?.toString() ?? '')
          : '',
    );
  }

  /// Terjemahan memuat HTML, mis. `<sup foot_note=1>1</sup>`.
  static String _plainText(String html) => html
      .replaceAll(RegExp(r'<sup[^>]*>.*?</sup>', dotAll: true), '')
      .replaceAll(RegExp(r'<[^>]+>'), '')
      .replaceAll('&nbsp;', ' ')
      .replaceAll('&quot;', '"')
      .replaceAll('&#39;', "'")
      .replaceAll('&amp;', '&')
      .trim();
}
