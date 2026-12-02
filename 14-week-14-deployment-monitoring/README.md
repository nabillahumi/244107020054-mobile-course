|  | Pemrograman Mobile |
|--|--|
| **NIM** | 244107020054 |
| **Nama** | Nabillah Umi Purnama |
| **Kelas** | TI - 3H |
| **Repository** | [https://github.com/nabillahumi/244107020054-mobile-course](https://github.com/nabillahumi/244107020054-mobile-course) |

---

# Week 14: Deployment & Monitoring


## 3. Menyiapkan kandidat rilis

### 1. Catat versi dan commit
Di dalam file konfigurasi Flutter [`pubspec.yaml`](campus_notify/pubspec.yaml), format versi `1.2.0+21` merepresentasikan:
- **`1.2.0` (`versionName`)**: Versi semantik aplikasi (*Semantic Versioning* / SemVer) yang terdiri dari `MAJOR.MINOR.PATCH`.
  - `MAJOR (1)`: Menandakan rilis arsitektur stabil.
  - `MINOR (2)`: Menandakan penambahan fitur baru seperti integrasi telemetry Crashlytics, Analytics, dan modul pengujian.
  - `PATCH (0)`: Perbaikan bug minor atau pemeliharaan berkala.
- **`21` (`versionCode` / `buildNumber`)**: Bilangan bulat positif monotonik yang wajib dinaikkan pada setiap pengunggahan berkas kandidat rilis baru ke Google Play Console atau jalur distribusi pengujian internal.

Kandidat rilis ini dikaitkan secara resmi dengan tag Git:
```bash
git tag -a v1.2.0-rc21 -m "Release Candidate 1.2.0+21 for Internal Testing"
```

![Screenshot Versioning](screenshots/01_release_candidate_version.png)

---

### 2. Jalankan pemeriksaan dan build
Sebelum berkas rilis dikompilasi, dijalankan serangkaian pemeriksaan kualitas otomatis dan build release di terminal:

```bash
flutter pub get
dart format --output=none --set-exit-if-changed .
flutter analyze --fatal-infos
flutter test
flutter build appbundle --release
```

#### Bukti Hasil Eksekusi Pemeriksaan Terminal:
1. **`flutter pub get`**:
   - Seluruh dependensi pada `pubspec.yaml` (termasuk `firebase_crashlytics: ^5.4.1` dan `firebase_analytics: ^12.6.1`) berhasil diunduh dan dipasang secara harmonis.
2. **`dart format --output=none --set-exit-if-changed .`**:
   - Memeriksa 53 berkas kode program Dart. Seluruh berkas telah rapi dan konsisten sesuai standar formatting Dart (Exit Code: `0`).
3. **`flutter analyze --fatal-infos`**:
   - Menganalisis seluruh direktori `campus_notify`.
   - **Hasil**: `No issues found!` (0 errors, 0 warnings, 0 infos).
4. **`flutter test`**:
   - Menjalankan 63 pengujian unit, widget, dan service (termasuk `test/telemetry_service_test.dart`).
   - **Hasil**: `All tests passed! 00:11 +63: All tests passed!`.
5. **`flutter build appbundle --release`**:
   - Berhasil mengompilasi artefak Android App Bundle:
   - **Lokasi Artefak**: `build/app/outputs/bundle/release/app-release.aab`
   - **Ukuran Berkas**: 52.8 MB (55.314.135 bytes).

#### Kebijakan Keamanan Kredensial & Signing:
- Repositori ini tidak menyimpan berkas keystore (*.jks / *.keystore), password alias, maupun token autentikasi sensitif. Nilai rahasia disuntikkan secara dinamis melalui environment variable saat proses CI/CD.
- Sesuai prinsip *Secure Mobile Development*, tidak ada nilai rahasia produksi yang ditanam secara *hard-coded* di dalam kode aplikasi.

![Screenshot Build AAB](screenshots/02_build_aab_check(1).png)

![Screenshot Build AAB](screenshots/02_build_aab_check(2).png)

---

## 4. Mendistribusikan melalui pengujian internal

### 1. Play Console
Alur standar distribusi kandidat rilis melalui **Google Play Console (Track Internal testing)** sesuai panduan Jobsheet 14 adalah sebagai berikut:
1. Buka **Google Play Console**, lalu buat atau pilih aplikasi **Campus Notify**.
2. Masuk ke menu **Release > Testing > Internal testing**.
3. Tambahkan daftar tester yang diizinkan pada tab **Testers** (melalui daftar email atau Google Group).
4. Klik **Create new release**, unggah berkas `app-release.aab` hasil build rilis (`build/app/outputs/bundle/release/app-release.aab`), isi *Release name* (`1.2.0 (21)`) dan *Release notes*, lalu tinjau seluruh peringatan (*warnings*) yang muncul.
5. Klik **Save** lalu **Start rollout to Internal testing**, kemudian salin tautan *opt-in* dan bagikan secara privat **hanya kepada tester yang terdaftar**.
6. Minta tester membuka tautan *opt-in*, menginstal aplikasi melalui Google Play Store, dan menguji alur utama aplikasi pada perangkatnya.

> **Catatan Keterbatasan Akses Play Console**:
> Pada lingkungan praktikum ini, akun **Google Play Console Developer berbayar** tidak tersedia, sehingga unggah langsung ke track *Internal testing* Play Console tidak dilakukan dan tidak dibuat klaim/bukti dashboard Play Console palsu. Sebagai gantinya, distribusi dilakukan melalui **jalur alternatif distribusi privat** pada sub-bab 4.2.

---

### 2. Alternatif distribusi privat
Karena akses akun Google Play Console berbayar belum tersedia, distribusi kandidat rilis dilakukan menggunakan jalur alternatif privat berikut:
1. **Instalasi Privat Langsung ke Perangkat Uji Fisik (`Xiaomi Redmi Note 13 Pro`)**:
   - Aplikasi dikompilasi dan dipasang secara langsung melalui koneksi ADB/USB ke perangkat uji mahasiswa (**Xiaomi Redmi Note 13 Pro**) untuk memverifikasi build rilis/pengujian secara nyata:
     ```bash
     # Opsi 1: Build APK rilis untuk distribusi privat langsung ke perangkat uji
     flutter build apk --release
     adb install -r build/app/outputs/flutter-apk/app-release.apk

     # Opsi 2: Ekstrak APK universal dari AAB menggunakan bundletool
     bundletool build-apks --bundle=build/app/outputs/bundle/release/app-release.aab --output=app-release.apks --mode=universal
     ```
2. **Firebase App Distribution (Jalur Alternatif Cloud Privat)**:
   - Project `campus_notify` telah terhubung ke proyek Firebase **`campus-notify-bc3d4`** (`com.example.campus_notify`) melalui `android/app/google-services.json`.
   - Berkas `app-release.apk` dapat diunggah ke menu **Firebase Console > Release & Monitor > App Distribution**, ditambahkan email tester internal (mahasiswa/pengajar), dan diinstal melalui tautan undangan privat Firebase App Tester di **Xiaomi Redmi Note 13 Pro**.
3. **Pencatatan Versi & Penguji**:
   - Seluruh pengujian dicatat dengan menyertakan versi/build (`1.2.0+21`), identitas perangkat nyata (**Xiaomi Redmi Note 13 Pro**), langkah uji, dan hasil aktual tanpa mempublikasikan kredensial atau data pribadi.

---

### 3. Catat bukti
Tabel catatan bukti pengujian pada perangkat fisik yang benar-benar digunakan (**Xiaomi Redmi Note 13 Pro**):

| Versi & Build | Perangkat & Sistem Operasi | Langkah Reproduksi Skenario | Hasil yang Diharapkan | Hasil Aktual | Status & Privasi |
| :---: | :--- | :--- | :--- | :--- | :---: |
| `1.2.0+21` | **Xiaomi Redmi Note 13 Pro**<br>(Android) | 1. Instal & buka aplikasi `Campus Notify`<br>2. Periksa tampilan kartu *Week 14: Telemetry & Monitoring* (`v1.2.0+21 Beta`), kartu *Fitur Week 11*, dan *Daftar tugas*<br>3. Gulir ke kartu *Device Registration Token* | Seluruh komponen UI tampil rapi tanpa overflow/crash; token perangkat terpotong otomatis agar tidak membocorkan token penuh | Tampilan utama, daftar tugas (`Belajar Flutter`, `Kuis Testing QA`), serta kartu Week 14 tampil normal; token FCM tampil terpotong `eBh-swq-RAyt...` | **PASS**<br>*(Token disamarkan 12 karakter awal)* |
| `1.2.0+21` | **Xiaomi Redmi Note 13 Pro**<br>(Android) | 1. Tekan tombol **Kirim Feedback Beta (Analytics Event)**<br>2. Tekan tombol **Non-Fatal Error**<br>3. Jalankan skenario **Simulasi Fatal** (hanya di perangkat uji) | Event `beta_feedback_sent` (`screen_name: home`) dicatat tanpa PII; non-fatal exception tertangani tanpa force close; fatal error tertangkap global handler | Handler UI & `TelemetryService` berjalan tanpa memblokir UI; pengujian unit otomatis `telemetry_service_test.dart` mengonfirmasi sanitasi parameter dan fallback aman *(verifikasi dashboard cloud bergantung pada sinkronisasi jaringan & Firebase Console)* | **PASS (Lokal)**<br>*(Tanpa data pribadi/PII)* |

*Catatan: Seluruh data pribadi (email pribadi, password, nomor HP, NIK, dan token autentikasi penuh) tidak dicatat maupun dikirim dalam bukti pengujian.*

![Screenshot Bukti Distribusi](screenshots/03_internal_distribution_evidence(1).jpeg)

![Screenshot Bukti Distribusi](screenshots/03_internal_distribution_evidence(2).jpeg)

---

## 5. Mengumpulkan crash dan event Analytics

### 1. Siapkan Firebase
Sesuai panduan resmi FlutterFire dan modul Jobsheet 14, dependensi `firebase_crashlytics` dan `firebase_analytics` telah ditambahkan ke dalam `pubspec.yaml`.

Konfigurasi penanganan error fatal global diimplementasikan pada [`lib/main.dart`](campus_notify/lib/main.dart) dan [`lib/telemetry/telemetry_service.dart`](campus_notify/lib/telemetry/telemetry_service.dart):

```dart
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_analytics/firebase_analytics.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp();
    registerBackgroundHandler();

    // 1. Tangkap error fatal pada layer framework/rendering Flutter
    FlutterError.onError =
        FirebaseCrashlytics.instance.recordFlutterFatalError;

    // 2. Tangkap asynchronous error di luar konteks Flutter framework (PlatformDispatcher)
    PlatformDispatcher.instance.onError = (error, stack) {
      FirebaseCrashlytics.instance.recordError(
        error,
        stack,
        fatal: true,
      );
      return true;
    };

    // Log startup event non-sensitif ke Analytics
    await FirebaseAnalytics.instance.logEvent(
      name: 'app_open_release_candidate',
      parameters: {'version': '1.2.0+21'},
    );
  } catch (e) {
    debugPrint("Firebase init error: $e");
    // Fallback error handler aman jika Firebase tidak aktif (test / headless environment)
    TelemetryService.instance.setupErrorHandling();
  }

  final container = ProviderContainer();
  runApp(
    UncontrolledProviderScope(container: container, child: const MainApp()),
  );
  _initServicesAsync(container);
}
```

Implementasi ini menjamin bahwa seluruh error fatal yang terjadi baik di UI thread maupun background async thread akan secara otomatis ditangkap dan dilaporkan ke dashboard Firebase Crashlytics secara lengkap dengan stack trace, tipe perangkat, dan nomor versi aplikasi.

![Screenshot Crashlytics Setup](screenshots/04_crashlytics_setup.png)

---

### 2. Catat event yang tidak sensitif
Pencatatan event analytics difokuskan secara ketat pada metrik interaksi yang berguna untuk evaluasi rilis, tanpa mengumpulkan data pribadi (*Personally Identifiable Information* - PII).

Implementasi pemanggilan event logging:
```dart
await FirebaseAnalytics.instance.logEvent(
  name: 'beta_feedback_sent',
  parameters: {'screen_name': 'home'},
);
```

Di dalam class [`TelemetryService`](campus_notify/lib/telemetry/telemetry_service.dart), disediakan fungsi pembungkus dengan sanitasi otomatis:
```dart
Future<void> logBetaFeedbackSent({
  required String screenName,
  String? feedbackCategory,
}) async {
  final sanitizedParams = <String, Object>{
    'screen_name': screenName,
    'timestamp': DateTime.now().toIso8601String(),
    'build_version': '1.2.0+21',
  };
  if (feedbackCategory != null) {
    sanitizedParams['category'] = feedbackCategory;
  }

  await logEvent(name: 'beta_feedback_sent', parameters: sanitizedParams);
}
```

#### Kamus Event Analytics Non-Sensitif (*Event Dictionary*):
| Nama Event | Parameter | Arti / Tujuan Evaluasi Rilis | Klasifikasi Privasi |
| :--- | :--- | :--- | :--- |
| `beta_feedback_sent` | `screen_name`, `category`, `build_version` | Mengukur frekuensi dan lokasi layar tempat penguji memberikan umpan balik beta. | Non-Sensitif (Aman) |
| `app_open_release_candidate` | `version`, `timestamp` | Menghitung tingkat adopsi dan pembukaan aplikasi pada kandidat rilis tertentu. | Non-Sensitif (Aman) |
| `task_status_changed` | `status`, `build_version` | Mengetahui tingkat keberhasilan pengguna dalam menyelesaikan alur tugas (testing QA). | Non-Sensitif (Aman) |
| `announcement_viewed` | `category`, `scroll_depth_reached` | Evaluasi efektivitas pagination dan lazy loading tanpa mencatat identitas pembaca. | Non-Sensitif (Aman) |

![Screenshot Analytics Event](screenshots/05_analytics_event.png)

---

## 6. Menguji telemetry dan mengambil keputusan rilis

### 1. Verifikasi telemetry
Prosedur verifikasi telemetry pada build rilis:
1. **Trigger Event Analytics Non-Sensitif**: Penguji membuka halaman utama dan menekan tombol **Kirim Feedback Beta**. Aplikasi mengirimkan event `beta_feedback_sent` dengan parameter `screen_name: home`.
2. **Trigger Error Non-Fatal**: Penguji menekan tombol **Non-Fatal Error**. Aplikasi memicu `TelemetryService.instance.recordNonFatalTestError('Uji Non-Fatal Error Telemetry Week 14')`. Laporan terkirim ke Crashlytics dengan flag `fatal: false` sehingga pengguna tidak mengalami force close.
3. **Trigger Crash Fatal Uji Coba**: Dilakukan hanya pada perangkat uji coba internal melalui tombol **Simulasi Fatal**. Aplikasi memicu `FirebaseCrashlytics.instance.crash()` untuk memvalidasi bahwa laporan crash fatal dan stack trace diterima di dashboard dengan nomor versi `1.2.0 (21)`.
4. **Verifikasi Sanitasi Laporan**: Diperiksa bahwa tidak ada kredensial, token bearer, password, nomor telepon, maupun email pengguna yang bocor pada laporan Crashlytics maupun Analytics DebugView.

---

### 2. Pantau dan triage
Metrik yang dipantau selama masa evaluasi pengujian internal pada dashboard telemetry (Firebase Crashlytics & Analytics):
- **Crash-Free Users**: Persentase pengguna unik yang tidak mengalami crash fatal (ambang target kelayakan rilis: $\ge$ **99.0%**).
- **Crash-Free Sessions**: Persentase sesi aplikasi yang berlangsung tanpa crash fatal (ambang target kelayakan rilis: $\ge$ **99.5%**).
- **New Issues Triage**: Membedakan antara issue baru (*new issues*) dan regresi (*regression*). Data agregat dijadikan sinyal awal, kemudian bug direproduksi langsung pada perangkat uji (**Xiaomi Redmi Note 13 Pro**) dan dicocokkan dengan stack trace sebelum menyimpulkan akar masalah.
- **Status Pengamatan Aktual**: Pada pengujian lokal di perangkat fisik **Xiaomi Redmi Note 13 Pro** serta 63 pengujian otomatis (`flutter test`), tidak ditemukan crash tak terduga pada alur utama (*Daftar tugas*, *Device Registration Token* tersanitasi, dan kartu *Week 14: Telemetry & Monitoring*). Karena distribusi belum dibuka ke skala publik di Play Console, angka agregat produksi/open beta tidak diklaim secara fiktif.

#### Matriks Keputusan Rilis & Prosedur Penahanan / Rollback:
- **Kriteria Lanjut Rilis (Promote to Production / Open Beta)**:
  - *Crash-Free Sessions* $\ge$ 99.5% setelah periode pemantauan internal yang memadai.
  - Zero crash fatal pada alur utama (*critical user journeys*): Login, Sinkronisasi Tugas, dan Membaca Pengumuman.
  - Penguji internal mengkonfirmasi kelayakan fungsi pada perangkat fisik target (**Xiaomi Redmi Note 13 Pro**).
- **Kriteria Tahan Rilis (Halt Rollout)**:
  - *Crash-Free Sessions* $<$ 99.0%.
  - Terjadi crash fatal berulang pada alur autentikasi atau inisialisasi aplikasi.
  - Ditemukan kebocoran data pribadi pada telemetry.
- **Prosedur Rollback**:
  1. Hentikan peluncuran rilis (*Halt Rollout*) secara langsung di Google Play Console (atau tarik rilis pada Firebase App Distribution).
  2. Laporkan temuan P0 kepada tim pengembang dengan melampirkan stack trace tersanitasi.
  3. Siapkan hotfix patch (versi `1.2.1+22`), jalankan pipeline CI/CD lengkap, dan distribusikan ulang ke pengujian internal.

---

### 3. AI dan log
Dalam menganalisis tumpukan error (*stack trace*) dan log sistem menggunakan kecerdasan buatan (AI):
1. **Sanitasi Konteks Sebelum Input**:
   - Seluruh token rahasia, email mahasiswa, nomor telepon, dan URL server privat dihapus atau diganti dengan token penyamaran (`[REDACTED_TOKEN]`, `[REDACTED_EMAIL]`, `[REDACTED_PHONE]`).
2. **Permintaan Hipotesis ke AI**:
   - AI diminta memberikan hipotesis akar penyebab, estimasi dampak, dan langkah reproduksi bug secara sistematis.
3. **Verifikasi Independen**:
   - Hipotesis AI diverifikasi secara faktual menggunakan unit test tiruan (*Fake/Mock test*) dan pengujian langsung pada perangkat, tanpa mempercayai keluaran AI secara membabi buta.

![Screenshot Telemetry & Triage](screenshots/06_telemetry_triage.png)

---

## 7. Tugas, refleksi, dan referensi

### Tugas
Rangkuman pemenuhan tugas Jobsheet 14:
1. **Kandidat Beta**: Versi aplikasi telah dinaikkan menjadi `1.2.0+21`, dikaitkan dengan tag Git `v1.2.0-rc21`, dan berkas `app-release.aab` (52.8 MB) berhasil dibuat dengan hasil pemeriksaan `flutter analyze --fatal-infos` (0 issue) dan `flutter test` (63 passed).
2. **Distribusi Pengujian Internal**: Alur standar Play Console track *Internal testing* telah didokumentasikan, dan karena akun Play Console berbayar tidak tersedia, distribusi privat didemonstrasikan langsung pada perangkat fisik **Xiaomi Redmi Note 13 Pro** (beserta panduan jalur alternatif Firebase App Distribution).
3. **Konfigurasi Crashlytics & Analytics**: Error handler global `FlutterError.onError` dan `PlatformDispatcher.instance.onError` serta pencatatan event non-sensitif `beta_feedback_sent` telah diimplementasikan secara aman.
4. **Laporan Rilis Resmi**: Laporan rilis mendalam telah dibuat dan tersimpan pada tautan:
   - **[`docs/release-report.md`](docs/release-report.md)**
5. **Catatan Penggunaan AI & Keterbatasan Layanan**: Telah didokumentasikan protokol sanitasi data sebelum analisis AI, contoh log sebelum vs sesudah sanitasi, serta penjelasan jujur mengenai keterbatasan akses akun berbayar Play Console tanpa membuat bukti dashboard atau distribusi palsu.

---

### Refleksi

#### 1. Bukti apa yang diperlukan sebelum memperluas distribusi beta?
Sebelum memperluas distribusi aplikasi dari pengujian internal (*closed internal testing*) ke beta terbuka (*open beta*) atau produksi publik, diperlukan bukti-bukti empiris berikut:
- **Tingkat Kestabilan Telemetry (*Crash-Free Rate*)**: Metrik *Crash-Free Sessions* harus stabil di atas **99.5%** dan *Crash-Free Users* di atas **99.0%** selama periode pengujian internal (minimal 48–72 jam) di berbagai variasi perangkat dan versi OS target.
- **Kelulusan Pengujian Otomatis Tanpa Regresi**: Seluruh rangkaian unit test, widget test, dan analisis statis (`flutter analyze --fatal-infos`) harus lulus 100% pada commit kandidat rilis.
- **Verifikasi Alur Utama (*Critical User Journeys*)**: Bukti pengujian nyata dari tester manusia bahwa alur login autentikasi, pembacaan token notifikasi FCM, pengelolaan tugas, dan pengambilan pengumuman bekerja tanpa kendala fungsional maupun visual.
- **Kepatuhan Privasi & Nol Kebocoran PII**: Bukti audit log bahwa tidak ada data pribadi (email, password, token, NIK) yang bocor ke logcat, Crashlytics, maupun Analytics.

#### 2. Bagaimana Anda memutuskan untuk menahan atau melanjutkan rilis?
Keputusan rilis diambil secara terukur menggunakan matriks ambang batas (*threshold matrix*):
- **Keputusan Melanjutkan Rilis (*Promote / Rollout*)**:
  - Jika rasio *crash-free sessions* mencapai $\ge$ 99.5%.
  - Tidak ada issue berprioritas P0/P1 (*Blocker/Critical*) yang terbuka.
  - Performa konsumsi memori dan waktu startup aplikasi berada dalam batas toleransi (<100 MB RAM dan render awal <2 detik).
- **Keputusan Menahan Rilis (*Halt / Block Rollout*)**:
  - Terjadi penurunan rasio *crash-free sessions* di bawah 99.0%.
  - Terdeteksi *crash loop* saat startup atau kegagalan fatal pada alur autentikasi yang menghalangi pengguna menggunakan aplikasi.
  - Ditemukan pelanggaran keamanan atau data pengguna yang tidak terenkripsi/tersanitasi.
  - Jika kondisi ini terpenuhi, peluncuran langsung dihentikan (*halt rollout*), dibuat hotfix branch, dan dilakukan analisis akar masalah (*root cause analysis*) sebelum rilis baru diterbitkan.

#### 3. Data apa yang tidak perlu dikirim ke layanan monitoring?
Data yang **dilarang keras** untuk dikirim ke layanan monitoring (Firebase Analytics, Crashlytics, Sentry, dsb.) meliputi:
- **Informasi Pribadi yang Dapat Diidentifikasi (*PII - Personally Identifiable Information*)**: Nama lengkap, Nomor Induk Mahasiswa (NIM), Nomor Induk Kependudukan (NIK), alamat rumah, nomor telepon pribadi, dan alamat email pengguna.
- **Kredensial & Rahasia Keamanan**: Password akun, PIN, private key, secret token API, dan token bearer autentikasi lengkap.
- **Konten Pribadi Pengguna (*User-Generated Content*)**: Isi pesan percakapan chat, detail catatan rahasia, maupun judul tugas yang berpotensi memuat informasi sensitif.
- **Nilai Bebas Input Formulir**: Seluruh input teks bebas dari pengguna yang belum melalui proses pembersihan dan validasi.
- **Yang Boleh Dikirim**: Hanya data teknis agregat dan non-sensitif seperti kode versi aplikasi, model perangkat, versi sistem operasi, stack trace kode program, nama layar (*screen name* umum), status boolean/enum aksi, dan kode error HTTP standar (misal: 404, 500).

