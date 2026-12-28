import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_exception.dart';
import '../models/quran_ayah.dart';
import '../models/surah.dart';
import '../models/surah_page.dart';

/// Data Al-Qur'an dari salima-web-api.
class QuranRepository {
  static const int ayahsPerPage = 20;

  /// ID resource terjemahan Indonesia (Kementerian Agama) di Quran Foundation.
  static const int _translationId = 33;

  final ApiClient _api;

  QuranRepository(this._api);

  Future<List<Surah>> getSurahs() async {
    final data = await _api.getData<Map<String, dynamic>>('/quran/chapters');

    return [
      for (final item in _readList(data, 'chapters'))
        Surah.fromJson(Map<String, dynamic>.from(item as Map)),
    ];
  }

  /// [page] dimulai dari 1, berisi [ayahsPerPage] ayat.
  Future<SurahPage> getAyahs(int surahNumber, int page) async {
    final data = await _api.getData<Map<String, dynamic>>(
      '/quran/verses/by-chapter/$surahNumber',
      queryParameters: {
        'page': page,
        'per_page': ayahsPerPage,
        'translations': _translationId,
      },
    );

    return SurahPage(
      numberOfAyahs: ((data['pagination'] as Map)['total_records'] as num)
          .toInt(),
      ayahs: [
        for (final item in _readList(data, 'verses'))
          QuranAyah.fromJson(Map<String, dynamic>.from(item as Map)),
      ],
    );
  }

  List<dynamic> _readList(Map<String, dynamic> data, String key) {
    final list = data[key];
    if (list is! List || list.isEmpty) {
      throw const ApiException('Data Al-Qur\'an tidak ditemukan.');
    }
    return list;
  }
}
