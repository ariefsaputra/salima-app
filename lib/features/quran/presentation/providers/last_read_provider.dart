import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/last_read.dart';
import '../../data/repositories/last_read_repository.dart';

final lastReadRepositoryProvider = Provider<LastReadRepository>((ref) {
  return LastReadRepository();
});

final lastReadProvider = AsyncNotifierProvider<LastReadNotifier, LastRead?>(
  LastReadNotifier.new,
);

class LastReadNotifier extends AsyncNotifier<LastRead?> {
  @override
  Future<LastRead?> build() =>
      ref.watch(lastReadRepositoryProvider).getLastRead();

  Future<void> save({
    required int surahNumber,
    required int ayahNumber,
    required String surahName,
  }) async {
    final lastRead = LastRead(
      surahNumber: surahNumber,
      ayahNumber: ayahNumber,
      surahName: surahName,
      updatedAt: DateTime.now(),
    );

    await ref.read(lastReadRepositoryProvider).saveLastRead(lastRead);
    state = AsyncData(lastRead);
  }
}
