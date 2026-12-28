import 'package:flutter_test/flutter_test.dart';
import 'package:salima/features/prayer/data/models/prayer_schedule.dart';
import 'package:salima/features/prayer/data/repositories/prayer_repository.dart';

import 'helpers/fake_api.dart';

void main() {
  final kediri = PrayerSchedule.fromJson(scheduleData('2026-12-28'));

  test('salat berikutnya dihitung dengan zona waktu kota', () {
    // 05:00 UTC = 12:00 WIB.
    final wib = kediri.nextPrayerAt(DateTime.utc(2026, 12, 28, 5))!;
    expect(wib.entry.name, 'Ashar');
    expect(wib.remaining, const Duration(hours: 3, minutes: 3));

    // Saat yang sama adalah 14:00 WIT.
    final jayapura = PrayerSchedule.fromJson(
      scheduleData('2026-12-28', province: 'PAPUA'),
    );
    final wit = jayapura.nextPrayerAt(DateTime.utc(2026, 12, 28, 5))!;
    expect(wit.remaining, const Duration(hours: 1, minutes: 3));
  });

  test('setelah Isya, berikutnya adalah Subuh besok', () {
    // 13:00 UTC = 20:00 WIB.
    final next = kediri.nextPrayerAt(DateTime.utc(2026, 12, 28, 13))!;
    expect(next.entry.name, 'Subuh');
    expect(next.remaining, const Duration(hours: 7, minutes: 53));
  });

  test('waktu kosong atau rusak dilewati', () {
    final schedule = PrayerSchedule.fromJson(
      scheduleData('2026-12-28', subuh: '--:--'),
    );
    expect(schedule.prayers.first.time, isNull);

    final beforeSubuh = DateTime.utc(2026, 12, 27, 18);
    expect(schedule.nextPrayerAt(beforeSubuh)!.entry.name, 'Dzuhur');

    final afterIsya = DateTime.utc(2026, 12, 28, 13);
    expect(schedule.nextPrayerAt(afterIsya), isNull);
  });

  test('zona waktu per provinsi', () {
    int hours(String province) => utcOffsetForProvince(province).inHours;
    expect(hours('DKI JAKARTA'), 7);
    expect(hours('KALIMANTAN BARAT'), 7);
    expect(hours('KALIMANTAN TENGAH'), 7);
    expect(hours('KALIMANTAN SELATAN'), 8);
    expect(hours('BALI'), 8);
    expect(hours('NUSA TENGGARA TIMUR'), 8);
    expect(hours('SULAWESI UTARA'), 8);
    expect(hours('MALUKU UTARA'), 9);
    expect(hours('PAPUA BARAT'), 9);
  });

  test('mengambil ulang bila kota sudah berganti hari', () async {
    final api = FakeApi(
      (uri) =>
          myQuranOk(scheduleData(uri.pathSegments.last, province: 'PAPUA')),
    );

    // 23:00 WIB tanggal 28 = 01:00 WIT tanggal 29.
    final schedule = await PrayerRepository(
      api.myQuran,
    ).getSchedule('x', DateTime.utc(2026, 12, 28, 16));

    expect(schedule.date, '2026-12-29');
    expect(api.requests, hasLength(2));
  });
}
