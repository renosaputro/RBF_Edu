<p align="center">
  <img src="assets/images/rbf_edu_logo.png" alt="Logo RBF Edu" width="180" />
</p>

<h1 align="center">RBF Edu</h1>

<p align="center">
  <strong>Raih Bintang, Fokus Belajar</strong><br/>
  Aplikasi belajar mobile offline-first untuk jenjang SD, SMP, dan SMA dengan fitur Scan OCR, AI Tutor multimodal, kuis 2 lapis terikat materi, dan isolasi data per akun.
</p>

---

## Fitur Utama

- **Materi 12 Kelas (Offline-First):** Tersedia 144 mata pelajaran bawaan (kelas 1 sampai 12), 432 bab materi, dan 4.320 soal kuis yang dapat diunduh untuk dibaca tanpa internet.
- **Mapel Kustom & Kelola Offline:** Siswa bisa menambah mata pelajaran sendiri melalui tombol `+` dan menghapus materi offline cukup dengan menggeser item ke kanan di menu Materi.
- **Scan OCR & AI Tutor Multimodal:** Foto soal dipindai dengan Google ML Kit OCR di perangkat dan dikirim ke rantai 3 model Gemini Vision (`gemini-3.5-flash-lite`, `gemini-3.6-flash`, `gemini-3.8-flash`) lengkap dengan tampilan rumus LaTeX.
- **Simpan Pembahasan dengan Filter Otomatis:** Percakapan AI dapat disimpan langsung menjadi bab materi. Pesan non-materi (sapaan biasa atau pesan error foto) otomatis tersaring.
- **Mesin Kuis Terikat Materi (2 Lapis):** Soal kuis disusun dari isi materi yang sedang dipelajari (online melalui JSON tervalidasi kata kunci `Aq >= 0,5`, atau fallback offline dengan `MaterialQuizBuilder`).
- **Isolasi Data per Akun:** Progres belajar, streak harian, materi kustom, dan daftar materi offline disimpan terpisah berdasarkan `uid` masing-masing akun.

---

## Tampilan Aplikasi

<table>
  <tr>
    <td align="center">
      <img src="docs/screenshots/s01_login.png" width="220" alt="Masuk Akun" /><br/>
      <sub><b>Masuk RBF Edu</b></sub>
    </td>
    <td align="center">
      <img src="docs/screenshots/s02_daftar.png" width="220" alt="Buat Akun" /><br/>
      <sub><b>Buat Akun & Pilih Jenjang</b></sub>
    </td>
    <td align="center">
      <img src="docs/screenshots/s03_beranda.png" width="220" alt="Beranda" /><br/>
      <sub><b>Beranda & Navigasi</b></sub>
    </td>
  </tr>
  <tr>
    <td align="center">
      <img src="docs/screenshots/s04_materi.png" width="220" alt="Katalog Materi" /><br/>
      <sub><b>Katalog Materi & Filter</b></sub>
    </td>
    <td align="center">
      <img src="docs/screenshots/s05_detail_mapel.png" width="220" alt="Detail Mata Pelajaran" /><br/>
      <sub><b>Detail Mapel & Unduh Offline</b></sub>
    </td>
    <td align="center">
      <img src="docs/screenshots/s06_ai_home.png" width="220" alt="AI Tutor & Scan OCR" /><br/>
      <sub><b>AI Tutor & Scan OCR</b></sub>
    </td>
  </tr>
  <tr>
    <td align="center">
      <img src="docs/screenshots/s07_ai_chat.png" width="220" alt="Jawaban AI Tutor" /><br/>
      <sub><b>Pembahasan Rumus & Simpan</b></sub>
    </td>
    <td align="center">
      <img src="docs/screenshots/s08_progress.png" width="220" alt="Progress Belajar" /><br/>
      <sub><b>Pelacakan Progres 7 Hari</b></sub>
    </td>
    <td align="center">
      <img src="docs/screenshots/s09_profil.png" width="220" alt="Profil Siswa" /><br/>
      <sub><b>Profil & Mode Gelap</b></sub>
    </td>
  </tr>
</table>

---

## Teknologi yang Digunakan

- **Frontend Mobile:** Flutter, Dart, Riverpod, GoRouter, `flutter_math_fork`, Google ML Kit Text Recognition, Image Cropper
- **Penyimpanan & Backend:** SharedPreferences (offline lokal per `uid`), Node.js + Express + MySQL REST API (9 tabel), Firebase Auth & Firestore
- **Layanan AI:** Cloudflare Worker + Gemini Vision 3-model fallback

---

## Unduh & Pasang APK (Android)

File APK rilis yang siap dipasang di perangkat Android tersedia langsung di repository:

- **Unduh APK:** [RBF_Edu.apk](release/RBF_Edu.apk) (Android Universal Release)

**Cara pemasangan di HP Android:**
1. Unduh file `RBF_Edu.apk` dari tautan di atas (klik **View raw** / **Download** di GitHub).
2. Buka file APK yang sudah terunduh, lalu izinkan pemasangan dari sumber tidak dikenal (*Install unknown apps*) jika diminta.
3. Setelah terpasang, buka aplikasi dan langsung masuk menggunakan **Akun Uji (Demo)** di bawah atau daftar akun baru.

---

## Akun Uji (Demo)

Aplikasi menyediakan akun demo bawaan yang langsung bisa digunakan untuk login tanpa mendaftar (berfungsi baik saat online maupun offline):

| Field | Nilai |
| --- | --- |
| **Email** | `demo@rbfedu.id` |
| **Kata Sandi** | `demo1234` |
| **Jenjang Default** | SMA · Kelas 11 |

---

## Cara Menjalankan Aplikasi

### 1. Prasyarat
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (Dart `^3.14.0`)
- [Node.js](https://nodejs.org/) (v18 atau lebih baru)
- MySQL / Laragon / XAMPP (opsional, untuk sinkronisasi database lokal)
- Emulator Android atau HP Android dengan **USB Debugging** aktif

### 2. Clone & Instal Dependensi
```bash
git clone https://github.com/renosaputro/RBF_Edu.git
cd RBF_Edu

# Instal paket Flutter
flutter pub get

# Instal paket backend MySQL API
cd backend/mysql-api
npm install
cd ../..
```

### 3. Siapkan Database MySQL (Opsional)
1. Nyalakan layanan MySQL (misalnya melalui XAMPP atau Laragon).
2. Buat database sesuai konfigurasi di `backend/mysql-api/.env` (salin dari `.env.example` jika tersedia) lalu jalankan skrip SQL di `backend/mysql-api/`.

### 4. Jalankan Aplikasi (Satu Perintah)
Project ini sudah dilengkapi launcher `scripts/run_all.js` agar backend MySQL API, `adb reverse`, dan Flutter berjalan bersamaan:

```bash
# Jalankan otomatis (deteksi perangkat aktif)
npm run dev

# Jalankan di HP Android lewat kabel USB
npm run usb

# Jalankan di Android Emulator
npm run emu

# Build file APK rilis/debug
npm run build:apk
```

Jika hanya ingin menjalankan backend MySQL API secara terpisah:
```bash
npm run api
```

### 5. Pengujian
```bash
flutter analyze --no-fatal-infos
flutter test
```

---

## Tim Pengembang

**Program Studi Informatika, Fakultas Teknik dan Ilmu Komputer**  
**Universitas Teknokrat Indonesia**

- Reno Saputro
- Farel Adyrangga
- M Bintang Ramadhan
