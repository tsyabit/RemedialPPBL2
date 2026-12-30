# JobFinder Mobile

Aplikasi Flutter untuk asesmen PPBL Kabupaten Bandung. Proyek menggunakan ChangeNotifier dan SharedPreferencesAsync. Nama proyek memakai akhiran nim karena NIM belum tersedia.

## Jalankan di Android

Siapkan Flutter, Android SDK, perangkat Android, serta alamat REST API pada Wi-Fi lokal dosen. Ganti IP contoh dengan alamat yang diberikan. Android emulator dapat memakai 10.0.2.2 jika API dijalankan di komputer host. Buka /api/lowongan dari perangkat untuk memastikan server dapat dijangkau.

    flutter pub get
    flutter devices
    flutter run -d ID_PERANGKAT --dart-define=API_BASE_URL=http://192.168.1.15:8000/api
    flutter build apk --release --dart-define=API_BASE_URL=http://192.168.1.15:8000/api

APK berada di build/app/outputs/flutter-apk/app-release.apk. Proyek menyertakan konfigurasi build release dengan kunci debug bawaan Flutter untuk demonstrasi lokal.

## Mode asesmen offline

Siapkan paket dan lakukan build Android pertama sebelum tahap offline. Setelah masuk tahap offline, tambahkan --no-pub pada flutter run dengan konfigurasi API yang sama. Untuk pengujian web, gunakan flutter run -d chrome --no-pub --no-web-resources-cdn dan pastikan API mengizinkan origin dari browser melalui CORS. Wi-Fi lokal dapat menjangkau REST API walaupun koneksi internet publik tidak tersedia.

Registrasikan akun pelamar melalui aplikasi. Gunakan akun admin dari dosen. Untuk memeriksa cache, login dan sinkronkan data dahulu, lalu putuskan akses jaringan. Buka kembali aplikasi, verifikasi data terakhir, dan sambungkan jaringan untuk melihat pembaruan. Pengujian 403 untuk lamaran lintas pemilik dilakukan dengan izin dosen menggunakan dua akun uji dan ID lamaran uji. Antarmuka pelamar hanya menampilkan lamaran milik akun aktif.
