# Salima

Aplikasi Flutter untuk jadwal salat dan bacaan Al-Qur'an. Data berasal dari
[MyQuran API V3](https://api.myquran.com/v3).

## Menjalankan

Butuh Flutter 3.44 atau lebih baru.

```bash
flutter pub get
flutter run
```

## Pemeriksaan

```bash
flutter analyze
flutter test
```

## Struktur

- `lib/core`: tema dan klien API (`ApiClient`), dipakai semua fitur.
- `lib/features/prayer`: pilihan kota dan jadwal salat.
- `lib/features/quran`: daftar surah, bacaan ayat, dan penanda terakhir dibaca.
- `lib/features/home`, `lib/features/splash`: beranda dan layar pembuka.

`QcfTestScreen` dan `QcfMushafLine` adalah percobaan tampilan mushaf. Keduanya
belum dipakai aplikasi dan baru mendukung font halaman 1.

## Rilis Android

Buat `android/key.properties` (sudah diabaikan git):

```properties
storeFile=/path/ke/keystore.jks
storePassword=...
keyAlias=...
keyPassword=...
```

Tanpa berkas ini, build rilis memakai debug key dan tidak bisa diunggah ke Play
Store.
