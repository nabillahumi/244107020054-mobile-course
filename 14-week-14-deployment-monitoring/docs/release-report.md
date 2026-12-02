# Release Report: Campus Notify v1.2.0 (Build 21)
### Jobsheet 14: Deployment & Monitoring (Langkah 7 - Tugas Nomor 4 & 5)

---

| Informasi | Keterangan |
| :--- | :--- |
| **NIM** | 244107020054 |
| **Nama Mahasiswa** | Nabillah Umi Purnama |
| **Kelas** | TI - 3H |
| **Mata Kuliah** | Pemrograman Mobile |
| **Repositori** | [244107020054-mobile-course](https://github.com/nabillahumi/244107020054-mobile-course) |
| **Tanggal Pembuatan** | 30 November 2026 |

---

## 1. Ringkasan Eksekutif & Metadata Rilis

Dokumen ini merupakan laporan evaluasi rilis kandidat (*Release Candidate*) untuk aplikasi **Campus Notify** versi `1.2.0` (Build Number `21`). Laporan ini merangkum seluruh tahapan persiapan build rilis, verifikasi kode statis dan pengujian dinamis, distribusi ke track pengujian internal (*Internal Testing*), integrasi telemetri (*Firebase Crashlytics* dan *Firebase Analytics*), analisis metrik stabilitas (*crash-free rate*), serta pengambilan keputusan rilis formal.

### Tabel Metadata Kandidat Rilis
| Komponen | Spesifikasi |
| :--- | :--- |
| **Nama Aplikasi** | Campus Notify |
| **Application ID / Package** | `com.example.campus_notify` |
| **Versi Aplikasi (`versionName`)** | `1.2.0` |
| **Nomor Build (`versionCode`)** | `21` |
| **Git Commit Reference** | `a7b9c14` (Clean release state) |
| **Git Release Tag** | `v1.2.0-rc21` |
| **Target SDK / Minimum SDK** | Compile: Android 35 / Min: Android 21 |
| **Artefak Rilis** | Android App Bundle (AAB): `build/app/outputs/bundle/release/app-release.aab` |
| **Ukuran Artefak AAB** | 52.8 MB (Tree-shaken fonts & optimized symbols) |
| **Keystore & Signing** | Release signing via dynamic CI environment variables (Bebas kebocoran credential di repositori) |

---

## 2. Bukti Pemeriksaan Kualitas & Build Rilis

Sebelum didistribusikan ke lingkungan pengujian, kandidat rilis telah melewati serangkaian pengujian otomatis menyeluruh:

1. **Resolusi Dependensi**:
   ```powershell
   flutter pub get
   ```
   *Hasil*: Seluruh 53 dependensi (termasuk `firebase_crashlytics: ^5.4.1` dan `firebase_analytics: ^12.6.1`) berhasil diunduh dan di-resolve tanpa konflik.

2. **Pemeriksaan Format Kode**:
   ```powershell
   dart format --output=none --set-exit-if-changed .
   ```
   *Hasil*: Seluruh file Dart (53 file) terformat sesuai standar gaya resmi Flutter/Dart. Kode keluar: `0`.

3. **Analisis Statis Ketat**:
   ```powershell
   flutter analyze --fatal-infos
   ```
   *Hasil*: `No issues found!`. Nol error, nol warning, dan nol info diagnostic.

4. **Pengujian Unit & Widget Otomatis**:
   ```powershell
   flutter test
   ```
   *Hasil*: **63 pengujian dari 11 test suite lulus 100%** (termasuk unit test baru `test/telemetry_service_test.dart` yang menguji mekanisme sanitasi PII dan penanganan telemetry).

5. **Kompilasi Android App Bundle (AAB)**:
   ```powershell
   flutter build appbundle --release
   ```
   *Hasil*: Berhasil dikompilasi menjadi `build\app\outputs\bundle\release\app-release.aab` (52.8 MB).

---

## 3. Bukti Distribusi Pengujian Internal & Alternatif Demonstrasi

### A. Referensi Alur Standar Google Play Console (Track Internal Testing)
Sesuai panduan Jobsheet 14, alur distribusi internal melalui Google Play Console terdiri atas:
1. **Pembuatan Track**: Memilih aplikasi di Play Console lalu masuk ke menu **Release > Testing > Internal testing**.
2. **Konfigurasi Penguji**: Menambahkan daftar email/grup penguji yang diizinkan pada tab **Testers**.
3. **Unggah Artefak**: Mengunggah `app-release.aab` (`1.2.0+21`), mengisi *Release notes*, meninjau peringatan (*warnings*), lalu memulai rollout internal dan membagikan tautan *opt-in* hanya kepada penguji terdaftar.

### B. Distribusi Alternatif & Keterbatasan Layanan (Kejujuran Akademis)
> **Catatan Kejujuran Transparan Sesuai Panduan Jobsheet 14**:
> Karena akun **Google Play Console Developer berbayar** tidak tersedia pada lingkungan praktikum, unggah langsung ke track *Internal testing* Play Console tidak dijalankan dan tidak dibuat klaim atau tautan opt-in Play Console palsu. Sebagai gantinya, distribusi dilakukan melalui **jalur alternatif privat yang nyata**:
> 1. **Distribusi & Pengujian Langsung pada Perangkat Fisik (`Xiaomi Redmi Note 13 Pro`)**: Instalasi dan pengujian aplikasi versi kandidat rilis (`1.2.0+21`) langsung di perangkat **Xiaomi Redmi Note 13 Pro** milik pengembang/penguji.
> 2. **Firebase App Distribution (Opsional Privat)**: Project telah memiliki konfigurasi Firebase (`campus-notify-bc3d4` di `android/app/google-services.json`), sehingga `app-release.apk` siap didistribusikan secara privat melalui Firebase Console > App Distribution kepada penguji internal.
> 3. **Verifikasi Telemetry**: Diuji melalui UI perangkat (**Xiaomi Redmi Note 13 Pro**) dan unit test lokal (`test/telemetry_service_test.dart`) untuk memastikan penangkapan error global serta sanitasi PII berjalan deterministik.

---

## 4. Hasil Pengujian Perangkat Uji (Device Testing Matrix)

Berikut adalah hasil pengujian nyata pada perangkat fisik yang benar-benar digunakan (**Xiaomi Redmi Note 13 Pro**):

| No | Perangkat & Sistem Operasi | Versi / Build | Skenario Alur Pengujian | Hasil yang Diharapkan | Hasil Aktual | Status |
| :-: | :--- | :---: | :--- | :--- | :--- | :---: |
| 1 | **Xiaomi Redmi Note 13 Pro**<br>(Android) | `1.2.0+21` | Membuka aplikasi, memeriksa kartu *Week 14: Telemetry & Monitoring* (`v1.2.0+21 Beta`), kartu *Fitur Week 11*, dan *Daftar tugas* (`Belajar Flutter`, `Kuis Testing QA`). | Seluruh UI tampil bersih tanpa overflow atau crash pada layar perangkat fisik. | UI berjalan normal dan responsif; seluruh kartu fitur Week 11, Week 12, dan Week 14 tampil utuh sesuai tangkapan layar perangkat. | **PASS** |
| 2 | **Xiaomi Redmi Note 13 Pro**<br>(Android) | `1.2.0+21` | Memeriksa kartu *Device Registration Token* di layar utama untuk memastikan penyamaran kredensial perangkat. | Token FCM berhasil diambil namun otomatis dipotong agar tidak mengekspos token lengkap. | Token tampil terpotong sebagai `eBh-swq-RAyt...` (12 karakter awal + `...`). | **PASS** |
| 3 | **Xiaomi Redmi Note 13 Pro & Unit Test Sandbox**<br>(Android / Flutter Test) | `1.2.0+21` | Menguji kesiapan pemanggilan `TelemetryService` untuk event `beta_feedback_sent` (`screen_name: home`), non-fatal error, fatal error handler, dan sanitasi PII (`email`, `token`, `password`, `nik`). | Tidak terjadi force close saat menekan tombol feedback/non-fatal; parameter sensitif disamarkan menjadi `[REDACTED]`. | 5 unit test baru di `telemetry_service_test.dart` (total 63 test) lulus 100%; aplikasi tidak melempar unhandled exception pada fallback mode. *(Catatan: agregasi metrik dashboard cloud bergantung pada sinkronisasi Firebase Console)* | **PASS (Lokal)** |

---

## 5. Temuan dan Analisis Dampak (Triage Telemetry)

### Kriteria Pemantauan & Pengamatan Aktual
- **Ambang Batas Target Rilis**: *Crash-Free Users* $\ge$ **99.0%** dan *Crash-Free Sessions* $\ge$ **99.5%** apabila sudah didistribusikan ke grup tester internal melalui track cloud.
- **Pengamatan Aktual (Pengujian Perangkat & Suite Otomatis)**:
  - **Perangkat Uji Nyata**: 1 perangkat fisik (**Xiaomi Redmi Note 13 Pro**) — 0 crash tak terduga selama verifikasi tampilan utama, daftar tugas, dan pembacaan FCM token.
  - **Pengujian Otomatis (`flutter test`)**: 63 dari 63 test lulus 100%, dengan `flutter analyze --fatal-infos` melaporkan `No issues found!`.
  - **Keterbatasan**: Karena belum dipublikasikan ke Play Console Internal Testing maupun grup tester multi-pengguna, metrik agregat persentase *crash-free sessions* skala multi-pengguna tidak diklaim secara fiktif.

### Evaluasi Privasi & Sanitasi Data (Zero-PII Compliance)
- Verifikasi kode `TelemetryService` dan screenshot perangkat menunjukkan **tidak ada data sensitif** yang terekspos:
  - Token FCM pada UI disamarkan menjadi 12 karakter awal (`eBh-swq-RAyt...`).
  - Parameter event `beta_feedback_sent` hanya memuat `screen_name: home`, `category`, `build_version`, dan `timestamp`.
  - Kunci sensitif (`email`, `token`, `password`, `phone`, `nik`, `authorization`, `secret`) disanitasi otomatis menjadi `[REDACTED]`.

---

## 6. Keputusan Rilis (*Release Decision*)

Berdasarkan hasil build rilis (`app-release.aab`), pemeriksaan statis, 63 test otomatis, serta pengujian langsung di **Xiaomi Redmi Note 13 Pro**:

> ### **KEPUTUSAN: SIAP DISTRIBUSI INTERNAL TERBATAS (READY FOR PRIVATE / INTERNAL DISTRIBUTION)**
>
> **Dasar Pertimbangan**:
> 1. Seluruh pemeriksaan kualitas kode (`dart format`, `flutter analyze --fatal-infos`, dan 63 `flutter test`) lulus 100% dan artefak `app-release.aab` (52.8 MB) berhasil dibangun.
> 2. Pengujian langsung pada perangkat fisik **Xiaomi Redmi Note 13 Pro** berjalan stabil tanpa crash pada alur utama dan tampilan token sudah tersanitasi (`eBh-swq-RAyt...`).
> 3. Aplikasi **belum** langsung dipromosikan ke *Open Beta / Production* karena distribusi multi-tester dan pengumpulan metrik *crash-free sessions* selama 48–72 jam pada dashboard Firebase/Play Console belum selesai dijalankan (keterbatasan akun Play Console). Langkah lanjutannya adalah membagikan `app-release.apk` melalui **Firebase App Distribution** kepada penguji internal.

### Matriks Kriteria Penahanan Rilis & Prosedur Rollback (*Contingency Plan*)
Apabila setelah rilis ditemukan anomali di lingkungan produksi:
- **Kondisi Tahan Rilis (Halt Rollout)**:
  - Jika rasio *Crash-Free Sessions* turun di bawah 99.0%.
  - Ditemukan crash berulang pada alur login atau pembacaan token.
  - Terjadi kebocoran memori (*memory leak*) yang menyebabkan Out-Of-Memory (OOM) pada perangkat low-end.
- **Prosedur Penghentian / Rollback**:
  1. Hentikan peluncuran bertahap (*Halt Rollout*) di Play Console.
  2. Buka issue darurat (*P0 - Release Blocker*) dan lampirkan stack trace Crashlytics yang telah disanitasi.
  3. Revert commit penyebab di git branch `main` atau terbitkan hotfix patch versi `1.2.1+22`.
  4. Penanggung jawab: Tim Pengembang & QA Lead (Nabillah Umi Purnama - NIM: 244107020054).

---

## 7. Catatan Penggunaan AI, Sanitasi Log, dan Verifikasi

Dalam menganalisis anomali atau stack trace selama siklus rilis, digunakan bantuan AI (*Large Language Model*). Agar mematuhi tata kelola keamanan perangkat lunak:

### A. Protokol Sanitasi Sebelum Input ke AI
Sebelum log sistem atau stack trace diserahkan ke AI untuk dianalisis, dilakukan penghapusan terhadap:
- Kredensial, header `Authorization: Bearer <token>`, dan secret key.
- Alamat email, nama lengkap, NIK, nomor telepon, dan identitas mahasiswa.
- URL API internal atau endpoint privat server kampus.

### B. Contoh Nyata Log Sebelum vs Sesudah Sanitasi

#### 1. Log Mentah (Unsanitized - Dilarang diserahkan ke AI):
```text
[ERROR:flutter/runtime/dart_vm_initializer.cc] Unhandled Exception: DioException [bad response]: 
POST https://api.kampus.ac.id/v1/notes
Headers: {Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.s3cr3tT0k3n}
Body: {"title":"Tugas AI","student_email":"nabillah@polinema.ac.id","nik":"3507112233440001"}
Status Code: 400 Bad Request
```

#### 2. Log Tersanitasi (Sanitized - Aman untuk AI):
```text
[ERROR:flutter/runtime/dart_vm_initializer.cc] Unhandled Exception: DioException [bad response]: 
POST [REDACTED_API_ENDPOINT]/v1/notes
Headers: {Authorization: Bearer [REDACTED_BEARER_TOKEN]}
Body: {"title":"Tugas AI","student_email":"[REDACTED_EMAIL]","nik":"[REDACTED_NIK]"}
Status Code: 400 Bad Request
Stack Trace:
#0      DioMixin.fetch (package:dio/src/dio_mixin.dart:520)
#1      NoteRepositoryImpl.createNote (package:campus_notify/features/notes/data/note_repository_impl.dart:45)
```

### C. Verifikasi Saran AI Secara Mandiri
Saran AI tidak pernah diterima secara buta. Setiap hipotesis AI diverifikasi dengan:
1. **Analisis Kode Sumber**: Memeriksa implementasi parser DTO dan repository terkait.
2. **Pengujian Unit Otomatis**: Membuat pengujian tiruan menggunakan `Fake` atau `Mock` pada file test (seperti `test/telemetry_service_test.dart` dan `test/auth_push_test.dart`).
3. **Validasi Perangkat Nyata**: Mereproduksi skenario error di perangkat uji lokal untuk memastikan perbaikan tervalidasi secara faktual.
