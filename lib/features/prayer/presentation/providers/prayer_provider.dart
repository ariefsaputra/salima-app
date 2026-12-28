import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_client.dart';
import '../../data/models/city.dart';
import '../../data/models/prayer_schedule.dart';
import '../../data/repositories/prayer_repository.dart';

/// Sumber waktu sekarang; di-override pada test.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

final prayerRepositoryProvider = Provider<PrayerRepository>((ref) {
  return PrayerRepository(ref.watch(myQuranApiProvider));
});

final cityListProvider = FutureProvider<List<City>>((ref) {
  return ref.watch(prayerRepositoryProvider).getCities();
});

final selectedCityProvider = AsyncNotifierProvider<SelectedCityNotifier, City?>(
  SelectedCityNotifier.new,
);

class SelectedCityNotifier extends AsyncNotifier<City?> {
  @override
  Future<City?> build() =>
      ref.watch(prayerRepositoryProvider).getSelectedCity();

  Future<void> select(City city) async {
    await ref.read(prayerRepositoryProvider).saveSelectedCity(city);
    state = AsyncData(city);
  }
}

/// Null berarti pengguna belum memilih kota.
final todayPrayerScheduleProvider = FutureProvider<PrayerSchedule?>((
  ref,
) async {
  final repository = ref.watch(prayerRepositoryProvider);
  final clock = ref.watch(clockProvider);
  final city = await ref.watch(selectedCityProvider.future);

  return city == null ? null : repository.getSchedule(city.id, clock());
});
