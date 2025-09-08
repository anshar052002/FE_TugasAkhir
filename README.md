# ChiliLeaf - Aplikasi Klasifikasi Penyakit Daun Cabai

Aplikasi Flutter untuk mendeteksi penyakit pada daun cabai menggunakan AI/Machine Learning.

## Setup Backend Server

Aplikasi ini memerlukan backend server untuk melakukan klasifikasi gambar. Ikuti langkah-langkah berikut:

### 1. Persiapan Backend
```bash
# Clone atau siapkan backend server
# Pastikan backend memiliki endpoint:
# - GET /health (health check)
# - POST /classify (image classification)
```

### 2. Menjalankan Backend
```bash
# Jalankan backend server di localhost:8000
python main.py
# atau
uvicorn main:app --host 0.0.0.0 --port 8000
```

### 3. Konfigurasi Network

**Untuk Android Emulator:**
- Backend harus berjalan di `localhost:8000` di komputer host
- App akan mengakses via `http://10.0.2.2:8000`

**Untuk Physical Device:**
- Ganti IP di `lib/services/api_service.dart`
- Gunakan IP address komputer host (misal: `http://192.168.1.100:8000`)

## Struktur Aplikasi

```
lib/
├── main.dart                 # Entry point
├── pages/
│   ├── splash_page.dart     # Splash screen dengan animasi
│   ├── onboarding_page.dart # Onboarding untuk user baru
│   ├── welcome_page.dart    # Halaman utama
│   ├── klasifikasi_page.dart # Halaman klasifikasi
│   ├── help_page.dart       # Bantuan dan FAQ
│   └── settings_page.dart   # Pengaturan aplikasi
├── services/
│   └── api_service.dart     # HTTP client untuk backend
├── utils/
│   ├── error_handler.dart   # Centralized error handling
│   └── tflite_helper.dart   # AI model helper
└── models/
    └── prediction_history.dart # Model data
```

## Fitur

- ✅ Splash screen dengan animasi
- ✅ Onboarding untuk user pertama kali
- ✅ Klasifikasi gambar daun cabai
- ✅ Ambil foto dari kamera atau galeri
- ✅ Error handling yang komprehensif
- ✅ Backend status monitoring
- ✅ Bantuan dan FAQ
- ✅ Pengaturan aplikasi

## Troubleshooting

### Backend Connection Issues

1. **TimeoutException**: Backend server tidak berjalan
   - Pastikan server berjalan di `localhost:8000`
   - Check dengan browser: `http://localhost:8000/health`

2. **SocketException**: Network connectivity issue
   - Untuk emulator: pastikan menggunakan `10.0.2.2:8000`
   - Untuk device: gunakan IP address yang benar

3. **Connection Refused**: Port atau service tidak tersedia
   - Pastikan tidak ada firewall yang memblokir
   - Cek apakah port 8000 sudah digunakan aplikasi lain

### Development

```bash
# Run aplikasi
flutter run

# Build APK
flutter build apk

# Hot reload saat development
# Tekan 'r' di terminal atau gunakan IDE hot reload
```

## Dependencies

- `flutter`: Framework utama
- `image_picker`: Untuk ambil foto dari kamera/galeri
- `http`: HTTP client untuk API calls
- `shared_preferences`: Local storage
- `provider`: State management (jika digunakan)

## Backend Requirements

Backend server harus menyediakan endpoint:

```
GET /health
Response: {"status": "healthy"}

POST /classify
Body: multipart/form-data dengan file gambar
Response: {
  "success": true,
  "class": "nama_penyakit",
  "confidence": 0.95,
  "disease_info": {...}
}
