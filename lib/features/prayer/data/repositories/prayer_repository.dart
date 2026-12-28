import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/network/api_client.dart';
import '../models/city.dart';
import '../models/prayer_schedule.dart';

class PrayerRepository {
  static const String _cityKey = 'salima_prayer_city';

  final ApiClient _api;

  PrayerRepository(this._api);

  Future<List<City>> getCities() async {
    final data = await _api.getData<List<dynamic>>('/sholat/kabkota/semua');
    return [
      for (final item in data)
        City.fromJson(Map<String, dynamic>.from(item as Map)),
    ];
  }

  /// Jadwal untuk tanggal yang sedang berlaku di kota pada saat [now].
  Future<PrayerSchedule> getSchedule(String cityId, DateTime now) async {
    // Zona waktu kota baru diketahui dari provinsi di dalam respons, jadi
    // mulai dari tanggal WIB lalu ambil ulang bila di kota sudah ganti hari.
    final wibDate = formatDate(now.toUtc().add(const Duration(hours: 7)));
    final schedule = await _fetch(cityId, wibDate);
    final cityDate = schedule.cityDateAt(now);

    return cityDate == wibDate ? schedule : _fetch(cityId, cityDate);
  }

  Future<PrayerSchedule> _fetch(String cityId, String date) async {
    final data = await _api.getData<Map<String, dynamic>>(
      '/sholat/jadwal/$cityId/$date',
    );
    return PrayerSchedule.fromJson(data);
  }

  Future<City?> getSelectedCity() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_cityKey);
    if (raw == null) return null;

    try {
      return City.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      await prefs.remove(_cityKey);
      return null;
    }
  }

  Future<void> saveSelectedCity(City city) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_cityKey, jsonEncode(city.toJson()));
  }
}
