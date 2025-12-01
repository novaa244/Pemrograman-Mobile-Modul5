# CJ Kamera Rental Application - Module 5: Location Tracking & Mapping

Aplikasi penyewaan kamera yang telah dikembangkan dengan fitur-fitur lokasi GPS, network location, live location tracking, dan integrasi peta OpenStreetMap menggunakan Flutter.

## Fitur Modul 5

### 1. GPS Location Detection
- Deteksi lokasi presisi menggunakan satelit GPS
- Akurasi tinggi (ketergantungan pada hardware perangkat)
- Menampilkan data: latitude, longitude, accuracy, altitude, speed, timestamp, address
- Cocok untuk outdoor dan area dengan sinyal satelit yang baik

### 2. Network Location Detection
- Deteksi lokasi menggunakan jaringan seluler dan WiFi
- Akurasi lebih rendah dari GPS tapi lebih cepat
- Berguna untuk indoor dan area dengan sinyal satelit terbatas
- Perbandingan otomatis dengan GPS location

### 3. Live Location Tracking
- Tracking lokasi real-time yang berkelanjutan
- Pencatatan multiple points dengan interval berdasarkan jarak atau waktu
- Manajemen starting point untuk pengukuran jarak
- Penyimpanan measurement dengan metadata (title, description, condition, notes)
- Tracking dapat dihentikan dan dilanjutkan

### 4. Map Integration
- Integrasi flutter_map dengan OpenStreetMap tiles
- Visualisasi lokasi real-time pada peta
- Penampilan polyline trail untuk tracking history
- Marker untuk starting point, current location, dan tracking points
- Kontrol zoom dan pan pada peta
- Counter untuk jumlah points yang telah direkam

### 5. Measurement Reporting
- Dokumentasi lengkap untuk setiap measurement
- Tampilan tabel data pengukuran
- Expor ke format teks dengan tabel ASCII
- CSV report untuk analisis lebih lanjut
- Penyimpanan measurement dengan metadata
- Perhitungan statistik (rata-rata akurasi, min/max)

## Arsitektur & Struktur Proyek

### Struktur Folder yang Modular

```
lib/
├── main.dart                          # Entry point dengan GetX
├── models/
│   └── location_model.dart            # Model untuk LocationData dan LocationMeasurement
├── services/
│   ├── location_service.dart          # Service untuk GPS, Network, Live Location
│   └── data_export_service.dart       # Service untuk export/import data
├── controllers/
│   └── location_controller.dart       # GetX Controller untuk state management
├── bindings/
│   └── location_binding.dart          # GetX Binding untuk dependency injection
├── pages/
│   ├── location/
│   │   ├── gps_location_page.dart     # Page untuk GPS location test
│   │   ├── network_location_page.dart # Page untuk network location test
│   │   ├── live_location_page.dart    # Page untuk live location tracking
│   │   └── map_page.dart              # Page untuk map visualization
│   ├── reporting/
│   │   └── reporting_page.dart        # Page untuk measurement report
│   ├── home_page.dart                 # Dashboard utama
│   ├── detail_page.dart               # Detail kamera
│   ├── rent_form_page.dart            # Form penyewaan
│   └── http_test_page.dart            # HTTP testing
├── widgets/
│   └── camera_card.dart               # Widget reusable
└── utils/
    └── app_drawer.dart                # Navigation drawer
```

### State Management dengan GetX

**LocationController** mengelola:
- `currentGpsLocation` - Lokasi GPS terkini
- `currentNetworkLocation` - Lokasi network terkini
- `liveLocationHistory` - Riwayat lokasi real-time
- `isLoading` - Status loading
- `isLiveLocationActive` - Status tracking
- `measurements` - Penyimpanan measurement
- `startingLocation` - Titik awal untuk pengukuran jarak

**LocationService** menyediakan:
- `getGPSLocation()` - Ambil GPS location
- `getNetworkLocation()` - Ambil network location
- `getLiveLocationStream()` - Stream lokasi real-time
- `calculateDistance()` - Hitung jarak antar koordinat
- Permission handling untuk Android & iOS

### Dependencies

```yaml
dependencies:
  geolocator: ^10.1.0              # GPS & Location
  flutter_map: ^6.1.0              # Map rendering
  flutter_map_location_marker: ^8.0.0 # Location marker untuk map
  geocoding: ^3.0.0                # Reverse geocoding
  permission_handler: ^11.4.4      # Permission management
  get: ^4.6.6                      # State management
  dio: ^5.3.0                      # HTTP client
  http: ^1.2.0                     # HTTP library
  logger: ^1.0.0                   # Logging
  intl: ^0.19.0                    # Internationalization
  image_picker: ^1.1.1             # Image picker
```

## Setup & Installation

### 1. Install Dependencies
```bash
flutter pub get
```

### 2. Android Configuration
Edit `android/app/src/main/AndroidManifest.xml`:
```xml
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
<uses-permission android:name="android.permission.ACCESS_BACKGROUND_LOCATION"/>
<uses-permission android:name="android.permission.INTERNET"/>
```

### 3. iOS Configuration
Edit `ios/Runner/Info.plist`:
```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>This app needs access to your location for measurement experiments.</string>
<key>NSLocationAlwaysAndWhenInUseUsageDescription</key>
<string>This app needs access to your location for background tracking.</string>
```

### 4. Run Aplikasi
```bash
flutter run
```

## Penggunaan Fitur

### GPS Location Testing
1. Buka drawer menu
2. Pilih "GPS Location"
3. Tap "Get GPS Location" button
4. Tunggu hingga koordinat ditampilkan
5. Opsi: Set sebagai starting point untuk measurement

### Network Location Testing
1. Buka drawer menu
2. Pilih "Network Location"
3. Tap "Get Network Location" button
4. Bandingkan dengan GPS location (otomatis)

### Live Location Tracking
1. Buka drawer menu
2. Pilih "Live Location"
3. Set starting location dengan "Get Current Location"
4. Masukkan metadata (title, description, condition, notes)
5. Tap "Start Tracking" untuk mulai recording
6. Aplikasi akan mencatat lokasi setiap kali terjadi perubahan (default 10m)
7. Tap "Stop Tracking" untuk berhenti
8. Tap "Save Measurement" untuk menyimpan hasil

### Map Viewing
1. Buka drawer menu
2. Pilih "Map View"
3. Peta menampilkan:
   - Current GPS location (blue marker)
   - Live tracking points (green markers dengan nomor)
   - Tracking path (green polyline)
   - Starting point (orange flag)
4. Gunakan tombol +/- untuk zoom

### Measurement Report
1. Buka drawer menu
2. Pilih "Measurement Report"
3. Lihat daftar semua measurement yang tersimpan
4. Tap measurement untuk detail
5. Opsi:
   - "View Report" - Lihat detail data
   - "Text Report" - Generate formatted text report
   - "Delete" - Hapus measurement

## Dokumentasi Hasil Pengukuran

### Format Report

Setiap measurement dokumentasikan dengan:
1. **Skenario Uji**: Lokasi, kondisi (indoor/outdoor/mixed), mode (GPS/NETWORK/LIVE)
2. **Tabel Hasil**: Koordinat, akurasi, altitude, speed, timestamp, jarak
3. **Temuan**: Perbandingan akurasi antar mode, performa di kondisi berbeda

### Contoh Hasil Measurement

```
LOCATION MEASUREMENT REPORT
═══════════════════════════════════════════════════════════════════════════════

GENERAL INFORMATION
Title: Campus Route A
Mode: LIVE
Location Condition: mixed
Created: 2025-12-01 14:30:00
Total Data Points: 45
Average Accuracy: 8.47m

SCENARIO DESCRIPTION
Testing live location tracking across campus with mixed indoor/outdoor conditions

MEASUREMENT DATA
┌─────┬──────────────┬──────────────┬────────────┬────────────┬──────────────┐
│ No  │   Latitude   │  Longitude   │ Accuracy(m)│ Altitude(m)│  Speed(m/s)  │
├─────┼──────────────┼──────────────┼────────────┼────────────┼──────────────┤
│ 1   │  -6.897147   │ 107.615423   │      5.23  │   150.45   │      0.12    │
│ 2   │  -6.897168   │ 107.615489   │      6.78  │   151.12   │      1.34    │
│ ...
└─────┴──────────────┴──────────────┴────────────┴────────────┴──────────────┘

SUMMARY
• Maximum Accuracy: 12.45m
• Minimum Accuracy: 3.12m
• Average Accuracy: 8.47m
```

## Testing & Eksplorasi

### Skenario Testing Recommended

1. **GPS Outdoor Testing**
   - Lokasi: Area outdoor terbuka
   - Kondisi: Cuaca cerah, sinyal satelit baik
   - Ekspektasi: Akurasi 5-10m

2. **GPS Indoor Testing**
   - Lokasi: Dalam ruangan
   - Kondisi: Jauh dari jendela
   - Ekspektasi: Akurasi 20-50m atau fail

3. **Network Location Testing**
   - Lokasi: Area dengan WiFi/4G
   - Kondisi: Beragam sinyal
   - Ekspektasi: Akurasi 50-200m, lebih cepat dari GPS

4. **Live Tracking Testing**
   - Rute: Berjalan/berkendara dengan jarak 500m-2km
   - Durasi: 5-10 menit
   - Recording: Capture perubahan akurasi dan jarak

## Troubleshooting

### Location Permission Denied
- Android: Buka Settings > Apps > demoo > Permissions > Location
- iOS: Buka Settings > demoo > Location > "While Using the App"

### GPS Location Not Found
- Pastikan lokasi outdoor dengan sinyal satelit jelas
- Aktifkan location service di device
- Tunggu 30 detik untuk cold start GPS

### Map Tidak Menampilkan
- Periksa internet connection
- OpenStreetMap tiles mungkin lambat
- Coba zoom in/out untuk refresh tiles

### Permission Error di iOS
- Jalankan: `cd ios && pod install`
- Build ulang project

## Fitur Lanjutan yang Dapat Dikembangkan

1. **Persistent Storage**
   - Simpan measurement ke local database (SQLite/Hive)
   - Load previous measurements saat app restart

2. **PDF Export**
   - Generate PDF report dengan charts dan graphs
   - Gunakan package: `pdf`, `printing`

3. **Real-time Sync**
   - Upload measurement ke cloud server
   - Sync dengan multiple devices

4. **Advanced Analytics**
   - Visualisasi akurasi dalam bentuk chart
   - Heatmap area berdasarkan akurasi
   - Prediksi kualitas sinyal

5. **Background Tracking**
   - Track lokasi di background
   - Notifikasi saat masuk area tertentu

## Kesimpulan

Modul 5 telah mengimplementasikan:
- ✅ GPS Location detection dengan akurasi tinggi
- ✅ Network Location detection untuk indoor
- ✅ Live Location tracking real-time
- ✅ Map visualization dengan OpenStreetMap
- ✅ Measurement reporting dan export
- ✅ Modular architecture dengan GetX
- ✅ Permission handling (Android & iOS)
- ✅ Service layer untuk separation of concerns

Struktur proyek yang modular memudahkan pengembangan dan maintenance lebih lanjut.
