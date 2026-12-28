import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../data/models/quran_ayah.dart';
import '../../data/models/surah_page.dart';
import '../../data/repositories/quran_repository.dart';
import '../providers/last_read_provider.dart';
import '../providers/quran_provider.dart';

class SurahDetailScreen extends ConsumerStatefulWidget {
  final int surahNumber;
  final String surahName;

  /// Ayat yang langsung dituju saat layar dibuka.
  final int initialAyah;

  const SurahDetailScreen({
    super.key,
    required this.surahNumber,
    required this.surahName,
    this.initialAyah = 1,
  });

  @override
  ConsumerState<SurahDetailScreen> createState() => _SurahDetailScreenState();
}

class _SurahDetailScreenState extends ConsumerState<SurahDetailScreen> {
  final GlobalKey _initialAyahKey = GlobalKey();

  late int _page = (widget.initialAyah - 1) ~/ QuranRepository.ayahsPerPage + 1;
  late bool _needsInitialScroll = widget.initialAyah > 1;

  AyahPage get _pageKey => (surahNumber: widget.surahNumber, page: _page);

  void _scrollToInitialAyah() {
    if (!_needsInitialScroll) return;
    _needsInitialScroll = false;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = _initialAyahKey.currentContext;
      if (target != null) Scrollable.ensureVisible(target);
    });
  }

  Future<void> _markLastRead(QuranAyah ayah) async {
    final messenger = ScaffoldMessenger.of(context);

    await ref
        .read(lastReadProvider.notifier)
        .save(
          surahNumber: widget.surahNumber,
          ayahNumber: ayah.number,
          surahName: widget.surahName,
        );

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('Ayat ${ayah.number} ditandai terakhir dibaca')),
      );
  }

  @override
  Widget build(BuildContext context) {
    final pageAsync = ref.watch(ayahPageProvider(_pageKey));

    return Scaffold(
      appBar: AppBar(title: Text(widget.surahName)),
      body: pageAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Ayat belum dapat dimuat.'),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () => ref.invalidate(ayahPageProvider(_pageKey)),
                icon: const Icon(Icons.refresh),
                label: const Text('Coba lagi'),
              ),
            ],
          ),
        ),
        data: (page) {
          _scrollToInitialAyah();
          return _buildPage(page);
        },
      ),
    );
  }

  Widget _buildPage(SurahPage page) {
    final lastRead = ref.watch(lastReadProvider).value;
    final lastReadAyah = lastRead?.surahNumber == widget.surahNumber
        ? lastRead?.ayahNumber
        : null;
    final pageCount = (page.numberOfAyahs / QuranRepository.ayahsPerPage)
        .ceil();

    // Column, bukan ListView: semua ayat harus sudah ter-layout agar bisa
    // langsung digulir ke ayat terakhir dibaca. Jumlahnya paling banyak 20.
    return SingleChildScrollView(
      key: ValueKey(_page),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: Column(
        children: [
          for (final ayah in page.ayahs)
            _AyahTile(
              key: ayah.number == widget.initialAyah ? _initialAyahKey : null,
              ayah: ayah,
              isLastRead: ayah.number == lastReadAyah,
              onMark: () => _markLastRead(ayah),
            ),
          if (pageCount > 1) ...[
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(
                  onPressed: _page > 1 ? () => setState(() => _page--) : null,
                  child: const Text('Sebelumnya'),
                ),
                Text('$_page / $pageCount'),
                TextButton(
                  onPressed: _page < pageCount
                      ? () => setState(() => _page++)
                      : null,
                  child: const Text('Berikutnya'),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _AyahTile extends StatelessWidget {
  final QuranAyah ayah;
  final bool isLastRead;
  final VoidCallback onMark;

  const _AyahTile({
    super.key,
    required this.ayah,
    required this.isLastRead,
    required this.onMark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Ayat ${ayah.number}',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.forestGreen,
                ),
              ),
              IconButton(
                tooltip: 'Tandai terakhir dibaca',
                onPressed: onMark,
                icon: Icon(
                  isLastRead
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                  color: AppColors.forestGreen,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            ayah.arabic,
            textDirection: TextDirection.rtl,
            style: const TextStyle(
              fontFamily: AppTypography.arabicFont,
              fontSize: 26,
              height: 2,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            ayah.translation,
            style: const TextStyle(
              fontSize: 14,
              height: 1.6,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
