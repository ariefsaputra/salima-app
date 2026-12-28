import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salima/core/network/api_client.dart';
import 'package:salima/features/prayer/presentation/providers/prayer_provider.dart';
import 'package:salima/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/fake_api.dart';

const _city = {'id': 'kdr', 'lokasi': 'KOTA KEDIRI'};
final _savedCity = {'salima_prayer_city': jsonEncode(_city)};

({int status, Object? body}) _respond(Uri uri) {
  final path = uri.path;
  if (path.endsWith('/kabkota/semua')) {
    return myQuranOk([
      _city,
      {'id': 'jkt', 'lokasi': 'KOTA JAKARTA'},
    ]);
  }
  if (path.contains('/sholat/jadwal/')) {
    return myQuranOk(scheduleData(uri.pathSegments.last));
  }

  final page = int.parse(uri.queryParameters['page']!);
  return salimaOk({
    'pagination': {'total_records': 286},
    'verses': [
      for (var n = (page - 1) * 20 + 1; n <= page * 20 && n <= 286; n++)
        verseData(n),
    ],
  });
}

Future<void> _pumpApp(
  WidgetTester tester,
  FakeApi api, {
  DateTime Function()? clock,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        myQuranApiProvider.overrideWithValue(api.myQuran),
        salimaApiProvider.overrideWithValue(api.salima),
        clockProvider.overrideWithValue(
          clock ?? () => DateTime.utc(2026, 12, 28, 5),
        ),
      ],
      child: const SalimaApp(),
    ),
  );
  await _settle(tester);
}

/// Bukan pumpAndSettle: spinner tidak pernah diam.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 20; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  testWidgets('pengguna baru diminta memilih kota', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final api = FakeApi(_respond);
    await _pumpApp(tester, api);

    expect(find.text('Pilih kota Anda'), findsOneWidget);
    expect(api.requests, isEmpty);

    await tester.tap(find.text('Pilih kota'));
    await _settle(tester);
    await tester.enterText(find.byType(TextField), 'kediri');
    await tester.pump();
    expect(find.text('KOTA JAKARTA'), findsNothing);

    await tester.tap(find.text('KOTA KEDIRI'));
    await _settle(tester);
    expect(find.text('Pukul 15:03 WIB'), findsOneWidget);
    expect(find.text('KOTA KEDIRI'), findsOneWidget);

    final prefs = await SharedPreferences.getInstance();
    expect(jsonDecode(prefs.getString('salima_prayer_city')!), _city);
  });

  testWidgets('jadwal dimuat ulang sekali saat tanggal berganti', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues(_savedCity);
    var now = DateTime.utc(2026, 12, 28, 5);
    final api = FakeApi(_respond);
    await _pumpApp(tester, api, clock: () => now);
    expect(api.requests.map((u) => u.pathSegments.last), ['2026-12-28']);

    now = DateTime.utc(2026, 12, 28, 17, 1); // 00:01 WIB tanggal 29.
    await _settle(tester);
    expect(api.requests.map((u) => u.pathSegments.last), [
      '2026-12-28',
      '2026-12-29',
    ]);
  });

  testWidgets('saat offline, error langsung muncul dan bisa dicoba lagi', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues(_savedCity);
    final api = FakeApi((_) => throw const SocketException('offline'));
    await _pumpApp(tester, api);
    expect(find.text('Coba lagi'), findsOneWidget);

    api.handler = _respond;
    await tester.tap(find.text('Coba lagi'));
    await _settle(tester);
    expect(find.text('Pukul 15:03 WIB'), findsOneWidget);
  });

  testWidgets('waktu salat yang kosong tidak membuat crash', (tester) async {
    SharedPreferences.setMockInitialValues(_savedCity);
    final api = FakeApi(
      (uri) => myQuranOk(scheduleData(uri.pathSegments.last, subuh: null)),
    );
    await _pumpApp(tester, api);
    expect(find.text('--:--'), findsOneWidget);
  });

  testWidgets('Terakhir Dibaca membuka ayat tersebut dan bisa ditandai ulang', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      ..._savedCity,
      'salima_last_read': jsonEncode({
        'surahNumber': 2,
        'ayahNumber': 255,
        'surahName': 'Al-Baqarah',
        'updatedAt': '2026-12-28T00:00:00.000',
      }),
    });
    final api = FakeApi(_respond);
    await _pumpApp(tester, api);

    await tester.tap(find.text('Al-Baqarah'));
    await _settle(tester);
    expect(api.requests.last.path, '/api/v1/quran/verses/by-chapter/2');
    expect(api.requests.last.queryParameters['page'], '13');
    expect(find.text('Ayat 255').hitTestable(), findsOneWidget);
    expect(find.byIcon(Icons.bookmark_rounded), findsOneWidget);

    await tester.tap(
      find.byTooltip('Tandai terakhir dibaca').hitTestable().at(1),
    );
    await _settle(tester);
    await tester.pageBack();
    await _settle(tester);
    expect(find.text('Surah 2 • Ayat 256'), findsOneWidget);
  });
}
