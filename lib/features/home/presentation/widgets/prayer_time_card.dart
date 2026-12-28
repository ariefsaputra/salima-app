import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../prayer/data/models/prayer_schedule.dart';

class PrayerTimeCard extends StatefulWidget {
  final PrayerSchedule schedule;
  final DateTime Function() clock;

  /// Dipanggil sekali saat tanggal di kota sudah melewati tanggal jadwal,
  /// termasuk ketika aplikasi dibuka kembali keesokan harinya.
  final VoidCallback onDateChanged;
  final VoidCallback onChangeCity;

  const PrayerTimeCard({
    super.key,
    required this.schedule,
    required this.onDateChanged,
    required this.onChangeCity,
    this.clock = DateTime.now,
  });

  @override
  State<PrayerTimeCard> createState() => _PrayerTimeCardState();
}

class _PrayerTimeCardState extends State<PrayerTimeCard> {
  Timer? _timer;
  late DateTime _now = widget.clock();
  PrayerSchedule? _expiredSchedule;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    setState(() => _now = widget.clock());

    final schedule = widget.schedule;
    if (schedule.cityDateAt(_now) != schedule.date &&
        !identical(_expiredSchedule, schedule)) {
      _expiredSchedule = schedule;
      widget.onDateChanged();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _formatCountdown(Duration? remaining) {
    if (remaining == null) return '--:--:--';

    String pad(int value) => value.toString().padLeft(2, '0');
    return [
      pad(remaining.inHours),
      pad(remaining.inMinutes.remainder(60)),
      pad(remaining.inSeconds.remainder(60)),
    ].join(':');
  }

  @override
  Widget build(BuildContext context) {
    final schedule = widget.schedule;
    final next = schedule.nextPrayerAt(_now);
    final nextPrayer = next?.entry;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.forestGreen,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: AppColors.forestGreen.withValues(alpha: 0.12),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Card header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'WAKTU SALAT BERIKUTNYA',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: AppColors.softGold,
                  letterSpacing: 1.1,
                ),
              ),
              const Icon(
                Icons.mosque_outlined,
                color: AppColors.softGold,
                size: 22,
              ),
            ],
          ),

          const SizedBox(height: 10),

          InkWell(
            onTap: widget.onChangeCity,
            child: Row(
              children: [
                const Icon(
                  Icons.location_on_outlined,
                  color: Colors.white,
                  size: 16,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    schedule.city,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          // Next prayer and countdown
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      nextPrayer?.name ?? 'Belum tersedia',
                      style: const TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 25,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'Pukul ${nextPrayer?.time ?? '--:--'} '
                      '${schedule.timeZoneLabel}',
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12,
                        color: AppColors.sage,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 8),

              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    _formatCountdown(next?.remaining),
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    'Menuju waktu salat',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 10,
                      color: AppColors.sage,
                    ),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 22),

          // Schedule divider
          Container(height: 1, color: Colors.white.withValues(alpha: 0.15)),

          const SizedBox(height: 18),

          // Five prayer schedules
          Row(
            children: schedule.prayers.map((prayer) {
              final isNext = nextPrayer?.name == prayer.name;

              return Expanded(
                child: Column(
                  children: [
                    Text(
                      prayer.name,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 10,
                        fontWeight: isNext ? FontWeight.w700 : FontWeight.w400,
                        color: isNext ? AppColors.softGold : Colors.white,
                      ),
                    ),

                    const SizedBox(height: 7),

                    Text(
                      prayer.time ?? '--:--',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: isNext ? AppColors.softGold : AppColors.sage,
                      ),
                    ),

                    const SizedBox(height: 8),

                    AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      width: isNext ? 20 : 4,
                      height: 3,
                      decoration: BoxDecoration(
                        color: isNext ? AppColors.softGold : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
