# UAS-PBM: SleepCycle Buddy

Aplikasi Flutter untuk mencatat tidur dan melihat polanya selama seminggu.

| Home | Log | Insights | Relax |
|---|---|---|---|
| ![Halaman Home](docs/home.png) | ![Halaman Log](docs/log.png) | ![Halaman Insights](docs/insights.png) | ![Halaman Relax](docs/relax.png) |

Data pada gambar adalah data contoh.

## Fitur

- **Home:** tidur terakhir, grafik jam tidur sampai jam bangun selama 7 hari, dan pelacakan tidur yang tetap berjalan walau aplikasi ditutup.
- **Log:** catat jam tidur, kualitas tidur, kafein, olahraga, dan waktu layar.
- **Insights:** skor tidur dan saran berdasarkan catatan 7 hari terakhir.
- **Relax:** suara hujan dan ombak, serta penghitung jam tidur berdasarkan siklus 90 menit.

## Menjalankan

Butuh [Flutter](https://docs.flutter.dev/get-started/install). Proyek ini diuji dengan Flutter 3.50.1.

```bash
git clone https://github.com/rynhdsmdr/sleep-cycle-buddy.git
cd sleep-cycle-buddy
flutter pub get
flutter run
```

Menjalankan test:

```bash
flutter test
```

Membuat APK:

```bash
flutter build apk
```

Jika build APK ditolak karena versi Gradle, tambahkan `--android-skip-build-dependency-validation`.

## Struktur kode

```
lib/
  core/       warna dan tema
  models/     catatan tidur, pengguna, insight, suara
  providers/  state aplikasi dan penyimpanan
  views/      halaman, satu folder per fitur
```

State dikelola dengan `provider`, grafik dengan `fl_chart`, dan suara dengan `audioplayers`.

## Keterbatasan

- Data hanya disimpan di perangkat dengan `shared_preferences`, tanpa server.
- Password disimpan sebagai teks biasa, jadi jangan pakai password asli.
- Semua akun di satu perangkat melihat catatan tidur yang sama.
- Aplikasi tidak membunyikan alarm.

## Lisensi font

Font Figtree memakai [SIL Open Font License](assets/fonts/OFL.txt).
