import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../data/models/city.dart';
import '../providers/prayer_provider.dart';

class CityPickerScreen extends ConsumerStatefulWidget {
  const CityPickerScreen({super.key});

  static Future<void> open(BuildContext context) {
    return Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const CityPickerScreen()));
  }

  @override
  ConsumerState<CityPickerScreen> createState() => _CityPickerScreenState();
}

class _CityPickerScreenState extends ConsumerState<CityPickerScreen> {
  String _query = '';

  Future<void> _select(City city) async {
    await ref.read(selectedCityProvider.notifier).select(city);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final citiesAsync = ref.watch(cityListProvider);
    final selectedId = ref.watch(selectedCityProvider).value?.id;

    return Scaffold(
      appBar: AppBar(title: const Text('Pilih Kota')),
      body: citiesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Daftar kota belum dapat dimuat.'),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () => ref.invalidate(cityListProvider),
                icon: const Icon(Icons.refresh),
                label: const Text('Coba lagi'),
              ),
            ],
          ),
        ),
        data: (cities) {
          final query = _query.trim().toUpperCase();
          final filtered = cities
              .where((city) => city.name.toUpperCase().contains(query))
              .toList();

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                child: TextField(
                  onChanged: (value) => setState(() => _query = value),
                  decoration: const InputDecoration(
                    hintText: 'Cari kota atau kabupaten...',
                    prefixIcon: Icon(Icons.search_rounded),
                  ),
                ),
              ),
              Expanded(
                child: filtered.isEmpty
                    ? const Center(child: Text('Kota tidak ditemukan'))
                    : ListView.builder(
                        itemCount: filtered.length,
                        itemBuilder: (context, index) {
                          final city = filtered[index];

                          return ListTile(
                            title: Text(city.name),
                            trailing: city.id == selectedId
                                ? const Icon(
                                    Icons.check_rounded,
                                    color: AppColors.forestGreen,
                                  )
                                : null,
                            onTap: () => _select(city),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
