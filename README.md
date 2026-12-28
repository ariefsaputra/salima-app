# Salima

Aplikasi Flutter untuk jadwal salat dan bacaan Al-Qur'an.

| Data | Sumber |
| --- | --- |
| Daftar surah, ayat, terjemahan | [salima-web-api](https://github.com/ariefsaputra/salima-web-api) |
| Daftar kota, jadwal salat | [MyQuran API V3](https://api.myquran.com/v3) |

## Menjalankan

Butuh Flutter 3.44 atau lebih baru.

Jalankan `salima-web-api` lebih dulu (`php artisan serve`), lalu:

```bash
flutter pub get
flutter run
```

Tanpa pengaturan, aplikasi memakai `http://localhost:8000/api/v1`. Untuk alamat
lain, termasuk **semua build rilis**, isi `SALIMA_API_URL`:

```bash
flutter run --dart-define=SALIMA_API_URL=https://domain-anda/api/v1
```

Di emulator Android, komputer Anda beralamat `http://10.0.2.2:8000/api/v1`. Di
HP fisik, jalankan `php artisan serve --host=0.0.0.0` dan pakai IP komputer.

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
