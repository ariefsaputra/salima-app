import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_client.dart';
import '../../data/models/surah.dart';
import '../../data/models/surah_page.dart';
import '../../data/repositories/quran_repository.dart';

final quranRepositoryProvider = Provider<QuranRepository>((ref) {
  return QuranRepository(ref.watch(apiClientProvider));
});

final surahListProvider = FutureProvider<List<Surah>>((ref) {
  return ref.watch(quranRepositoryProvider).getSurahs();
});

typedef AyahPage = ({int surahNumber, int page});

final ayahPageProvider = FutureProvider.autoDispose.family<SurahPage, AyahPage>(
  (ref, key) {
    return ref
        .watch(quranRepositoryProvider)
        .getAyahs(key.surahNumber, key.page);
  },
);
