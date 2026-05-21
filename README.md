# Gold Price Calculator App - Flutter

Aplikasi mobile Flutter yang production-ready, highly scalable, dan dirancang dengan tampilan modern untuk menghitung estimasi nilai emas berdasarkan harga emas pasar secara real-time.

Proyek ini dibuat sebagai technical assessment untuk **Flutter Hiring Task** di **Nellava**, dengan mengikuti standar arsitektur aplikasi, praktik clean code, serta kebutuhan testing yang telah ditentukan.

---

## Key Features

* **Pengambilan Harga Real-Time**: Mengkonsumsi Core API untuk mengambil harga dasar emas 24K secara dinamis (simulasi).
* **Separation of Concerns**: Dipisahkan secara ketat menggunakan lapisan Clean Architecture: Domain (business logic independent), Data (repository dan data source), serta Presentation (Reactive UI dan state management).
* **State Management yang Andal**: Menggunakan **BLoC** untuk memisahkan application logic dari layer widget.
* **Caching Lokal**: Menyimpan harga emas terbaru secara lokal menggunakan `SharedPreferences` untuk mendukung mode offline dengan connection status indicator.
* **Validasi Input Pintar**: Mencegah input huruf, simbol, negative value, maupun kesalahan double dot. Support format desimal universal termasuk penggunaan koma `,` pada indonesia locale.
* **Formatting IDR Dinamis**: Helper formatting khusus untuk menampilkan nilai sesuai standar mata uang Rupiah dan format lokal Indonesia.
* **Adaptive Dark Mode & Light Mode**: Tema modern dengan dynamic contrast token, card elevation, dan efek glassmorphism.
* **Unit Test**: 9/9 unit test dan widget test berhasil dijalankan, mencakup perhitungan, validasi, mock repository, dan mode offline.

---

## Tech Stack & Dependencies

* **Flutter SDK**: `^3.11.4`
* **State Management**: `flutter_bloc` & `bloc`
* **Value Equality**: `equatable`
* **Formatting Utilities**: `intl`
* **Persistence Layer**: `shared_preferences`
* **Testing Library**: `flutter_test`

---

## Architectural Breakdown

Proyek ini menggunakan **Clean Architecture** yang dikombinasikan dengan **Feature-First / Layered Structure** untuk memisahkan dan melindungi aturan bisnis (domain rules) dari komponen eksternal.

### Why BLoC (Business Logic Component)?
Saya memilih **BLoC** sebagai state management berdasarkan beberapa pertimbangan berikut:

1. **Unidirectional Data Flow**: Alur data yang terstruktur dan mudah diprediksi, mulai dari event (input pengguna) $\rightarrow$ logika BLoC $\rightarrow$ state.
2. **Pemisahan Layer**: Layer UI (`GoldCalculatorScreen`) bersifat sepenuhnya pasif. UI tidak mengetahui data source maupun formula bisnis, melainkan hanya listen stream state dan mengirim interaksi pengguna sebagai event.
3. **Mudah Diuji (High Testability)**: Pemisahan logika perhitungan dari UI membuat seluruh logika kalkulasi bisa diuji menggunakan unit test Dart standar tanpa perlu menjalankan simulator/AVD.
4. **Resilience**: Menghindari praktik yang menjadi “red flag”, seperti menaruh formula bisnis atau pemanggilan network langsung di dalam blok `StatefulWidget.setState()`.

---

## How to Run the Project

Pastikan Flutter sudah terinstal dan terkonfigurasi dengan benar. Jalankan (`flutter doctor`).

### 1. Setup & Dependencies
Get seluruh package yang dibutuhkan.
```bash
flutter pub get
```

### 2. Run the Test
Untuk menjalankan 9 unit test dan widget test untuk memverifikasi alur state, formatting numerik, perhitungan, dan mekanisme caching fallback.
```bash
flutter test
```

### 3. Run the Application
Run App:
```bash
flutter run
```

---

## Testing Summary

Serangkaian pengujian telah diimplementasikan pada direktori `/test` untuk mencakup aturan inti aplikasi:

* **Validasi Initial State**: Memastikan parameter awal sesuai dengan kriteria default yang ditentukan.
* **Perhitungan**: Memverifikasi bahwa `WeightChanged` dan `KaratChanged` menghitung harga dengan benar berdasarkan formula:
  $$\text{harga} = \text{harga\_24k} \times \left(\frac{\text{karat}}{24}\right) \times \text{berat}$$
* **Parsing Locale Indonesia**: Memastikan input berat seperti `2,5` (menggunakan koma sebagai pemisah desimal) dapat dinormalisasi dan dihitung dengan benar.
* **Validation Hardening**: Memastikan input angka negatif maupun string seperti `abc` langsung menghasilkan state peringatan terlokalisasi tanpa memunculkan runtime exception yang tidak tertangani.
* **Mock Repository & Latency**: Menguji bahwa `FetchGoldPrice` dapat berpindah state dengan benar saat loading, mengambil data remote, maupun melakukan fallback ke cache ketika terjadi kegagalan.

To run:
```bash
flutter test test/presentation/blocs/gold_calculator_bloc_test.dart
```

---

## Assessment "Red Flags" Mitigation

* **Seluruh logika berada di layer UI**: **Mitigated**. Tidak ada perhitungan maupun network call di dalam UI. Seluruh proses dijalankan melalui controller BLoC.
* **Tidak ada error handling**: **Mitigated**. Kegagalan remote API disimulasikan (dengan kemungkinan gagal sebesar 30% saat `simulateRandomErrors: true` diaktifkan pada `main.dart`). Ketika tombol "Refresh" ditekan, aplikasi akan menampilkan kartu error jaringan yang interaktif dengan aksi "Try Again", atau menggunakan fallback harga dari cache.
* **Hardcoded values**: **Mitigated**. Seluruh nilai dikelola melalui state entity, sedangkan hex code di-mapping menggunakan semantic color token.
* **Improper async handling**: **Mitigated**. Loading spinner pada network request serta animated switcher state mencegah double click dan race condition saat proses request berjalan di background.
