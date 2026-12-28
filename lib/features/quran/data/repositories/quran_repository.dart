import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_exception.dart';
import '../models/quran_ayah.dart';
import '../models/surah.dart';
import '../models/surah_page.dart';

class QuranRepository {
  static const int ayahsPerPage = 20;

  final ApiClient _api;

  QuranRepository(this._api);

  Future<List<Surah>> getSurahs() async {
    final data = await _api.getData<List<dynamic>>('/quran');
    if (data.isEmpty) {
      throw const ApiException('Daftar surah kosong.');
    }

    return [
      for (final item in data)
        Surah.fromJson(Map<String, dynamic>.from(item as Map)),
    ];
  }

  /// [page] dimulai dari 1, berisi [ayahsPerPage] ayat.
  Future<SurahPage> getAyahs(int surahNumber, int page) async {
    final data = await _api.getData<Map<String, dynamic>>(
      '/quran/$surahNumber',
      queryParameters: {'page': page, 'limit': ayahsPerPage},
    );

    final ayahs = data['ayahs'];
    if (ayahs is! List || ayahs.isEmpty) {
      throw const ApiException('Data ayat tidak ditemukan.');
    }

    return SurahPage(
      numberOfAyahs: (data['number_of_ayahs'] as num).toInt(),
      ayahs: [
        for (final item in ayahs)
          QuranAyah.fromJson(Map<String, dynamic>.from(item as Map)),
      ],
    );
  }
}
