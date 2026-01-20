# Proyek IoT Monitoring Suhu & Sistem Rumah Sakit

Proyek ini dibuat untuk memenuhi tugas UTS IoT. Sistem ini menggabungkan aplikasi mobile (Flutter) dan perangkat keras (ESP32) yang terhubung melalui Firebase Realtime Database.

**Nama:** Fauzan (Kagari)  
**NIM:** 3.34.24.1.08  

## Fitur
1. **Smart Home Monitor:** Memantau Suhu & Kelembapan (DHT11) dan mengontrol lampu LED via Internet.
2. **Hospital Alert System:** Simulasi tombol darurat pasien yang akan menyalakan alarm di pos perawat (Aplikasi & LED Merah).

## Tech Stack
- **Hardware:** ESP32, DHT11, LED, Resistor.
- **Software:** Flutter (Dart), Firebase Realtime Database.
- **Tools:** VS Code, Arduino IDE.

## Cara Menggunakan
1. Clone repositori ini.
2. Masukkan file `google-services.json` anda sendiri ke folder `android/app/`.
3. Sesuaikan API Key dan URL Database di kode ESP32 dan Flutter.
