import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/foundation.dart'; // PENTING: Untuk mendeteksi Web (kIsWeb)

// --- PROGRAM UTAMA ---
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inisialisasi Firebase sesuai Platform
  if (kIsWeb) {
    // Kodingan untuk WEB (Browser) - Menggunakan Config Manual yang kamu temukan
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: "AIzaSyC80jgpbqjqwWC2sPMledxQLEmr7KlzkrM",
        authDomain: "remed-4869.firebaseapp.com",
        databaseURL: "https://remed-4869-default-rtdb.asia-southeast1.firebasedatabase.app",
        projectId: "remed-4869",
        storageBucket: "remed-4869.firebasestorage.app",
        messagingSenderId: "137472041928",
        appId: "1:137472041928:web:057459bafdda7233dad6fd",
        measurementId: "G-R807KT0J5Z",
      ),
    );
  } else {
    // Kodingan untuk ANDROID/IOS - Otomatis baca file google-services.json
    // Pastikan file google-services.json sudah ada di folder android/app
    await Firebase.initializeApp();
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'UTS IoT Kagari',
      theme: ThemeData(
        brightness: Brightness.dark, // Tema Gelap
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const HalamanUts(),
    );
  }
}

class HalamanUts extends StatefulWidget {
  const HalamanUts({super.key});

  @override
  State<HalamanUts> createState() => _HalamanUtsState();
}

class _HalamanUtsState extends State<HalamanUts> {
  final DatabaseReference _dbRef = FirebaseDatabase.instance.ref();

  // Variabel Data
  int _suhu = 0;
  int _kelembapan = 0;
  int _statusLed = 0;
  int _p1Status = 0;
  int _p2Status = 0;

  @override
  void initState() {
    super.initState();
    _mulaiListener();
  }

  void _mulaiListener() {
    // 1. Dengar Sensor Suhu/Lembap
    _dbRef.child('sensor').onValue.listen((event) {
      final data = event.snapshot.value as Map?;
      if (data != null) {
        setState(() {
          // Pakai try-catch kecil untuk jaga-jaga kalau data bukan int
          _suhu = (data['suhu'] is int) ? data['suhu'] : 0;
          _kelembapan = (data['kelembapan'] is int) ? data['kelembapan'] : 0;
        });
      }
    });

    // 2. Dengar Status LED Rumah
    _dbRef.child('kontrol_led/status').onValue.listen((event) {
      if (event.snapshot.exists) {
        setState(() => _statusLed = event.snapshot.value as int);
      }
    });

    // 3. Dengar Pasien 01
    _dbRef.child('rumah_sakit/pasien_01/status').onValue.listen((event) {
      if (event.snapshot.exists) {
        setState(() => _p1Status = event.snapshot.value as int);
      }
    });

    // 4. Dengar Pasien 02
    _dbRef.child('rumah_sakit/pasien_02/status').onValue.listen((event) {
      if (event.snapshot.exists) {
        setState(() => _p2Status = event.snapshot.value as int);
      }
    });
  }

  // Fungsi Kirim Data ke Firebase
  void _updateLed(int val) => _dbRef.child('kontrol_led').update({'status': val});
  
  void _updatePasien(String id, int val) {
    _dbRef.child('rumah_sakit/$id').update({
      'status': val,
      'pesan': val == 1 ? "DARURAT!" : "Aman"
    });
  }

  @override
  Widget build(BuildContext context) {
    // Logika Alarm: Jika salah satu pasien = 1, maka darurat aktif
    bool darurat = (_p1Status == 1 || _p2Status == 1);

    return Scaffold(
      appBar: AppBar(
        title: const Text("UTS IoT - Kagari (Final)"), 
        backgroundColor: Colors.indigo,
        elevation: 5,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ============================================
            // BAGIAN SOAL 1: SMART HOME
            // ============================================
            const Text("SOAL 1: SMART HOME", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.cyanAccent, fontSize: 18)),
            const SizedBox(height: 15),
            
            // Kartu Monitor Sensor
            Row(
              children: [
                _kotakInfo("Suhu", "$_suhu°C", Icons.thermostat, Colors.orange),
                const SizedBox(width: 10),
                _kotakInfo("Lembap", "$_kelembapan%", Icons.water_drop, Colors.blue),
              ],
            ),
            
            const SizedBox(height: 15),
            
            // Tombol Kontrol Lampu
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.white24),
                borderRadius: BorderRadius.circular(10)
              ),
              child: Column(
                children: [
                   const Text("KONTROL LAMPU UTAMA", style: TextStyle(color: Colors.white70)),
                   const SizedBox(height: 10),
                   Row(
                    children: [
                      Expanded(child: ElevatedButton(
                        onPressed: () => _updateLed(1), 
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _statusLed == 1 ? Colors.purpleAccent : Colors.grey[800],
                          foregroundColor: Colors.white
                        ),
                        child: const Text("NYALA"),
                      )),
                      const SizedBox(width: 10),
                      Expanded(child: ElevatedButton(
                        onPressed: () => _updateLed(0), 
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _statusLed == 0 ? Colors.purpleAccent : Colors.grey[800],
                          foregroundColor: Colors.white
                        ),
                        child: const Text("MATI"),
                      )),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),
            const Divider(color: Colors.white24, thickness: 2),
            const SizedBox(height: 20),

            // ============================================
            // BAGIAN SOAL 2: RUMAH SAKIT
            // ============================================
            const Text("SOAL 2: SISTEM RUMAH SAKIT", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.redAccent, fontSize: 18)),
            const SizedBox(height: 15),
            
            // Panel Kontrol Pasien 1
            _barisPasien("Pasien 01 (Kamar A)", "pasien_01", _p1Status),
            const SizedBox(height: 10),
            // Panel Kontrol Pasien 2
            _barisPasien("Pasien 02 (Kamar B)", "pasien_02", _p2Status),

            const SizedBox(height: 25),
            
            // Layar Monitor Perawat
            AnimatedContainer(
              duration: const Duration(milliseconds: 500),
              padding: const EdgeInsets.all(20),
              width: double.infinity,
              decoration: BoxDecoration(
                color: darurat ? Colors.red[900] : Colors.green[800],
                borderRadius: BorderRadius.circular(15),
                border: darurat ? Border.all(color: Colors.redAccent, width: 4) : null,
                boxShadow: [
                  if(darurat) BoxShadow(color: Colors.red.withOpacity(0.6), blurRadius: 20, spreadRadius: 2)
                ],
              ),
              child: Column(
                children: [
                  Icon(darurat ? Icons.warning_amber_rounded : Icons.local_hospital, size: 60, color: Colors.white),
                  const SizedBox(height: 10),
                  const Text("MONITOR NURSE STATION", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white70)),
                  const SizedBox(height: 5),
                  Text(
                    darurat ? "PERHATIAN!\nPASIEN MEMBUTUHKAN BANTUAN" : "SEMUA PASIEN AMAN",
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Colors.white),
                  ),
                  if (_p1Status == 1) const Text("-> Cek Kamar A (01)", style: TextStyle(color: Colors.yellowAccent)),
                  if (_p2Status == 1) const Text("-> Cek Kamar B (02)", style: TextStyle(color: Colors.yellowAccent)),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  // --- Widget Pembantu (Biar rapi) ---
  
  Widget _kotakInfo(String label, String val, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 10),
        decoration: BoxDecoration(color: Colors.grey[850], borderRadius: BorderRadius.circular(12)),
        child: Column(children: [
          Icon(icon, color: color, size: 32), 
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(color: Colors.white60)), 
          Text(val, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold))
        ]),
      ),
    );
  }

  Widget _barisPasien(String label, String id, int status) {
    return Card(
      color: Colors.blueGrey[900],
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
            Row(
              children: [
                ElevatedButton(
                  onPressed: () => _updatePasien(id, 1), // Kirim 1 (Darurat)
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 12)),
                  child: const Text("SOS"),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () => _updatePasien(id, 0), // Kirim 0 (Aman)
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 12)),
                  child: const Text("OK"),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}