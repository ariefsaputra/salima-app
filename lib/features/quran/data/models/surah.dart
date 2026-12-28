class Surah {
  final int number;
  final String nameArabic;
  final String nameLatin;
  final int numberOfAyahs;

  /// Arti nama surah dalam bahasa Indonesia. Kosong bila API mengirimnya
  /// dalam bahasa lain.
  final String translation;
  final String revelation;

  const Surah({
    required this.number,
    required this.nameArabic,
    required this.nameLatin,
    required this.numberOfAyahs,
    required this.translation,
    required this.revelation,
  });

  /// Satu item `chapters` dari Quran Foundation.
  factory Surah.fromJson(Map<String, dynamic> json) {
    final translated = json['translated_name'];
    final isIndonesian =
        translated is Map &&
        translated['language_name']?.toString().toLowerCase() == 'indonesian';

    return Surah(
      number: (json['id'] as num).toInt(),
      nameArabic: json['name_arabic']?.toString() ?? '',
      nameLatin: json['name_simple']?.toString() ?? '',
      numberOfAyahs: (json['verses_count'] as num?)?.toInt() ?? 0,
      translation: isIndonesian ? translated['name']?.toString() ?? '' : '',
      revelation: switch (json['revelation_place']) {
        'makkah' => 'Makkiyah',
        'madinah' => 'Madaniyah',
        _ => '',
      },
    );
  }
}
