<div align="center">
  <img src="assets/images/brand.png" alt="Salutna Logo" width="110" />
  <h1>Salutna — Personal Finance & Cashflow Management</h1>
  <p>
    <strong>Aplikasi Manajemen Keuangan Pribadi Lintas Platform dengan UI/UX Modern, Responsif, & Local-First Persistence</strong>
  </p>

  <p>
    <img src="https://img.shields.io/badge/Flutter-3.x-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter" />
    <img src="https://img.shields.io/badge/Dart-%3E%3D3.5.4-0175C2?style=for-the-badge&logo=dart&logoColor=white" alt="Dart" />
    <img src="https://img.shields.io/badge/State-BLoC-8E24AA?style=for-the-badge" alt="BLoC" />
    <img src="https://img.shields.io/badge/Storage-SQLite%20%7C%20Local-0F766E?style=for-the-badge&logo=sqlite&logoColor=white" alt="SQLite" />
    <img src="https://img.shields.io/badge/UI-Material%203-14B8A6?style=for-the-badge" alt="Material 3" />
  </p>
</div>

---

> **Document Control**  
> **Project Name:** Salutna (`proyekakhir_app`) · **Version:** `1.0.0+1` · **Architecture:** Layered Architecture + BLoC · **QA Status:** `flutter analyze` Passed (0 Issues)

---

## 1. Executive Summary

**Salutna** adalah aplikasi manajemen keuangan pribadi lintas platform (_cross-platform_) yang dirancang untuk membantu pengguna mencatat pemasukan dan pengeluaran secara cepat (termasuk lewat **input suara**), memantau arus kas secara real-time, serta menganalisis distribusi pengeluaran berdasarkan kategori.

Aplikasi ini dibangun dengan pendekatan **UI/UX modern (Material 3)** yang sepenuhnya **responsif**—beradaptasi mulus pada layar **Mobile**, **Tablet**, hingga **Desktop/Web**—serta menggunakan penyimpanan lokal _offline-first_ sehingga seluruh fitur dapat langsung digunakan tanpa ketergantungan pada koneksi server eksternal.

---

## 2. Visual Preview (Screenshots)

|                     Dashboard (Mobile)                      |                      Input & Voice (Mobile)                      |                Statistik & Grafik (Desktop/Web)                |
| :---------------------------------------------------------: | :--------------------------------------------------------------: | :------------------------------------------------------------: |
| ![Dashboard Preview](docs/screenshots/dashboard_mobile.png) | ![Add Transaction Preview](docs/screenshots/add_transaction.png) | ![Statistics Preview](docs/screenshots/statistics_desktop.png) |
|     _Saldo bersih, rasio tabungan & transaksi terbaru_      |        _Input cepat nominal & pengenalan suara (`id_ID`)_        |       _KPI grid, grafik bulanan & donut chart kategori_        |

---

## 3. Project Scope & Key Features

| Modul                    | Fitur Utama                                                    | Keterangan                                                                                                                            |
| :----------------------- | :------------------------------------------------------------- | :------------------------------------------------------------------------------------------------------------------------------------ |
| **Autentikasi & Sesi**   | Registrasi, Login, Logout, Persistensi Sesi                    | Validasi form, toggle visibilitas kata sandi, dan penyimpanan sesi lokal otomatis.                                                    |
| **Dashboard (Beranda)**  | Ringkasan Saldo Bersih, Pemasukan, Pengeluaran, Rasio Tabungan | Kartu saldo gradien, _quick actions_, dan daftar transaksi terbaru dengan _pull-to-refresh_.                                          |
| **Pencatatan Transaksi** | Input Manual & **Input Cepat via Suara**                       | Dukungan `speech_to_text` (`id_ID`) untuk mengekstrak nominal, jenis transaksi, dan deskripsi dari suara, serta _chip_ nominal cepat. |
| **Riwayat Transaksi**    | Pencarian Real-time, Filter Jenis, Pengelompokan Bulanan       | Filter `Semua` / `Pemasukan` / `Pengeluaran`, dialog **Edit** transaksi, dan konfirmasi **Hapus**.                                    |
| **Statistik & Analisis** | KPI Summary, Grafik Arus Kas Bulanan, Donut Chart Kategori     | Visualisasi interaktif menggunakan `syncfusion_flutter_charts` dan _progress bar_ proporsi kategori.                                  |
| **Profil Pengguna**      | Ubah Nama, Ubah Foto Profil, Informasi Penyimpanan             | Pemilihan gambar galeri (`image_picker`) dan pembaruan profil tersinkronisasi ke state BLoC.                                          |

---

## 4. System Architecture & Data Flow

```mermaid
flowchart LR
    UI["Presentation Layer<br/>(Responsive Screens & Widgets)"] --> BLoC["State Management<br/>(AuthBloc & TransactionBloc)"]
    BLoC --> Repo["Repository Layer<br/>(LocalAuth & Transaction Repository)"]
    Repo -->|Android / iOS / Desktop| SQLite[("SQLite<br/>salutna_local.db")]
    Repo -->|Web / Fallback| WebStore[("SharedPreferences<br/>localStorage JSON")]
```

### Database Schema (ER Diagram)

```mermaid
erDiagram
    USERS ||--o{ TRANSACTIONS : "owns"
    CATEGORIES ||--o{ TRANSACTIONS : "categorizes"

    USERS {
        string id PK
        string name
        string email UK
        string password
        string avatar_path
        string created_at
    }
    CATEGORIES {
        string id PK
        string name
    }
    TRANSACTIONS {
        string id PK
        string user_id FK
        double amount
        string description
        string type
        string category_id FK
        string created_at
    }
    SESSION {
        string key PK
        string value
    }
```

---

## 5. Responsive Design & UI/UX System

Aplikasi menerapkan sistem desain terpusat pada `lib/core/theme/app_theme.dart` dan utilitas responsif pada `lib/core/utils/responsive.dart`:

- **Mobile (`< 600px`):** `NavigationBar` di bagian bawah, layout vertikal satu kolom, dan header _compact_.
- **Tablet (`600px – 1023px`):** `NavigationRail` ringkas di sisi kiri dan _split-screen_ pada halaman autentikasi.
- **Desktop / Web (`>= 1024px`):** `NavigationRail` diperluas (_extended sidebar_), dashboard 2 kolom, grafik statistik berdampingan (_side-by-side_), serta pembatasan lebar maksimum konten (`1200px`).

| Token       | Warna     | Hex       |
| :---------- | :-------- | :-------- |
| **Primary** | Deep Teal | `#0F766E` |
| **Income**  | Emerald   | `#10B981` |
| **Expense** | Rose      | `#F43F5E` |
| **Accent**  | Amber     | `#F59E0B` |

---

## 6. Project Directory Structure

```text
lib/
├── core/
│   ├── constants/variables.dart
│   ├── theme/app_theme.dart
│   └── utils/ (currency_formatter.dart, get_week_of_year.dart, responsive.dart)
├── data/
│   ├── local/ (database_helper.dart, web_local_store.dart)
│   ├── models/ (category_model.dart, local_user.dart, transaction_model.dart)
│   └── repositories/ (local_auth_repository.dart, transaction_repository.dart)
├── presentation/
│   ├── blocs/ (auth/, transaction/)
│   ├── screens/ (splash, login, sign_up, home, home_tab, add_transaction, transaction, statistics, profile)
│   └── widgets/transaction_tile.dart
└── main.dart
```

---

## 7. Getting Started (Deployment & Setup Guide)

1. **Clone repository**
   ```bash
   git clone <repository-url>
   cd proyekakhir_app
   ```
2. **Unduh dependensi**
   ```bash
   flutter pub get
   ```
3. **Jalankan analisis statis (QA Check)**
   ```bash
   flutter analyze
   ```
4. **Jalankan aplikasi**

   ```bash
   # Web (Chrome)
   flutter run -d chrome

   # Android / Emulator
   flutter run
   ```
