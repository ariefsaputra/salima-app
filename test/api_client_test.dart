import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:salima/core/network/api_exception.dart';
import 'package:salima/features/quran/data/repositories/quran_repository.dart';

import 'helpers/fake_api.dart';

Matcher throwsApi(String message) =>
    throwsA(isA<ApiException>().having((e) => e.message, 'message', message));

void main() {
  test('daftar surah memakai nama Arab, bukan field name', () async {
    final api = FakeApi(
      (_) => ok([
        {'number': 1, 'name': 'Al-Fatihah', 'name_latin': 'Al-Fatihah'},
        {'number': 114, 'name': 'An-Nas', 'name_latin': 'An-Nas'},
      ]),
    );

    final surahs = await QuranRepository(api.client).getSurahs();
    expect(surahs.map((s) => s.nameArabic), ['الفاتحة', 'الناس']);
  });

  test('kegagalan menjadi ApiException', () async {
    final api = FakeApi(
      (_) => (status: 400, body: {'status': false, 'message': 'Too big'}),
    );
    final repository = QuranRepository(api.client);
    await expectLater(repository.getSurahs(), throwsApi('Too big'));

    api.handler = (_) => ok({'bukan': 'list'});
    await expectLater(
      repository.getSurahs(),
      throwsApi('Data dari API tidak sesuai format.'),
    );

    api.handler = (_) => throw const SocketException('offline');
    await expectLater(
      repository.getSurahs(),
      throwsApi('Tidak dapat terhubung ke server MyQuran.'),
    );
  });
}
