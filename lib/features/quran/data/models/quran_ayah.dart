class QuranAyah {
  final int number;
  final String arabic;
  final String translation;

  const QuranAyah({
    required this.number,
    required this.arabic,
    required this.translation,
  });

  factory QuranAyah.fromJson(Map<String, dynamic> json) {
    return QuranAyah(
      number: (json['ayah_number'] as num).toInt(),
      arabic: json['arab'] as String,
      translation: json['translation']?.toString() ?? '',
    );
  }
}
