import 'quran_ayah.dart';

/// Satu halaman ayat hasil paging API (bukan halaman mushaf).
class SurahPage {
  final int numberOfAyahs;
  final List<QuranAyah> ayahs;

  const SurahPage({required this.numberOfAyahs, required this.ayahs});
}
