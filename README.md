# Groceria — Aplikasi Mobile

Aplikasi Flutter untuk **Sistem Informasi Warung Kelontong Groceria**. Ini adalah frontend mobile dari REST API PHP/MySQL yang ada di proyek web (`C:\htdocs\Final-Project-PBW`, disajikan Laragon dari `C:\laragon\www\groceria`).

> Catatan untuk agen/session baru: baca `AGENTS.md` dulu — berisi kontrak API, jebakan jaringan, dan keputusan arsitektur yang tidak terlihat dari nama file.

## Fitur

- **Autentikasi**: login (username/email), role `admin`/`kasir`, logout, lupa password via OTP email.
- **Kelola pengguna** (admin): lihat, tambah (`register`), edit email/username/role, hapus user.
- **Barang** (admin): list + cari, tambah/edit/hapus, stok & harga beli/jual.
- **Pembelian supplier** (admin): pilih supplier + item, `qty × harga_beli` dihitung otomatis, stok bertambah di backend, detail pembelian.
- **Kasir**: cari barang, keranjang, pelanggan opsional + tukar poin, bayar → kembalian otomatis, **struk layar & PDF** (80mm thermal).
- **Riwayat transaksi**: kasir hanya melihat transaksinya sendiri, admin melihat semua (ditegakkan di backend). Tap transaksi → cetak ulang struk.
- **Laporan penjualan** (admin): filter rentang tanggal, ringkasan pendapatan/keuntungan/transaksi/item, grafik batang harian, produk terlaris.
- **Pengaturan server**: base URL bisa diubah dari HP saat runtime (tanpa rebuild APK).

## Arsitektur singkat

```
Flutter (lib/)
  └─ ApiClient (Dio) ── Bearer + X-API-TOKEN ──▶ REST API PHP (api/)
                                                   └─ MySQL warung_kelontong
```

- `lib/core/` — `api_client.dart`, `api_exception.dart`, `app_config.dart`, `token_storage.dart`, `router.dart`.
- `lib/features/` — `auth/`, `user/`, `barang/`, `pembelian/`, `kasir/`, `laporan/`, `settings/`, `home/`.
- `lib/models/` — model Dart tangan (tanpa codegen): `user`, `barang`, `supplier`, `pelanggan`, `transaksi`, `pembelian`, `laporan`.
- `lib/shared/currency.dart` — format Rupiah ala `number_format` PHP, tanggal, nomor `TRC-xxxxx`.
- `test/` — unit test parser model & formatter.

Stack: Dio, go_router, flutter_secure_storage, shared_preferences, intl, pdf, path_provider, share_plus, open_filex.

## Prasyarat

- Flutter **3.47.6** / Dart **3.13.5** (stable).
- JDK **17+** — di mesin ini: `C:\Program Files\Android\Android Studio\jbr` (shell tidak punya `JAVA_HOME`, set manual untuk build Android).
- **Laragon** aktif (Apache + MySQL) untuk backend.
- **cloudflared** untuk akses dari HP (lihat catatan jaringan di bawah).

## Menjalankan backend

1. Aktifkan Laragon (Apache + MySQL).
2. Pastikan database `warung_kelontong` ada. Jika belum, buka sekali `http://localhost/groceria/api/setup.php`, lalu **hapus file `setup.php`**.
3. Konfigurasi DB: `C:\laragon\www\groceria\config\koneksi.php` (atau `api/config/koneksi.php`).
4. Akun uji dari seed SQL:
   - Admin: `admin2` / `admin123`
   - Kasir: `kasir2` / `kasir123`
5. Pastikan API merespons: `POST /groceria/api/auth/login.php` dengan body JSON `{"username":"admin2","password":"admin123"}`.

## Menjalankan aplikasi

```bash
flutter pub get
flutter run -d <device>
```

Contoh: `flutter run -d chrome` (web) atau `flutter run -d VK8H5XKVQSZ99DYP` (HP fisik yang terhubung via USB).

Set JBR untuk build Android bila `JAVA_HOME` kosong:

```powershell
$env:JAVA_HOME = 'C:\Program Files\Android\Android Studio\jbr'
$env:PATH = "$env:JAVA_HOME\bin;$env:PATH"
flutter run -d <device>
```

## Mencoba aplikasi (untuk teman / instalasi mandiri)

Aplikasi ini **tidak menyimpan backend** — teman perlu menyiapkan API PHP sendiri atau memakai tunnel dari komputer yang menjalankan backend. Cara mandiri (disarankan):

### 1. Siapkan backend PHP

```bash
git clone https://github.com/razannabilWebDev/Final-Project-PBW.git
cd Final-Project-PBW
composer install
```

- Install **Laragon** (Apache + MySQL) dan aktifkan.
- Letakkan folder proyek di `C:\laragon\www\groceria` (sesuaikan virtual host bila perlu).
- Import `database/warung_kelontong.sql` ke MySQL (database `warung_kelontong`).
- Sesuaikan koneksi di `config/koneksi.php`.
- Buka sekali `http://localhost/groceria/api/setup.php`, lalu **hapus file `setup.php`**.
- Akun yang tersedia dari seed: admin `admin2/admin123`, kasir `kasir2/kasir123`.
  Akun kasir tambahan untuk uji: `teman_kasir/teman123` (dibuat via `POST /api/auth/register.php`).

### 2. Buka akses dari HP (karena Apache tidak bisa diakses via localhost di HP)

Jalankan tunnel (tanpa akun Cloudflare):

```powershell
& 'C:\cloudflared\cloudflared.exe' tunnel --url http://localhost:80
```

Salin URL `https://xxxx.trycloudflare.com` yang muncul. Tunnel harus tetap berjalan selama mencoba.

### 3. Jalankan Flutter & isi base URL

```bash
git clone <repo-flutter-ini>
cd groceria
flutter pub get
flutter run -d <device>
```

Di aplikasi: buka **Atur alamat server** (dari halaman login atau beranda), masukkan:

```
https://xxxx.trycloudflare.com/groceria/api
```

Lalu login. Catatan:
- URL quick tunnel **berubah setiap dijalankan ulang** → update lagi di halaman Pengaturan Server.
- Jangan pakai `localhost` di HP fisik; emulator Android bisa pakai `http://10.0.2.2/groceria/api`.
- **Satu token aktif per user** — login di perangkat lain akan menggugurkan sesi lama. Gunakan akun berbeda jika mencoba bareng.
- Android/iOS memblokir HTTP cleartext → gunakan HTTPS tunnel.

## Base URL & jaringan (penting di mesin ini)

Wi-Fi di sini mengaktifkan **client isolation**: HP tidak bisa menghubungi IP LAN komputer meski SSID sama. Jadi `http://192.168.1.27/groceria/api` **tidak bisa** dipakai dari HP fisik.

Solusi: **Cloudflare quick tunnel** (tanpa akun).

```powershell
& 'C:\cloudflared\cloudflared.exe' tunnel --url http://localhost:80
```

Output berisi URL seperti `https://xxxx.trycloudflare.com`. Buka aplikasi → halaman Login → **Atur alamat server**, masukkan:

```
https://xxxx.trycloudflare.com/groceria/api
```

Catatan:
- URL quick tunnel **berubah setiap kali dijalankan ulang** → cukup update di halaman Pengaturan Server, tidak perlu rebuild.
- Tunnel harus tetap berjalan selama pengujian.
- Untuk emulator Android, alternatif: `http://10.0.2.2/groceria/api`.
- Jangan pakai `localhost` di HP fisik.
- Android/iOS memblokir HTTP cleartext; gunakan HTTPS (tunnel) atau aktifkan `usesCleartextTraffic` hanya untuk dev.

## Perintah developer

```bash
flutter analyze          # lint/analyze (harus bersih)
flutter test             # unit test
flutter build apk --debug
dart format .
```

`analysis_options.yaml` hanya memakai `package:flutter_lints/flutter.yaml`, tanpa aturan kustom.

## Catatan teknis yang mudah terlewat

- API membalas envelope `{status, message, data}`. `ApiClient` membuka `data` dan melempar `ApiException` untuk error.
- Apache di mesin ini membuang header `Authorization` untuk PHP → `ApiClient` mengirim **dua header**: `Authorization: Bearer <token>` dan `X-API-TOKEN: <token>`.
- Beberapa endpoint (`pembelian.php`, `transaksi.php`, `user.php`) mengembalikan angka sebagai **string** dari mysqli → model memakai helper `_asInt()`.
- Dua salinan proyek PHP: `htdocs` (referensi awal) dan `laragon/www` (yang dipakai server). Perbaikan backend diterapkan di **keduanya**.
- `android/gradle.properties` berisi `kotlin.incremental=false` (mengatasi gagal build Kotlin di mesin ini) — jangan dihapus tanpa menguji ulang build.
- Navigasi: `context.push()` untuk masuk ke halaman fitur agar tombol back HP kembali ke dashboard; `context.go()` hanya setelah login/logout.
- `ErrorWidget.builder` di `main.dart` menampilkan exception sebagai teks merah agar tidak terjadi layar putih.

Detail lengkap ada di `AGENTS.md`.
