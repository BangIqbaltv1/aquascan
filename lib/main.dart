import 'dart:io';
import 'dart:convert'; // Untuk JSON
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'tflite_service.dart';
import 'database_helper.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AquaScan',
      debugShowCheckedModeBanner: false,
      // Upgrade Tema: Menggunakan warna air (Cyan/Biru)
      theme: ThemeData(
        primarySwatch: Colors.cyan,
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF0F8FF),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.cyan,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
      ),
      home: const MainScreen(),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});
  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  final List<Widget> _pages = [const ScanPage(), const HistoryPage()];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _pages),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: Colors.cyan[800],
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.camera_alt), label: 'Scan'),
          BottomNavigationBarItem(icon: Icon(Icons.history), label: 'Riwayat'),
        ],
      ),
    );
  }
}

// ==========================================
// HALAMAN SCAN (UPGRADE UI)
// ==========================================
class ScanPage extends StatefulWidget {
  const ScanPage({super.key});
  @override
  State<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends State<ScanPage> {
  final TFLiteService _tfliteService = TFLiteService();
  final ImagePicker _picker = ImagePicker();
  final DatabaseHelper _dbHelper = DatabaseHelper();

  File? _image;
  bool _isLoading = false;
  bool _isModelLoaded = false;
  Map<String, double>? _results;

  @override
  void initState() {
    super.initState();
    _initModel();
  }

  Future<void> _initModel() async {
    await _tfliteService.loadModel();
    setState(() => _isModelLoaded = true);
  }

  Future<void> _pickImage(ImageSource source) async {
    final pickedFile = await _picker.pickImage(source: source);
    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
        _results = null;
      });
    }
  }

  Future<void> _predictImage() async {
    if (_image == null) return;
    setState(() => _isLoading = true);

    try {
      final results = await _tfliteService.predict(_image!);
      setState(() => _results = results);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _saveToHistory() async {
    if (_results == null) return;
    var topEntry = _results!.entries.reduce((a, b) => a.value > b.value ? a : b);
    
    // Simpan semua probabilitas ke JSON
    String probsJson = jsonEncode(_results);

    History history = History(
      label: topEntry.key,
      confidence: topEntry.value,
      timestamp: DateTime.now().toString().substring(0, 19),
      imagePath: _image!.path, // Simpan path gambar
      probabilities: probsJson, // Simpan 6 probabilitas
    );

    await _dbHelper.insertHistory(history);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Hasil berhasil disimpan!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('AquaScan - Deteksi Air'), centerTitle: true),
      body: !_isModelLoaded
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Preview Gambar (Lebih Modern)
                  Container(
                    height: 300,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10, spreadRadius: 2)],
                      border: Border.all(color: Colors.cyan, width: 2),
                    ),
                    child: _image != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(18),
                            child: Image.file(_image!, fit: BoxFit.cover),
                          )
                        : const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.water_drop, size: 80, color: Colors.cyan),
                              SizedBox(height: 10),
                              Text('Ambil gambar permukaan air', style: TextStyle(color: Colors.grey)),
                            ],
                          ),
                  ),
                  const SizedBox(height: 20),

                  // Tombol Kamera & Galeri
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _pickImage(ImageSource.camera),
                          icon: const Icon(Icons.camera_alt),
                          label: const Text('Kamera'),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 15),
                            backgroundColor: Colors.white,
                            foregroundColor: Colors.cyan[800],
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _pickImage(ImageSource.gallery),
                          icon: const Icon(Icons.photo_library),
                          label: const Text('Galeri'),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 15),
                            backgroundColor: Colors.white,
                            foregroundColor: Colors.cyan[800],
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Tombol Analisis
                  ElevatedButton(
                    onPressed: _image == null || _isLoading ? null : _predictImage,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      backgroundColor: Colors.cyan[700],
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: _isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text('Analisis Gambar', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  ),
                  
                  // Hasil Prediksi (Dibuat Bar Chart Visual)
                  if (_results != null) ...[
                    const SizedBox(height: 30),
                    const Text('Hasil Deteksi:', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 15),
                    ..._results!.entries.map((entry) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(entry.key, style: const TextStyle(fontWeight: FontWeight.w600)),
                                Text('${(entry.value * 100).toStringAsFixed(2)}%'),
                              ],
                            ),
                            const SizedBox(height: 4),
                            LinearProgressIndicator(
                              value: entry.value,
                              backgroundColor: Colors.grey[300],
                              color: entry.key == _results!.entries.reduce((a, b) => a.value > b.value ? a : b).key
                                  ? Colors.green
                                  : Colors.cyan,
                              minHeight: 8,
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      onPressed: _saveToHistory,
                      icon: const Icon(Icons.save),
                      label: const Text('Simpan ke Riwayat'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ],
                ],
              ),
            ),
    );
  }
}

// ==========================================
// HALAMAN RIWAYAT (List Sederhana)
// ==========================================
class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});
  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  List<History> _histories = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    setState(() => _isLoading = true);
    final histories = await _dbHelper.getHistory();
    setState(() {
      _histories = histories;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Deteksi'),
        centerTitle: true,
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadHistory)
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _histories.isEmpty
              ? const Center(child: Text('Belum ada riwayat deteksi.'))
              : ListView.builder(
                  padding: const EdgeInsets.all(10),
                  itemCount: _histories.length,
                  itemBuilder: (context, index) {
                    final item = _histories[index];
                    return Card(
                      elevation: 3,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      child: ListTile(
                        onTap: () {
                          // Pindah ke Halaman Detail
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => DetailHistoryPage(history: item)),
                          );
                        },
                        leading: CircleAvatar(
                          backgroundColor: item.label.contains('natural') ? Colors.green : Colors.orange,
                          child: const Icon(Icons.water_drop, color: Colors.white),
                        ),
                        title: Text(item.label, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('Akurasi: ${(item.confidence * 100).toStringAsFixed(2)}%\nWaktu: ${item.timestamp}'),
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                        isThreeLine: true,
                      ),
                    );
                  },
                ),
    );
  }
}

// ==========================================
// HALAMAN DETAIL (KONSEP TEMANMU - UPGRADE)
// ==========================================
class DetailHistoryPage extends StatefulWidget {
  final History history;
  const DetailHistoryPage({super.key, required this.history});

  @override
  State<DetailHistoryPage> createState() => _DetailHistoryPageState();
}

class _DetailHistoryPageState extends State<DetailHistoryPage> {
  int _selectedTab = 0; // 0: Asli, 1: Edge, 2: Threshold

  // Fungsi untuk menghasilkan teks analisis otomatis
  String getAnalisis(String label) {
    if (label.contains('plastic') || label.contains('polythene')) {
      return "Terdeteksi dominasi sampah plastik. Permukaan air terlihat dipenuhi material anorganik yang sulit terurai. Saran: Lakukan pembersihan mekanis menggunakan jaring sampah di area ini.";
    } else if (label.contains('chemical')) {
      return "Terdeteksi indikasi pencemaran kimia. Warna air mungkin berubah akibat limbah. Saran: Hindari kontak langsung dan laporkan ke dinas lingkungan untuk uji lab.";
    } else if (label.contains('natural')) {
      return "Kondisi air terpantau relatif alami/organik. Dominasi vegetasi atau ganggang. Saran: Pemantauan rutin tetap diperlukan agar ekosistem seimbang.";
    } else {
      return "Terdeteksi campuran sampah (mixed). Saran: Diperlukan penanganan menyeluruh (organik dan anorganik).";
    }
  }

  // Fungsi untuk memberikan warna unik pada setiap kelas (ala GitHub)
  Color getColorForClass(String className) {
    switch (className) {
      case 'Algae_Pollution': return Colors.green;
      case 'chemical_pollution': return Colors.purple;
      case 'mixed_pollution': return Colors.orange;
      case 'natural_polution': return Colors.blue;
      case 'plastic_pollution': return Colors.red;
      case 'polythene_pollution': return Colors.pink;
      default: return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    Map<String, dynamic> probs = jsonDecode(widget.history.probabilities);

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Analisis')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. GAMBAR DENGAN EFEK TAB (ASLI, EDGE, THRESHOLD)
            Container(
              height: 220,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15),
                color: Colors.black12,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: _selectedTab == 0
                    // Tampilan Asli
                    ? Image.file(File(widget.history.imagePath), fit: BoxFit.cover)
                    // Simulasi Tampilan Edge (Grayscale Kontras Tinggi)
                    : _selectedTab == 1
                        ? ColorFiltered(
                            colorFilter: const ColorFilter.matrix([
                              -1, 0, 0, 0, 255, // Merah
                              0, -1, 0, 0, 255, // Hijau
                              0, 0, -1, 0, 255, // Biru
                              0, 0, 0, 1, 0,    // Alpha
                            ]),
                            child: Image.file(File(widget.history.imagePath), fit: BoxFit.cover),
                          )
                        // Simulasi Tampilan Threshold (Hitam Putih Ekstrem)
                        : ColorFiltered(
                            colorFilter: const ColorFilter.matrix([
                              0.33, 0.33, 0.33, 0, 0,
                              0.33, 0.33, 0.33, 0, 0,
                              0.33, 0.33, 0.33, 0, 0,
                              0, 0, 0, 1, 0,
                            ]),
                            child: Image.file(File(widget.history.imagePath), fit: BoxFit.cover),
                          ),
              ),
            ),
            const SizedBox(height: 15),

            // 2. TAB INTERAKTIF (Asli, Edge, Threshold)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30),
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildClickableTab("Asli", 0),
                  _buildClickableTab("Edge", 1),
                  _buildClickableTab("Threshold", 2),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // 3. HEADER HASIL
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(widget.history.label, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(color: Colors.green, borderRadius: BorderRadius.circular(10)),
                  child: Text('${(widget.history.confidence * 100).toStringAsFixed(2)}%', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                )
              ],
            ),
            const Divider(height: 30),

            // 4. GITHUB-STYLE STACKED BAR CHART
            const Text("Distribusi Probabilitas (Stacked Bar):", style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Row(
              children: probs.entries.map((e) {
                double val = e.value;
                if (val < 0.01) return const SizedBox(); // Sembunyikan jika < 1%
                return Expanded(
                  flex: (val * 1000).toInt(), // Pembobotan lebar bar
                  child: Container(
                    height: 20,
                    decoration: BoxDecoration(
                      color: getColorForClass(e.key),
                      // Membuat sudut membulat di ujung kiri dan kanan
                      borderRadius: BorderRadius.horizontal(
                        left: e.key == probs.keys.first ? const Radius.circular(5) : Radius.zero,
                        right: e.key == probs.keys.last ? const Radius.circular(5) : Radius.zero,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 10),
            
            // Legenda Bar (Teks kecil di bawah)
            Wrap(
              spacing: 10,
              runSpacing: 5,
              children: probs.entries.map((e) {
                if (e.value < 0.01) return const SizedBox();
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(width: 12, height: 12, color: getColorForClass(e.key)),
                    const SizedBox(width: 4),
                    Text('${e.key} (${(e.value * 100).toStringAsFixed(1)}%)', style: const TextStyle(fontSize: 10)),
                  ],
                );
              }).toList(),
            ),
            
            const SizedBox(height: 20),
            const Divider(),

            // 5. PROBABILITAS DETAIL (VERTIKAL)
            const Text("Detail Persentase:", style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            ...probs.entries.map((e) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    Text(e.key, style: const TextStyle(fontSize: 12)),
                    Text('${(e.value * 100).toStringAsFixed(2)}%', style: const TextStyle(fontSize: 12)),
                  ]),
                  LinearProgressIndicator(
                    value: e.value, 
                    minHeight: 5, 
                    backgroundColor: Colors.grey[300], 
                    color: getColorForClass(e.key)
                  ),
                ],
              ),
            )).toList(),
            
            const SizedBox(height: 20),

            // 6. TEKS ANALISIS
            Card(
              color: Colors.blue[50],
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Analisis Gambar", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 8),
                    Text(getAnalisis(widget.history.label), style: const TextStyle(height: 1.5)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text("Waktu: ${widget.history.timestamp}", style: const TextStyle(color: Colors.grey, fontSize: 12), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  // Widget Tab yang bisa diklik
  Widget _buildClickableTab(String text, int index) {
    bool isActive = _selectedTab == index;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedTab = index;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? Colors.cyan : Colors.transparent,
          borderRadius: BorderRadius.circular(30),
        ),
        child: Text(
          text, 
          style: TextStyle(
            color: isActive ? Colors.white : Colors.black, 
            fontWeight: FontWeight.bold
          )
        ),
      ),
    );
  }
}