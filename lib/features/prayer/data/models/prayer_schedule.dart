class PrayerTimeEntry {
  final String name;

  /// Jam lokal kota dalam format `HH:mm`, atau null bila API tidak mengirimnya.
  final String? time;

  const PrayerTimeEntry({required this.name, required this.time});
}

class NextPrayer {
  final PrayerTimeEntry entry;
  final Duration remaining;

  const NextPrayer({required this.entry, required this.remaining});
}

class PrayerSchedule {
  final String city;
  final String province;

  /// Tanggal jadwal di kota tersebut, format `yyyy-MM-dd`.
  final String date;

  /// Lima waktu salat, berurutan dari Subuh sampai Isya.
  final List<PrayerTimeEntry> prayers;

  const PrayerSchedule({
    required this.city,
    required this.province,
    required this.date,
    required this.prayers,
  });

  /// Menerima isi field `data` dari `/sholat/jadwal/{id}/{tanggal}`.
  factory PrayerSchedule.fromJson(Map<String, dynamic> data) {
    final jadwal = data['jadwal'];
    if (jadwal is! Map || jadwal.isEmpty) {
      throw const FormatException('Data jadwal salat kosong.');
    }

    final entry = jadwal.entries.first;
    final times = entry.value;
    if (times is! Map) {
      throw const FormatException('Data jadwal salat tidak valid.');
    }

    PrayerTimeEntry read(String name, String key) =>
        PrayerTimeEntry(name: name, time: _validTime(times[key]));

    return PrayerSchedule(
      city: data['kabko']?.toString() ?? '',
      province: data['prov']?.toString() ?? '',
      date: entry.key.toString(),
      prayers: [
        read('Subuh', 'subuh'),
        read('Dzuhur', 'dzuhur'),
        read('Ashar', 'ashar'),
        read('Maghrib', 'maghrib'),
        read('Isya', 'isya'),
      ],
    );
  }

  static final _timePattern = RegExp(r'^([01]\d|2[0-3]):[0-5]\d$');

  static String? _validTime(Object? value) {
    final text = value?.toString().trim() ?? '';
    return _timePattern.hasMatch(text) ? text : null;
  }

  Duration get utcOffset => utcOffsetForProvince(province);

  String get timeZoneLabel => switch (utcOffset.inHours) {
    8 => 'WITA',
    9 => 'WIT',
    _ => 'WIB',
  };

  /// Tanggal di kota ini pada saat [now], format `yyyy-MM-dd`.
  String cityDateAt(DateTime now) => formatDate(now.toUtc().add(utcOffset));

  /// Salat berikutnya, dihitung dengan zona waktu kota, bukan perangkat.
  /// Setelah Isya, memakai jam Subuh hari ini sebagai perkiraan Subuh besok.
  NextPrayer? nextPrayerAt(DateTime now) {
    final available = prayers.where((prayer) => prayer.time != null).toList();
    if (available.isEmpty) return null;

    for (final prayer in available) {
      final remaining = _instantOf(prayer).difference(now);
      if (remaining > Duration.zero) {
        return NextPrayer(entry: prayer, remaining: remaining);
      }
    }

    final first = available.first;
    if (first.name != 'Subuh') return null;

    final remaining = _instantOf(
      first,
    ).add(const Duration(days: 1)).difference(now);
    return remaining > Duration.zero
        ? NextPrayer(entry: first, remaining: remaining)
        : null;
  }

  DateTime _instantOf(PrayerTimeEntry prayer) =>
      DateTime.parse('${date}T${prayer.time}:00Z').subtract(utcOffset);
}

String formatDate(DateTime date) {
  String pad(int value, int width) => value.toString().padLeft(width, '0');
  return '${pad(date.year, 4)}-${pad(date.month, 2)}-${pad(date.day, 2)}';
}

/// API memberi jam lokal kota tanpa zona waktu, jadi zona diturunkan dari
/// nama provinsi. Indonesia tidak memakai daylight saving time.
Duration utcOffsetForProvince(String province) {
  final name = province.toUpperCase();

  if (name.contains('PAPUA') || name.contains('MALUKU')) {
    return const Duration(hours: 9);
  }

  const wita = [
    'BALI',
    'NUSA TENGGARA',
    'SULAWESI',
    'GORONTALO',
    'KALIMANTAN SELATAN',
    'KALIMANTAN TIMUR',
    'KALIMANTAN UTARA',
  ];
  if (wita.any(name.contains)) return const Duration(hours: 8);

  return const Duration(hours: 7);
}
