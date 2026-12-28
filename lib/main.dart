import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/theme/app_theme.dart';
import 'features/splash/splash_screen.dart';

void main() {
  runApp(
    ProviderScope(
      // Riverpod mencoba ulang otomatis hingga 10 kali dan menahan pesan error
      // selama itu. Semua layar sudah punya tombol "Coba lagi".
      retry: (retryCount, error) => null,
      child: const SalimaApp(),
    ),
  );
}

class SalimaApp extends StatelessWidget {
  const SalimaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const SplashScreen(),
    );
  }
}
