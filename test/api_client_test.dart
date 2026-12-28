import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:salima/core/network/api_exception.dart';
import 'package:salima/features/quran/data/repositories/quran_repository.dart';

import 'helpers/fake_api.dart';

Matcher throwsApi(String message) =>
    throwsA(isA<ApiException>().having((e) => e.message, 'message', message));

Map<String, dynamic> _chapter(String language, String name) => {
  'id': 1,
  'revelation_place': 'makkah',
  'name_simple': 'Al-Fatihah',
  'name_arabic': 'الفاتحة',
  'verses_count': 7,
  'translated_name': {'language_name': language, 'name': name},
};

void main() {
  test('daftar surah dari salima-web-api', () async {
    final api = FakeApi(
      (_) => salimaOk({
        'chapters': [
          _chapter('english', 'The Opener'),
          _chapter('indonesian', 'Pembukaan'),
        ],
      }),
    );

    final surahs = await QuranRepository(api.salima).getSurahs();

    expect(api.requests.single.path, '/api/v1/quran/chapters');
    expect(surahs.first.nameArabic, 'الفاتحة');
    expect(surahs.first.nameLatin, 'Al-Fatihah');
    expect(surahs.first.revelation, 'Makkiyah');
    expect(surahs.map((s) => s.translation), ['', 'Pembukaan']);
  });

  test('ayat disusun dari kata dan terjemahan dibersihkan', () async {
    final api = FakeApi(
      (_) => salimaOk({
        'pagination': {'total_records': 286},
        'verses': [
          verseData(1, translation: 'Alif<sup foot_note=5>1</sup> <i>Lam</i>'),
        ],
      }),
    );

    final page = await QuranRepository(api.salima).getAyahs(2, 3);

    expect(api.requests.single.queryParameters, {
      'page': '3',
      'per_page': '20',
      'translations': '33',
    });
    expect(page.numberOfAyahs, 286);
    expect(page.ayahs.single.arabic, 'الٓمٓ ١');
    expect(page.ayahs.single.translation, 'Alif Lam');
  });

  test('kegagalan menjadi ApiException', () async {
    final api = FakeApi(
      (_) => (status: 502, body: {'success': false, 'message': 'Gagal'}),
    );
    final repository = QuranRepository(api.salima);
    await expectLater(repository.getSurahs(), throwsApi('Gagal'));

    api.handler = (_) => salimaOk(['bukan map']);
    await expectLater(
      repository.getSurahs(),
      throwsApi('Data dari API tidak sesuai format.'),
    );

    api.handler = (_) => throw const SocketException('offline');
    await expectLater(
      repository.getSurahs(),
      throwsApi('Tidak dapat terhubung ke server.'),
    );
  });
}
