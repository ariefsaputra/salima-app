import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../prayer/presentation/providers/prayer_provider.dart';
import '../../../prayer/presentation/screens/city_picker_screen.dart';
import 'prayer_time_card.dart';

class PrayerTimeSection extends ConsumerWidget {
  const PrayerTimeSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prayerAsync = ref.watch(todayPrayerScheduleProvider);

    return prayerAsync.when(
      loading: () => const Card(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Center(child: CircularProgressIndicator()),
        ),
      ),
      error: (error, stackTrace) => _buildMessage(
        title: 'Jadwal salat belum tersedia',
        description: 'Periksa koneksi internet, lalu coba kembali.',
        icon: Icons.refresh,
        action: 'Coba lagi',
        onPressed: () => ref.invalidate(todayPrayerScheduleProvider),
      ),
      data: (schedule) {
        if (schedule == null) {
          return _buildMessage(
            title: 'Pilih kota Anda',
            description: 'Waktu salat berbeda di setiap kota.',
            icon: Icons.location_on_outlined,
            action: 'Pilih kota',
            onPressed: () => CityPickerScreen.open(context),
          );
        }

        return PrayerTimeCard(
          schedule: schedule,
          clock: ref.watch(clockProvider),
          onDateChanged: () => ref.invalidate(todayPrayerScheduleProvider),
          onChangeCity: () => CityPickerScreen.open(context),
        );
      },
    );
  }

  Widget _buildMessage({
    required String title,
    required String description,
    required IconData icon,
    required String action,
    required VoidCallback onPressed,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            Text(description),
            const SizedBox(height: 12),
            TextButton.icon(
              onPressed: onPressed,
              icon: Icon(icon),
              label: Text(action),
            ),
          ],
        ),
      ),
    );
  }
}
