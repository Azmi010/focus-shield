# Focus Shield 🛡️

Focus Shield adalah aplikasi mobile berbasis Flutter yang dirancang untuk mengelola dan membatasi waktu penggunaan perangkat (*screen time*). Jika durasi penggunaan harian pengguna telah melampaui batas yang ditentukan, aplikasi secara otomatis akan memblokir penuh layar ponsel hingga hari berikutnya (atau dibuka dengan PIN bypass darurat).

## 🚀 Fitur Utama

- **Foreground Screen Time Service**: Layanan latar belakang native (Android Kotlin Service) yang tangguh untuk menghitung screen time secara real-time.
- **Full-Screen Blocker Overlay**: Memblokir penuh navigasi HP ketika batas harian tercapai menggunakan jendela overlay (`SYSTEM_ALERT_WINDOW`).
- **Emergency Bypass & Grace Time**: Penambahan waktu tambahan (+15 menit) atau unlock penuh hari ini menggunakan otentikasi PIN yang aman.
- **Auto-Start on Boot**: Menggunakan `BootReceiver` untuk mendeteksi mulai ulang perangkat dan mengaktifkan kembali layanan pemblokir secara otomatis.
- **Premium UI Dashboard**: Visual antarmuka gelap modern (*dark mode*) yang dilengkapi radial progress gauge dinamis dan kontrol limit harian.
- **Automated CI/CD Release**: Build APK otomatis dan rilis langsung ke tab **Releases** repositori GitHub Anda menggunakan GitHub Actions.

## 🛠️ Tech Stack

- **Framework**: Flutter 3.10.x & Dart
- **Native Implementation**: Kotlin (Android Foreground Service, WindowManager Overlays, BroadcastReceivers)
- **Dependency Injection & Routing**: Flutter Modular
- **State Management (development)**: BLoC & flutter_bloc
- **Local Storage**: Hive & SharedPreferences
- **Code Generation (development)**: Freezed & JSON Serializable

## 📂 Struktur Project Utama

```
lib/
├── app/
│   ├── controller/          # Global app controller (AppControllerBloc)
│   ├── modules/
│   │   └── home/            # Modul utama aplikasi
│   │       └── presentation/
│   │           └── pages/
│   │               └── home_page.dart  # Halaman Dashboard Focus Shield
│   ├── pages/               # Halaman bersama (Splash Screen, dll.)
│   ├── app_module.dart      # Konfigurasi DI & routing Modular
│   └── app_widget.dart      # Inisialisasi MaterialApp
├── services/
│   └── screentime_service.dart # Dart interface ke Android Native MethodChannel
├── theme/                   # Tema warna premium gelap & terang
└── main.dart                # Entry point aplikasi
```

## ⚙️ Cara Menjalankan Project Secara Lokal

1. **Clone Repositori**:
   ```bash
   git clone https://github.com/USERNAME/focus_shield.git
   cd focus_shield
   ```

2. **Siapkan Environment (opsional)**:
   Salin berkas `.env.example` menjadi `.env` (atau jalankan perintah copy).
   ```bash
   cp .env.example .env
   ```

3. **Unduh Dependencies**:
   ```bash
   flutter pub get
   ```

4. **Jalankan Code Generation (opsional)** (jika ada perubahan model/state):
   ```bash
   dart run build_runner build --delete-conflicting-outputs
   ```

5. **Jalankan Aplikasi** (Android):
   Pastikan emulator Android berjalan atau perangkat HP fisik terhubung melalui USB debugging.
   ```bash
   flutter run
   ```

## 📦 Menguji Fitur Pemblokir Layar (Simulasi 10 Detik)

Untuk mempermudah pengujian tanpa perlu menunggu berjam-jam:
1. Buka aplikasi **Focus Shield**.
2. Berikan izin **Akses Penggunaan** dan **Tampil di atas aplikasi lain (Overlay)** melalui tombol yang disediakan di halaman utama.
3. Scroll ke bagian bawah ke bagian **"Pusat Simulasi & Developer"**.
4. Klik tombol **"Simulasi 10 Detik"**.
5. Layar HP akan terhitung memiliki 50 detik penggunaan dengan batas 1 menit. Setelah sisa 10 detik habis, layar kunci overlay akan muncul menghalangi seluruh layar ponsel Anda.
6. Masukkan PIN bawaan `1234` dan pilih **"+15 Menit"** atau **"Buka Penuh"** untuk menutup layar blokir.

## 🛡️ Lisensi

Project ini dilisensikan di bawah **ISC License**.
